
USE FraudShieldDB;
GO

-- 1. Verify all tables
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

-- 2. Verify Primary Keys and Foreign Keys
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE IN ('PRIMARY KEY', 'FOREIGN KEY');

-- 3. Verify Unique Constraints
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE = 'UNIQUE';

-- 4. Verify Default Constraints
SELECT
    OBJECT_NAME(parent_object_id) AS TableName,
    name AS ConstraintName
FROM sys.default_constraints;

-- 5. Verify Indexes
SELECT
    OBJECT_NAME(object_id) AS TableName,
    name AS IndexName
FROM sys.indexes
WHERE name IS NOT NULL;

-- 6. Verify Sample Data
SELECT 'Customer' AS TableName, COUNT(*) AS TotalRecords FROM Customer
UNION ALL
SELECT 'Card', COUNT(*) FROM Card
UNION ALL
SELECT 'Merchant', COUNT(*) FROM Merchant
UNION ALL
SELECT 'Transaction', COUNT(*) FROM [Transaction]
UNION ALL
SELECT 'FraudFlag', COUNT(*) FROM FraudFlag
UNION ALL
SELECT 'RiskRule', COUNT(*) FROM RiskRule;
GO

