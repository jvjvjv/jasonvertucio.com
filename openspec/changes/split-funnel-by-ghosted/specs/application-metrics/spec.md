## ADDED Requirements

### Requirement: Pipeline funnel shows ghosted applications

The Pipeline funnel SHALL divide each stage's bar into the applications that are not ghosted and the applications that are, with the ghosted part drawn as a grey segment at the end of the bar. An application SHALL count as ghosted in the funnel exactly when its outcome is Ghosted, and its ghosted part SHALL appear in every stage it reached. The split SHALL NOT change any stage's total. A stage with one or more ghosted applications SHALL be labelled with its total and its ghosted count, except on a narrow card, where it SHALL be labelled with its total alone; a stage with none SHALL be labelled with its total alone. Pointing at a stage SHALL show its total and its ghosted count. The funnel SHALL follow the selected period, and SHALL show the split even when the ghosted rate is not applicable for that period.

#### Scenario: Ghosted after applying

- **WHEN** the selected period contains three applications that reached only Applied, one of them ghosted
- **THEN** the Applied bar has a total of 3, of which 1 is drawn as the grey ghosted segment
- **AND** it is labelled with the total 3 and "1 ghosted"

#### Scenario: Ghosted after an interview

- **WHEN** an application's history is `applied`, `interviewing`, `interviewed`, then `ghosted`
- **THEN** it counts in the ghosted segment of Applied, Interviewing and Interviewed
- **AND** it does not count in Offered or Accepted

#### Scenario: Company replied after ghosting

- **WHEN** an application's history is `applied`, `ghosted`, then `interviewing`
- **THEN** it counts in Applied and Interviewing and in neither stage's ghosted segment

#### Scenario: Funnel agrees with Outcomes

- **WHEN** the dashboard is shown for any period
- **THEN** the Applied stage's ghosted count equals the count in the Outcomes chart's Ghosted bucket, or is 0 when that bucket is absent

#### Scenario: Stage with no ghosted applications

- **WHEN** a stage holds applications and none of them is ghosted
- **THEN** its bar has no grey segment and is labelled with its total alone

#### Scenario: Stage where every application is ghosted

- **WHEN** every application that reached a stage is ghosted
- **THEN** the whole bar is grey and is labelled with its total and the same number as ghosted

#### Scenario: Empty stage

- **WHEN** no application reached a stage
- **THEN** the stage is still listed, with no bar and no ghosted label

#### Scenario: Narrow card

- **WHEN** the funnel chart is too narrow to spare room for the longer label and a stage holds ghosted applications
- **THEN** its bar still has the grey segment and is labelled with its total alone
- **AND** pointing at the stage still shows its ghosted count

#### Scenario: Pointing at a stage

- **WHEN** the admin points at a stage that has 9 applications, 2 of them ghosted
- **THEN** the tooltip shows a total of 9 and 2 ghosted

#### Scenario: Period too recent for a ghosted rate

- **WHEN** the selected period is too recent for a ghosted rate and holds an application whose outcome is Ghosted
- **THEN** the funnel still shows it in the ghosted segment
