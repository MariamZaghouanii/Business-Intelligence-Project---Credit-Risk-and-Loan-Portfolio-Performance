/* Prosper_DW - checks we run after the SSIS load. */

USE Prosper_DW;
GO

/*We run this to get the rowcount reconciliation of the latest run (read = loaded + rejected + unchanged)*/
WITH last_run AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY PackageName ORDER BY LogID DESC) AS rn
    FROM dbo.Etl_Log
)
SELECT PackageName, RunTime, RowsRead, RowsLoaded, RowsRejected, RowsUnchanged,
       CASE WHEN RowsRead = RowsLoaded + RowsRejected + RowsUnchanged
            THEN 'OK' ELSE 'CHECK' END AS Balanced
FROM last_run
WHERE rn = 1
ORDER BY PackageName;

/*We run this to see why rows were rejected*/
SELECT PackageName, RejectReason, COUNT(*) AS RejectedRows
FROM dbo.Etl_Rejects
GROUP BY PackageName, RejectReason
ORDER BY PackageName, RejectedRows DESC;

/*We run this to compare the counts from raw staging to the fact table*/
SELECT
    (SELECT COUNT(*) FROM dbo.Stg_ProsperLoansRaw)                                   AS RawRows,
    (SELECT COUNT(*) FROM dbo.Stg_ProsperLoans)                                      AS CleanRows,
    (SELECT COUNT(*) FROM dbo.Etl_Rejects WHERE PackageName = N'02_Clean_Staging')   AS RejectedInClean,
    (SELECT COUNT(*) FROM dbo.Fact_Loans)                                            AS FactRows,
    (SELECT COUNT(*) FROM dbo.Etl_Rejects WHERE PackageName = N'07_Load_Fact_Loans') AS RejectedInFact;

/*We run this to count fact rows linked to the Unknown (key 0) members, ClosedDateKey = 0 means the loan is still open*/
SELECT
    SUM(CASE WHEN OriginationDateKey = 0 THEN 1 ELSE 0 END) AS UnknownOrigDate,
    SUM(CASE WHEN ClosedDateKey      = 0 THEN 1 ELSE 0 END) AS NotClosedYet,
    SUM(CASE WHEN BorrowerKey        = 0 THEN 1 ELSE 0 END) AS UnknownBorrower,
    SUM(CASE WHEN LocationKey        = 0 THEN 1 ELSE 0 END) AS UnknownLocation,
    SUM(CASE WHEN LoanTypeKey        = 0 THEN 1 ELSE 0 END) AS UnknownLoanType
FROM dbo.Fact_Loans;

/*We run this to check that only open loans are missing a closed date*/
SELECT LoanStatus, COUNT(*) AS Loans,
       SUM(CASE WHEN ClosedDateKey = 0 THEN 1 ELSE 0 END) AS WithoutClosedDate
FROM dbo.Fact_Loans
GROUP BY LoanStatus
ORDER BY Loans DESC;

/*We run this to check there are no duplicates on the business keys*/
SELECT 'Dim_Borrower' AS TableName, COUNT(*) AS Rows_, COUNT(*) - COUNT(DISTINCT MemberKey) AS Duplicates FROM dbo.Dim_Borrower
UNION ALL
SELECT 'Dim_Location', COUNT(*), COUNT(*) - COUNT(DISTINCT StateLabel) FROM dbo.Dim_Location
UNION ALL
SELECT 'Dim_LoanType', COUNT(*), COUNT(*) - COUNT(DISTINCT CONCAT(TermMonths, '|', LoanPurposeCode)) FROM dbo.Dim_LoanType
UNION ALL
SELECT 'Dim_Date', COUNT(*), COUNT(*) - COUNT(DISTINCT FullDate) FROM dbo.Dim_Date
UNION ALL
SELECT 'Fact_Loans', COUNT(*), COUNT(*) - COUNT(DISTINCT ListingKey) FROM dbo.Fact_Loans;

/*We run this to find states that did not get a region*/
SELECT StateLabel, RegionLabel FROM dbo.Dim_Location WHERE RegionLabel = N'Unknown' AND LocationKey <> 0;

/*We run this as a quick check of the measures (service and collection fees are negative in the source)*/
SELECT
    SUM(LoanOriginalAmount)     AS TotalVolume,
    MIN(BorrowerRate)           AS MinRate,     MAX(BorrowerRate)   AS MaxRate,
    MIN(ServiceFees)            AS MinServiceFee, MAX(ServiceFees)  AS MaxServiceFee,
    MIN(CollectionFees)         AS MinCollectionFee, MAX(CollectionFees) AS MaxCollectionFee,
    SUM(GrossPrincipalLoss)     AS GrossLoss,   SUM(NetPrincipalLoss) AS NetLoss
FROM dbo.Fact_Loans;

/*We run this after running 00_Master twice to compare the last two runs of each package*/
WITH r AS (
    SELECT PackageName, RowsLoaded, RowsUnchanged,
           ROW_NUMBER() OVER (PARTITION BY PackageName ORDER BY LogID DESC) AS rn
    FROM dbo.Etl_Log
)
SELECT a.PackageName,
       b.RowsLoaded AS LoadedPreviousRun, a.RowsLoaded AS LoadedLatestRun,
       a.RowsUnchanged AS UnchangedLatestRun
FROM r AS a
LEFT JOIN r AS b ON b.PackageName = a.PackageName AND b.rn = 2
WHERE a.rn = 1
ORDER BY a.PackageName;
GO
