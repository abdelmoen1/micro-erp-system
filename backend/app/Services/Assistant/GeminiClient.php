<?php

namespace App\Services\Assistant;

use App\Exceptions\ApiException;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Google Gemini generateContent (REST, v1beta) with function calling. The model's reply turn is
 * returned as Gemini sent it: its parts may carry a thought signature that must go back unchanged
 * with the next request, so callers keep the whole `content` object in the conversation.
 */
class GeminiClient
{
    public function enabled(): bool
    {
        return !blank(config('hisbah.assistant.gemini_key'));
    }

    /**
     * One model turn. When the main model is overloaded (503/500) or out of free quota (429), the
     * fallback models are tried in order; within one request the model that answered is kept.
     *
     * @param  list<array>  $contents  the conversation so far (role user / model, parts)
     * @param  list<array>  $functions  function declarations
     * @return array{role: string, parts: list<array>} the model's turn
     */
    public function generate(string $system, array $contents, array $functions): array
    {
        $models = array_values(array_unique(array_filter([
            $this->workingModel ?? config('hisbah.assistant.model'),
            config('hisbah.assistant.model'),
            ...(array) config('hisbah.assistant.fallback_models', []),
        ])));

        $busy = false;
        $silent = false;
        foreach ($models as $i => $model) {
            $response = $this->post($model, $system, $i === 0 ? $contents : self::withoutSignatures($contents), $functions);
            if ($response === null) {
                // No answer in time: the next model may be quicker.
                Log::info('assistant.gemini_timeout', ['model' => $model]);
                $silent = true;
                continue;
            }

            // Overloaded, out of free quota, or a model Google retired: try the next one.
            if (in_array($response->status(), [404, 429, 500, 503], true)) {
                $busy = true;
                Log::info('assistant.gemini_busy', ['model' => $model, 'status' => $response->status()]);
                continue;
            }

            if ($response->failed()) {
                Log::warning('assistant.gemini_failed', [
                    'model' => $model,
                    'status' => $response->status(),
                    'error' => mb_substr((string) $response->json('error.message'), 0, 300),
                ]);
                throw new ApiException(502, 'ASSISTANT_FAILED', 'تعذّر على المساعد الرد. جرّب مرة ثانية.');
            }

            $this->workingModel = $model;
            $content = $response->json('candidates.0.content');
            if (!is_array($content) || !is_array($content['parts'] ?? null) || $content['parts'] === []) {
                // Blocked by a safety filter, or an empty turn.
                return ['role' => 'model', 'parts' => [['text' => 'ما قدرت أفهم الطلب. احكيه بطريقة ثانية لو سمحت.']]];
            }
            $content['role'] = 'model';
            // A call with no arguments arrives as `{}` and decodes to []: sent back as a list,
            // Google refuses the whole request, so it goes back as an object.
            foreach ($content['parts'] as $k => $part) {
                if (isset($part['functionCall']) && ($part['functionCall']['args'] ?? []) === []) {
                    $content['parts'][$k]['functionCall']['args'] = new \stdClass();
                }
            }

            return $content;
        }

        if ($silent && !$busy) {
            throw new ApiException(503, 'ASSISTANT_UNREACHABLE', 'المساعد لا يرد الآن. جرّب بعد قليل.');
        }

        throw new ApiException(429, 'ASSISTANT_BUSY', 'المساعد مشغول الآن عند Google. جرّب بعد دقيقة.');
    }

    /** The model that answered last in this request: the next steps stay on it. */
    private ?string $workingModel = null;

    /** Null when Google could not be reached at all. */
    private function post(string $model, string $system, array $contents, array $functions): ?Response
    {
        $url = rtrim((string) config('hisbah.assistant.base_url'), '/') . '/models/' . $model . ':generateContent';

        try {
            return Http::timeout((int) config('hisbah.assistant.timeout', 40))
                ->withHeaders(['x-goog-api-key' => (string) config('hisbah.assistant.gemini_key')])
                ->acceptJson()
                ->post($url, [
                    'systemInstruction' => ['parts' => [['text' => $system]]],
                    'contents' => $contents,
                    'tools' => [['functionDeclarations' => $functions]],
                    'toolConfig' => ['functionCallingConfig' => ['mode' => 'AUTO']],
                    'generationConfig' => ['maxOutputTokens' => 2048],
                ]);
        } catch (ConnectionException) {
            return null;
        }
    }

    /**
     * A thought signature belongs to the model that wrote it; another model is sent Google's
     * placeholder instead, which tells it to skip the check for turns it did not write.
     */
    private static function withoutSignatures(array $contents): array
    {
        foreach ($contents as &$turn) {
            foreach ($turn['parts'] ?? [] as $k => $part) {
                if (isset($part['thoughtSignature'])) {
                    $turn['parts'][$k]['thoughtSignature'] = 'skip_thought_signature_validator';
                }
            }
        }

        return $contents;
    }
}
