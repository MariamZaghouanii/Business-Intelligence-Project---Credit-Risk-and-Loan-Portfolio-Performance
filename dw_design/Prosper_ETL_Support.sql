/* Prosper_DW - ETL support objects.
   Run after Prosper_DW_Schema_Creation.sql. */

USE Prosper_DW;
GO

/*We use this table to give each state its US Census region*/
IF OBJECT_ID(N'dbo.Ref_StateRegion', N'U') IS NULL
    CREATE TABLE dbo.Ref_StateRegion (
        StateCode   NVARCHAR(20) NOT NULL CONSTRAINT PK_Ref_StateRegion PRIMARY KEY,
        RegionLabel NVARCHAR(30) NOT NULL
    );
GO

TRUNCATE TABLE dbo.Ref_StateRegion;
INSERT INTO dbo.Ref_StateRegion (StateCode, RegionLabel) VALUES
 (N'CT',N'Northeast'),(N'ME',N'Northeast'),(N'MA',N'Northeast'),(N'NH',N'Northeast'),
 (N'RI',N'Northeast'),(N'VT',N'Northeast'),(N'NJ',N'Northeast'),(N'NY',N'Northeast'),(N'PA',N'Northeast'),
 (N'IL',N'Midwest'),(N'IN',N'Midwest'),(N'MI',N'Midwest'),(N'OH',N'Midwest'),(N'WI',N'Midwest'),
 (N'IA',N'Midwest'),(N'KS',N'Midwest'),(N'MN',N'Midwest'),(N'MO',N'Midwest'),(N'NE',N'Midwest'),
 (N'ND',N'Midwest'),(N'SD',N'Midwest'),
 (N'DE',N'South'),(N'DC',N'South'),(N'FL',N'South'),(N'GA',N'South'),(N'MD',N'South'),(N'NC',N'South'),
 (N'SC',N'South'),(N'VA',N'South'),(N'WV',N'South'),(N'AL',N'South'),(N'KY',N'South'),(N'MS',N'South'),
 (N'TN',N'South'),(N'AR',N'South'),(N'LA',N'South'),(N'OK',N'South'),(N'TX',N'South'),
 (N'AZ',N'West'),(N'CO',N'West'),(N'ID',N'West'),(N'MT',N'West'),(N'NV',N'West'),(N'NM',N'West'),
 (N'UT',N'West'),(N'WY',N'West'),(N'AK',N'West'),(N'CA',N'West'),(N'HI',N'West'),(N'OR',N'West'),(N'WA',N'West');
GO

/*We use this table to turn the loan purpose code into a readable label*/
IF OBJECT_ID(N'dbo.Ref_ListingCategory', N'U') IS NULL
    CREATE TABLE dbo.Ref_ListingCategory (
        LoanPurposeCode  INT           NOT NULL CONSTRAINT PK_Ref_ListingCategory PRIMARY KEY,
        LoanPurposeLabel NVARCHAR(100) NOT NULL
    );
GO

TRUNCATE TABLE dbo.Ref_ListingCategory;
INSERT INTO dbo.Ref_ListingCategory (LoanPurposeCode, LoanPurposeLabel) VALUES
 (0,N'Not Available'),(1,N'Debt Consolidation'),(2,N'Home Improvement'),(3,N'Business'),
 (4,N'Personal Loan'),(5,N'Student Use'),(6,N'Auto'),(7,N'Other'),(8,N'Baby & Adoption'),
 (9,N'Boat'),(10,N'Cosmetic Procedure'),(11,N'Engagement Ring'),(12,N'Green Loans'),
 (13,N'Household Expenses'),(14,N'Large Purchases'),(15,N'Medical/Dental'),(16,N'Motorcycle'),
 (17,N'RV'),(18,N'Taxes'),(19,N'Vacation'),(20,N'Wedding Loans');
GO

/*We keep one row per package run here so we can compare rows read, loaded and rejected*/
IF OBJECT_ID(N'dbo.Etl_Log', N'U') IS NULL
    CREATE TABLE dbo.Etl_Log (
        LogID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Etl_Log PRIMARY KEY,
        RunTime       DATETIME2(0)  NOT NULL CONSTRAINT DF_Etl_Log_RunTime DEFAULT SYSDATETIME(),
        PackageName   NVARCHAR(100) NOT NULL,
        RowsRead      INT NOT NULL,
        RowsLoaded    INT NOT NULL,
        RowsRejected  INT NOT NULL,
        RowsUnchanged INT NOT NULL
    );
