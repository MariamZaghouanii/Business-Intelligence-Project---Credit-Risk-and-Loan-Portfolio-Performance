# Prosper Loan Portfolio – DAX measures

All measures live in the `_Measures` table of `Prosper_Loans.pbix`. Full code is in `DAX_Measures.dax`.
"Closed" loans are Completed, Chargedoff and Defaulted; "defaulted" loans are Chargedoff and Defaulted.

## Calculated columns

| Column | Table | Explanation |
|---|---|---|
| RiskGrade | Fact_Loans | ProsperRating_Alpha (2009+) or, if empty, CreditGrade (pre-2009); "Unrated" when both are empty |
| RiskGradeOrder | Fact_Loans | Sort key so grades read AA, A, B, C, D, E, HR, NC |
| StatusGroup | Fact_Loans | Groups LoanStatus into Completed / Defaulted / Open / Cancelled |
| Income Range | Dim_Borrower | Copy of IncomeBracket, sorted by IncomeBracketOrder, used in visuals |
| IncomeBracketOrder | Dim_Borrower | Sort key for income ranges, lowest to highest |
| TermLabel | Dim_LoanType | "12 months", "36 months", "60 months" |
| MapLocation | Dim_Location | "State, USA" so the map places two-letter codes correctly |

## Volume

| Measure | Explanation | KPI |
|---|---|---|
| Total Loan Volume | Sum of original loan amounts | 1 |
| Number of Loans | Count of funded loans (fact rows) | 2 |
| Average Loan Size | Total Loan Volume ÷ Number of Loans (DIVIDE) | 3 |
| Volume PY | Loan volume for the same period one year earlier (SAMEPERIODLASTYEAR) | – |
| Volume YoY Growth | (Volume − Volume PY) ÷ Volume PY; shown when a single year is in context | 10 |
| Volume YTD | Cumulative volume from 1 January to the date in context (TOTALYTD) | – |
| Volume Growth vs Same Period LY | Latest year's year-to-date volume against the same months a year earlier; handles the partial year 2014 | 10 |
| Growth Label | Text explaining which period the growth card compares | – |

## Risk

| Measure | Explanation | KPI |
|---|---|---|
| Closed Loans | Loans whose outcome is known (Completed + defaulted) | – |
| Defaulted Loans | Chargedoff + Defaulted loans | – |
| Open Loans | Loans still running (Current, Past Due, FinalPaymentInProgress) | – |
| Default Rate | Defaulted Loans ÷ Closed Loans | 4 |
| Closed Volume | Loan volume of closed loans | – |
| Net Principal Loss | Principal lost after recoveries | – |
| Gross Principal Loss | Principal lost before recoveries | – |
| Net Principal Loss (Closed) | Net principal loss on closed loans only | – |
| Loss Rate | Net Principal Loss (Closed) ÷ Closed Volume | 6 |
| Recovered Amount | Gross − Net Principal Loss | – |
| Recovery Rate | Recovered Amount ÷ Gross Principal Loss | 7 |
| High-Risk Volume | Volume in grades D, E and HR | – |
| High-Risk Concentration | High-Risk Volume ÷ Total Loan Volume | 9 |
| Closed Loans (by Closing Date) | Closed loans dated by closing date, through the inactive relationship (USERELATIONSHIP) | – |
| Defaulted Loans (by Closing Date) | Defaults dated by the month they closed | – |
| Default Rate (by Closing Date) | Default rate of the loans that closed in the period | – |

## Return

| Measure | Explanation | KPI |
|---|---|---|
| Weighted Avg Borrower Rate | Σ(BorrowerRate × amount) ÷ Total Loan Volume: large loans weigh more | 5 |
| Net Return Amount | Interest & fees + service fees + collection fees (stored negative) − net principal loss, closed loans | – |
| Net Return | Net Return Amount ÷ Closed Volume | 8 |

## Targets and status

| Measure | Explanation |
|---|---|
| Default Rate Target (25%), Loss Rate Target (15%), Recovery Rate Target (5%), High-Risk Target (25%), Borrower Rate Target (15%), Net Return Target (0%) | Phase 1 targets as constant measures, shown as reference labels and constant lines |
| Default Rate vs Target | Gap to target in percentage points (negative = better than target) |
| Default Rate Target Use | Default Rate ÷ target (100% = at the limit) |
| Default / Loss / Recovery / High-Risk / Net Return / Borrower Rate Color | Return green or red depending on whether the KPI meets its target; drive card colours |

## Rankings and text

| Measure | Explanation |
|---|---|
| Purpose Default Rank | Rank of each loan purpose by default rate among the purposes in view (RANKX + ALLSELECTED) |
| State Default Rank | Same ranking for states |
| Selected Period | "Loans originated Nov 2005 – Mar 2014" for the current filters |
| Segment Title | Dynamic title for the drill-through page |
