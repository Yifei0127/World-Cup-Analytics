# World Cup 2026 | Matchday transit planning

[Explore the scenarios](https://yifei0127.github.io/#football) · [Download the Excel planner](https://raw.githubusercontent.com/Yifei0127/World-Cup-Analytics/main/Transit_Planner.xlsx)

**How much throughput would a stadium need to clear the observed NJ TRANSIT crowds within an hour?** The busiest of eight matches had 26,221 outbound movements. A uniform 24,000 per hour would cover five matches in 60 minutes and all eight in 70 minutes. NJ TRANSIT recorded seven clearances in 60 minutes and one in 70. Actual rates varied.

| Assumed hourly rate | Within 60 min | Within 70 min | Largest excess at 60 min |
|---:|---:|---:|---:|
|20,000|0/8|5/8|6,221|
|22,000|3/8|5/8|4,221|
|24,000|5/8|8/8|2,221|
|26,000|6/8|8/8|221|

Treat the three highest-volume fixtures as stress tests for a one-hour target. The calculation assumes a constant rate and everyone ready to leave at once. Individual wait times, staffing costs and feasible timetables require additional data.

### Boston · When to review ticket inventory

The same 14 round trips ran on each matchday. June 13 sold 19,900 tickets and June 29 sold 10,912, a sales ratio of **1.82 to 1**. That works out to 1,421 versus 779 tickets per round trip on average, a spread of 642. The dark green train segments in the [city’s summer report, p. 9](https://www.bostonplans.org/getattachment/573b2985-73e5-40d0-9d4e-0b1f63faa255#page=9) show the same ordering, roughly 19,500 versus 10,700 boardings. These are visual estimates from an unlabeled series. They do not enter the CSV, calculations or alerts.

**Planning implication.** Review ticket inventory and compare loads with usable capacity by departure before changing service. Equal trip counts can mask different daily volumes, and a daily average can hide a crowded departure.

A 90% threshold on a 20,000-ticket reference flags June 13 and 19 on final sales. At 85%, June 26 also qualifies. On June 17, none of the three upcoming matches with reported bookings reached 90%. They were 2, 6 and 9 calendar days away, so compare future booking curves at equal lead times. The June 13 service reportedly sold out at 19,900.

### New Jersey · Which counts to use

The camera estimates differ from agency counts by 953.4 movements on average in absolute terms across five matched games. Camera boundaries and staff movements may explain part of the difference. Use the agency series for volume scenarios. Keep missing estimates blank. Boston round-trip sales and NJ directional movements represent different units and are analyzed separately.

### Reproduce

1. Download the repository and open [Transit_Planner.xlsx](Transit_Planner.xlsx). Edit the gold cells. The NJ sheet compares actual minutes with outbound volume × 60 / hourly rate. Boston thresholds use final sales. Count checks use matched pairs only.
2. From the repository root run `Rscript analysis.R` (base R) for a two-page PDF and sensitivity tables. No packages required.
3. In a SQLite CLI session started in the repository root, run `.read review.sql` in a fresh database. Check 8 agency rows, 5 paired estimates, 3,294 additional outbound movements and 3 pending Boston matches with sales snapshots.

### Data and provenance

Manually transcribed aggregate figures for the 2026 tournament. Dates in [boston.csv](boston.csv) are MM/DD. The June 17 snapshot contains two completed games and three upcoming games. Blank values were unavailable. The seven labeled sales bars sum to 108,940. The city recorded 106,373 scanned riders across all seven games. The difference of 2,567 represents **2.36% of sales**. These aggregate counts do not identify individual no-shows or measure seat utilization. No per-game scans were inferred.

- [City of Boston, p. 3](https://www.bostonplans.org/getattachment/68e4e1a4-1ca3-4ee0-8533-4e584ac4bd07#page=3) · final sales and total scans
- [MassDOT, June 17, p. 9](https://www.mass.gov/doc/world-cup-2026-update-presented-to-the-massdot-board-on-june-17-2026/download) · 8 a.m. snapshot
- [Massachusetts operations summary](https://www.mass.gov/news/governor-healey-celebrates-successful-world-cup-operations-across-massachusetts) · 98 round trips operated, 14 per match. The state says “over 108,940” tickets. The exact sum above comes from the city chart.
- [Boston Globe](https://www.bostonglobe.com/2026/07/17/storylab/boston-world-cup-data/) · approximate sales ceiling and [sold-out service](https://www.bostonglobe.com/2026/06/16/sports/world-cup-boston-live-news-norway-iraq/)
- [NJ TRANSIT after-action report](https://www.njtransit.com/press-releases/new-jersey-interagency-transportation-after-action-report-aar-njny-stadium-fifa) · [nj.csv](nj.csv), match ID, inbound and outbound movements, egress minutes. Excludes host committee shuttles.
- [NYU C2SMART](https://c2smart.engineering.nyu.edu/worldcup-metlife/) · [camera.csv](camera.csv), combined rail area and shuttle terminal egress estimates, mapped to match IDs 7, 17, 67, 77 and 104 by fixture.

### Project history

This portfolio extension by Yifei Huang uses AI-assisted research and implementation. The original ALY6015 team project covered historical match outcomes. Its data and model are separate from the transit analysis.

<details><summary>Original course study and team credits</summary>



ALY6015 team analysis by Yi Zhang, Yifei Huang and Qingxi Liu.

[Read the R Markdown analysis](analysis.Rmd)

#### Which results were hardest to classify?

Of 190 draws, the model identified 52 correctly and labeled 112 as home wins. This gap is easy to miss in the overall accuracy.

We used halftime scores, year and attendance to classify 850 records. The multinomial model identified 85.4% of home wins but only 27.4% of draws. Its 66.7% overall accuracy was measured on training records. A later tournament would make a useful holdout.

Ridge and LASSO used cross-validation for penalty selection. Training RMSE was 1.337 and 1.343 goals respectively. Sparse stage counts limit interpretation of the chi-square approximation.

#### Reproduction

Place WorldCupMatches.csv, WorldCupPlayers.csv and WorldCups.csv alongside analysis.Rmd. These inputs were not bundled. Knit to HTML with RStudio and tidyverse, glmnet, nnet, caret, corrplot, knitr and rmarkdown installed.

[Explore my portfolio](https://yifei0127.github.io/#football) · Yifei Huang · Northeastern University


</details>