GO

/*We send the rejected rows here with the reason they were rejected*/
IF OBJECT_ID(N'dbo.Etl_Rejects', N'U') IS NULL
    CREATE TABLE dbo.Etl_Rejects (
        RejectID     BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Etl_Rejects PRIMARY KEY,
        RejectedAt   DATETIME2(0)  NOT NULL CONSTRAINT DF_Etl_Rejects_At DEFAULT SYSDATETIME(),
        PackageName  NVARCHAR(100) NOT NULL,
        ListingKey   NVARCHAR(100) NULL,
        RejectReason NVARCHAR(200) NOT NULL,
        ErrorCode    INT NULL,
        ErrorColumn  INT NULL
    );
GO

/*Each SSIS package calls this at the end: EXEC dbo.usp_LogEtlRun ?, ?, ?, ?, ?*/
CREATE OR ALTER PROCEDURE dbo.usp_LogEtlRun
    @PackageName   NVARCHAR(100),
    @RowsRead      INT,
    @RowsLoaded    INT,
    @RowsRejected  INT,
    @RowsUnchanged INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Etl_Log (PackageName, RowsRead, RowsLoaded, RowsRejected, RowsUnchanged)
    VALUES (@PackageName, @RowsRead, @RowsLoaded, @RowsRejected, @RowsUnchanged);
END;
GO

/*Source of package 02: we trim the raw values, fix dates and numbers, cap incomes above 250000
  and flag duplicates and invalid rows for the Conditional Split*/
