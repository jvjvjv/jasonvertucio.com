## Context

See proposal.md for motivation. What shapes the approach:

- `AiMemoryController::index` gets its list from the package's `AiMemoryManager::paginate()`. That method accepts only `feature`, `category` and `status`, and returns a finished paginator, so a search cannot be added to its query from outside.
- The package is not edited from this project.
- `paginate()` does not carry the query string into its page links, which is why the filters are lost on page 2 today.
- `DebouncedSearchField` already exists and is used by the Applications and Targeted Resumes lists. It owns its text after mount, and is reset only by remounting.
- Inertia keeps page state across `router.delete` and `router.post` by default, so the search field stays mounted through a delete or rebuild.

## Goals / Non-Goals

**Goals:**

- Search behaves like the admin's other searchable lists, using the same field.
- The change stays within one controller and one page.

**Non-Goals:**

- Changing the search on the other lists. They match a whole phrase and do not escape `%` or `_`.
- Full-text indexing.

## Decisions

### 1. The controller builds the list query

`index` queries `AiFeatureMemory` directly, using the model's `forFeature` and `byCategory` scopes, and reproduces the manager's status filter, order, eager load and page size of 50. The manager still handles `features()`, create, update, delete and rebuild. `JobUrlParserController` and `TargetedResumeController` build their list queries the same way.

It adds `id` as a last sort key. Many memories share the same confidence and reinforcement count, and without a tiebreaker MySQL may repeat or skip rows between pages.

*Alternatives:*

- *Add a `search` filter to `AiMemoryManager::paginate()`.* This avoids about 15 duplicated lines, but the feature would wait for a package release. If the package gains the filter later, the controller can go back to calling it with no visible change.
- *Use the manager when there is no search, and a local query otherwise.* Two code paths for one list could drift apart.

### 2. Word matching with escaped `LIKE`

Trim the search and split it on whitespace. Each word adds one grouped condition, `key LIKE %word% OR content LIKE %word%`, and the groups are joined with AND. Escape `\`, `%` and `_` in each word first. The columns use `utf8mb4_unicode_ci`, so matching already ignores case.

The groups must be nested closures, so that the `OR` cannot escape the feature, category and status filters.

*Alternatives:*

- *One phrase, as the other lists do.* It fails on hyphenated keys, which are nearly all of them.
- *A MySQL full-text index.* It needs a migration, ignores short words and does not match parts of words. A scan of a few hundred short rows is fast enough.

### 3. Page links use `withQueryString()`

This fixes the dropped filters and carries the search.

### 4. Delete sends the active filters, and the redirect returns them

The page sends its current `filters` with the delete request, and `destroy` redirects to the index with the recognised ones (`search`, `feature`, `category`, `status`). The page number is left out, because deleting the only row on the last page would otherwise land on an empty page.

*Alternative:* `redirect()->back()`. It depends on the referrer and would keep the page number.

### 5. Rebuild remounts the page

Rebuild already redirects to the rebuilt feature without the other filters. The request sets `preserveState: false`, so the search field remounts empty and matches the list.

### 6. Field wiring follows the Applications list

- The search field comes first in the filter row, with the placeholder "Key or content...".
- A search visit uses `preserveState`, `preserveScroll` and `replace`, and reloads only `memories` and `filters`.
- A filter change calls the field's `takeText()`, so text still waiting to be sent goes with the filter and cannot overwrite it afterwards.

## Risks / Trade-offs

- [The controller's query and the package's `paginate()` can drift apart] → Only the controller's query feeds this page. Tests cover the filters and the order.
- [A row can match on content the list does not show, so the reason is not visible] → The placeholder says content is searched, and the row's Edit link shows it. Showing a snippet would change the table and is left out.
- [Typing within moments of changing a filter, before that response arrives, can send the search with the old filter] → Already true of the Applications list. The selects show what was applied, so the admin can see it and pick again.
