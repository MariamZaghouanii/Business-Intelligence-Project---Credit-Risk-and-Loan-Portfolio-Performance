IF DB_ID('Prosper_DW') IS NULL 
    CREATE DATABASE Prosper_DW;
GO

USE Prosper_DW;
GO

IF OBJECT_ID('dbo.Stg_ProsperLoansRaw', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_ProsperLoansRaw
    (
        SourceRowID BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Stg_ProsperLoansRaw PRIMARY KEY,

        [ListingKey] NVARCHAR(4000) NULL,
        [ListingNumber] NVARCHAR(4000) NULL,
        [ListingCreationDate] NVARCHAR(4000) NULL,
        [CreditGrade] NVARCHAR(4000) NULL,
        [Term] NVARCHAR(4000) NULL,
        [LoanStatus] NVARCHAR(4000) NULL,
        [ClosedDate] NVARCHAR(4000) NULL,
        [BorrowerAPR] NVARCHAR(4000) NULL,
        [BorrowerRate] NVARCHAR(4000) NULL,
        [LenderYield] NVARCHAR(4000) NULL,
        [EstimatedEffectiveYield] NVARCHAR(4000) NULL,
        [EstimatedLoss] NVARCHAR(4000) NULL,
        [EstimatedReturn] NVARCHAR(4000) NULL,
        [ProsperRating (numeric)] NVARCHAR(4000) NULL,
        [ProsperRating (Alpha)] NVARCHAR(4000) NULL,
        [ProsperScore] NVARCHAR(4000) NULL,
        [ListingCategory (numeric)] NVARCHAR(4000) NULL,
        [BorrowerState] NVARCHAR(4000) NULL,
        [Occupation] NVARCHAR(4000) NULL,
        [EmploymentStatus] NVARCHAR(4000) NULL,
        [EmploymentStatusDuration] NVARCHAR(4000) NULL,
        [IsBorrowerHomeowner] NVARCHAR(4000) NULL,
        [CurrentlyInGroup] NVARCHAR(4000) NULL,
        [GroupKey] NVARCHAR(4000) NULL,
        [DateCreditPulled] NVARCHAR(4000) NULL,
        [CreditScoreRangeLower] NVARCHAR(4000) NULL,
        [CreditScoreRangeUpper] NVARCHAR(4000) NULL,
        [FirstRecordedCreditLine] NVARCHAR(4000) NULL,
        [CurrentCreditLines] NVARCHAR(4000) NULL,
        [OpenCreditLines] NVARCHAR(4000) NULL,
        [TotalCreditLinespast7years] NVARCHAR(4000) NULL,
        [OpenRevolvingAccounts] NVARCHAR(4000) NULL,
        [OpenRevolvingMonthlyPayment] NVARCHAR(4000) NULL,
        [InquiriesLast6Months] NVARCHAR(4000) NULL,
        [TotalInquiries] NVARCHAR(4000) NULL,
        [CurrentDelinquencies] NVARCHAR(4000) NULL,
        [AmountDelinquent] NVARCHAR(4000) NULL,
        [DelinquenciesLast7Years] NVARCHAR(4000) NULL,
        [PublicRecordsLast10Years] NVARCHAR(4000) NULL,
        [PublicRecordsLast12Months] NVARCHAR(4000) NULL,
        [RevolvingCreditBalance] NVARCHAR(4000) NULL,
        [BankcardUtilization] NVARCHAR(4000) NULL,
        [AvailableBankcardCredit] NVARCHAR(4000) NULL,
        [TotalTrades] NVARCHAR(4000) NULL,
        [TradesNeverDelinquent (percentage)] NVARCHAR(4000) NULL,
        [TradesOpenedLast6Months] NVARCHAR(4000) NULL,
        [DebtToIncomeRatio] NVARCHAR(4000) NULL,
        [IncomeRange] NVARCHAR(4000) NULL,
        [IncomeVerifiable] NVARCHAR(4000) NULL,
        [StatedMonthlyIncome] NVARCHAR(4000) NULL,
        [LoanKey] NVARCHAR(4000) NULL,
        [TotalProsperLoans] NVARCHAR(4000) NULL,
        [TotalProsperPaymentsBilled] NVARCHAR(4000) NULL,
        [OnTimeProsperPayments] NVARCHAR(4000) NULL,
        [ProsperPaymentsLessThanOneMonthLate] NVARCHAR(4000) NULL,
        [ProsperPaymentsOneMonthPlusLate] NVARCHAR(4000) NULL,
        [ProsperPrincipalBorrowed] NVARCHAR(4000) NULL,
        [ProsperPrincipalOutstanding] NVARCHAR(4000) NULL,
        [ScorexChangeAtTimeOfListing] NVARCHAR(4000) NULL,
        [LoanCurrentDaysDelinquent] NVARCHAR(4000) NULL,
        [LoanFirstDefaultedCycleNumber] NVARCHAR(4000) NULL,
        [LoanMonthsSinceOrigination] NVARCHAR(4000) NULL,
        [LoanNumber] NVARCHAR(4000) NULL,
        [LoanOriginalAmount] NVARCHAR(4000) NULL,
        [LoanOriginationDate] NVARCHAR(4000) NULL,
        [LoanOriginationQuarter] NVARCHAR(4000) NULL,
        [MemberKey] NVARCHAR(4000) NULL,
        [MonthlyLoanPayment] NVARCHAR(4000) NULL,
        [LP_CustomerPayments] NVARCHAR(4000) NULL,
        [LP_CustomerPrincipalPayments] NVARCHAR(4000) NULL,
        [LP_InterestandFees] NVARCHAR(4000) NULL,
        [LP_ServiceFees] NVARCHAR(4000) NULL,
        [LP_CollectionFees] NVARCHAR(4000) NULL,
        [LP_GrossPrincipalLoss] NVARCHAR(4000) NULL,
        [LP_NetPrincipalLoss] NVARCHAR(4000) NULL,
        [LP_NonPrincipalRecoverypayments] NVARCHAR(4000) NULL,
        [PercentFunded] NVARCHAR(4000) NULL,
        [Recommendations] NVARCHAR(4000) NULL,
        [InvestmentFromFriendsCount] NVARCHAR(4000) NULL,
        [InvestmentFromFriendsAmount] NVARCHAR(4000) NULL,
        [Investors] NVARCHAR(4000) NULL
    );
END;
GO


IF OBJECT_ID(N'dbo.Stg_ProsperLoans' , N'U') IS NOT NULL 
    DROP TABLE dbo.Stg_ProsperLoans;
GO

CREATE TABLE dbo.Stg_ProsperLoans (
    ListingKey NVARCHAR(100) NULL,
    MemberKey NVARCHAR(100) NULL,
    LoanOriginationDate NVARCHAR(100) NULL,
    ClosedDate NVARCHAR(100) NULL, 
    Term NVARCHAR(100) NULL,
    LoanStatus NVARCHAR(100) NULL,
    BorrowerAPR NVARCHAR(100) NULL,
    BorrowerRate NVARCHAR(100) NULL,
    ProsperRating_Alpha NVARCHAR(100) NULL,
    CreditGrade NVARCHAR(100) NULL,
    ProsperScore NVARCHAR(100) NULL,
    ListingCategory_numeric NVARCHAR(100) NULL,
    BorrowerState NVARCHAR(100) NULL,
    Occupation NVARCHAR(100) NULL,
    EmploymentStatus NVARCHAR(100) NULL,
    IsBorrowerHomeowner NVARCHAR(100) NULL,
    IncomeRange NVARCHAR(100) NULL,
    StatedMonthlyIncome NVARCHAR(100) NULL,
    LoanOriginalAmount NVARCHAR(100) NULL,
    LP_InterestandFees NVARCHAR(100) NULL,
    LP_ServiceFees NVARCHAR(100) NULL,
    LP_CollectionFees NVARCHAR(100) NULL,
    LP_GrossPrincipalLoss NVARCHAR(100) NULL,
    LP_NetPrincipalLoss NVARCHAR(100) NULL,
    LP_CustomerPayments NVARCHAR(100) NULL,
    LP_CustomerPrincipalPayments NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'dbo.Fact_Loans', N'U') IS NOT NULL 
    DROP TABLE dbo.Fact_Loans;
IF OBJECT_ID(N'dbo.Dim_Date', N'U') IS NOT NULL 
    DROP TABLE dbo.Dim_Date;
IF OBJECT_ID(N'dbo.Dim_LoanType', N'U') IS NOT NULL 
    DROP TABLE dbo.Dim_LoanType;
IF OBJECT_ID(N'dbo.Dim_Borrower', N'U') IS NOT NULL 
    DROP TABLE dbo.Dim_Borrower;
IF OBJECT_ID(N'dbo.Dim_Location', N'U') IS NOT NULL 
    DROP TABLE dbo.Dim_Location;
GO

CREATE TABLE dbo.Dim_Date (
        DateKey INT IDENTITY(1,1) NOT NULL 
        CONSTRAINT PK_Dim_Date PRIMARY KEY,
        FullDate DATE NOT NULL
        CONSTRAINT UQ_Dim_Date_FullDate UNIQUE,
        CalendarYear SMALLINT NOT NULL,
        QuarterNumber TINYINT NOT NULL,
        QuarterLabel VARCHAR(2) NOT NULL,
        MonthNumber TINYINT NOT NULL,
        MonthName VARCHAR(20) NOT NULL,
        DayNumber TINYINT NOT NULL,
        DayOfWeekNumber TINYINT NOT NULL,
        DayOfWeekName VARCHAR(20) NOT NULL
);
GO

SET IDENTITY_INSERT dbo.Dim_Date ON;

INSERT INTO dbo.Dim_Date (
        DateKey, FullDate, CalendarYear, QuarterNumber, QuarterLabel, MonthNumber, MonthName,DayNumber, DayOfWeekNumber, DayOfWeekName)
Values(
0, '19000101', 1900, 1, 'Q1', 1, 'Unknown', 1,1, 'Unknown' 
); 
SET IDENTITY_INSERT dbo.Dim_Date OFF;
GO

;WITH DateSeries AS 
(
        SELECT CAST('20000101' AS DATE) AS FullDate
        UNION ALL
        SELECT DATEADD (DAY, 1, FullDate)
        FROM DateSeries
        WHERE FullDate < CAST('20351231' AS DATE)
)
INSERT INTO dbo.Dim_Date
( 
        FullDate, CalendarYear, QuarterNumber, QuarterLabel, MonthNumber, MonthName, DayNumber, DayOfWeekNumber,DayOfWeekName)
SELECT
       FullDate,
       YEAR(FullDate),
       DATEPART(QUARTER, FullDate),
       CONCAT('Q', DATEPART(QUARTER, FullDate)),
       MONTH(FullDate),
       DATENAME(MONTH, FullDate),
       DAY(FullDate),
       ((DATEDIFF(DAY, '19000101', FullDate) % 7) + 1),
       DATENAME(WEEKDAY, FullDate)
FROM DateSeries
OPTION (MAXRECURSION 0); 
GO

CREATE TABLE dbo.Dim_Borrower (
       BorrowerKey INT IDENTITY(1,1) NOT NULL 
       CONSTRAINT PK_Dim_Borrower PRIMARY KEY,
       MemberKey NVARCHAR(100) NOT NULL
       CONSTRAINT UQ_Dim_Borrower_MemberKey UNIQUE,
       EmploymentLabel NVARCHAR(100) NULL,
       IncomeBracket NVARCHAR(100) NULL,
       OccupationLabel NVARCHAR(200) NULL,
       HomeownerStatus NVARCHAR(20) NULL
);
GO

SET IDENTITY_INSERT dbo.Dim_Borrower ON;
INSERT INTO dbo.Dim_Borrower (
      BorrowerKey, MemberKey, EmploymentLabel, IncomeBracket, OccupationLabel, HomeownerStatus)
VALUES (
0, N'UNKNOWN', N'Unknown', N'Unknown', N'Unknown',N'Unknown'
);

SET IDENTITY_INSERT dbo.Dim_Borrower OFF;
GO


CREATE TABLE dbo.Dim_Location(
       LocationKey INT IDENTITY(1,1) NOT NULL
       CONSTRAINT PK_Dim_Location PRIMARY KEY,
       StateLabel NVARCHAR(20) NOT NULL
       CONSTRAINT UQ_Dim_Location UNIQUE,
       RegionLabel NVARCHAR(30) NULL
);
GO
SET IDENTITY_INSERT dbo.Dim_Location ON;
INSERT INTO dbo.Dim_Location(
      LocationKey, StateLabel, RegionLabel)
Values( 
      0, N'UNKNOWN' , N'Unknown' 
);
SET IDENTITY_INSERT dbo.Dim_Location OFF;
GO


CREATE TABLE dbo.Dim_LoanType (
      LoanTypeKey INT IDENTITY(1,1) NOT NULL
      CONSTRAINT PK_Dim_LoanType PRIMARY KEY,
      TermMonths INT NOT NULL,
      LoanPurposeCode INT NOT NULL,
      LoanPurposeLabel NVARCHAR(100) NULL,
      CONSTRAINT UQ_Dim_LoanType UNIQUE (TermMonths, LoanPurposeCode)
);
GO

SET IDENTITY_INSERT dbo.Dim_LoanType ON;
INSERT INTO dbo.Dim_LoanType (
     LoanTypeKey, TermMonths, LoanPurposeCode, LoanPurposeLabel )
VALUES(
     0, -1, -1, N'Unknown' 
);
SET IDENTITY_INSERT dbo.Dim_LoanType OFF;
GO

CREATE TABLE dbo.Fact_Loans (
    FactLoanKey BIGINT IDENTITY(1,1) NOT NULL,
    ListingKey NVARCHAR(100) NOT NULL,
    OriginationDateKey INT NOT NULL,
    ClosedDateKey INT NOT NULL,
    BorrowerKey INT NOT NULL,
    LocationKey INT NOT NULL,
    LoanTypeKey INT NOT NULL,
    LoanStatus NVARCHAR(100) NULL,
    ProsperRating_Alpha NVARCHAR(20) NULL,
    CreditGrade NVARCHAR(20) NULL,
    ProsperScore DECIMAL(8,2) NULL,
    LoanOriginalAmount DECIMAL(18,2) NULL,
    StatedMonthlyIncome DECIMAL(18,2) NULL,
    BorrowerAPR DECIMAL(12,6) NULL,
    BorrowerRate DECIMAL(12,6) NULL,
    InterestAndFees DECIMAL(18,2) NULL,
    ServiceFees DECIMAL(18,2) NULL,
    CollectionFees DECIMAL(18,2) NULL,
    GrossPrincipalLoss DECIMAL(18,2) NULL,
    NetPrincipalLoss DECIMAL(18,2) NULL,
    CustomerPayments DECIMAL(18,2) NULL,
    CustomerPrincipalPayments DECIMAL(18,2) NULL,
    CONSTRAINT PK_Fact_Loans PRIMARY KEY (FactLoanKey),
    CONSTRAINT UQ_Fact_Loans_ListingKey UNIQUE (ListingKey),
    CONSTRAINT FK_Fact_Loans_OriginationDate FOREIGN KEY (OriginationDateKey) REFERENCES dbo.Dim_Date (DateKey), 
    CONSTRAINT FK_Fact_Loans_ClosedDate FOREIGN KEY (ClosedDateKey) REFERENCES dbo.Dim_Date(DateKey),
    CONSTRAINT FK_Fact_Loans_Borrower FOREIGN KEY (BorrowerKey) REFERENCES dbo.Dim_Borrower (BorrowerKey),
    CONSTRAINT FK_Fact_Loans_Location FOREIGN KEY (LocationKey) REFERENCES dbo.Dim_Location (LocationKey),
    CONSTRAINT FK_Fact_Loans_LoanType FOREIGN KEY (LoanTypeKey) REFERENCES dbo.Dim_LoanType (LoanTypeKey)
);
GO


CREATE OR ALTER PROCEDURE dbo.usp_TruncateStaging 
AS 
BEGIN
    SET NOCOUNT ON;
    TRUNCATE TABLE dbo.Stg_ProsperLoansRaw;
    TRUNCATE TABLE dbo.Stg_ProsperLoans;
END;
GO