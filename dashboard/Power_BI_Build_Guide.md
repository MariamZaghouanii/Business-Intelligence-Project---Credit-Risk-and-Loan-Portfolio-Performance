# Prosper DW – Power BI build guide (Phase 3)

Everything needed to build `Prosper_Loans.pbix` on top of the warehouse that the SSIS packages load.
Files in this folder:

| File | What it is |
|---|---|
| `Power_BI_Build_Guide.md` | This guide: connection, model, pages, visuals, export |
| `DAX_Measures.dax` | Every calculated column and measure, ready to paste |
| `DAX_Measures_List.md` | The required deliverable: each measure with a short explanation |
| `Prosper_Theme.json` | Report theme (colours, fonts, card style) |

Table and column names come from the SSIS handoff. If a name differs in your database, change it in the DAX.

---

## 1. Connect to the warehouse

1. If the database is not on your machine yet: SSMS → Databases → Restore Database → Device → `etl/Prosper_DW.bak`.
   Check with `SELECT COUNT(*) FROM dbo.Fact_Loans;` → **113,066**.
2. Power BI Desktop → Get data → SQL Server.
   - Server: `localhost` (or `.\SQLEXPRESS`, whatever SSMS shows) · Database: `Prosper_DW` · Mode: **Import**.
3. Tick only these five tables: `Fact_Loans`, `Dim_Date`, `Dim_Borrower`, `Dim_Location`, `Dim_LoanType`.
   Leave out the `Stg_`, `Ref_` and `Etl_` tables. Click **Transform data**.

## 2. Power Query (before loading)

- **Dim_Date**: filter `DateKey` → does not equal `0` (removes the 1900-01-01 Unknown row).
  Optionally also keep only `CalendarYear` 2005–2014 so slicers don't show empty years up to 2035.
  The equivalent M step is:
  ```
  = Table.SelectRows(#"Navigation", each [DateKey] <> 0 and [CalendarYear] >= 2005 and [CalendarYear] <= 2014)
  ```
  (Keep the whole years so the date range has no gaps.)
- Check the types: `FullDate` = Date; the rates and amounts = Decimal number; the keys = Whole number.
- Close & Apply.

## 3. Model view

1. Relationships (single direction, many-to-one, from Fact to dimension):
   | From | To | Active |
   |---|---|---|
   | `Fact_Loans[OriginationDateKey]` | `Dim_Date[DateKey]` | **Yes** |
   | `Fact_Loans[ClosedDateKey]` | `Dim_Date[DateKey]` | No (dashed): used by `USERELATIONSHIP` |
   | `Fact_Loans[BorrowerKey]` | `Dim_Borrower[BorrowerKey]` | Yes |
   | `Fact_Loans[LocationKey]` | `Dim_Location[LocationKey]` | Yes |
   | `Fact_Loans[LoanTypeKey]` | `Dim_LoanType[LoanTypeKey]` | Yes |

   Delete any relationship Power BI auto-detected that is not in this table.
2. Select `Dim_Date` → Table tools → **Mark as date table** → `FullDate`.
3. Date hierarchy in `Dim_Date`: `CalendarYear` > `QuarterLabel` > `MonthName` > `DayNumber`.
   Sort `MonthName` by `MonthNumber`.
4. Create the measures table: Home → Enter data → name it `_Measures` → Load. After adding the first measure,
   delete its `Column1`; the table moves to the top of the Fields list.
5. Add the **calculated columns** from section 0 of `DAX_Measures.dax`, then:
   - `Fact_Loans[RiskGrade]` → Sort by column `RiskGradeOrder`
   - `Dim_Borrower[Income Range]` (a copy of IncomeBracket) → Sort by column `IncomeBracketOrder`;
     hide `IncomeBracket`. Sorting IncomeBracket itself gives a circular dependency error.
   - `Dim_LoanType[TermLabel]` → Sort by column `TermMonths`
   - `Dim_Location[MapLocation]` → Data category **Place**; `StateLabel` → Data category **State or Province**
6. Add the **measures** from sections 1–5 into `_Measures`. Set the formats:
   - Currency, no decimals: Total Loan Volume, Average Loan Size, Closed Volume, Net Return Amount, the loss amounts
   - Percentage, 1 decimal: Default Rate, Loss Rate, Recovery Rate, Net Return, Weighted Avg Borrower Rate,
     High-Risk Concentration, Volume YoY Growth, Volume Growth vs Same Period LY, all targets
   - Whole number with thousands separator: the loan counts
   - Use Display folders (Properties pane) `1 Volume`, `2 Risk`, `3 Return`, `4 Targets`, `5 Helpers` to keep it tidy.
