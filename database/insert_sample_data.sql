/*
  FraudShield sample data
  Target: SQL Server / FraudShieldDB
  Branch: feature/database-design

  Run database/create_table.sql first, then run this file.
  Intended for a fresh database where the six tables are empty.
*/
USE FraudShieldDB;
GO
SET NOCOUNT ON;
GO

-- 1. Customers
INSERT INTO Customer (FirstName, LastName, Email)
VALUES
(N'Arun', N'Kumar', N'arun.kumar@example.com'),
(N'Priya', N'Sharma', N'priya.sharma@example.com'),
(N'Karthik', N'Raj', N'karthik.raj@example.com'),
(N'Divya', N'Srinivasan', N'divya.srinivasan@example.com'),
(N'Rahul', N'Verma', N'rahul.verma@example.com'),
(N'Sneha', N'Reddy', N'sneha.reddy@example.com'),
(N'Vijay', N'Anand', N'vijay.anand@example.com'),
(N'Meena', N'Krishnan', N'meena.krishnan@example.com'),
(N'Aditya', N'Rao', N'aditya.rao@example.com'),
(N'Nithya', N'Mohan', N'nithya.mohan@example.com');
GO

-- 2. Cards
INSERT INTO Card (CustomerID, CardNumberMasked, Status)
VALUES
(1, N'XXXX-XXXX-XXXX-1001', N'Active'),
(2, N'XXXX-XXXX-XXXX-1002', N'Active'),
(3, N'XXXX-XXXX-XXXX-1003', N'Active'),
(4, N'XXXX-XXXX-XXXX-1004', N'Blocked'),
(5, N'XXXX-XXXX-XXXX-1005', N'Active'),
(6, N'XXXX-XXXX-XXXX-1006', N'Active'),
(7, N'XXXX-XXXX-XXXX-1007', N'Blocked'),
(8, N'XXXX-XXXX-XXXX-1008', N'Active'),
(9, N'XXXX-XXXX-XXXX-1009', N'Active'),
(10, N'XXXX-XXXX-XXXX-1010', N'Active');
GO

-- 3. Merchants
INSERT INTO Merchant (MerchantName, Category)
VALUES
(N'Amazon', N'E-Commerce'),
(N'Flipkart', N'E-Commerce'),
(N'Swiggy', N'Food Delivery'),
(N'Zomato', N'Food Delivery'),
(N'BigBasket', N'Grocery'),
(N'Myntra', N'Fashion'),
(N'Uber', N'Transportation'),
(N'BookMyShow', N'Entertainment'),
(N'Reliance Digital', N'Electronics'),
(N'MakeMyTrip', N'Travel');
GO

-- 4. Transactions: exactly 200 rows, with valid CardID and MerchantID references.
;WITH Numbers AS
(
    SELECT TOP (200)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
)
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt, Status)
SELECT
    CASE WHEN n BETWEEN 11 AND 15 THEN 1 ELSE ((n - 1) % 10) + 1 END,
    ((n * 7 - 1) % 10) + 1,
    CAST(
        CASE
            WHEN n % 25 = 0 THEN 55000.00 + (n * 10)
            WHEN n % 13 = 0 THEN 12000.00 + (n * 5)
            ELSE 150.00 + ((n * 137) % 4800)
        END AS DECIMAL(12,2)
    ),
    DATEADD(SECOND,
        CASE WHEN n BETWEEN 11 AND 15 THEN 600 + ((n - 11) * 8)
             ELSE n * 37 END,
        CAST('2026-12-28T10:00:00' AS DATETIME2)
    ),
    CASE WHEN n % 17 = 0 THEN N'Failed'
         WHEN n % 19 = 0 THEN N'Pending'
         ELSE N'Success' END
FROM Numbers;
GO

-- 5. Fraud flags
INSERT INTO FraudFlag
    (TransactionID, RiskScore, Reason, FlaggedAt, ReviewStatus)
VALUES
(4, 85.50, N'Unusual high-value transaction', '2026-12-28T10:02:29', N'Pending'),
(7, 95.00, N'High-risk card activity', '2026-12-28T10:04:19', N'Pending'),
(9, 78.50, N'High transaction amount', '2026-12-28T10:05:33', N'Pending'),
(13, 98.00, N'Multiple transactions within a short time', '2026-12-28T10:10:16', N'Pending'),
(14, 99.00, N'Suspicious repeated payment pattern', '2026-12-28T10:10:24', N'Rejected'),
(16, 82.00, N'Unusual merchant activity', '2026-12-28T10:09:52', N'Approved'),
(18, 91.00, N'High-value transaction', '2026-12-28T10:11:06', N'Pending'),
(2, 45.00, N'Unusual transaction pattern', '2026-12-28T10:01:14', N'Approved'),
(11, 75.00, N'Rapid transaction frequency', '2026-12-28T10:10:00', N'Pending'),
(12, 88.00, N'Multiple transactions in velocity window', '2026-12-28T10:10:08', N'Pending');
GO

-- 6. Risk rules. Threshold is DECIMAL(5,2) in the current schema.
INSERT INTO RiskRule (RuleName, Threshold, Active)
VALUES
(N'High Transaction Amount', 100.00, 1),
(N'Very High Transaction Amount', 500.00, 1),
(N'Rapid Transaction Frequency', 5.00, 1),
(N'Multiple Failed Transactions', 3.00, 1),
(N'Blocked Card Usage', 1.00, 1),
(N'Unusual Merchant Activity', 70.00, 1),
(N'International Transaction', 60.00, 1),
(N'Unusual Transaction Pattern', 75.00, 1),
(N'Dormant Card Activity', 80.00, 1),
(N'Repeated Payment Attempts', 4.00, 1);
GO

-- Verify row counts
SELECT N'Customer' AS TableName, COUNT_BIG(*) AS TotalRows FROM Customer
UNION ALL SELECT N'Card', COUNT_BIG(*) FROM Card
UNION ALL SELECT N'Merchant', COUNT_BIG(*) FROM Merchant
UNION ALL SELECT N'Transaction', COUNT_BIG(*) FROM [Transaction]
UNION ALL SELECT N'FraudFlag', COUNT_BIG(*) FROM FraudFlag
UNION ALL SELECT N'RiskRule', COUNT_BIG(*) FROM RiskRule;
GO
