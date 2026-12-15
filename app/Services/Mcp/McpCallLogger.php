<?php

namespace App\Services\Mcp;

use App\Models\McpCall;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Symfony\Component\HttpFoundation\Response;

/**
 * Writes the record of one MCP request.
 *
 * Kept out of the middleware so the decisions about *what* a record contains
 * live in one testable place, following the `DocumentDownloadLogger` pattern.
 *
 * Logging must never break the endpoint: a failure here is reported to the
 * application log and swallowed.
 *
 * The calling agent's self-reported name and version come from the request
 * itself. Clients on the 2026-07-28 protocol send them in `_meta` with every
 * request; older clients send them only in `initialize`. laravel/mcp 1.x keeps
 * no sessions, so an older client's later calls cannot be attributed.
 */
class McpCallLogger
{
    public function record(Request $request, ?Response $response, float $startedAtNanos, ?string $forcedOutcome = null, ?int $forcedStatus = null): void
    {
        try {
            $status = $forcedStatus ?? $response?->getStatusCode();
            $identity = $this->reportedClientIdentity($request);

            McpCall::create([
                'session_id' => $this->sessionId($request, $response),
                'method' => (string) ($request->json('method') ?? 'unknown'),
                'tool_name' => $this->toolName($request),
                'user_id' => $request->user()?->getAuthIdentifier(),
                'client_address' => $request->header('CF-Connecting-IP') ?? $request->ip(),
                'user_agent' => mb_substr((string) $request->userAgent(), 0, 512) ?: null,
                'client_name' => $identity['name'] ?? null,
                'client_version' => $identity['version'] ?? null,
                'outcome' => $forcedOutcome ?? $this->outcome($status, $response),
                'status_code' => $status,
                'duration_ms' => (int) round((hrtime(true) - $startedAtNanos) / 1_000_000),
            ]);
        } catch (\Throwable $e) {
            Log::warning('mcp.call-log: failed to record call', ['message' => $e->getMessage()]);
        }
    }

    /**
     * The name and version the client reported, read from the request's
     * `_meta` or, for an older client's handshake, from `clientInfo`.
     *
     * @return array{name?: string, version?: string}
     */
    private function reportedClientIdentity(Request $request): array
    {
        $meta = $request->json('params._meta');
        $clientInfo = (is_array($meta) ? $meta['io.modelcontextprotocol/clientInfo'] ?? null : null)
            ?? $request->json('params.clientInfo');

        if (! is_array($clientInfo)) {
            return [];
        }

        return array_filter([
            'name' => is_string($clientInfo['name'] ?? null) ? mb_substr($clientInfo['name'], 0, 128) : null,
            'version' => is_string($clientInfo['version'] ?? null) ? mb_substr($clientInfo['version'], 0, 64) : null,
        ], static fn (?string $value): bool => $value !== null && $value !== '');
    }

    private function sessionId(Request $request, ?Response $response): ?string
    {
        $fromResponse = $response?->headers->get('MCP-Session-Id');

        return $fromResponse ?: ($request->header('MCP-Session-Id') ?: null);
    }

    private function toolName(Request $request): ?string
    {
        $name = $request->json('params.name');

        return is_string($name) && $name !== '' ? mb_substr($name, 0, 128) : null;
    }

    private function outcome(?int $status, ?Response $response): string
    {
        if ($status === 429) {
            return McpCall::OUTCOME_THROTTLED;
        }

        if ($status === 401) {
            return McpCall::OUTCOME_UNAUTHENTICATED;
        }

        if ($status !== null && $status >= 400) {
            return McpCall::OUTCOME_ERROR;
        }

        return $this->bodyReportsError($response)
            ? McpCall::OUTCOME_ERROR
            : McpCall::OUTCOME_OK;
    }

    /**
     * A JSON-RPC response can carry a protocol error, or a tool result flagged
     * as an error, while the HTTP status stays 200.
     */
    private function bodyReportsError(?Response $response): bool
    {
        if ($response === null || ! $response->headers->contains('Content-Type', 'application/json')) {
            return false;
        }

        $payload = json_decode((string) $response->getContent(), true);

        if (! is_array($payload)) {
            return false;
        }

        return isset($payload['error']) || ($payload['result']['isError'] ?? false) === true;
    }
}