7. Hide from report view: every key column (`*Key`), the `*Order` columns, `ProsperRating_Alpha` and `CreditGrade`
   (use `RiskGrade` instead).
8. View → Themes → Browse for themes → `Prosper_Theme.json`.

---

## 4. Report pages

Canvas 16:9 (1280 × 720). Every page has the same top band: title text box on the left, page navigator on the right
(Insert → Buttons → Navigator → **Page navigator**), and the `Selected Period` measure in a card under the title.

### Slicers that filter the whole report

Put these four slicers on the Executive Summary, then View → **Sync slicers** and tick *sync + visible* on
Risk Deep Dive and Geography (sync only, not visible, on the tooltip page):

| Slicer | Field | Style |
|---|---|---|
| Year | `Dim_Date[CalendarYear]` | Tile / dropdown, multi-select |
| Region | `Dim_Location[RegionLabel]` | Dropdown |
| Risk grade | `Fact_Loans[RiskGrade]` | Tile |
| Term | `Dim_LoanType[TermLabel]` | Tile |

Add a "Reset filters" button: Insert → Buttons → Reset; Action → Bookmark → a bookmark saved with no filters.

### Page 1 – Executive Summary  (Q1, Q2, Q10)

**KPI row** (8 cards, new *Card* visual). For the risk cards, add a reference label with the target and colour the
callout with the matching `… Color` measure (Callout value → Color → fx → Format style: Field value).

| Card | Value | Reference label | Callout colour |
|---|---|---|---|
| Loan volume | Total Loan Volume | Volume Growth vs Same Period LY (+ `Growth Label`) | – |
| Loans | Number of Loans | Open Loans | – |
| Avg loan size | Average Loan Size | – | – |
| Default rate | Default Rate | Default Rate Target | Default Rate Color |
| Loss rate | Loss Rate | Loss Rate Target | Loss Rate Color |
| Recovery rate | Recovery Rate | Recovery Rate Target | Recovery Rate Color |
| Net return | Net Return | Net Return Amount | Net Return Color |
| High-risk share | High-Risk Concentration | High-Risk Target | High-Risk Color |

**Charts**

1. *Line and clustered column*: X = `Dim_Date` hierarchy (Year, drill to Quarter), Columns = Total Loan Volume,
   Line = Default Rate. Title: "Loan volume and default rate by origination year".
2. *Clustered column*: X = `CalendarYear`, Y = Volume YoY Growth; conditional colour red when negative.
3. *Donut*: Legend = `Fact_Loans[StatusGroup]`, Values = Number of Loans.
4. *Gauge*: Value = Default Rate, Target = Default Rate Target, Max = 0.5 (the "Is the platform meeting its targets?" visual).

### Page 2 – Risk Deep Dive  (Q3–Q9)

1. *Line and clustered column*: X = `RiskGrade`, Columns = Default Rate and Loss Rate,
   Line = Weighted Avg Borrower Rate. Answers "does the rate charged cover the losses in each grade?".
2. *Clustered bar*: Y = `Dim_LoanType[LoanPurposeLabel]`, X = Default Rate, sorted descending.
   Visual-level filter **Closed Loans ≥ 100** (small purposes give unstable rates).
   Analytics pane → Constant line = 0.25 labelled "Target 25%".
3. *Clustered column*: X = `TermLabel`, Y = Default Rate, Tooltip = Closed Loans.
4. *Matrix (heat map)*: Rows = `Dim_Borrower[Income Range]`, Columns = `Dim_Borrower[EmploymentLabel]`,
   Values = Default Rate → Cell elements → Background colour → gradient green (low) → red (high).
5. *Table*: `RiskGrade`, `LoanPurposeLabel`, Closed Loans, Default Rate, Net Return, Net Return Amount, Purpose Default Rank.
   Filter Closed Loans ≥ 100, sort Net Return ascending, background rules: Net Return < 0 → red.
   This is the "which segments lose money" list.
6. *Line chart* "Defaults by closing month": X = `Dim_Date` Year/Quarter, Y = Defaulted Loans (by Closing Date)
   and Closed Loans (by Closing Date). It uses the inactive closing-date relationship.

