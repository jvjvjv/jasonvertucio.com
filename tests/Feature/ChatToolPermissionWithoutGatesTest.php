<?php

namespace Tests\Feature;

use App\Models\User;
use BSPDX\Keystone\Models\KeystonePermission as Permission;
use Illuminate\Auth\Access\Gate;
use Illuminate\Contracts\Auth\Access\Gate as GateContract;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Jvjvjv\CodeTalker\Models\AiConversation;
use Jvjvjv\CodeTalker\Services\Mcp\ChatBotToolRegistry;
use Tests\TestCase;

/**
 * Chat turns run in the queue worker, where Keystone registers no gates, and
 * the chat registry consults each granted tool's shouldRegister(). A tool that
 * checked its permission with can() would be withheld from everyone there, so
 * these run with an empty gate, as the worker has.
 */
class ChatToolPermissionWithoutGatesTest extends TestCase
{
    use DatabaseTransactions;

    private const RESUME_EDIT_TOOL = 'update-resume-section';

    private const TARGETED_RESUME_TOOL = 'save-tailored-resume';

    private const JOB_SEARCH_TOOL = 'search-insight-global-jobs';

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();

        Permission::firstOrCreate(['name' => 'edit-resume']);
        Permission::firstOrCreate(['name' => 'save-resume']);

        $this->user = User::factory()->create();
        $this->user->givePermissionTo('edit-resume');
        $this->user->givePermissionTo('save-resume');

        $this->app->instance(GateContract::class, new Gate($this->app, fn () => null));
    }

    public function test_the_worker_has_no_gates_so_can_refuses(): void
    {
        $this->assertFalse($this->user->can('edit-resume'));
        $this->assertTrue($this->user->hasPermissionTo('edit-resume'));
    }

    public function test_a_permitted_user_is_offered_the_granted_resume_tools(): void
    {
        $tools = $this->offeredTools($this->user->id);

        $this->assertContains(self::RESUME_EDIT_TOOL, $tools);
        $this->assertContains(self::TARGETED_RESUME_TOOL, $tools);
        $this->assertContains(self::JOB_SEARCH_TOOL, $tools);
    }

    public function test_a_user_without_the_permissions_is_offered_none_of_them(): void
    {
        $tools = $this->offeredTools(User::factory()->create()->id);

        $this->assertNotContains(self::RESUME_EDIT_TOOL, $tools);
        $this->assertNotContains(self::TARGETED_RESUME_TOOL, $tools);
        $this->assertNotContains(self::JOB_SEARCH_TOOL, $tools);
    }

    /**
     * @return array<int, string>
     */
    private function offeredTools(string $userId): array
    {
        $registry = new ChatBotToolRegistry(
            new AiConversation(['user_id' => $userId]),
            [self::RESUME_EDIT_TOOL, self::TARGETED_RESUME_TOOL, self::JOB_SEARCH_TOOL],
        );

        return array_column($registry->toApiTools(), 'name');
    }
}
