<?php

namespace Tests\Feature;

use App\Models\McpCall;
use App\Models\ResumeVersion;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/**
 * What the endpoint records, including for the calls it refuses.
 */
class PublicMcpCallLoggingTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();

        RateLimiter::clear('mcp');
        McpCall::query()->delete();
    }

    /**
     * @param  array<string, mixed>  $params
     * @param  array<string, string>  $headers
     */
    private function rpc(string $method, array $params = [], array $headers = []): TestResponse
    {
        return $this->postJson('/mcp', [
            'jsonrpc' => '2.0',
            'id' => 1,
            'method' => $method,
            'params' => $params,
        ], array_merge(['Accept' => 'application/json'], $headers));
    }

    /**
     * @param  array<string, string>  $headers
     * @param  array<string, mixed>|null  $clientInfo
     */
    private function initialize(array $headers = [], ?array $clientInfo = ['name' => 'phpunit-client', 'version' => '9.9.9']): TestResponse
    {
        $params = ['protocolVersion' => '2025-06-18', 'capabilities' => []];

        if ($clientInfo !== null) {
            $params['clientInfo'] = $clientInfo;
        }

        return $this->rpc('initialize', $params, $headers);
    }

    private function liveVersion(): ResumeVersion
    {
        $version = ResumeVersion::factory()->create(['is_current' => true]);
        $version->personalInfo()->create([
            'name' => 'Jason Vertucio',
            'title' => 'Engineer',
            'email' => 'jason@example.com',
        ]);

        return $version;
    }

    public function test_an_anonymous_tool_call_is_recorded(): void
    {
        $this->liveVersion();
        $this->initialize();

        $this->rpc('tools/call', ['name' => 'get-resume-data', 'arguments' => []])->assertOk();

        $record = McpCall::query()->where('method', 'tools/call')->firstOrFail();

        $this->assertSame('get-resume-data', $record->tool_name);
        $this->assertTrue($record->isAnonymous());
        $this->assertSame(McpCall::OUTCOME_OK, $record->outcome);
        $this->assertSame(200, $record->status_code);
        $this->assertNotNull($record->client_address);
        $this->assertIsInt($record->duration_ms);
    }

    public function test_an_authenticated_call_records_the_identity_and_no_credential(): void
    {
        $this->liveVersion();

        $user = User::factory()->create();
        $plainTextToken = $user->createToken('mcp-test')->plainTextToken;
        $headers = ['Authorization' => 'Bearer '.$plainTextToken];

        $this->initialize($headers);
        $this->rpc('tools/call', ['name' => 'get-resume-data', 'arguments' => []], $headers)->assertOk();

        $record = McpCall::query()->where('method', 'tools/call')->firstOrFail();

        $this->assertSame($user->getAuthIdentifier(), $record->user_id);

        // No part of the credential may appear anywhere in the row.
        [, $secret] = explode('|', $plainTextToken, 2);
        $serialized = json_encode($record->toArray());

        $this->assertStringNotContainsString($plainTextToken, $serialized);
        $this->assertStringNotContainsString($secret, $serialized);
    }

    public function test_a_rejected_unauthenticated_call_is_still_recorded(): void
    {
        $this->rpc('tools/list', [], ['Authorization' => 'Bearer nonsense'])->assertStatus(401);

        $record = McpCall::query()->firstOrFail();

        $this->assertSame(McpCall::OUTCOME_UNAUTHENTICATED, $record->outcome);
        $this->assertSame(401, $record->status_code);
        $this->assertTrue($record->isAnonymous());
    }

    public function test_a_throttled_call_is_still_recorded(): void
    {
        config(['mcp-server.limits.anonymous.per_minute' => 2]);

        $this->rpc('ping')->assertOk();
        $this->rpc('ping')->assertOk();
        $this->rpc('ping')->assertStatus(429);

        $throttled = McpCall::query()->where('outcome', McpCall::OUTCOME_THROTTLED)->get();

        $this->assertCount(1, $throttled);
        $this->assertSame(429, $throttled->first()->status_code);
    }

    public function test_the_identity_an_older_client_reports_at_the_handshake_is_recorded(): void
    {
        $this->initialize()->assertOk();

        $handshake = McpCall::query()->where('method', 'initialize')->firstOrFail();

        $this->assertSame('phpunit-client', $handshake->client_name);
        $this->assertSame('9.9.9', $handshake->client_version);
    }

    public function test_the_identity_a_current_client_sends_with_a_call_is_recorded(): void
    {
        $this->liveVersion();

        $this->rpc('tools/call', [
            'name' => 'get-site-info',
            'arguments' => [],
            '_meta' => [
                'io.modelcontextprotocol/protocolVersion' => '2026-07-28',
                'io.modelcontextprotocol/clientCapabilities' => [],
                'io.modelcontextprotocol/clientInfo' => ['name' => 'phpunit-client', 'version' => '10.0.0'],
            ],
        ], [
            'MCP-Protocol-Version' => '2026-07-28',
            'Mcp-Method' => 'tools/call',
            'Mcp-Name' => 'get-site-info',
        ])->assertOk();

        $call = McpCall::query()->where('method', 'tools/call')->firstOrFail();

        $this->assertSame('get-site-info', $call->tool_name);
        $this->assertSame(McpCall::OUTCOME_OK, $call->outcome);
        $this->assertSame('phpunit-client', $call->client_name);
        $this->assertSame('10.0.0', $call->client_version);
    }

    public function test_an_oversized_reported_identity_is_truncated(): void
    {
        $this->initialize(clientInfo: ['name' => str_repeat('n', 300), 'version' => str_repeat('v', 100)])->assertOk();

        $record = McpCall::query()->where('method', 'initialize')->firstOrFail();

        $this->assertSame(128, mb_strlen($record->client_name));
        $this->assertSame(64, mb_strlen($record->client_version));
    }

    public function test_a_client_reporting_no_identity_is_tolerated(): void
    {
        $this->initialize(clientInfo: null)->assertOk();

        $record = McpCall::query()->where('method', 'initialize')->firstOrFail();

        $this->assertNull($record->client_name);
        $this->assertNull($record->client_version);
    }

    public function test_the_sweep_deletes_records_past_the_retention_period(): void
    {
        config(['mcp-server.log_retention_days' => 30]);

        $old = McpCall::factory()->create(['created_at' => now()->subDays(31)]);
        $recent = McpCall::factory()->create(['created_at' => now()->subDays(29)]);

        $this->artisan('mcp:sweep-call-log')->assertSuccessful();

        $this->assertNull(McpCall::find($old->id));
        $this->assertNotNull(McpCall::find($recent->id));
    }
}
