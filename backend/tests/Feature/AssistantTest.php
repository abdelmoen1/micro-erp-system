<?php

namespace Tests\Feature;

use App\Models\Product;
use App\Models\Store;
use App\Models\Supplier;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * 2.0 in-app assistant. Gemini is faked: each test scripts the model's turns and checks what the
 * server sends back to it (tool results) and to the phone (reply and action cards).
 */
class AssistantTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;
    private User $owner;
    private Product $pepsi;

    protected function setUp(): void
    {
        parent::setUp();
        config(['hisbah.assistant.gemini_key' => 'test-key', 'hisbah.assistant.model' => 'gemini-test']);
        $this->store = $this->makeStore('بقالة الأمل');
        $this->owner = $this->makeUser($this->store);
        $this->pepsi = $this->makeProduct($this->store, ['name' => 'بيبسي 330', 'selling_price' => '3.00', 'cost_price' => '2.20', 'current_stock' => 48]);
    }

    /** @param list<array> $turns the model's turns, in order */
    private function script(array $turns): void
    {
        $responses = array_map(fn(array $parts) => Http::response(['candidates' => [['content' => ['role' => 'model', 'parts' => $parts]]]]), $turns);
        Http::fake(['generativelanguage.googleapis.com/*' => Http::sequence($responses)]);
    }

    private function say(string $message, ?User $user = null, array $extra = [])
    {
        return $this->actingAs($user ?? $this->owner, 'sanctum')
            ->postJson('/api/v1/assistant/messages', ['message' => $message] + $extra);
    }

    public function test_a_question_is_answered_from_the_shops_own_data(): void
    {
        $this->script([
            [['functionCall' => ['name' => 'find_products', 'args' => ['query' => 'بيبسي']], 'thoughtSignature' => 'sig-1']],
            [['text' => 'عندك 48 علبة بيبسي، سعر العلبة 3 شيكل.']],
        ]);

        $this->say('قديش عندي بيبسي؟')->assertOk()
            ->assertJsonPath('data.reply', 'عندك 48 علبة بيبسي، سعر العلبة 3 شيكل.')
            ->assertJsonPath('data.actions', []);

        Http::assertSentCount(2);
        $recorded = Http::recorded();
        $second = $recorded[1][0]->data();
        // The model's turn goes back unchanged (with its thought signature), then the tool result.
        $this->assertSame('sig-1', $second['contents'][1]['parts'][0]['thoughtSignature']);
        $result = $second['contents'][2]['parts'][0]['functionResponse'];
        $this->assertSame('find_products', $result['name']);
        $this->assertSame($this->pepsi->id, $result['response']['products'][0]['id']);
        $this->assertSame('48 قطعة', $result['response']['products'][0]['stock']);
        $this->assertSame('test-key', $recorded[0][0]->header('x-goog-api-key')[0]);
        $this->assertStringContainsString('بقالة الأمل', $second['systemInstruction']['parts'][0]['text']);
    }

    public function test_a_sale_comes_back_as_a_card_and_nothing_is_sold_on_the_server(): void
    {
        $this->script([
            [['functionCall' => ['name' => 'propose_sale', 'args' => ['items' => [['product_id' => $this->pepsi->id, 'quantity' => 2]]]]]],
            [['text' => 'جهزتلك الفاتورة، راجعها واضغط تأكيد.']],
        ]);

        $response = $this->say('بيع ٢ بيبسي')->assertOk()
            ->assertJsonPath('data.actions.0.type', 'sale')
            ->assertJsonPath('data.actions.0.payload.items.0.product_id', $this->pepsi->id)
            ->assertJsonPath('data.actions.0.payload.items.0.quantity', '2')
            ->assertJsonPath('data.actions.0.payload.total', '6.00')
            ->assertJsonPath('data.actions.0.lines.0', 'بيبسي 330 × 2 = 6.00 ₪');

        $this->assertDatabaseCount('invoices', 0);
        $this->assertSame(48.0, (float) $this->pepsi->refresh()->current_stock);
        $this->assertTrue(\Illuminate\Support\Str::isUuid($response->json('data.conversation_id')));
    }

    public function test_a_price_change_is_proposed_with_before_and_after(): void
    {
        $this->script([
            [['functionCall' => ['name' => 'propose_product_update', 'args' => ['product_id' => $this->pepsi->id, 'selling_price' => 3.5]]]],
            [['text' => 'راجع التعديل واضغط تأكيد.']],
        ]);

        $this->say('خلي سعر البيبسي ٣ ونص')->assertOk()
            ->assertJsonPath('data.actions.0.type', 'update_product')
            ->assertJsonPath('data.actions.0.payload.changes.selling_price', '3.50')
            ->assertJsonPath('data.actions.0.lines.1', 'سعر البيع: 3.00 ← 3.50 ₪');
        $this->assertSame('3.00', (string) $this->pepsi->refresh()->selling_price);
    }

    public function test_an_employee_cannot_get_a_price_change_card(): void
    {
        $employee = $this->makeUser($this->store, 'employee');
        $this->script([
            [['functionCall' => ['name' => 'propose_product_update', 'args' => ['product_id' => $this->pepsi->id, 'selling_price' => 1]]]],
            [['text' => 'تعديل الأسعار للمالك أو المدير.']],
        ]);

        $this->say('خلي البيبسي بشيكل', $employee)->assertOk()->assertJsonPath('data.actions', []);
        $result = Http::recorded()[1][0]->data()['contents'][2]['parts'][0]['functionResponse']['response'];
        $this->assertStringContainsString('للمالك أو المدير', $result['error']);
    }

    public function test_another_stores_product_cannot_be_reached(): void
    {
        $theirs = $this->makeProduct($this->makeStore('Other'), ['name' => 'Theirs']);
        $this->script([
            [['functionCall' => ['name' => 'propose_sale', 'args' => ['items' => [['product_id' => $theirs->id, 'quantity' => 1]]]]]],
            [['text' => 'ما لقيت الصنف.']],
        ]);

        $this->say('بيع واحد')->assertOk()->assertJsonPath('data.actions', []);
        $result = Http::recorded()[1][0]->data()['contents'][2]['parts'][0]['functionResponse']['response'];
        $this->assertArrayHasKey('error', $result);
    }

    public function test_the_conversation_continues_and_hears_what_happened_to_a_card(): void
    {
        $this->script([
            [['text' => 'أهلا! شو بدك؟']],
            [['text' => 'تمام.']],
        ]);

        $id = $this->say('مرحبا')->assertOk()->json('data.conversation_id');
        $card = (string) \Illuminate\Support\Str::uuid();
        $this->say('شكرا', null, ['conversation_id' => $id, 'events' => [['action_id' => $card, 'status' => 'done', 'detail' => 'فاتورة 12']]])
            ->assertOk()->assertJsonPath('data.conversation_id', $id);

        $contents = Http::recorded()[1][0]->data()['contents'];
        $this->assertCount(3, $contents);
        $this->assertStringContainsString($card . ': نفّذها المستخدم بنجاح (فاتورة 12)', $contents[2]['parts'][0]['text']);
        $this->assertStringEndsWith('شكرا', $contents[2]['parts'][0]['text']);
    }

    public function test_the_daily_limit_and_the_switch(): void
    {
        config(['hisbah.assistant.daily_limit' => 1]);
        $this->script([[['text' => 'أهلا']]]);
        $this->say('مرحبا')->assertOk()->assertJsonPath('data.remaining_today', 0);
        $this->say('مرحبا')->assertStatus(429)->assertJsonPath('code', 'ASSISTANT_DAILY_LIMIT');

        config(['hisbah.assistant.gemini_key' => null]);
        $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/assistant')->assertOk()->assertJsonPath('data.enabled', false);
        $this->say('مرحبا')->assertStatus(503)->assertJsonPath('code', 'ASSISTANT_OFF');
    }

    public function test_googles_free_quota_answer_becomes_a_clear_busy_message(): void
    {
        Http::fake(['generativelanguage.googleapis.com/*' => Http::response(['error' => ['message' => 'quota']], 429)]);
        $this->say('مرحبا')->assertStatus(429)->assertJsonPath('code', 'ASSISTANT_BUSY');
    }

    public function test_an_overloaded_model_hands_over_to_the_next_one_which_keeps_the_conversation(): void
    {
        config(['hisbah.assistant.fallback_models' => ['gemini-lite-test']]);
        Http::fake([
            'generativelanguage.googleapis.com/*/gemini-test:*' => Http::response(['error' => ['message' => 'high demand']], 503),
            'generativelanguage.googleapis.com/*/gemini-lite-test:*' => Http::sequence([
                Http::response(['candidates' => [['content' => ['role' => 'model', 'parts' => [
                    ['functionCall' => ['name' => 'find_products', 'args' => ['query' => 'بيبسي']], 'thoughtSignature' => 'lite-sig'],
                ]]]]]),
                Http::response(['candidates' => [['content' => ['role' => 'model', 'parts' => [['text' => 'عندك 48 علبة.']]]]]]),
            ]),
        ]);

        $this->say('قديش عندي بيبسي؟')->assertOk()->assertJsonPath('data.reply', 'عندك 48 علبة.');

        $urls = array_map(fn($pair) => $pair[0]->url(), Http::recorded()->all());
        // The main model once; then the lite one answers, and the tool step stays on it.
        $this->assertCount(3, $urls);
        $this->assertStringContainsString('gemini-test:', $urls[0]);
        $this->assertStringContainsString('gemini-lite-test:', $urls[1]);
        $this->assertStringContainsString('gemini-lite-test:', $urls[2]);
    }

    public function test_a_tool_called_without_arguments_goes_back_to_google_as_objects(): void
    {
        $this->script([
            [['functionCall' => ['name' => 'list_low_stock', 'args' => new \stdClass()]]],
            [['text' => 'ما في شي ناقص.']],
        ]);

        $this->say('شو الناقص عندي؟')->assertOk()->assertJsonPath('data.reply', 'ما في شي ناقص.');

        // Google refuses `"args":[]` and a list as a function response (live 400 on 12-18).
        $body = Http::recorded()[1][0]->body();
        $this->assertStringContainsString('"args":{}', $body);
        $this->assertStringNotContainsString('"args":[]', $body);
        $this->assertStringNotContainsString('"response":[', $body);
    }

    public function test_goods_from_a_supplier_come_back_as_a_card_and_nothing_is_bought(): void
    {
        $this->pepsi->update(['barcode' => '7290001', 'pack_size' => 24, 'pack_price' => '65.00']);
        Supplier::create(['store_id' => $this->store->id, 'name' => 'شركة النور']);
        $this->script([
            [['functionCall' => ['name' => 'propose_goods_receipt', 'args' => [
                'supplier_name' => 'شركة النور',
                'items' => [
                    ['product_id' => $this->pepsi->id, 'cartons' => 5, 'buy_price' => 60],
                    ['name' => 'شيبس جديد', 'selling_price' => 2, 'pieces' => 30, 'buy_price' => 1.2],
                    ['name' => 'جبنة بيضاء', 'selling_price' => 28, 'kilos' => 2.5, 'buy_price' => 20],
                ],
            ]]]],
            [['text' => 'جهزتلك البضاعة، راجعها.']],
        ]);

        $card = $this->say('استلمت من شركة النور 5 كراتين بيبسي بـ 60...')->assertOk()->json('data.actions.0');

        $this->assertSame('goods_receipt', $card['type']);
        $this->assertSame('شركة النور', $card['payload']['supplier_name']);
        $this->assertSame('المورد: شركة النور', $card['lines'][0]);
        // 5×60 + 30×1.20 + 2.5×20
        $this->assertSame('المجموع: 386.00 ₪', end($card['lines']));
        [$pepsi, $chips, $cheese] = $card['payload']['lines'];
        $this->assertSame(['kind' => 'carton', 'cartons' => 5, 'pack_size' => 24, 'loose_pieces' => 0], array_intersect_key($pepsi, array_flip(['kind', 'cartons', 'pack_size', 'loose_pieces'])));
        $this->assertSame($this->pepsi->id, $pepsi['product_id']);
        $this->assertSame('7290001', $pepsi['barcode']);
        $this->assertSame('65.00', $pepsi['carton_price']);
        $this->assertSame(['carton', 30, 1, null], [$chips['kind'], $chips['cartons'], $chips['pack_size'], $chips['product_id']]);
        $this->assertSame(['weight', '2.500', '28.00'], [$cheese['kind'], $cheese['kilos'], $cheese['selling_price']]);

        // Nothing bought, nothing moved.
        $this->assertDatabaseCount('purchase_invoices', 0);
        $this->assertSame(48, (int) $this->pepsi->fresh()->current_stock);
    }

    public function test_an_employee_cannot_get_a_goods_card(): void
    {
        $cashier = $this->makeUser($this->store, 'employee');
        $this->script([
            [['functionCall' => ['name' => 'propose_goods_receipt', 'args' => ['items' => [['product_id' => $this->pepsi->id, 'cartons' => 1]]]]]],
            [['text' => 'هذه للمالك فقط.']],
        ]);

        $this->say('سجل بضاعة', $cashier)->assertOk()->assertJsonPath('data.actions', []);
    }

    public function test_every_model_busy_is_a_clear_busy_message(): void
    {
        config(['hisbah.assistant.fallback_models' => ['gemini-lite-test']]);
        Http::fake(['generativelanguage.googleapis.com/*' => Http::response(['error' => ['message' => 'high demand']], 503)]);
        $this->say('مرحبا')->assertStatus(429)->assertJsonPath('code', 'ASSISTANT_BUSY');
        Http::assertSentCount(2);
    }

    public function test_pharmacy_tools_appear_only_for_shops_that_track_expiry(): void
    {
        $this->script([[['text' => 'أهلا']], [['text' => 'أهلا']]]);
        $this->say('مرحبا')->assertOk();
        $names = array_column(Http::recorded()[0][0]->data()['tools'][0]['functionDeclarations'], 'name');
        $this->assertNotContains('list_expiring', $names);
        $this->assertNotContains('propose_variants', $names);

        $this->store->update(['business_type' => 'pharmacy']);
        $this->owner->refresh();
        $this->say('مرحبا')->assertOk();
        $names = array_column(Http::recorded()[1][0]->data()['tools'][0]['functionDeclarations'], 'name');
        $this->assertContains('list_expiring', $names);
        $this->assertContains('propose_expiry_batch', $names);
    }
}
