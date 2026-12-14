<?php

namespace Tests\Feature;

use App\Models\User;
use BSPDX\Keystone\Models\KeystonePermission as Permission;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Inertia\Testing\AssertableInertia as Assert;
use Jvjvjv\CodeTalker\Models\AiFeatureMemory;
use Tests\TestCase;

class AiMemoryControllerTest extends TestCase
{
    use DatabaseTransactions;

    private function authenticatedUser(): User
    {
        Permission::firstOrCreate(['name' => 'manage-ai-tools']);
        $user = User::factory()->create();
        $user->givePermissionTo('manage-ai-tools');

        return $user;
    }

    /**
     * Create a memory whose sortable and searchable values are fixed, so a
     * test only states what it depends on.
     *
     * @param  array<string, mixed>  $attributes
     */
    private function memory(array $attributes): AiFeatureMemory
    {
        return AiFeatureMemory::factory()->create([
            'feature' => 'targeted-resume',
            'category' => 'preference',
            'content' => 'Nothing notable.',
            'confidence' => 50,
            'times_reinforced' => 0,
            'is_active' => true,
            ...$attributes,
        ]);
    }

    /**
     * @param  list<string>  $expectedKeys  In the order they should be listed.
     * @param  array<string, string>  $query
     */
    private function assertListedKeys(array $expectedKeys, array $query = []): void
    {
        $memories = $this->get(route('admin.ai.memories.index', $query))
            ->assertOk()
            ->inertiaProps('memories.data');

        $this->assertSame($expectedKeys, array_column($memories, 'key'));
    }

    public function test_index_requires_authentication(): void
    {
        $response = $this->get(route('admin.ai.memories.index'));

        $response->assertRedirect(route('login'));
    }

    public function test_index_requires_manage_ai_tools_permission(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user);

        $response = $this->get(route('admin.ai.memories.index'));

