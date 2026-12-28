erDiagram
    CUSTOMER ||--o{ CARD : owns
    CARD ||--o{ TRANSACTION : has
    MERCHANT ||--o{ TRANSACTION : receives
    TRANSACTION ||--o{ FRAUD_FLAG : generates

    CUSTOMER {
        int CustomerID PK
        string FirstName
        string LastName
        string Email
    }

    CARD {
        int CardID PK
        int CustomerID FK
        string CardNumberMasked
        string Status
    }

    MERCHANT {
        int MerchantID PK
        string MerchantName
        string Category
    }

    TRANSACTION {
        bigint TransactionID PK
        int CardID FK
        int MerchantID FK
        decimal Amount
        timestamp OccurredAt
        string Status
    }

    FRAUD_FLAG {
        int FlagID PK
        bigint TransactionID FK
        decimal RiskScore
        string Reason
        timestamp FlaggedAt
        string ReviewStatus
    }

    RISK_RULE {
        int RuleID PK
        string RuleName
        decimal Threshold
        boolean Active
    }