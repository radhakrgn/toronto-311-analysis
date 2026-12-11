# Toronto 311 Service Requests: 2025 Volume, Outcomes and Seasonal Demand

A SQL analysis of 500,269 customer-initiated service requests made to the City of
Toronto in 2025, written in SQLite. The work asks four things of the data: how
request volume is distributed across service types, divisions and wards; how it
moves through the year; what share of requests reach a resolved state; and how
much of the seasonal variation is snow-driven.

## Data

City of Toronto Open Data, [311 Service Requests - Customer Initiated](https://open.toronto.ca/dataset/311-service-requests-customer-initiated/).
The 2025 extract contains 500,269 rows covering 1 January to 31 December 2025,
across nine columns: creation date, status, first three characters of postal code,
two intersection street fields, ward, service request type, division and section.

The City notes that this dataset covers six of its 45 divisions and represents a
subset of all 311 contacts, so volumes here are not a full picture of municipal
service demand.

## Method

Data is loaded into SQLite with `sqlite_load.py`, which reads the published CSV
directly so the database can be rebuilt from source. All analysis lives in
`sql/311_analysis.sql`, with each query numbered and preceded by the question it
answers.

## Findings

**Volume sits with three divisions.** Solid Waste Management Services accounts for
170,443 requests (34%), Transportation Services 130,056 (26%) and Municipal
Licensing & Standards 117,630 (24%). Toronto Water and Environment follow at
36,839 and 36,174, with 311 itself at 7,690 and Parks and Recreation at 1,437.
Division totals sum to exactly 500,269, so nothing is lost to a bad join or a
filtered row.

**The year is not flat.** January is the quietest month at 32,793 requests.
February jumps to 53,707, a 64% rise in a single month. Volume then climbs
through spring and summer to a July peak of 48,120 before falling away through
autumn, reaching 33,525 in November and rising again to 42,829 in December.

**Snow explains the February spike.** Restricting to request types containing
snow, plow or icy gives 23,937 requests in February alone, which is 44.6% of that
month's total. Across the four winter months the figure is 33,106, against 84 in
July; February alone carries roughly 285 times the July count. The
largest request types in that month are snow-related, led by sidewalk snow
clearing at 8,722 and road plowing at 4,987.

**Most requests resolve, but not evenly.** Treating Completed and Closed as
resolved, 402,820 of 500,269 requests reach a resolved state, or 80.5%. By
division that ranges from 97.6% for 311 itself and 88.0% for Transportation down
to 77.8% for Municipal Licensing & Standards and 41.5% for Environment.

**The Environment figure has a specific cause.** General Pruning alone accounts
for 12,873 requests at 21.8% resolved, against 96.3% for Dangerous Private Tree
Investigation. The division is not uniformly failing; a small set of high-volume
tree maintenance categories remain unresolved in the extract.

**The winter peak shifts between years.** Comparing snow-related volume by month
across 2025 and 2026, January 2026 records 23,272 requests against 1,214 in
January 2025, while February falls from 23,937 to 13,652. The seasonal peak lands
in a different month each year, which makes a single year a poor basis for
capacity planning.

## Data quality notes

The service request type field is complete: zero rows are null or blank, so
grouping on it does not silently drop records.

The City's data dictionary lists four statuses — Initiated, In Progress, Canceled
and Closed — but the published file contains six, including Completed (392,653
rows), New (16,816) and Unknown (6,917). Building a resolution rate on 'Closed'
alone would have reported roughly 2% and been badly wrong. This analysis defines
resolution as Completed or Closed and states that definition explicitly.

The 2026 extract ends before December completes, which is why that month returns
NULL in the year-over-year comparison rather than a count.

## Limitations

Snow demand is shown to be seasonal and consistent with weather, but no weather
data is joined here, so the relationship is association rather than proven cause.

Status values are undocumented in the data dictionary, so an unresolved request
may reflect a genuine backlog or a scheduling convention where work stays open
until it is actioned. The analysis reports what the data shows without claiming
which.

The 2026 comparison is month-level only, since that file covers a partial year.

## Files

| File | Purpose |
| --- | --- |
| `sql/311_analysis.sql` | All analysis queries, numbered and commented |
| `sqlite_load.py` | Builds the SQLite database from the published CSVs |

## Reproducing

Download the 2025 and 2026 CSVs from the dataset link above, then:

```
python sqlite_load.py sr2025.csv sr2025
python sqlite_load.py sr2026.csv sr2026
```

Open `toronto311.db` in any SQLite client and run the statements in
`sql/311_analysis.sql`.
