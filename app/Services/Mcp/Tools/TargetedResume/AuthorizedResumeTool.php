<?php

namespace App\Services\Mcp\Tools\TargetedResume;

use App\Models\Application;
use App\Models\User;
use App\Services\CompanyGhostingTally;
use Jvjvjv\CodeTalker\Support\ToolContext;
use Laravel\Mcp\Response;
use Laravel\Mcp\Server\Tool;

/**
 * Base class for targeted-resume tools, gating every action on the Keystone
 * `save-resume` permission of the user the tool runs for.
 *
 * The user comes from the conversation's ToolContext. {@see shouldRegister()}
 * withholds the tool from a conversation whose user lacks the permission, and
 * {@see guard()} refuses a call made by name anyway.
 *
 * The permission is checked with hasPermissionTo() rather than can(): turns run
 * in the queue worker, where Keystone registers no gates, so can() would hide
 * the tool from everyone there.
 */
abstract class AuthorizedResumeTool extends Tool
{
    public function __construct(
        protected ToolContext $context,
    ) {}

    public function shouldRegister(): bool
    {
        return $this->resolveAuthorizedUser() !== null;
    }

    protected function guard(): ?Response
    {
        if ($this->resolveAuthorizedUser() === null) {
            return Response::error('This action requires resume-management access.');
        }

        return null;
    }

    /**
     * The tracked job the tool's conversation belongs to. Null outside a
     * targeted-resume session, and for an external caller with no
     * conversation at all.
     */
    protected function application(): ?Application
    {
        $conversation = $this->context->conversation;

        return $conversation !== null ? Application::forConversation($conversation) : null;
    }

    /**
     * How many of the owner's other applications this company is currently
     * ghosting. The system lowers the displayed fit score for it, so the
     * model is told to score the role on its merits rather than apply the
     * penalty a second time.
     *
     * @return array{ghosted_applications: int, penalty_per_ghosting: int, note: string}
     */
    protected function companyGhosting(Application $application): array
    {
        $penalty = (int) config('resume.ghosted_fit_penalty');
        $tally = app(CompanyGhostingTally::class)->forApplication($application);

        return [
            'ghosted_applications' => $tally,
            'penalty_per_ghosting' => $penalty,
            'note' => $tally === 0
                ? 'This company is not ghosting any of the owner\'s other applications; no penalty applies.'
                : "The system lowers this company's displayed fit score by {$penalty} points per ghosted application. "
                    .'Score the role on its merits; do not apply this penalty yourself.',
        ];
    }

    /**
     * The status these tools have always reported for a saved resume. A
     * resume that has not been applied with reads `finalized`, which is no
     * longer an application status but is the word the model was given.
     */
    protected function reportedStatus(Application $application): string
    {
        return $application->status->isPipeline() ? $application->status->value : 'finalized';
    }

    private function resolveAuthorizedUser(): ?User
    {
        if ($this->context->userId === null) {
            return null;
        }

        $user = User::find($this->context->userId);

        return $user !== null && $user->hasPermissionTo('save-resume') ? $user : null;
    }
}
