## 1. Server

- [x] 1.1 In `AiMemoryController::index`, replace the `AiMemoryManager::paginate()` call with a query on `AiFeatureMemory` that keeps the feature, category and status filters, the order, the `sourceConversation` eager load and 50 per page, and adds `id` as the last sort key and `withQueryString()`. Verify with new tests in `AiMemoryControllerTest` for the category filter, the status filter, the order, and page links that keep the feature filter, plus the existing index tests.
- [x] 1.2 Add the `search` filter (trimmed, split on whitespace, each word escaped and matched against key or content, all words required) and return it in the `filters` prop. Verify with tests for: key match, content match, several words against a hyphenated key, a missing word, case, blank search, no match, literal `%`, literal `_`, search combined with a feature, and page 2 of a search.
- [x] 1.3 Make `destroy` redirect to the index with any `search`, `feature`, `category` and `status` sent with the request, and no page number. Verify with a test that sends filters and a page number, and that the existing `test_destroy_removes_memory` still passes unchanged.

## 2. Page

- [x] 2.1 In `resources/js/admin/pages/ai/memories/Index.tsx`, add `search` to `Filters` and put a `DebouncedSearchField` first in the filter row, wired as in design decision 6. Verify in the browser that typing updates the list, keeps focus, updates the address, and that Back leaves the page.
- [x] 2.2 Make `handleFilter` include the text from `takeText()`. Verify in the browser that typing and then immediately changing a filter applies both.
- [x] 2.3 Send the active filters with the delete request, and set `preserveState: false` on the rebuild request. Verify in the browser, on throwaway memories only, that a delete keeps the search and filters. Rebuild regenerates real memories with AI calls, so check it with the request intercepted, or ask the developer to check it.
- [x] 2.4 In the shared `DataTable`, show a card with the empty message or empty state, and no table, when there are no rows. Verify in the browser at 360 and 1280 pixels on the memories page and the design reference.

## 3. Checks

- [x] 3.1 Run `vendor/bin/phpunit tests/Feature/AiMemoryControllerTest.php tests/Feature/AiMemoryCreateFormTest.php`, `npm run lint` and `npm run build`, and confirm all pass.
- [x] 3.2 Take screenshots of the page at 1280 and 360 pixels, with a search that has results and one that has none, confirm the filter row wraps cleanly, and show them to the developer before merging.
