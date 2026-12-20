<?php

namespace App\Services\Assistant;

use App\Exceptions\ApiException;
use App\Models\User;
use App\Services\DashboardService;
use App\Services\ExpiryService;
use App\Support\BusinessClock;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;

/**
 * One message to the in-app assistant: the model reads the conversation, calls the shop's tools
 * (AssistantTools) as many times as it needs, and answers. Changes come back as action cards for
 * the phone to confirm. The conversation is kept in the cache for two hours per user, so the
 * phone only sends the new message (and what happened to earlier cards).
 */
class AssistantService
{
    /** Model turns per message; a question rarely needs more than three. */
    public const MAX_STEPS = 6;

    /** Turns kept per conversation, so an old chat does not grow without end. */
    public const MAX_CONTENTS = 40;

    public const TTL_MINUTES = 120;

    private const BUSINESS_NAMES = [
        'grocery' => 'بقالة / سوبرماركت',
        'pharmacy' => 'صيدلية',
        'clothing' => 'محل ملابس وأحذية',
        'cosmetics' => 'عطور ومستحضرات تجميل',
        'electronics' => 'جوالات وإلكترونيات',
        'stationery' => 'مكتبة وقرطاسية',
        'produce' => 'خضار وفواكه',
        'other' => 'محل',
    ];

    public function __construct(
        private readonly GeminiClient $gemini,
        private readonly DashboardService $dashboard,
        private readonly ExpiryService $expiry,
    ) {}

    public function enabled(): bool
    {
        return $this->gemini->enabled();
    }

    /**
     * @param  list<array{action_id: string, status: string, detail?: string}>  $events  what the
     *         shopkeeper did with earlier cards (done / cancelled / failed)
     * @return array{conversation_id: string, reply: string, actions: list<array>, remaining_today: int}
     */
    public function send(User $user, ?string $conversationId, string $message, array $events = []): array
    {
        if (!$this->enabled()) {
            throw new ApiException(503, 'ASSISTANT_OFF', 'المساعد الذكي غير مفعّل الآن.');
        }

        $used = $this->countToday($user);
        $limit = (int) config('hisbah.assistant.daily_limit', 80);
        if ($used >= $limit) {
            throw new ApiException(429, 'ASSISTANT_DAILY_LIMIT', "وصلت حد المساعد اليوم ($limit رسالة). يرجع بكرة.");
        }

        $conversationId = $conversationId && Str::isUuid($conversationId) ? $conversationId : (string) Str::uuid();
        $key = "assistant:{$user->id}:{$conversationId}";
        $contents = Cache::get($key, []);

        $text = trim($message);
        $notes = $this->eventNotes($events);
        if ($notes !== '') {
            $text = $notes . "\n\n" . $text;
        }
        $contents[] = ['role' => 'user', 'parts' => [['text' => $text]]];

        $tools = new AssistantTools($user, $this->dashboard, $this->expiry);
        $declarations = $tools->declarations();
        $system = $this->systemPrompt($user);
        $actions = [];
        $reply = '';

        for ($step = 0; $step < self::MAX_STEPS; $step++) {
            $turn = $this->gemini->generate($system, $contents, $declarations);
            $contents[] = $turn;

            $calls = array_values(array_filter($turn['parts'], fn($part) => isset($part['functionCall'])));
            $reply = trim(implode("\n", array_filter(array_map(
                fn($part) => isset($part['text']) && empty($part['thought']) ? $part['text'] : null,
                $turn['parts'],
            ))));

            if ($calls === []) {
                break;
            }

            $responses = [];
            foreach ($calls as $part) {
                $name = (string) ($part['functionCall']['name'] ?? '');
                $args = is_array($part['functionCall']['args'] ?? null) ? $part['functionCall']['args'] : [];
                $result = $tools->call($name, $args);
                // Gemini wants an object here: a plain list (or nothing) is wrapped.
                $result = $result === [] ? new \stdClass() : (array_is_list($result) ? ['items' => $result] : $result);
                $responses[] = ['functionResponse' => ['name' => $name, 'response' => $result]];
            }
            array_push($actions, ...$tools->takeActions());
            $contents[] = ['role' => 'user', 'parts' => $responses];
            $reply = '';
        }

        if ($reply === '') {
            $reply = $actions !== [] ? 'جهزتلك العملية، راجعها واضغط تأكيد.' : 'ما قدرت أكمل الطلب. جرّب تحكيه بطريقة أبسط.';
        }

        Cache::put($key, $this->trim($contents), now()->addMinutes(self::TTL_MINUTES));
        $this->bumpToday($user);

        return [
            'conversation_id' => $conversationId,
            'reply' => $reply,
            'actions' => $actions,
            'remaining_today' => max(0, $limit - $used - 1),
        ];
    }

