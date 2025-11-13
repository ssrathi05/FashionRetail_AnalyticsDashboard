-- ============================================================================
-- RETAIL STORE INVENTORY ANALYTICS - ANALYTICAL QUERIES
-- 15-20 SQL queries demonstrating advanced analytics capabilities
-- ============================================================================

-- ============================================================================
-- QUERY 1: Top-Selling Product Categories by Region
-- ============================================================================
-- Business Question: Which product categories perform best in each region?
SELECT 
    s.region,
    p.category,
    SUM(i.units_sold) as total_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    COUNT(DISTINCT i.product_id) as unique_products,
    RANK() OVER (PARTITION BY s.region ORDER BY SUM(i.units_sold) DESC) as category_rank
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
GROUP BY s.region, p.category
ORDER BY s.region, total_units_sold DESC;

-- ============================================================================
-- QUERY 2: Inventory Turnover Rate per Store
-- ============================================================================
-- Business Question: How efficiently is each store managing inventory?
-- Inventory Turnover = Cost of Goods Sold / Average Inventory
SELECT 
    s.store_id,
    s.store_name,
    s.region,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as cost_of_goods_sold,
    AVG(i.inventory_level * p.price) as avg_inventory_value,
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
GROUP BY s.store_id, s.store_name, s.region
ORDER BY inventory_turnover_rate DESC;

-- ============================================================================
-- QUERY 3: Daily Sell-Through Rate
-- ============================================================================
-- Business Question: What percentage of inventory is sold each day?
-- Sell-Through Rate = Units Sold / (Starting Inventory + Units Sold)
SELECT 
    i.date,
    s.region,
    p.category,
    SUM(i.units_sold) as total_units_sold,
    SUM(i.inventory_level + i.units_sold) as starting_inventory,
    CASE 
        WHEN SUM(i.inventory_level + i.units_sold) > 0
        THEN ROUND(100.0 * SUM(i.units_sold) / SUM(i.inventory_level + i.units_sold), 2)
        ELSE 0
    END as sell_through_rate_pct
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
GROUP BY i.date, s.region, p.category
HAVING SUM(i.inventory_level + i.units_sold) > 0
ORDER BY i.date DESC, sell_through_rate_pct DESC
LIMIT 100;

-- ============================================================================
-- QUERY 4: Stockout Analysis (Days with Zero Inventory)
-- ============================================================================
-- Business Question: Which products and stores experience stockouts most frequently?
SELECT 
    s.store_id,
    s.store_name,
    s.region,
    p.product_id,
    p.product_name,
    p.category,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_days,
    COUNT(*) as total_days,
    ROUND(100.0 * COUNT(*) FILTER (WHERE i.inventory_level = 0) / COUNT(*), 2) as stockout_rate_pct,
    SUM(i.units_sold) FILTER (WHERE i.inventory_level = 0) as lost_sales_units
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
GROUP BY s.store_id, s.store_name, s.region, p.product_id, p.product_name, p.category
HAVING COUNT(*) FILTER (WHERE i.inventory_level = 0) > 0
ORDER BY stockout_days DESC, stockout_rate_pct DESC
LIMIT 50;

-- ============================================================================
-- QUERY 5: Price Elasticity - Correlation between Discount and Units Sold
-- ============================================================================
-- Business Question: How does discount percentage affect sales volume?
SELECT 
    p.category,
    CASE 
        WHEN i.discount = 0 THEN 'No Discount'
        WHEN i.discount BETWEEN 1 AND 10 THEN 'Low Discount (1-10%)'
        WHEN i.discount BETWEEN 11 AND 20 THEN 'Medium Discount (11-20%)'
        WHEN i.discount > 20 THEN 'High Discount (>20%)'
    END as discount_tier,
    COUNT(*) as transaction_count,
    AVG(i.discount) as avg_discount_pct,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.category, discount_tier
ORDER BY p.category, avg_discount_pct;

-- ============================================================================
-- QUERY 6: Seasonality Patterns per Category
-- ============================================================================
-- Business Question: How do sales vary by season for each product category?
SELECT 
    p.category,
    p.seasonality,
    COUNT(DISTINCT i.date) as days_in_season,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_daily_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_daily_revenue,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY i.units_sold) as median_units_sold
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.category, p.seasonality
ORDER BY p.category, 
    CASE p.seasonality
        WHEN 'Spring' THEN 1
        WHEN 'Summer' THEN 2
        WHEN 'Autumn' THEN 3
        WHEN 'Winter' THEN 4
    END;

