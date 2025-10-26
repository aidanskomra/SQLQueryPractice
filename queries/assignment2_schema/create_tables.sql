CREATE TABLE DimDate (
    DateKey INTEGER PRIMARY KEY,
    FullDate DATE NOT NULL,
    DayOfWeek VARCHAR NOT NULL,
    Month INTEGER NOT NULL,
    Quarter INTEGER NOT NULL,
    Year INTEGER NOT NULL,
    IsWeekday BOOLEAN NOT NULL
);

CREATE TABLE DimTime (
    TimeKey INTEGER PRIMARY KEY,
    TimeOfDay TIME NOT NULL,
    Hour INTEGER NOT NULL,
    Minute INTEGER NOT NULL,
    TimeSlot VARCHAR NOT NULL,
    AM_PM VARCHAR NOT NULL
);

CREATE TABLE DimCustomer (
    CustomerKey INTEGER PRIMARY KEY,
    CustomerID VARCHAR NOT NULL,
    CustomerSegment VARCHAR,
    Region VARCHAR,
    SignupDate DATE
);

CREATE TABLE DimProduct (
    ProductKey INTEGER PRIMARY KEY,
    ProductID VARCHAR NOT NULL,
    ProductName VARCHAR NOT NULL,
    Category VARCHAR NOT NULL,
    Brand VARCHAR NOT NULL,
    Supplier VARCHAR
);

CREATE TABLE DimChannel (
    ChannelKey INTEGER PRIMARY KEY,
    ChannelName VARCHAR NOT NULL,
    ChannelType VARCHAR NOT NULL
);

CREATE TABLE DimPromotion (
    PromotionKey INTEGER PRIMARY KEY,
    PromotionID VARCHAR NOT NULL,
    PromotionName VARCHAR NOT NULL,
    PromotionType VARCHAR NOT NULL,
    DiscountPercent DECIMAL(5,2)
);

-- Fact Table (DuckDB handles foreign keys differently)
CREATE TABLE FactProfitability (
    DateKey INTEGER NOT NULL,
    TimeKey INTEGER NOT NULL,
    CustomerKey INTEGER NOT NULL,
    ProductKey INTEGER NOT NULL,
    ChannelKey INTEGER NOT NULL,
    PromotionKey INTEGER NOT NULL,
    TicketNumber INTEGER NOT NULL,
    UnitsSold INTEGER NOT NULL,
    GrossRevenue DECIMAL(12,2) NOT NULL,
    ManufacturingAllowance DECIMAL(12,2) NOT NULL,
    MarketingPromotion DECIMAL(12,2) NOT NULL,
    SalesMarkdown DECIMAL(12,2) NOT NULL,
    NetRevenue DECIMAL(12,2) NOT NULL,
    ManufacturingCost DECIMAL(12,2) NOT NULL,
    StorageCost DECIMAL(12,2) NOT NULL,
    GrossProfit DECIMAL(12,2) NOT NULL,
    FreightCost DECIMAL(12,2) NOT NULL,
    NetProfit DECIMAL(12,2) NOT NULL
);

-- Create indexes
CREATE INDEX IX_FactProfitability_Date ON FactProfitability(DateKey);
CREATE INDEX IX_FactProfitability_Customer ON FactProfitability(CustomerKey);
CREATE INDEX IX_FactProfitability_Product ON FactProfitability(ProductKey);
CREATE INDEX IX_FactProfitability_Channel ON FactProfitability(ChannelKey);
CREATE INDEX IX_FactProfitability_Promotion ON FactProfitability(PromotionKey);

-- Use a regular VIEW instead of MATERIALIZED VIEW
CREATE VIEW MV_MonthlyChannelProfitability AS
SELECT 
    d.Year,
    d.Month,
    c.ChannelName,
    p.Category,
    SUM(f.UnitsSold) AS TotalUnits,
    SUM(f.GrossRevenue) AS TotalGrossRevenue,
    SUM(f.NetRevenue) AS TotalNetRevenue,
    SUM(f.NetProfit) AS TotalNetProfit,
    ROUND(SUM(f.NetProfit) / NULLIF(SUM(f.NetRevenue), 0) * 100, 2) AS NetMarginPercent
FROM FactProfitability f
JOIN DimDate d ON f.DateKey = d.DateKey
JOIN DimChannel c ON f.ChannelKey = c.ChannelKey
JOIN DimProduct p ON f.ProductKey = p.ProductKey
GROUP BY d.Year, d.Month, c.ChannelName, p.Category;

-- Insert test data
INSERT INTO DimDate VALUES 
(1, '2025-10-01', 'Wednesday', 10, 4, 2025, true),
(2, '2025-10-02', 'Thursday', 10, 4, 2025, true);

INSERT INTO DimTime VALUES 
(1, '14:30:00', 14, 30, 'Afternoon', 'PM'),
(2, '09:15:00', 9, 15, 'Morning', 'AM');

INSERT INTO DimCustomer VALUES 
(1, 'CUST001', 'Premium', 'North America', '2024-01-15'),
(2, 'CUST002', 'Standard', 'Europe', '2024-02-20');

INSERT INTO DimProduct VALUES 
(1, 'PROD001', 'Gaming Laptop', 'Electronics', 'Dell', 'Tech Supplier Inc'),
(2, 'PROD002', 'Wireless Mouse', 'Electronics', 'Logitech', 'Tech Supplier Inc');

INSERT INTO DimChannel VALUES 
(1, 'Web Store', 'Online'),
(2, 'Main Store', 'Physical');

INSERT INTO DimPromotion VALUES 
(1, 'PROMO001', 'Back to School Sale', 'Seasonal', 15.00),
(2, 'PROMO002', 'Black Friday', 'Limited Time', 25.00);

INSERT INTO FactProfitability VALUES 
(1, 1, 1, 1, 1, 1, 1001, 2, 2000.00, 100.00, 50.00, 0.00, 1850.00, 1200.00, 50.00, 600.00, 25.00, 575.00),
(2, 2, 2, 2, 2, 2, 1002, 1, 150.00, 0.00, 15.00, 0.00, 135.00, 80.00, 5.00, 50.00, 8.00, 42.00);

-- Verify everything works
SELECT '=== TABLE CREATION COMPLETE ===' as status;
SELECT 'DimDate:' as table_name, COUNT(*) as row_count FROM DimDate
UNION ALL
SELECT 'DimCustomer:', COUNT(*) FROM DimCustomer
UNION ALL
SELECT 'FactProfitability:', COUNT(*) FROM FactProfitability;

SELECT '=== SAMPLE DATA ===' as sample_data;
SELECT * FROM FactProfitability;

SELECT '=== VIEW TEST ===' as view_test;
SELECT * FROM MV_MonthlyChannelProfitability;