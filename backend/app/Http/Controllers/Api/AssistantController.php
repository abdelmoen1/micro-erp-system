<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\Assistant\AssistantService;
use Illuminate\Http\Request;

/**
 * 2.0 in-app assistant (chat and voice). The assistant answers questions from the shop's data and
 * proposes changes as cards; the phone runs a card through its own screens only when the
 * shopkeeper confirms, and tells the assistant what happened with the next message (`events`).
 */
class AssistantController extends Controller
{
    public function __construct(private AssistantService $assistant)
    {
    }

    /** GET /assistant: is it on (the app hides the button when not). */
    public function status()
    {
        return response()->json(['data' => [
            'enabled' => $this->assistant->enabled(),
            'daily_limit' => (int) config('hisbah.assistant.daily_limit', 80),
        ]]);
    }

    /** POST /assistant/messages {message, conversation_id?, events?: [{action_id, status, detail?}]} */
    public function message(Request $request)
    {
        $data = $request->validate([
            'message' => ['required', 'string', 'max:1000'],
            'conversation_id' => ['nullable', 'uuid'],
            'events' => ['nullable', 'array', 'max:10'],
            'events.*.action_id' => ['required', 'uuid'],
            'events.*.status' => ['required', 'in:done,cancelled,failed'],
            'events.*.detail' => ['nullable', 'string', 'max:300'],
        ], [
            'message.required' => 'اكتب أو احكِ طلبك.',
            'message.max' => 'الرسالة طويلة؛ قسّمها لطلبات أقصر.',
        ]);

        $result = $this->assistant->send($request->user(), $data['conversation_id'] ?? null, $data['message'], $data['events'] ?? []);

        return response()->json(['data' => $result]);
    }

    /** DELETE /assistant/conversations/{id}: «محادثة جديدة». */
    public function forget(Request $request, string $conversation)
    {
        // Only the user's own chats exist for them; any other id is unknown.
        abort_unless($this->assistant->forget($request->user(), $conversation), 404);

        return response()->json(['message' => 'تم مسح المحادثة.']);
    }
}