-- ============================================================================
-- QUERY 7: 7-Day Moving Average of Units Sold (Window Function)
-- ============================================================================
-- Business Question: What is the trend in daily sales over time?
SELECT 
    i.date,
    s.store_id,
    p.category,
    SUM(i.units_sold) as daily_units_sold,
    AVG(SUM(i.units_sold)) OVER (
        PARTITION BY s.store_id, p.category 
        ORDER BY i.date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as moving_avg_7day,
    SUM(SUM(i.units_sold)) OVER (
        PARTITION BY s.store_id, p.category 
        ORDER BY i.date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as moving_sum_7day
FROM inventory_daily i
JOIN stores s ON i.store_id = s.store_id
JOIN products p ON i.product_id = p.product_id
WHERE i.date >= (SELECT MAX(date) - INTERVAL '30 days' FROM inventory_daily)
GROUP BY i.date, s.store_id, p.category
ORDER BY i.date DESC, s.store_id, p.category
LIMIT 200;

-- ============================================================================
-- QUERY 8: Year-over-Year (YOY) Revenue Growth
-- ============================================================================
-- Business Question: How does this year's performance compare to last year?
WITH yearly_revenue AS (
    SELECT 
        c.year,
        s.region,
        p.category,
        SUM(i.units_sold * p.price * (1 - i.discount/100)) as revenue
    FROM inventory_daily i
    JOIN calendar c ON i.date = c.date
    JOIN stores s ON i.store_id = s.store_id
    JOIN products p ON i.product_id = p.product_id
    GROUP BY c.year, s.region, p.category
)
SELECT 
    curr.region,
    curr.category,
    curr.year as current_year,
    curr.revenue as current_revenue,
    prev.year as previous_year,
    prev.revenue as previous_revenue,
    curr.revenue - prev.revenue as revenue_change,
    CASE 
        WHEN prev.revenue > 0 
        THEN ROUND(100.0 * (curr.revenue - prev.revenue) / prev.revenue, 2)
        ELSE NULL
    END as yoy_growth_pct
FROM yearly_revenue curr
LEFT JOIN yearly_revenue prev 
    ON curr.region = prev.region 
    AND curr.category = prev.category 
    AND curr.year = prev.year + 1
WHERE prev.revenue IS NOT NULL
ORDER BY yoy_growth_pct DESC NULLS LAST;

-- ============================================================================
-- QUERY 9: Top Brands with Highest ROI
-- ============================================================================
-- Business Question: Which brands generate the best return on investment?
-- ROI = (Revenue - Cost) / Cost * 100
SELECT 
    p.brand,
    p.category,
    COUNT(DISTINCT i.product_id) as product_count,
    SUM(i.units_sold) as total_units_sold,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    SUM(i.units_sold * p.price * 0.6) as estimated_cost, -- Assuming 60% cost of goods
    SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6) as profit,
    CASE 
        WHEN SUM(i.units_sold * p.price * 0.6) > 0
        THEN ROUND(100.0 * (SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6)) / SUM(i.units_sold * p.price * 0.6), 2)
        ELSE 0
    END as roi_pct
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.brand, p.category
HAVING SUM(i.units_sold * p.price * 0.6) > 0
ORDER BY roi_pct DESC
LIMIT 20;

-- ============================================================================
-- QUERY 10: Most Overstocked Products (Slow-Moving Inventory)
-- ============================================================================
-- Business Question: Which products have high inventory but low sales?
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    s.region,
    AVG(i.inventory_level) as avg_inventory_level,
    AVG(i.units_sold) as avg_daily_units_sold,
    SUM(i.units_sold) as total_units_sold,
    COUNT(*) as days_tracked,
    CASE 
        WHEN AVG(i.units_sold) > 0
        THEN ROUND(AVG(i.inventory_level) / AVG(i.units_sold), 2)
        ELSE NULL
    END as days_of_inventory,
    AVG(i.inventory_level * p.price) as avg_inventory_value
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
JOIN stores s ON i.store_id = s.store_id
GROUP BY p.product_id, p.product_name, p.category, s.region
HAVING AVG(i.inventory_level) > 100 AND AVG(i.units_sold) < 10
ORDER BY days_of_inventory DESC NULLS LAST, avg_inventory_value DESC
LIMIT 50;

