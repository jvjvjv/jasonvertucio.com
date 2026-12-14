<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\StoreAiFeatureMemoryRequest;
use App\Http\Requests\Admin\UpdateAiFeatureMemoryRequest;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Inertia\Inertia;
use Inertia\Response as InertiaResponse;
use Jvjvjv\CodeTalker\Models\AiFeatureMemory;
use Jvjvjv\CodeTalker\Services\Management\AiMemoryManager;

/**
 * code-talker 0.11.0 removed the package's admin `AiMemoryController` — this
 * is a from-scratch host controller built on `AiMemoryManager`, reproducing
 * the removed controller's behavior.
 */
class AiMemoryController extends Controller
{
    public function __construct(private AiMemoryManager $memories)
    {
    }

    /**
     * Display all AI feature memories.
     */
    public function index(Request $request): InertiaResponse
    {
        $filters = $this->activeFilters($request);

        return Inertia::render('ai/memories/Index', [
            'memories' => $this->filteredMemories($filters)->paginate(50)->withQueryString(),
            'features' => $this->memories->features(),
            'filters' => $filters,
        ]);
    }

    /**
     * Show the form for creating a new memory entry.
     */
    public function create(): InertiaResponse
    {
        return Inertia::render('ai/memories/Create', [
            'users' => User::query()->orderBy('name')->get(['id', 'name', 'email']),
        ]);
    }

    /**
     * Store a manually created memory entry.
     */
    public function store(StoreAiFeatureMemoryRequest $request): RedirectResponse
    {
        $this->memories->create($request->validated());

        return redirect()->route('admin.ai.memories.index')
            ->with('success', 'Memory entry created successfully.');
    }

    /**
     * Show the form for editing a memory entry.
     */
    public function edit(AiFeatureMemory $memory): InertiaResponse
    {
        return Inertia::render('ai/memories/Edit', [
            'memory' => $memory,
        ]);
    }

    /**
     * Update the specified memory entry.
     */
    public function update(UpdateAiFeatureMemoryRequest $request, AiFeatureMemory $memory): RedirectResponse
    {
        $this->memories->update($memory, $request->validated());

        return redirect()->route('admin.ai.memories.index')
            ->with('success', 'Memory entry updated successfully.');
    }

    /**
     * Delete the specified memory entry, returning to the list as it was
     * searched and filtered. The page is dropped: it may no longer exist.
     */
    public function destroy(Request $request, AiFeatureMemory $memory): RedirectResponse
    {
        $this->memories->delete($memory);

        return redirect()->route('admin.ai.memories.index', $this->activeFilters($request))
            ->with('success', 'Memory entry deleted.');
    }

    /**
     * Rebuild all memories for a feature from scratch.
     */
    public function rebuild(string $feature): RedirectResponse
    {
        $this->memories->rebuild($feature);

        return redirect()->route('admin.ai.memories.index', ['feature' => $feature])
            ->with('success', "Memories for \"{$feature}\" have been rebuilt.");
    }

    /**
     * The search and filters sent with the request, without the blank ones.
     *
     * @return array{search?: string, feature?: string, category?: string, status?: string}
     */
    private function activeFilters(Request $request): array
    {
        return array_filter($request->only(['search', 'feature', 'category', 'status']), filled(...));
    }

    /**
     * Memories in triage order: active first, then most confident, then most
     * reinforced. Queried here because `AiMemoryManager::paginate()` has no
     * search and returns a finished page.
     *
     * @param  array{search?: string, feature?: string, category?: string, status?: string}  $filters
     * @return Builder<AiFeatureMemory>
     */
    private function filteredMemories(array $filters): Builder
    {
        $query = AiFeatureMemory::query()
            ->with('sourceConversation')
            ->when($filters['feature'] ?? null, fn (Builder $query, string $feature) => $query->forFeature($feature))
            ->when($filters['category'] ?? null, fn (Builder $query, string $category) => $query->byCategory($category))
            ->when($filters['status'] ?? null, fn (Builder $query, string $status) => $query->where('is_active', $status === 'active'))
            ->orderByDesc('is_active')
            ->orderByDesc('confidence')
            ->orderByDesc('times_reinforced')
            ->orderByDesc('id');

        foreach (Str::of($filters['search'] ?? '')->split('/\s+/', flags: PREG_SPLIT_NO_EMPTY) as $word) {
            $pattern = '%'.addcslashes($word, '\\%_').'%';

            $query->where(fn (Builder $matching) => $matching
                ->where('key', 'like', $pattern)
                ->orWhere('content', 'like', $pattern));
        }

        return $query;
    }
}
