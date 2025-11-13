-- ============================================================================
-- RETAIL STORE INVENTORY ANALYTICS - MATERIALIZED VIEWS
-- Pre-computed views for improved query performance on large datasets
-- ============================================================================

-- ============================================================================
-- MATERIALIZED VIEW 1: fast_product_stats
-- ============================================================================
-- Pre-aggregated product statistics for fast lookups
CREATE MATERIALIZED VIEW IF NOT EXISTS fast_product_stats AS
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    p.seasonality,
    COUNT(*) as total_transactions,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    STDDEV(i.units_sold) as stddev_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    AVG(i.inventory_level) as avg_inventory_level,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_count,
    ROUND(100.0 * COUNT(*) FILTER (WHERE i.inventory_level = 0) / COUNT(*), 2) as stockout_rate_pct,
    AVG(i.discount) as avg_discount_pct,
    COUNT(DISTINCT i.store_id) as store_count,
    COUNT(DISTINCT i.date) as days_active,
    MIN(i.date) as first_sale_date,
    MAX(i.date) as last_sale_date
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.brand, p.seasonality;

-- Create index on materialized view
CREATE UNIQUE INDEX IF NOT EXISTS idx_fast_product_stats_product_id 
    ON fast_product_stats(product_id);
CREATE INDEX IF NOT EXISTS idx_fast_product_stats_category 
    ON fast_product_stats(category);
CREATE INDEX IF NOT EXISTS idx_fast_product_stats_revenue 
    ON fast_product_stats(total_revenue DESC);

COMMENT ON MATERIALIZED VIEW fast_product_stats IS 
    'Pre-aggregated product statistics for fast analytical queries';

-- ============================================================================
-- MATERIALIZED VIEW 2: region_sales_heatmap
-- ============================================================================
-- Regional sales heatmap data for visualization
CREATE MATERIALIZED VIEW IF NOT EXISTS region_sales_heatmap AS
SELECT 
    s.region,
    p.category,
    c.year,
    c.quarter,
    c.month,
    COUNT(*) as transaction_count,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    COUNT(DISTINCT i.store_id) as store_count,
    COUNT(DISTINCT i.product_id) as product_count,
    AVG(i.discount) as avg_discount_pct
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
JOIN calendar c ON i.date = c.date
GROUP BY s.region, p.category, c.year, c.quarter, c.month;

-- Create indexes on materialized view
CREATE INDEX IF NOT EXISTS idx_region_sales_heatmap_region_category 
    ON region_sales_heatmap(region, category);
CREATE INDEX IF NOT EXISTS idx_region_sales_heatmap_date 
    ON region_sales_heatmap(year, quarter, month);
CREATE INDEX IF NOT EXISTS idx_region_sales_heatmap_revenue 
    ON region_sales_heatmap(total_revenue DESC);

COMMENT ON MATERIALIZED VIEW region_sales_heatmap IS 
    'Regional sales data aggregated by category and time period for heatmap visualizations';