CREATE OR ALTER VIEW dbo.vw_Etl_CleanSource
AS
WITH t AS (
    SELECT
        r.SourceRowID,
        NULLIF(LTRIM(RTRIM(r.[ListingKey])), N'')                  AS ListingKey,
        NULLIF(LTRIM(RTRIM(r.[MemberKey])), N'')                   AS MemberKey,
        NULLIF(LTRIM(RTRIM(r.[LoanOriginationDate])), N'')         AS LoanOriginationDate,
        NULLIF(LTRIM(RTRIM(r.[ClosedDate])), N'')                  AS ClosedDate,
        NULLIF(LTRIM(RTRIM(r.[Term])), N'')                        AS Term,
        NULLIF(LTRIM(RTRIM(r.[LoanStatus])), N'')                  AS LoanStatus,
        NULLIF(LTRIM(RTRIM(r.[BorrowerAPR])), N'')                 AS BorrowerAPR,
        NULLIF(LTRIM(RTRIM(r.[BorrowerRate])), N'')                AS BorrowerRate,
        NULLIF(LTRIM(RTRIM(r.[ProsperRating (Alpha)])), N'')       AS ProsperRating_Alpha,
        NULLIF(LTRIM(RTRIM(r.[CreditGrade])), N'')                 AS CreditGrade,
        NULLIF(LTRIM(RTRIM(r.[ProsperScore])), N'')                AS ProsperScore,
        NULLIF(LTRIM(RTRIM(r.[ListingCategory (numeric)])), N'')   AS ListingCategory_numeric,
        NULLIF(LTRIM(RTRIM(r.[BorrowerState])), N'')               AS BorrowerState,
        NULLIF(LTRIM(RTRIM(r.[Occupation])), N'')                  AS Occupation,
        NULLIF(LTRIM(RTRIM(r.[EmploymentStatus])), N'')            AS EmploymentStatus,
        NULLIF(LTRIM(RTRIM(r.[IsBorrowerHomeowner])), N'')         AS IsBorrowerHomeowner,
        NULLIF(LTRIM(RTRIM(r.[IncomeRange])), N'')                 AS IncomeRange,
        NULLIF(LTRIM(RTRIM(r.[StatedMonthlyIncome])), N'')         AS StatedMonthlyIncome,
        NULLIF(LTRIM(RTRIM(r.[LoanOriginalAmount])), N'')          AS LoanOriginalAmount,
        NULLIF(LTRIM(RTRIM(r.[LP_InterestandFees])), N'')          AS LP_InterestandFees,
        NULLIF(LTRIM(RTRIM(r.[LP_ServiceFees])), N'')              AS LP_ServiceFees,
        NULLIF(LTRIM(RTRIM(r.[LP_CollectionFees])), N'')           AS LP_CollectionFees,
        NULLIF(LTRIM(RTRIM(r.[LP_GrossPrincipalLoss])), N'')       AS LP_GrossPrincipalLoss,
        NULLIF(LTRIM(RTRIM(r.[LP_NetPrincipalLoss])), N'')         AS LP_NetPrincipalLoss,
        NULLIF(LTRIM(RTRIM(r.[LP_CustomerPayments])), N'')         AS LP_CustomerPayments,
        NULLIF(LTRIM(RTRIM(r.[LP_CustomerPrincipalPayments])), N'') AS LP_CustomerPrincipalPayments
    FROM dbo.Stg_ProsperLoansRaw AS r
),
c AS (
    SELECT
        t.*,
        TRY_CONVERT(DATE, LEFT(t.LoanOriginationDate, 10), 23) AS OrigDate,
        TRY_CONVERT(DATE, LEFT(t.ClosedDate, 10), 23)          AS ClsDate,
        TRY_CONVERT(FLOAT, t.LoanOriginalAmount)               AS AmountF,
        TRY_CONVERT(FLOAT, t.StatedMonthlyIncome)              AS IncomeF
    FROM t
)
SELECT
    c.SourceRowID,
    CAST(c.ListingKey AS NVARCHAR(100))                      AS ListingKey,
    CAST(c.MemberKey  AS NVARCHAR(100))                      AS MemberKey,
    CAST(CONVERT(CHAR(10), c.OrigDate, 23) AS NVARCHAR(100)) AS LoanOriginationDate,
    CAST(CONVERT(CHAR(10), c.ClsDate, 23)  AS NVARCHAR(100)) AS ClosedDate,
    CAST(TRY_CONVERT(INT, TRY_CONVERT(FLOAT, c.Term)) AS NVARCHAR(100))                    AS Term,
    CAST(c.LoanStatus AS NVARCHAR(100))                      AS LoanStatus,
    CAST(TRY_CONVERT(DECIMAL(12,6), TRY_CONVERT(FLOAT, c.BorrowerAPR))  AS NVARCHAR(100))  AS BorrowerAPR,
    CAST(TRY_CONVERT(DECIMAL(12,6), TRY_CONVERT(FLOAT, c.BorrowerRate)) AS NVARCHAR(100))  AS BorrowerRate,
    CAST(c.ProsperRating_Alpha AS NVARCHAR(100))             AS ProsperRating_Alpha,
    CAST(c.CreditGrade AS NVARCHAR(100))                     AS CreditGrade,
    CAST(TRY_CONVERT(DECIMAL(8,2), TRY_CONVERT(FLOAT, c.ProsperScore)) AS NVARCHAR(100))   AS ProsperScore,
    CAST(TRY_CONVERT(INT, TRY_CONVERT(FLOAT, c.ListingCategory_numeric)) AS NVARCHAR(100)) AS ListingCategory_numeric,
    CAST(UPPER(c.BorrowerState) AS NVARCHAR(100))            AS BorrowerState,
    CAST(c.Occupation AS NVARCHAR(100))                      AS Occupation,
    CAST(c.EmploymentStatus AS NVARCHAR(100))                AS EmploymentStatus,
    CAST(c.IsBorrowerHomeowner AS NVARCHAR(100))             AS IsBorrowerHomeowner,
    CAST(c.IncomeRange AS NVARCHAR(100))                     AS IncomeRange,
    CAST(TRY_CONVERT(DECIMAL(18,2), CASE WHEN c.IncomeF > 250000 THEN NULL ELSE c.IncomeF END) AS NVARCHAR(100)) AS StatedMonthlyIncome,
    CAST(TRY_CONVERT(DECIMAL(18,2), c.AmountF) AS NVARCHAR(100))                                   AS LoanOriginalAmount,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_InterestandFees))    AS NVARCHAR(100)) AS LP_InterestandFees,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_ServiceFees))        AS NVARCHAR(100)) AS LP_ServiceFees,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_CollectionFees))     AS NVARCHAR(100)) AS LP_CollectionFees,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_GrossPrincipalLoss)) AS NVARCHAR(100)) AS LP_GrossPrincipalLoss,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_NetPrincipalLoss))   AS NVARCHAR(100)) AS LP_NetPrincipalLoss,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_CustomerPayments))   AS NVARCHAR(100)) AS LP_CustomerPayments,
    CAST(TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, c.LP_CustomerPrincipalPayments)) AS NVARCHAR(100)) AS LP_CustomerPrincipalPayments,
    CAST(ROW_NUMBER() OVER (PARTITION BY c.ListingKey ORDER BY c.SourceRowID) AS INT)  AS DupRank,
    CAST(CASE WHEN c.AmountF > 0 THEN 1 ELSE 0 END AS INT)                             AS IsValidAmount,
    CAST(CASE WHEN c.OrigDate IS NOT NULL THEN 1 ELSE 0 END AS INT)                    AS IsValidOrigDate