-- ============================================================================
-- QUERY 11: Understocked Products (High Demand, Low Supply)
-- ============================================================================
-- Business Question: Which products have high sales but frequently run out?
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    s.region,
    AVG(i.units_sold) as avg_daily_units_sold,
    AVG(i.inventory_level) as avg_inventory_level,
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_days,
    COUNT(*) as total_days,
    ROUND(100.0 * COUNT(*) FILTER (WHERE i.inventory_level = 0) / COUNT(*), 2) as stockout_rate_pct,
    SUM(i.units_sold) FILTER (WHERE i.inventory_level = 0) as lost_sales_due_to_stockout
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
JOIN stores s ON i.store_id = s.store_id
GROUP BY p.product_id, p.product_name, p.category, s.region
HAVING AVG(i.units_sold) > 50 AND COUNT(*) FILTER (WHERE i.inventory_level = 0) > 5
ORDER BY lost_sales_due_to_stockout DESC, stockout_rate_pct DESC
LIMIT 50;

-- ============================================================================
-- QUERY 12: Weather Impact on Sales
-- ============================================================================
-- Business Question: How does weather condition affect sales performance?
SELECT 
    i.weather_condition,
    p.category,
    COUNT(*) as transaction_count,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY i.units_sold) as median_units_sold
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
WHERE i.weather_condition IS NOT NULL
GROUP BY i.weather_condition, p.category
ORDER BY i.weather_condition, total_revenue DESC;

-- ============================================================================
-- QUERY 13: Weekend vs Weekday Performance
-- ============================================================================
-- Business Question: Do sales differ significantly between weekends and weekdays?
SELECT 
    c.is_weekend,
    CASE WHEN c.is_weekend THEN 'Weekend' ELSE 'Weekday' END as day_type,
    p.category,
    COUNT(DISTINCT i.date) as days_count,
    AVG(i.units_sold) as avg_units_sold,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY i.units_sold) as median_units_sold
FROM inventory_daily i
JOIN calendar c ON i.date = c.date
JOIN products p ON i.product_id = p.product_id
GROUP BY c.is_weekend, p.category
ORDER BY p.category, c.is_weekend;

-- ============================================================================
-- QUERY 14: Ranking Stores by Profitability using RANK()
-- ============================================================================
-- Business Question: Which stores are most profitable?
WITH store_metrics AS (
    SELECT 
        s.store_id,
        s.store_name,
        s.region,
        SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
        SUM(i.units_sold * p.price * 0.6) as estimated_cost,
        SUM(i.units_sold * p.price * (1 - i.discount/100)) - SUM(i.units_sold * p.price * 0.6) as profit,
        COUNT(DISTINCT i.product_id) as unique_products,
        COUNT(DISTINCT i.date) as days_active
    FROM inventory_daily i
    JOIN stores s ON i.store_id = s.store_id
    JOIN products p ON i.product_id = p.product_id
    GROUP BY s.store_id, s.store_name, s.region
)
SELECT 
    store_id,
    store_name,
    region,
    total_revenue,
    estimated_cost,
    profit,
    unique_products,
    days_active,
    RANK() OVER (ORDER BY profit DESC) as profit_rank,
    RANK() OVER (PARTITION BY region ORDER BY profit DESC) as regional_profit_rank,
    ROUND(100.0 * profit / NULLIF(total_revenue, 0), 2) as profit_margin_pct
FROM store_metrics
ORDER BY profit DESC;

-- ============================================================================
-- QUERY 15: Clustering-Ready Summary Table by Product
-- ============================================================================
-- Business Question: Create aggregated features for machine learning clustering
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    p.seasonality,
    -- Sales metrics
    COUNT(*) as total_transactions,
    SUM(i.units_sold) as total_units_sold,
    AVG(i.units_sold) as avg_units_sold,
    STDDEV(i.units_sold) as stddev_units_sold,
    MIN(i.units_sold) as min_units_sold,
    MAX(i.units_sold) as max_units_sold,
    -- Revenue metrics
    SUM(i.units_sold * p.price * (1 - i.discount/100)) as total_revenue,
    AVG(i.units_sold * p.price * (1 - i.discount/100)) as avg_revenue,
    -- Inventory metrics
    AVG(i.inventory_level) as avg_inventory_level,
    STDDEV(i.inventory_level) as stddev_inventory_level,
    -- Discount metrics
    AVG(i.discount) as avg_discount_pct,
    COUNT(*) FILTER (WHERE i.discount > 0) as discounted_transactions,
    -- Stockout metrics
    COUNT(*) FILTER (WHERE i.inventory_level = 0) as stockout_count,
    ROUND(100.0 * COUNT(*) FILTER (WHERE i.inventory_level = 0) / COUNT(*), 2) as stockout_rate_pct,
    -- Store coverage
    COUNT(DISTINCT i.store_id) as store_count,
    -- Date range
    MIN(i.date) as first_sale_date,
    MAX(i.date) as last_sale_date,
    MAX(i.date) - MIN(i.date) as days_active
