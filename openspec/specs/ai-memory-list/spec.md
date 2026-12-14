# ai-memory-list Specification

## Purpose
Lets the site owner find a stored AI memory on the admin AI Memories page by what it says, alone or together with the feature, category and status filters.

## Requirements

### Requirement: Memories can be searched by keyword

The AI Memories page SHALL provide a search field that limits the list to memories whose key or content contains every word typed. Words are separated by whitespace, MAY appear in any order, and MAY be split between the key and the content. Matching SHALL ignore case and SHALL match parts of words. An empty or whitespace-only search SHALL NOT limit the list.

#### Scenario: Matching the key

- **WHEN** the admin searches for a word that appears in one memory's key and nowhere else
- **THEN** only that memory is listed

#### Scenario: Matching the content

- **WHEN** the admin searches for a word that appears only in one memory's content
- **THEN** only that memory is listed

#### Scenario: Several words against a hyphenated key

- **WHEN** a memory's key is `cover-letter-recommended-for-consulting-firms` and the admin searches for `consulting cover`
- **THEN** that memory is listed

#### Scenario: Every word is required

- **WHEN** a memory contains one of the two words searched for but not the other
- **THEN** that memory is not listed

#### Scenario: Case is ignored

- **WHEN** a memory's content contains `Laravel` and the admin searches for `laravel`
- **THEN** that memory is listed

#### Scenario: Blank search

- **WHEN** the search contains only spaces
- **THEN** the list is the same as with no search

#### Scenario: Nothing matches

- **WHEN** no memory matches the search
- **THEN** the page shows its empty message and the search text stays in the field

#### Scenario: Nothing matches on a narrow screen

- **WHEN** no memory matches the search on a screen 360 pixels wide
- **THEN** the empty message is shown in a card that fits the screen, with no table

### Requirement: Search text is matched literally

Characters in the search text SHALL have no special meaning. In particular `%`, `_` and `\` SHALL match only themselves.

#### Scenario: Percent sign

- **WHEN** one memory's content contains `100%`, another contains `100 percent`, and the admin searches for `100%`
- **THEN** only the first memory is listed

#### Scenario: Underscore

- **WHEN** one memory's key is `user_name`, another's is `user-name`, and the admin searches for `user_name`
- **THEN** only the first memory is listed

### Requirement: Search combines with the filters

The list SHALL show only memories that match the search and every active feature, category and status filter. Changing one SHALL keep the others, including search text typed just before a filter is changed. The list's order SHALL NOT depend on the search: active memories first, then by confidence, then by times reinforced.

#### Scenario: Search within a feature

- **WHEN** memories in two features match the search and the admin filters by one of those features
- **THEN** only the matching memories of that feature are listed

#### Scenario: Changing a filter keeps the search

- **WHEN** a search is active and the admin changes the status filter
- **THEN** the list reflects both the search and the new status

#### Scenario: Changing a filter right after typing

- **WHEN** the admin types a search and changes a filter before the search has been sent
- **THEN** the list reflects both the typed search and the new filter

### Requirement: The list updates while typing

The list SHALL update shortly after the admin stops typing, without a submit action. The field SHALL keep focus and everything typed while the list updates. Searching SHALL NOT add a browser history entry for each update.

#### Scenario: Typing a search

- **WHEN** the admin types a word and pauses
- **THEN** the list updates and the admin can keep typing without clicking back into the field

#### Scenario: Leaving the page after a search

- **WHEN** the admin opens the AI Memories page, types a search that updates the list several times, and presses the browser's Back button
- **THEN** the browser returns to the page visited before AI Memories

### Requirement: Search and filters are kept while working through the list

The active search and filters SHALL be part of the page address, and SHALL be kept when the admin reloads the page, moves to another page of results, or deletes a memory. Changing the search or a filter, or deleting a memory, SHALL return to the first page of results. The search field SHALL always show the search that the list reflects once an update has finished.

#### Scenario: Next page of results

- **WHEN** a search and a feature filter match more than one page of memories and the admin opens page 2
- **THEN** page 2 lists further memories matching that search and filter

#### Scenario: Reloading

- **WHEN** the admin reloads the page with a search active
- **THEN** the same results are listed and the field shows the search

#### Scenario: Deleting a result

- **WHEN** a search and a filter are active and the admin deletes one of the listed memories
- **THEN** the remaining matches are listed, and the search and filter are still active

#### Scenario: Rebuilding a feature

- **WHEN** a search is active and the admin rebuilds a feature's memories
- **THEN** the list shows that feature's memories and the search field is empty