### Page 3 – Geography  (Q7) – the "additional visualization"

1. *Azure Maps* (or Filled map): Location = `Dim_Location[MapLocation]`, Size/Colour = Default Rate,
   Tooltips = Total Loan Volume, Loss Rate. If maps are blocked on your PC (File → Options → Security →
   "Use Map and Filled Map visuals" / Azure Maps tenant setting), use a bar chart by state instead.
2. *Clustered bar*: Y = `RegionLabel`, X = Default Rate and Loss Rate.
3. *Table*: `StateLabel`, Number of Loans, Total Loan Volume, Default Rate, Loss Rate, Recovery Rate, State Default Rank;
   top 10 by rank (filter State Default Rank ≤ 10).

### Page 4 – Tooltip page

1. New page → Format page → Page information → **Allow use as tooltip** = On; Canvas settings → Type = Tooltip.
2. Contents: 4 small cards (Number of Loans, Default Rate, Loss Rate, Net Return) and a mini column chart
   Default Rate by `RiskGrade`.
3. On the Geography map and the Risk Deep Dive purpose bar: Format → General → Tooltips → Type = Report page →
   Page = this one. Hide the page (right-click the tab → Hide page).

### Page 5 – Segment Detail (drill-through)

1. New page; in the Visualizations pane, *Drill through* well: add `Dim_LoanType[LoanPurposeLabel]`,
   `Fact_Loans[RiskGrade]` and `Dim_Location[StateLabel]`. Keep "Keep all filters" On.
   Power BI adds a Back button automatically.
2. Title card bound to `Segment Title`.
3. Cards: Number of Loans, Total Loan Volume, Default Rate, Loss Rate, Recovery Rate, Net Return.
4. *Line chart*: Default Rate and Weighted Avg Borrower Rate by `CalendarYear`.
5. *Stacked bar*: Number of Loans by `StatusGroup`.
6. Hide the page. Users get to it with right-click → Drill through → Segment Detail on any purpose, grade or state.

---

## 5. Requirements check

| Requirement | Where |
|---|---|
| Connect Power BI to the SQL Server DW | Section 1 (Import from `Prosper_DW`) |
| ≥ 5 DAX measures | 40+ in `DAX_Measures.dax` |
| Time intelligence (YoY / MoM / YTD) | Volume YoY Growth (`SAMEPERIODLASTYEAR`), Volume YTD (`TOTALYTD`), Volume Growth vs Same Period LY |
| Ratio with DIVIDE | Default Rate, Loss Rate, Recovery Rate, Net Return, … |
| Executive Summary (KPI cards + trends) | Page 1 |
| Deep Dive (breakdowns, comparisons, rankings) | Page 2 |
| Additional visualization (map, drill-through, tooltip) | Pages 3, 4 and 5: all three |
| ≥ 8 visuals | ~25 |
| Slicers filtering the whole report | Synced Year / Region / Risk grade / Term |
| Consistent colours, titles, navigation | Theme JSON, page navigator, red/green status colours |

## 6. Before submitting

- Check the totals against the ETL: Number of Loans with no filter = **113,066**.
- Pick a single year in the slicer and check that Volume YoY Growth and the chart agree.
- File → Export → **Export to PDF** (export with the tooltip and drill-through pages unhidden, or add screenshots of them).
- Put `Prosper_Loans.pbix`, the PDF and `DAX_Measures_List.md` (or a PDF of it) in `/dashboard`.

## 7. Points to keep in mind for the insights report

- **Maturity bias.** Loans from 2012–2014 are mostly still Open, so their default rate is computed on few closed loans
  (mostly early payoffs) and looks better than it will end up. Compare vintages carefully, or show Closed Loans next to the rate.
- **2014 holds only Jan–Mar**, so full-year YoY for 2014 is misleading. The card uses the same-period comparison.
- **Two rating systems.** Pre-2009 `CreditGrade` and post-2009 `ProsperRating_Alpha` are merged into `RiskGrade`, but they
  were built differently. Filtering on 2009+ gives a cleaner grade comparison.
- **Borrower attributes are SCD Type 1.** A member with several loans carries the labels of their latest loan.
- **Borrower rate vs loss rate.** The rate is annual and the loss rate covers the loan's whole life, so Net Return is the
  fairer test of whether pricing covers losses.
