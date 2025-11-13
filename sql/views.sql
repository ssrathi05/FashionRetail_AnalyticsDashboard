-- ============================================================================
-- RETAIL STORE INVENTORY ANALYTICS - VIEWS
-- Reusable views for common analytical queries
-- ============================================================================

-- ============================================================================
-- VIEW 1: product_performance
-- ============================================================================
-- Aggregated product performance metrics
CREATE OR REPLACE VIEW product_performance AS
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    p.seasonality,
    COUNT(*) as total_transactions,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    AVG(i.inventory_level) as avg_inventory_level,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_days,
    ROUND(100.0 * COUNT(*) FILTER (WHERE i.inventory_level = 0) / COUNT(*), 2) as stockout_rate_pct,
    AVG(i.discount) as avg_discount_pct,
    MIN(i.date) as first_sale_date,
    MAX(i.date) as last_sale_date
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.brand, p.seasonality;

COMMENT ON VIEW product_performance IS 'Aggregated product performance metrics including sales, revenue, and stockout rates';

-- ============================================================================
-- VIEW 2: store_performance
-- ============================================================================
-- Aggregated store performance metrics
CREATE OR REPLACE VIEW store_performance AS
SELECT 
    s.store_id,
    s.store_name,
    s.region,
    s.city,
    COUNT(DISTINCT i.product_id) as unique_products,
    COUNT(DISTINCT i.date) as days_active,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_daily_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_daily_revenue,
    SUM(i.units_sold * p.price * 0.6) as estimated_cost,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6) as total_profit,
    ROUND(100.0 * (SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6)) / 
        NULLIF(SUM(i.units_sold * p.price * (1 - i.discount/100)), 0), 2) as profit_margin_pct,
    AVG(i.inventory_level * p.price) as avg_inventory_value,
    CASE 
        WHEN AVG(i.inventory_level * p.price) > 0 
        THEN SUM(i.units_sold * p.price * (1 - i.discount/100)) / AVG(i.inventory_level * p.price)
        ELSE 0 
    END as inventory_turnover_rate
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
GROUP BY s.store_id, s.store_name, s.region, s.city;

COMMENT ON VIEW store_performance IS 'Aggregated store performance metrics including revenue, profit, and inventory turnover';

-- ============================================================================
-- VIEW 3: daily_sales_summary
-- ============================================================================
-- Daily aggregated sales summary
CREATE OR REPLACE VIEW daily_sales_summary AS
SELECT 
    i.date,
    c.day_of_week,
    c.month,
    c.quarter,
    c.year,
    c.is_weekend,
    c.is_holiday,
    COUNT(DISTINCT i.store_id) as active_stores,
    COUNT(DISTINCT i.product_id) as active_products,
    COUNT(*) as total_transactions,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    SUM(i.inventory_level * p.price) as total_inventory_value,
    AVG(i.discount) as avg_discount_pct,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_occurrences
FROM inventory_daily i
JOIN calendar c ON i.date = c.date
JOIN products p ON i.product_id = p.product_id
GROUP BY i.date, c.day_of_week, c.month, c.quarter, c.year, c.is_weekend, c.is_holiday;

COMMENT ON VIEW daily_sales_summary IS 'Daily aggregated sales metrics with calendar attributes';

-- ============================================================================
-- VIEW 4: category_trends
-- ============================================================================
-- Category-level trends over time
CREATE OR REPLACE VIEW category_trends AS
SELECT 
    c.year,
    c.quarter,
    c.month,
    p.category,
    COUNT(DISTINCT i.date) as days_in_period,
    COUNT(DISTINCT i.store_id) as stores_selling,
    COUNT(DISTINCT i.product_id) as unique_products,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY i.units_sold) as median_units_sold,
    AVG(i.discount) as avg_discount_pct,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_count
FROM inventory_daily i
JOIN calendar c ON i.date = c.date
JOIN products p ON i.product_id = p.product_id
GROUP BY c.year, c.quarter, c.month, p.category;

COMMENT ON VIEW category_trends IS 'Category-level sales trends aggregated by time periods';

