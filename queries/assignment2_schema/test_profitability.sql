-- Test 1: Basic table verification
SELECT '=== TABLE VERIFICATION ===' as test;
SELECT 'DimDate:' as table_name, COUNT(*) as row_count FROM DimDate
UNION ALL SELECT 'DimCustomer:', COUNT(*) FROM DimCustomer
UNION ALL SELECT 'DimProduct:', COUNT(*) FROM DimProduct
UNION ALL SELECT 'FactProfitability:', COUNT(*) FROM FactProfitability;

-- Test 2: Sample data preview
SELECT '=== SAMPLE DATA ===' as test;
SELECT * FROM FactProfitability LIMIT 5;

-- Test 3: Basic profitability analysis
SELECT '=== PROFITABILITY BY CHANNEL ===' as test;
SELECT 
    c.ChannelName,
    COUNT(*) as total_transactions,
    SUM(f.NetProfit) as total_profit,
    ROUND(AVG(f.NetProfit), 2) as avg_profit_per_transaction
FROM FactProfitability f
JOIN DimChannel c ON f.ChannelKey = c.ChannelKey
GROUP BY c.ChannelName
ORDER BY total_profit DESC;

-- Test 4: Product category performance
SELECT '=== PRODUCT CATEGORY PERFORMANCE ===' as test;
SELECT 
    p.Category,
    SUM(f.UnitsSold) as total_units,
    SUM(f.GrossRevenue) as total_revenue,
    SUM(f.NetProfit) as total_profit,
    ROUND(SUM(f.NetProfit) / SUM(f.GrossRevenue) * 100, 2) as profit_margin_percent
FROM FactProfitability f
JOIN DimProduct p ON f.ProductKey = p.ProductKey
GROUP BY p.Category
ORDER BY total_profit DESC;

-- Test 5: Customer segment analysis
SELECT '=== CUSTOMER SEGMENT ANALYSIS ===' as test;
SELECT 
    c.CustomerSegment,
    COUNT(DISTINCT f.CustomerKey) as unique_customers,
    SUM(f.NetProfit) as total_profit,
    ROUND(SUM(f.NetProfit) / COUNT(DISTINCT f.CustomerKey), 2) as profit_per_customer
FROM FactProfitability f
JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
GROUP BY c.CustomerSegment
ORDER BY total_profit DESC;

-- Test 6: Promotion effectiveness
SELECT '=== PROMOTION EFFECTIVENESS ===' as test;
SELECT 
    p.PromotionName,
    p.DiscountPercent,
    COUNT(*) as transactions_count,
    SUM(f.NetProfit) as total_profit,
    ROUND(AVG(f.NetProfit), 2) as avg_profit_per_transaction
FROM FactProfitability f
JOIN DimPromotion p ON f.PromotionKey = p.PromotionKey
GROUP BY p.PromotionName, p.DiscountPercent
ORDER BY total_profit DESC;