    /** Forgets one of the user's own conversations («محادثة جديدة»); false when there is none. */
    public function forget(User $user, string $conversationId): bool
    {
        return Cache::pull("assistant:{$user->id}:{$conversationId}") !== null;
    }

    private function systemPrompt(User $user): string
    {
        $store = $user->store;
        $clock = BusinessClock::forStore($store);
        $type = self::BUSINESS_NAMES[$store->business_type] ?? 'محل';
        $role = match ($user->role?->value ?? (string) $user->role) {
            'owner' => 'صاحب المحل',
            'manager' => 'مدير',
            default => 'بائع (كاشير)',
        };
        $extra = match (true) {
            $store->tracksExpiry() => "\n- المحل يتابع تواريخ الانتهاء والمادة الفعالة؛ عند السؤال عن دواء ابحث بالاسم التجاري أو المادة الفعالة، واقترح البدائل الموجودة بنفس المادة.",
            $store->sellsVariants() => "\n- كل مقاس ولون صنف مستقل باسم مثل «قميص كتان M أزرق»؛ ابحث باسم الموديل ثم اختر المقاس واللون.",
            default => '',
        };

        return <<<PROMPT
أنت «مساعد حسبة»، مساعد ذكي داخل تطبيق حسبة لإدارة المحلات، تساعد العاملين في المحل بالبيع والمخزون والديون والأصناف.

المحل: «{$store->name}» — نوعه: {$type}.
المستخدم الذي يكلمك: {$user->name} ({$role}).
العملة: الشيكل (₪).

قواعد مهمة:
- رد باللهجة الفلسطينية البسيطة، بجمل قصيرة وواضحة، لأن الرد قد يُقرأ بصوت عالٍ. لا تستعمل جداول ولا رموز تنسيق.
- لا تخترع أرقامًا أبدًا: كل سعر أو كمية أو مبلغ يجب أن يأتي من الأدوات.
- قبل أي عملية على صنف أو زبون ابحث عنه لتعرف رقمه. إذا رجع أكثر من نتيجة متقاربة اسأل المستخدم أي واحد يقصد.
- لأي تغيير (بيع، تعديل صنف، صنف جديد، مخزون، بضاعة من مورد، دين، دفعة، زبون جديد) استعمل أدوات propose_*. هذه الأدوات لا تنفذ شيئًا: تظهر للمستخدم بطاقة ويؤكد بنفسه. بعدها قل له باختصار أن يراجع البطاقة ويضغط «تأكيد» أو يقول «أكّد». لا تقل أبدًا أن العملية تمت قبل أن يصلك أنها تمت.
- إذا طلب عدة أشياء مرة واحدة، جهّز كل واحدة ببطاقتها.
- إذا رفضت أداة الطلب (مثلًا الصلاحية للمالك فقط) اشرح السبب بلطف.
- لا تجاوب عن أشياء خارج المحل إلا بجملة قصيرة، وارجع للشغل.
- الكميات بالقطعة أو الكيلو حسب الصنف. «كرتونة» تعني عدد قطع الكرتونة المذكور في الصنف.{$extra}

التاريخ اليوم: {$clock->now()->toDateString()} (توقيت {$clock->timezone()}).
PROMPT;
    }

    private function eventNotes(array $events): string
    {
        $lines = [];
        foreach (array_slice($events, 0, 10) as $event) {
            $status = match ($event['status'] ?? '') {
                'done' => 'نفّذها المستخدم بنجاح',
                'cancelled' => 'ألغاها المستخدم',
                default => 'فشلت',
            };
            $detail = mb_substr(trim((string) ($event['detail'] ?? '')), 0, 200);
            $lines[] = "- البطاقة {$event['action_id']}: {$status}" . ($detail !== '' ? " ({$detail})" : '');
        }

        return $lines === [] ? '' : "[ملاحظة من التطبيق عن البطاقات السابقة]\n" . implode("\n", $lines);
    }

    /** Keeps the newest turns, starting at a user message so no function reply is orphaned. */
    private function trim(array $contents): array
    {
        if (count($contents) <= self::MAX_CONTENTS) {
            return $contents;
        }
        $contents = array_slice($contents, -self::MAX_CONTENTS);
        while ($contents !== [] && !($contents[0]['role'] === 'user' && isset($contents[0]['parts'][0]['text']))) {
            array_shift($contents);
        }

        return array_values($contents);
    }

    private function countToday(User $user): int
    {
        return (int) Cache::get($this->counterKey($user), 0);
    }

    private function bumpToday(User $user): void
    {
        $key = $this->counterKey($user);
        Cache::add($key, 0, now()->addDay());
        Cache::increment($key);
    }

    private function counterKey(User $user): string
    {
        return 'assistant:count:' . $user->store_id . ':' . BusinessClock::forStore($user->store)->now()->toDateString();
    }
}