-- ============================================================================
-- VIEW 5: inventory_turnover
-- ============================================================================
-- Inventory turnover metrics by store and product
CREATE OR REPLACE VIEW inventory_turnover AS
SELECT 
    s.store_id,
    s.store_name,
    s.region,
    p.product_id,
    p.product_name,
    p.category,
    COUNT(*) as days_tracked,
    AVG(i.inventory_level) as avg_inventory_level,
    AVG(i.units_sold) as avg_daily_units_sold,
    SUM(i.units_sold) as total_units_sold,
    CASE 
        WHEN AVG(i.units_sold) > 0
        THEN ROUND(AVG(i.inventory_level) / AVG(i.units_sold), 2)
        ELSE NULL
    END as days_of_inventory,
    AVG(i.inventory_level * p.price) as avg_inventory_value,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    CASE 
        WHEN AVG(i.inventory_level * p.price) > 0 
        THEN SUM(i.units_sold * p.price * (1 - i.discount/100)) / AVG(i.inventory_level * p.price)
        ELSE 0 
    END as inventory_turnover_rate,
    ROUND(365.0 / NULLIF(
        CASE 
            WHEN AVG(i.inventory_level * p.price) > 0 
            THEN SUM(i.units_sold * p.price * (1 - i.discount/100)) / AVG(i.inventory_level * p.price)
            ELSE 0 
        END, 0
    ), 2) as days_inventory_on_hand
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
GROUP BY s.store_id, s.store_name, s.region, p.product_id, p.product_name, p.category;

COMMENT ON VIEW inventory_turnover IS 'Inventory turnover metrics showing how efficiently inventory is managed';

-- ============================================================================
-- VIEW 6: regional_performance
-- ============================================================================
-- Regional performance comparison
CREATE OR REPLACE VIEW regional_performance AS
SELECT 
    s.region,
    COUNT(DISTINCT s.store_id) as store_count,
    COUNT(DISTINCT i.product_id) as unique_products,
    COUNT(DISTINCT i.date) as days_active,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    SUM(i.units_sold * p.price * 0.6) as estimated_cost,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6) as total_profit,
    ROUND(100.0 * (SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6)) / 
        NULLIF(SUM(i.units_sold * p.price * (1 - i.discount/100)), 0), 2) as profit_margin_pct,
    AVG(i.discount) as avg_discount_pct,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as total_stockouts
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
GROUP BY s.region;

COMMENT ON VIEW regional_performance IS 'Aggregated performance metrics by geographic region';

-- ============================================================================
-- VIEW 7: seasonal_analysis
-- ============================================================================
-- Seasonal sales patterns
CREATE OR REPLACE VIEW seasonal_analysis AS
SELECT 
    p.seasonality,
    p.category,
    COUNT(DISTINCT i.date) as days_in_season,
    COUNT(DISTINCT i.store_id) as stores_active,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_daily_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_daily_revenue,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY i.units_sold) as q1_units_sold,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY i.units_sold) as median_units_sold,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY i.units_sold) as q3_units_sold,
    AVG(i.discount) as avg_discount_pct
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.seasonality, p.category
ORDER BY p.category, 
    CASE p.seasonality
        WHEN 'Spring' THEN 1
        WHEN 'Summer' THEN 2
        WHEN 'Autumn' THEN 3
        WHEN 'Winter' THEN 4
    END;

COMMENT ON VIEW seasonal_analysis IS 'Seasonal sales patterns by category';

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

-- Example 1: Get top 10 products by revenue
-- SELECT * FROM product_performance ORDER BY total_revenue DESC LIMIT 10;

-- Example 2: Compare store performance
-- SELECT * FROM store_performance ORDER BY total_profit DESC;

-- Example 3: Daily sales trend
-- SELECT * FROM daily_sales_summary ORDER BY date DESC LIMIT 30;

-- Example 4: Category trends by quarter
-- SELECT * FROM category_trends WHERE year = 2022 ORDER BY quarter, category;

-- Example 5: Slow-moving inventory
-- SELECT * FROM inventory_turnover WHERE days_of_inventory > 30 ORDER BY days_of_inventory DESC;