-- ============================================================================
-- MATERIALIZED VIEW 3: stockout_risk_products
-- ============================================================================
-- Products at risk of stockout based on historical patterns
CREATE MATERIALIZED VIEW IF NOT EXISTS stockout_risk_products AS
WITH product_store_stats AS (
    SELECT 
        i.store_id,
        i.product_id,
        AVG(i.units_sold) as avg_daily_units_sold,
        STDDEV(i.units_sold) as stddev_daily_units_sold,
        AVG(i.inventory_level) as avg_inventory_level,
        COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_days,
        COUNT(*) as total_days,
        ROUND(100.0 * COUNT(*) FILTER (WHERE i.inventory_level = 0) / COUNT(*), 2) as stockout_rate_pct,
        -- Calculate days of inventory based on average sales
        CASE 
            WHEN AVG(i.units_sold) > 0
            THEN ROUND(AVG(i.inventory_level) / AVG(i.units_sold), 2)
            ELSE NULL
        END as days_of_inventory,
        -- Calculate reorder point (safety stock + average lead time demand)
        CASE 
            WHEN AVG(i.units_sold) > 0 AND STDDEV(i.units_sold) > 0
            THEN (AVG(i.units_sold) * 7) + (1.65 * STDDEV(i.units_sold) * SQRT(7)) -- 7-day lead time, 95% service level
            ELSE NULL
        END as recommended_reorder_point
    FROM inventory_daily i
    GROUP BY i.store_id, i.product_id
    HAVING COUNT(*) >= 10
)
SELECT 
    ps.store_id,
    s.store_name,
    s.region,
    ps.product_id,
    p.product_name,
    p.category,
    ps.avg_daily_units_sold,
    ps.stddev_daily_units_sold,
    ps.avg_inventory_level,
    ps.stockout_days,
    ps.total_days,
    ps.stockout_rate_pct,
    ps.days_of_inventory,
    ps.recommended_reorder_point,
    -- Risk classification
    CASE 
        WHEN ps.days_of_inventory IS NULL THEN 'Unknown'
        WHEN ps.days_of_inventory < 3 THEN 'Critical Risk'
        WHEN ps.days_of_inventory < 7 THEN 'High Risk'
        WHEN ps.days_of_inventory < 14 THEN 'Medium Risk'
        WHEN ps.days_of_inventory < 30 THEN 'Low Risk'
        ELSE 'Overstocked'
    END as risk_level,
    -- Current inventory vs recommended reorder point
    CASE 
        WHEN ps.recommended_reorder_point IS NOT NULL 
        THEN ps.avg_inventory_level - ps.recommended_reorder_point
        ELSE NULL
    END as inventory_vs_reorder_point
FROM product_store_stats ps
JOIN stores s ON ps.store_id = s.store_id
JOIN products p ON ps.product_id = p.product_id;

-- Create indexes on materialized view
CREATE INDEX IF NOT EXISTS idx_stockout_risk_store_product 
    ON stockout_risk_products(store_id, product_id);
CREATE INDEX IF NOT EXISTS idx_stockout_risk_category 
    ON stockout_risk_products(category);
CREATE INDEX IF NOT EXISTS idx_stockout_risk_level 
    ON stockout_risk_products(risk_level);
CREATE INDEX IF NOT EXISTS idx_stockout_risk_rate 
    ON stockout_risk_products(stockout_rate_pct DESC);

COMMENT ON MATERIALIZED VIEW stockout_risk_products IS 
    'Products at risk of stockout with recommended reorder points and risk classifications';

-- ============================================================================
-- REFRESH COMMANDS
-- ============================================================================

-- Refresh all materialized views
-- Note: Run these commands after data updates to keep materialized views current

-- Refresh fast_product_stats
-- REFRESH MATERIALIZED VIEW CONCURRENTLY fast_product_stats;

-- Refresh region_sales_heatmap
-- REFRESH MATERIALIZED VIEW CONCURRENTLY region_sales_heatmap;

-- Refresh stockout_risk_products
-- REFRESH MATERIALIZED VIEW CONCURRENTLY stockout_risk_products;

-- ============================================================================
-- INITIAL POPULATION
-- ============================================================================

-- Populate materialized views after initial data load
REFRESH MATERIALIZED VIEW fast_product_stats;
REFRESH MATERIALIZED VIEW region_sales_heatmap;
REFRESH MATERIALIZED VIEW stockout_risk_products;

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

-- Example 1: Get top products by revenue (fast lookup)
-- SELECT * FROM fast_product_stats ORDER BY total_revenue DESC LIMIT 20;

-- Example 2: Regional heatmap data for Q1 2022
-- SELECT * FROM region_sales_heatmap 
-- WHERE year = 2022 AND quarter = 1 
-- ORDER BY total_revenue DESC;

-- Example 3: Find products at critical stockout risk
-- SELECT * FROM stockout_risk_products 
-- WHERE risk_level = 'Critical Risk' 
-- ORDER BY stockout_rate_pct DESC;

-- Example 4: Products needing reorder
-- SELECT * FROM stockout_risk_products 
-- WHERE inventory_vs_reorder_point < 0 
-- ORDER BY inventory_vs_reorder_point ASC;

