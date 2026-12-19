USE Prosper_DW;
GO

/*We run this to check the completeness of our Raw data */

SELECT
    COUNT(*) AS TotalRawRows,
    COUNT(DISTINCT [ListingKey]) AS DistinctListingKeys,
    COUNT(*) - COUNT(DISTINCT [ListingKey]) AS DuplicateOrNullListingKeys,
    SUM(CASE WHEN [ListingKey] IS NULL OR LTRIM(RTRIM([ListingKey])) = N'' THEN 1 ELSE 0 END) AS MissingListingKey,
    SUM(CASE WHEN [MemberKey] IS NULL OR LTRIM(RTRIM([MemberKey])) = N'' THEN 1 ELSE 0 END) AS MissingMemberKey,
    SUM(CASE WHEN [LoanOriginationDate] IS NULL OR LTRIM(RTRIM([LoanOriginationDate])) = N'' THEN 1 ELSE 0 END) AS MissingOriginationDate,
    SUM(CASE WHEN [ClosedDate] IS NULL OR LTRIM(RTRIM([ClosedDate])) = N'' THEN 1 ELSE 0 END) AS MissingClosedDate,
    SUM(CASE WHEN [BorrowerState] IS NULL OR LTRIM(RTRIM([BorrowerState])) = N'' THEN 1 ELSE 0 END) AS MissingState,
    MIN(TRY_CAST([LoanOriginalAmount] AS DECIMAL(18,2))) AS MinLoanAmount,
    MAX(TRY_CAST([LoanOriginalAmount] AS DECIMAL(18,2))) AS MaxLoanAmount,
    MIN(TRY_CAST([BorrowerAPR] AS DECIMAL(12,6))) AS MinAPR,
    MAX(TRY_CAST([BorrowerAPR] AS DECIMAL(12,6))) AS MaxAPR
FROM dbo.Stg_ProsperLoansRaw;

/*We run this to detect rows that fail decimal conversion or are extreme outliers*/

SELECT TOP 25 [ListingKey], [LoanOriginalAmount], [BorrowerAPR], [StatedMonthlyIncome]
FROM dbo.Stg_ProsperLoansRaw
WHERE ([LoanOriginalAmount] IS NOT NULL AND TRY_CAST([LoanOriginalAmount] AS DECIMAL(18,2)) IS NULL)
   OR ([BorrowerAPR] IS NOT NULL AND TRY_CAST([BorrowerAPR] AS DECIMAL(12,6)) IS NULL)
   OR (TRY_CAST([StatedMonthlyIncome] AS DECIMAL(18,2)) > 250000);

/*We run this to check whether (Term,ListingCategory) pairs cause unexpected duplicates in Dim_LoanType */ 
SELECT
    COUNT(*) AS TotalRawRows,
    COUNT(DISTINCT CONCAT(
        COALESCE(NULLIF(LTRIM(RTRIM([Term])), N''), N'-1'),
        N'|',
        COALESCE(NULLIF(LTRIM(RTRIM([ListingCategory (numeric)])), N''), N'-1')
    )) AS DistinctTermCategoryPairs
FROM dbo.Stg_ProsperLoansRaw;
GO

/*We run this to check all base tables exist in Prosper_DW*/
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

/*We run this to confirm Dim_Date table is populated across the specified calendar range */
SELECT COUNT(*) AS TotalDateRecords, MIN(FullDate) AS FirstDate, MAX(FullDate) AS LastDate
FROM dbo.Dim_Date;

/*We run this to check that all dimensions still have the key=0 row for unmatched and missing attributes */ 
SELECT 'Dim_Date' AS TableName, COUNT(*) AS SentinelRows FROM dbo.Dim_Date WHERE DateKey = 0
UNION ALL
SELECT 'Dim_Borrower', COUNT(*) FROM dbo.Dim_Borrower WHERE BorrowerKey = 0
UNION ALL
SELECT 'Dim_Location', COUNT(*) FROM dbo.Dim_Location WHERE LocationKey = 0
UNION ALL
SELECT 'Dim_LoanType', COUNT(*) FROM dbo.Dim_LoanType WHERE LoanTypeKey = 0;

/*We run this to count rows throughout the process*/ 
SELECT
    (SELECT COUNT(*) FROM dbo.Stg_ProsperLoansRaw) AS RawStagingRows,
    (SELECT COUNT(*) FROM dbo.Stg_ProsperLoans) AS CleanStagingRows,
    (SELECT COUNT(*) FROM dbo.Dim_Date) AS DimDateRows,
    (SELECT COUNT(*) FROM dbo.Dim_Borrower) AS DimBorrowerRows,
    (SELECT COUNT(*) FROM dbo.Dim_Location) AS DimLocationRows,
    (SELECT COUNT(*) FROM dbo.Dim_LoanType) AS DimLoanTypeRows,
    (SELECT COUNT(*) FROM dbo.Fact_Loans) AS FactLoanRows;


SELECT
    SUM(CASE WHEN f.OriginationDateKey IS NULL THEN 1 ELSE 0 END) AS MissingOrigDateFK,
    SUM(CASE WHEN f.ClosedDateKey IS NULL THEN 1 ELSE 0 END) AS MissingClosedDateFK,
    SUM(CASE WHEN f.BorrowerKey IS NULL THEN 1 ELSE 0 END) AS MissingBorrowerFK,
    SUM(CASE WHEN f.LocationKey IS NULL THEN 1 ELSE 0 END) AS MissingLocationFK,
    SUM(CASE WHEN f.LoanTypeKey IS NULL THEN 1 ELSE 0 END) AS MissingLoanTypeFK
FROM dbo.Fact_Loans f;
GO