FROM inventory_daily i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.brand, p.seasonality
ORDER BY total_revenue DESC;

-- ============================================================================
-- QUERY 16: Predict Next Week's Inventory with SQL Window Features
-- ============================================================================
-- Business Question: Forecast inventory needs for next week using historical patterns
WITH recent_sales AS (
    SELECT 
        i.store_id,
        i.product_id,
        i.date,
        i.units_sold,
        i.inventory_level,
        AVG(i.units_sold) OVER (
            PARTITION BY i.store_id, i.product_id 
            ORDER BY i.date 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) as avg_units_sold_7day,
        AVG(i.units_sold) OVER (
            PARTITION BY i.store_id, i.product_id 
            ORDER BY i.date 
            ROWS BETWEEN 13 PRECEDING AND CURRENT ROW
        ) as avg_units_sold_14day,
        LAG(i.units_sold, 7) OVER (
            PARTITION BY i.store_id, i.product_id 
            ORDER BY i.date
        ) as units_sold_same_day_last_week
    FROM inventory_daily i
    WHERE i.date >= (SELECT MAX(date) - INTERVAL '30 days' FROM inventory_daily)
)
SELECT 
    rs.store_id,
    rs.product_id,
    p.product_name,
    p.category,
    rs.date,
    rs.units_sold as actual_units_sold,
    rs.inventory_level as current_inventory,
    rs.avg_units_sold_7day as forecast_7day_avg,
    rs.avg_units_sold_14day as forecast_14day_avg,
    COALESCE(rs.units_sold_same_day_last_week, rs.avg_units_sold_7day) as forecast_same_day_last_week,
    -- Recommended inventory level (7 days of forecasted sales)
    (rs.avg_units_sold_7day * 7)::INTEGER as recommended_inventory_7day,
    -- Safety stock (20% buffer)
    ((rs.avg_units_sold_7day * 7) * 1.2)::INTEGER as recommended_inventory_with_buffer
FROM recent_sales rs
JOIN products p ON rs.product_id = p.product_id
WHERE rs.date >= (SELECT MAX(date) - INTERVAL '7 days' FROM inventory_daily)
ORDER BY rs.store_id, rs.product_id, rs.date DESC;

-- ============================================================================
-- QUERY 17: Detect Anomalies in Sales using Z-Score
-- ============================================================================
-- Business Question: Identify unusual sales patterns that may indicate issues
WITH sales_stats AS (
    SELECT 
        i.store_id,
        i.product_id,
        AVG(i.units_sold) as mean_units_sold,
        STDDEV(i.units_sold) as stddev_units_sold,
        COUNT(*) as observation_count
    FROM inventory_daily i
    GROUP BY i.store_id, i.product_id
    HAVING COUNT(*) >= 10 AND STDDEV(i.units_sold) > 0
),
anomaly_detection AS (
    SELECT 
        i.date,
        i.store_id,
        i.product_id,
        p.product_name,
        p.category,
        i.units_sold,
        ss.mean_units_sold,
        ss.stddev_units_sold,
        (i.units_sold - ss.mean_units_sold) / ss.stddev_units_sold as z_score,
        CASE 
            WHEN ABS((i.units_sold - ss.mean_units_sold) / ss.stddev_units_sold) > 3 THEN 'Extreme Anomaly'
            WHEN ABS((i.units_sold - ss.mean_units_sold) / ss.stddev_units_sold) > 2 THEN 'Moderate Anomaly'
            ELSE 'Normal'
        END as anomaly_type
    FROM inventory_daily i
    JOIN sales_stats ss ON i.store_id = ss.store_id AND i.product_id = ss.product_id
    JOIN products p ON i.product_id = p.product_id
)
SELECT 
    date,
    store_id,
    product_id,
    product_name,
    category,
    units_sold,
    mean_units_sold::INTEGER,
    stddev_units_sold::NUMERIC(10,2),
    ROUND(z_score, 2) as z_score,
    anomaly_type
FROM anomaly_detection
WHERE ABS(z_score) > 2
ORDER BY ABS(z_score) DESC
LIMIT 100;

-- ============================================================================
-- END OF ANALYTICAL QUERIES
-- ============================================================================

