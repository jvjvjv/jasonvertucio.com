<?php

namespace Tests\Feature;

use App\Models\User;
use BSPDX\Keystone\Models\KeystonePermission as Permission;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Inertia\Testing\AssertableInertia as Assert;
use Tests\TestCase;

class AiMemoryCreateFormTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();

        Permission::firstOrCreate(['name' => 'manage-ai-tools']);
        $user = User::factory()->create(['name' => 'Memory Admin']);
        $user->givePermissionTo('manage-ai-tools');
        $this->actingAs($user);
    }

    public function test_create_page_offers_the_users_a_memory_can_belong_to(): void
    {
        $subject = User::factory()->create(['name' => 'Memory Subject']);

        $response = $this->get(route('admin.ai.memories.create'));

        $response->assertInertia(fn (Assert $page) => $page
            ->component('ai/memories/Create', false)
            ->where('users', fn ($users) => collect($users)->firstWhere('id', $subject->id) == [
                'id' => $subject->id,
                'name' => 'Memory Subject',
                'email' => $subject->email,
            ])
        );
    }

    public function test_store_accepts_a_memory_for_a_user(): void
    {
        $subject = User::factory()->create();

        $response = $this->post(route('admin.ai.memories.store'), $this->payload([
            'user_id' => $subject->id,
            'visitor_email' => '',
        ]));

        $response->assertSessionHasNoErrors();
        $this->assertDatabaseHas('ai_feature_memories', [
            'key' => 'form-memory',
            'category' => 'preference',
            'user_id' => $subject->id,
            'visitor_email' => null,
        ]);
    }

    public function test_store_says_what_to_do_when_no_identity_is_given(): void
    {
        $response = $this->post(route('admin.ai.memories.store'), $this->payload([
            'user_id' => '',
            'visitor_email' => '',
        ]));

        $response->assertSessionHasErrors([
            'user_id' => 'Choose a user.',
            'visitor_email' => 'Enter a visitor email address.',
        ]);
    }

    /**
     * @param  array<string, mixed>  $identity
     * @return array<string, mixed>
     */
    private function payload(array $identity): array
    {
        return [
            'feature' => 'targeted-resume',
            'category' => 'preference',
            'key' => 'form-memory',
            'content' => 'Written from the Add Memory page',
            'confidence' => 50,
            'is_active' => true,
            ...$identity,
        ];
    }
}
