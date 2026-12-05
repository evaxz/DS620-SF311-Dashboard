# Same problem, slower close: neighborhood response times for San Francisco 311 requests (2024–2025)

DS620 Data Visualization, term project · Prince Musaid bin Abdulrahman University, College of Computing and Informatics
Team: Yousef Al-Dayhan (G250000553) and Sattam Al-Harbi (G250000238) · CRN 11656

![Dashboard](dashboard/dashboard_screenshot.png)

## Start here

| What | File |
|---|---|
| Project report (PDF) | [report/YousefAlDayhan_SattamAlharbi_DS620.pdf](report/YousefAlDayhan_SattamAlharbi_DS620.pdf) |
| Project report (Word, Prince Musaid bin Abdulrahman University template) | [report/YousefAlDayhan_SattamAlharbi_DS620.docx](report/YousefAlDayhan_SattamAlharbi_DS620.docx) |
| Power BI dashboard | [dashboard/SF311_2024-2025_v2.pbix](dashboard/SF311_2024-2025_v2.pbix) |
| DAX measures, date table, relationship, check queries | [code/SF_DAX_measures.txt](code/SF_DAX_measures.txt) |
| Power Query (M) cleaning script | [code/SF_FactRequests.m](code/SF_FactRequests.m) |
| Presentation (8 slides) | [presentation/DS620_presentation.pptx](presentation/DS620_presentation.pptx) |

## Question and audience

In 2024 and 2025, after holding request type constant, which San Francisco neighborhoods had 311 requests closed more slowly than the city norm?
Audience: the SF Board of Supervisors and 311 / Public Works managers, who decide where to review crew capacity.

## Key findings

- Request type drives waiting time: medians range from 1.6 hours (parking enforcement) to 819 hours (tree maintenance).
- After mix adjustment, four neighborhoods are 5+ points slower than the city norm: Bayview Hunters Point (−8.0), Potrero Hill (−6.6), Golden Gate Park (−6.1), Visitacion Valley (−5.6).
- District 10 is the only district well below the norm (−6.9); street and sidewalk cleaning contributes −4.5 of those points.
- Demand rose 15% from 2024 (756,471) to 2025 (871,935).

## Data

- Source: DataSF, *311 Cases*, dataset `vw6y-z8j6`, City and County of San Francisco: https://data.sfgov.org/City-Infrastructure/311-Cases/vw6y-z8j6
- Licence: Open Data Commons Public Domain Dedication and License (PDDL) v1.0
- Extract: requests opened 1 Jan 2024 to 31 Dec 2025, retrieved 16 Nov 2026 (1,628,952 rows; 546 test records removed → 1,628,406)
- The raw CSV is not stored here because of its size. The .pbix contains the imported data, so the dashboard opens without it.
- No personal data: only neighborhood and district level fields are used.

## How to open the dashboard

1. Install Power BI Desktop (Windows, 2025 release or later; the report uses the PBIR format and the new card visual).
2. Open `dashboard/SF311_2024-2025_v2.pbix`. Page 1 is the dashboard; "Page Tooltip" is the hover tooltip.
3. Use the Year slider and the Service type and Supervisor district dropdowns; click any bar to cross-filter; hover for timed n, median, 90th percentile and gap.

## How to rebuild from the raw data

1. Export the dataset as CSV from the link above with `requested_datetime` between 2024-01-01 and 2025-12-31 (expect 1,628,952 rows).
2. Save it as `vw6y-z8j6.csv` in any folder.
3. In Power BI Desktop: Transform data › Manage parameters › set `DataFolder` to that folder (ending with `\`).
4. Close & Apply, then Refresh. Expected after cleaning: 1,628,406 rows.

DataSF updates the dataset nightly, so later downloads can differ slightly from our extract.

## Method in one paragraph

Each timed request is scored against the citywide median for its own request type (1 if faster, 0.5 if equal, 0 if slower; types with 200+ timed requests). A neighborhood's mean score is compared with the 50% city norm and shown as a gap in percentage points. A neighborhood is flagged when the gap is −5 or worse and it has at least 2,000 timed requests. Full details are in the report.

## Team contribution

See the Acknowledgments section of the report.
