## Why

The AI Memories page can only be narrowed by feature, category and status. With about 400 memories at 50 per page, finding one by what it says means paging through the list and opening entries, because the list does not show a memory's content.

## What Changes

- Add a search field to the AI Memories filter row. It searches each memory's key and content, and combines with the feature, category and status filters.
- Match by word: every word typed must appear in the key or the content, in any order. Keys are hyphenated (`cover-letter-recommended-for-consulting-firms`), so a phrase match on "cover letter" would miss them.
- Keep the search in the page address, so a searched list can be reloaded or bookmarked.
- Keep the active search and filters when moving between pages. Today the page links drop the filters, so page 2 of a filtered list shows page 2 of everything. Search results would break the same way.
- Keep the active search and filters after deleting a memory. Today a delete returns to the unfiltered list, which would leave the search text showing above a list it no longer describes.
- Show a card with the empty message, and no table, when a list has no rows. On a phone the table is wider than the screen and cuts the message off. This is in the shared table, so every admin list that uses it changes too.

Not included: relevance ranking, highlighting matches, showing content in the list, searching by owner, and keeping the search after editing a memory.

## Capabilities

### New Capabilities

- `ai-memory-list`: finding memories on the admin AI Memories page: keyword search, how it combines with the filters, and when the search and filters are kept.

### Modified Capabilities

None. No existing spec covers the AI Memories page.

## Impact

- `app/Http/Controllers/Admin/AiMemoryController.php`: `index` and `destroy`.
- `resources/js/admin/pages/ai/memories/Index.tsx`: the filter row, delete and rebuild. Reuses the existing `DebouncedSearchField`.
- `resources/js/admin/components/DataTable.tsx`: the empty state.
- `tests/Feature/AiMemoryControllerTest.php`: new cases.
- No migration, new dependency, route or permission. The page still requires `manage-ai-tools`.
- No change to the `jvjvjv/code-talker` package (see design.md, decision 1).