        $response->assertForbidden();
    }

    public function test_index_displays_memories(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        AiFeatureMemory::factory()->create([
            'feature' => 'targeted-resume',
            'key' => 'test-memory-key',
        ]);

        $response = $this->get(route('admin.ai.memories.index'));

        $response->assertOk();
        $response->assertInertia(fn (Assert $page) => $page
            ->component('ai/memories/Index', false)
            ->where('memories.data', fn ($memories) => collect($memories)->count() === 1
                && collect($memories)->first()['key'] === 'test-memory-key')
        );
    }

    public function test_index_filters_by_feature(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        AiFeatureMemory::factory()->create([
            'feature' => 'targeted-resume',
            'key' => 'resume-memory',
        ]);

        AiFeatureMemory::factory()->create([
            'feature' => 'other-feature',
            'key' => 'other-memory',
        ]);

        $response = $this->get(route('admin.ai.memories.index', ['feature' => 'targeted-resume']));

        $response->assertOk();
        $response->assertInertia(fn (Assert $page) => $page
            ->component('ai/memories/Index', false)
            ->where('filters.feature', 'targeted-resume')
            ->where('memories.data', fn ($memories) => collect($memories)->count() === 1
                && collect($memories)->first()['key'] === 'resume-memory')
        );
    }

    public function test_index_filters_by_category(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'wanted', 'category' => 'preference']);
        $this->memory(['key' => 'unwanted', 'category' => 'system_tuning']);

        $this->assertListedKeys(['wanted'], ['category' => 'preference']);
    }

    public function test_index_filters_by_status(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'switched-on', 'is_active' => true]);
        $this->memory(['key' => 'switched-off', 'is_active' => false]);

        $this->assertListedKeys(['switched-on'], ['status' => 'active']);
        $this->assertListedKeys(['switched-off'], ['status' => 'inactive']);
    }

    public function test_index_orders_by_status_then_confidence_then_reinforcement_then_newest(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'inactive', 'is_active' => false, 'confidence' => 100]);
        $this->memory(['key' => 'reinforced-older', 'confidence' => 60, 'times_reinforced' => 5]);
        $this->memory(['key' => 'reinforced-newer', 'confidence' => 60, 'times_reinforced' => 5]);
        $this->memory(['key' => 'reinforced-most', 'confidence' => 60, 'times_reinforced' => 9]);
        $this->memory(['key' => 'confident', 'confidence' => 90]);

        $this->assertListedKeys([
            'confident',
            'reinforced-most',
            'reinforced-newer',
            'reinforced-older',
            'inactive',
        ]);
    }

    public function test_search_matches_the_key(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'sql-server-experience']);
        $this->memory(['key' => 'writing-tone']);

        $this->assertListedKeys(['sql-server-experience'], ['search' => 'server']);
    }

    public function test_search_matches_the_content(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'first', 'content' => 'Prefers short paragraphs.']);
        $this->memory(['key' => 'second', 'content' => 'Prefers long tables.']);

        $this->assertListedKeys(['first'], ['search' => 'paragraphs']);
    }

    public function test_search_matches_words_in_any_order_against_a_hyphenated_key(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'cover-letter-recommended-for-consulting-firms']);
        $this->memory(['key' => 'cover-letter-tone']);

        $this->assertListedKeys(
            ['cover-letter-recommended-for-consulting-firms'],
            ['search' => '  consulting   cover '],
        );
    }

    public function test_search_words_can_be_split_between_key_and_content(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'payment-app', 'content' => 'Built in Kotlin.']);
        $this->memory(['key' => 'payment-history', 'content' => 'Nothing to add.']);

        $this->assertListedKeys(['payment-app'], ['search' => 'payment kotlin']);
    }

    public function test_search_ignores_case(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'framework', 'content' => 'Knows Laravel well.']);

        $this->assertListedKeys(['framework'], ['search' => 'laravel']);
    }

    public function test_blank_search_does_not_limit_the_list(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'first', 'confidence' => 90]);
        $this->memory(['key' => 'second', 'confidence' => 80]);

        $this->assertListedKeys(['first', 'second'], ['search' => '   ']);
    }

    public function test_search_without_matches_lists_nothing_and_keeps_the_search(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'first']);

        $this->get(route('admin.ai.memories.index', ['search' => 'zzqqxx']))
            ->assertOk()
            ->assertInertia(fn (Assert $page) => $page
                ->component('ai/memories/Index', false)
                ->where('filters.search', 'zzqqxx')
                ->has('memories.data', 0)
            );
    }

    public function test_search_treats_wildcards_literally(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'user_name', 'content' => 'Wants 100% remote.']);
        $this->memory(['key' => 'user-name', 'content' => 'Wants 100 percent remote.']);
        $this->memory(['key' => 'namespace', 'content' => 'Lives in App\\Models here.']);

        $this->assertListedKeys(['user_name'], ['search' => '100%']);
        $this->assertListedKeys(['user_name'], ['search' => 'user_name']);
        $this->assertListedKeys(['namespace'], ['search' => 'App\\Models']);
    }

    public function test_search_combines_with_the_filters(): void
    {
        $this->actingAs($this->authenticatedUser());
        $this->memory(['key' => 'wanted', 'feature' => 'targeted-resume', 'content' => 'Likes Kotlin.']);
        $this->memory(['key' => 'kotlin-elsewhere', 'feature' => 'other-feature', 'content' => 'Likes Kotlin.']);
        $this->memory(['key' => 'no-match', 'feature' => 'targeted-resume', 'content' => 'Likes Swift.']);

        $this->assertListedKeys(['wanted'], ['feature' => 'targeted-resume', 'search' => 'kotlin']);
    }

    public function test_page_links_keep_the_search_and_filters(): void
    {
        $this->actingAs($this->authenticatedUser());
        foreach (range(1, 51) as $number) {
            $this->memory(['key' => "kotlin-{$number}", 'feature' => 'targeted-resume']);
        }
        $this->memory(['key' => 'kotlin-elsewhere', 'feature' => 'other-feature', 'confidence' => 1]);
        $this->memory(['key' => 'no-match', 'feature' => 'targeted-resume', 'confidence' => 1]);

        $nextPageUrl = $this->get(route('admin.ai.memories.index', [
            'feature' => 'targeted-resume',
            'search' => 'kotlin',
        ]))->assertOk()->inertiaProps('memories.next_page_url');

        $this->get($nextPageUrl)
            ->assertOk()
            ->assertInertia(fn (Assert $page) => $page
                ->component('ai/memories/Index', false)
                ->where('filters.feature', 'targeted-resume')
                ->where('filters.search', 'kotlin')
                ->where('memories.current_page', 2)
                ->where('memories.total', 51)
                ->has('memories.data', 1)
                ->where('memories.data.0.key', 'kotlin-1')
            );
    }

    public function test_create_displays_form(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        $response = $this->get(route('admin.ai.memories.create'));

        $response->assertOk();
        $response->assertInertia(fn (Assert $page) => $page
            ->component('ai/memories/Create', false)
        );
    }

    public function test_store_creates_memory(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        $response = $this->post(route('admin.ai.memories.store'), [
            'feature' => 'targeted-resume',
            'category' => 'preference',
            'key' => 'new-test-memory',
            'content' => 'Test memory content',
            'confidence' => 75,
            'is_active' => true,
            'visitor_email' => 'visitor@example.com',
        ]);

        $response->assertRedirect(route('admin.ai.memories.index'));
        $this->assertDatabaseHas('ai_feature_memories', [
            'key' => 'new-test-memory',
            'content' => 'Test memory content',
            'user_id' => null,
            'visitor_email' => 'visitor@example.com',
        ]);
    }

    public function test_store_validates_required_fields(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        $response = $this->post(route('admin.ai.memories.store'), []);

        $response->assertSessionHasErrors(['feature', 'category', 'key', 'content', 'confidence']);
    }

    public function test_update_saves_changes(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        $memory = AiFeatureMemory::factory()->create([
            'content' => 'Original content',
        ]);

        $response = $this->put(route('admin.ai.memories.update', $memory), [
            'category' => $memory->category,
            'key' => $memory->key,
            'content' => 'Updated content',
            'confidence' => 90,
            'is_active' => true,
        ]);

        $response->assertRedirect(route('admin.ai.memories.index'));
        $this->assertEquals('Updated content', $memory->fresh()->content);
        $this->assertEquals(90, $memory->fresh()->confidence);
    }

    public function test_destroy_removes_memory(): void
    {
        $user = $this->authenticatedUser();
        $this->actingAs($user);

        $memory = AiFeatureMemory::factory()->create();

        $response = $this->delete(route('admin.ai.memories.destroy', $memory));

        $response->assertRedirect(route('admin.ai.memories.index'));
        $this->assertDatabaseMissing('ai_feature_memories', ['id' => $memory->id]);
    }

    public function test_destroy_returns_to_the_first_page_of_the_active_search_and_filters(): void
    {
        $this->actingAs($this->authenticatedUser());
        $memory = $this->memory(['key' => 'kotlin']);
        $filters = [
            'search' => 'kotlin',
            'feature' => 'targeted-resume',
            'category' => 'preference',
            'status' => 'active',
        ];

        $this->delete(route('admin.ai.memories.destroy', ['memory' => $memory, ...$filters, 'page' => 2]))
            ->assertRedirect(route('admin.ai.memories.index', $filters));
    }
}