FROM c;
GO

/*Source of package 03: all the dates used by the loans with the same columns as Dim_Date*/
CREATE OR ALTER VIEW dbo.vw_Etl_DimDateSource
AS
WITH d AS (
    SELECT TRY_CONVERT(DATE, LoanOriginationDate, 23) AS FullDate FROM dbo.Stg_ProsperLoans
    UNION
    SELECT TRY_CONVERT(DATE, ClosedDate, 23) FROM dbo.Stg_ProsperLoans
)
SELECT
    d.FullDate,
    CAST(YEAR(d.FullDate) AS SMALLINT)                                   AS CalendarYear,
    CAST(DATEPART(QUARTER, d.FullDate) AS TINYINT)                       AS QuarterNumber,
    CAST(CONCAT('Q', DATEPART(QUARTER, d.FullDate)) AS VARCHAR(2))       AS QuarterLabel,
    CAST(MONTH(d.FullDate) AS TINYINT)                                   AS MonthNumber,
    CAST(DATENAME(MONTH, d.FullDate) AS VARCHAR(20))                     AS MonthName,
    CAST(DAY(d.FullDate) AS TINYINT)                                     AS DayNumber,
    CAST((DATEDIFF(DAY, '19000101', d.FullDate) % 7) + 1 AS TINYINT)     AS DayOfWeekNumber,
    CAST(DATENAME(WEEKDAY, d.FullDate) AS VARCHAR(20))                   AS DayOfWeekName
FROM d
WHERE d.FullDate IS NOT NULL;
GO

/*Source of package 04: one row per borrower, we keep the labels of their most recent loan*/
CREATE OR ALTER VIEW dbo.vw_Etl_DimBorrowerSource
AS
WITH b AS (
    SELECT
        s.MemberKey, s.EmploymentStatus, s.IncomeRange, s.Occupation, s.IsBorrowerHomeowner,
        ROW_NUMBER() OVER (PARTITION BY s.MemberKey
                           ORDER BY TRY_CONVERT(DATE, s.LoanOriginationDate, 23) DESC, s.ListingKey DESC) AS rn
    FROM dbo.Stg_ProsperLoans AS s
    WHERE s.MemberKey IS NOT NULL
)
SELECT
    CAST(b.MemberKey AS NVARCHAR(100))           AS MemberKey,
    CAST(b.EmploymentStatus AS NVARCHAR(100))    AS EmploymentLabel,
    CAST(b.IncomeRange AS NVARCHAR(100))         AS IncomeBracket,
    CAST(b.Occupation AS NVARCHAR(200))          AS OccupationLabel,
    CAST(b.IsBorrowerHomeowner AS NVARCHAR(20))  AS HomeownerStatus
FROM b
WHERE b.rn = 1;
GO

/*Source of package 05: distinct states, the region is added in SSIS*/
CREATE OR ALTER VIEW dbo.vw_Etl_DimLocationSource
AS
SELECT DISTINCT CAST(s.BorrowerState AS NVARCHAR(20)) AS StateLabel
FROM dbo.Stg_ProsperLoans AS s
WHERE s.BorrowerState IS NOT NULL;
GO

/*Source of package 06: distinct term and purpose pairs, converted to integers in SSIS*/
CREATE OR ALTER VIEW dbo.vw_Etl_DimLoanTypeSource
AS
SELECT DISTINCT s.Term, s.ListingCategory_numeric
FROM dbo.Stg_ProsperLoans AS s
WHERE s.Term IS NOT NULL
  AND s.ListingCategory_numeric IS NOT NULL;
GO
