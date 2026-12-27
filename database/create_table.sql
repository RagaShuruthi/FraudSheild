-- FraudShield Database
CREATE DATABASE FraudShieldDB;
GO

USE FraudShieldDB;
GO

-- 1. Customer Table
CREATE TABLE Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Email NVARCHAR(100) UNIQUE
);
GO

-- 2. Card Table
CREATE TABLE Card (
    CardID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    CardNumberMasked NVARCHAR(20),
    Status NVARCHAR(20) DEFAULT 'Active',

    CONSTRAINT FK_Card_Customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
);
GO

-- 3. Merchant Table
CREATE TABLE Merchant (
    MerchantID INT IDENTITY(1,1) PRIMARY KEY,
    MerchantName NVARCHAR(100),
    Category NVARCHAR(50)
);
GO

-- 4. Transaction Table
CREATE TABLE [Transaction] (
    TransactionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CardID INT,
    MerchantID INT,
    Amount DECIMAL(12,2) NOT NULL,
    OccurredAt DATETIME2 NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Pending',

    CONSTRAINT FK_Transaction_Card
        FOREIGN KEY (CardID)
        REFERENCES Card(CardID),

    CONSTRAINT FK_Transaction_Merchant
        FOREIGN KEY (MerchantID)
        REFERENCES Merchant(MerchantID)
);
GO

-- Index for frequent card and time-based lookups
CREATE INDEX IX_Transaction_Card_OccurredAt
ON [Transaction](CardID, OccurredAt);
GO

-- 5. FraudFlag Table
CREATE TABLE FraudFlag (
    FlagID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID BIGINT,
    RiskScore DECIMAL(5,2),
    Reason NVARCHAR(200),
    FlaggedAt DATETIME2,
    ReviewStatus NVARCHAR(20),

    CONSTRAINT FK_FraudFlag_Transaction
        FOREIGN KEY (TransactionID)
        REFERENCES [Transaction](TransactionID)
);
GO

-- 6. RiskRule Table
CREATE TABLE RiskRule (
    RuleID INT IDENTITY(1,1) PRIMARY KEY,
    RuleName NVARCHAR(100),
    Threshold DECIMAL(5,2),
    Active BIT DEFAULT 1
);
GO

