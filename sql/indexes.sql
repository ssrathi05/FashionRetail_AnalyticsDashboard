-- ============================================================================
-- RETAIL STORE INVENTORY ANALYTICS - INDEX STRATEGY
-- Performance optimization indexes for analytical queries
-- ============================================================================

-- Note: Some indexes are already created in create_tables.sql
-- This file contains additional indexes for specific query patterns

-- ============================================================================
-- PRIMARY KEY INDEXES (Auto-created, listed for reference)
-- ============================================================================
-- products.product_id (PK)
-- stores.store_id (PK)
-- calendar.date (PK)
-- inventory_daily.id (PK)

-- ============================================================================
-- FOREIGN KEY INDEXES
-- ============================================================================
-- These are often auto-created, but explicitly defined for clarity

-- Index on inventory_daily.store_id (FK to stores)
CREATE INDEX IF NOT EXISTS idx_inventory_store_fk ON inventory_daily(store_id);

-- Index on inventory_daily.product_id (FK to products)
CREATE INDEX IF NOT EXISTS idx_inventory_product_fk ON inventory_daily(product_id);

-- Index on inventory_daily.date (FK to calendar)
CREATE INDEX IF NOT EXISTS idx_inventory_date_fk ON inventory_daily(date);

-- ============================================================================
-- COMPOSITE INDEXES FOR COMMON QUERY PATTERNS
-- ============================================================================

-- Store + Date queries (already in create_tables.sql, but ensuring it exists)
CREATE INDEX IF NOT EXISTS idx_inventory_store_date ON inventory_daily(store_id, date);

-- Product + Date queries (already in create_tables.sql)
CREATE INDEX IF NOT EXISTS idx_inventory_product_date ON inventory_daily(product_id, date);

-- Store + Product queries
CREATE INDEX IF NOT EXISTS idx_inventory_store_product ON inventory_daily(store_id, product_id);

-- Date + Category queries (via join)
CREATE INDEX IF NOT EXISTS idx_inventory_date_category ON inventory_daily(date, product_id);

-- ============================================================================
-- FILTERING INDEXES
-- ============================================================================

-- Index for stockout analysis (inventory_level = 0)
CREATE INDEX IF NOT EXISTS idx_inventory_stockout 
    ON inventory_daily(store_id, product_id, date) 
    WHERE inventory_level = 0;

-- Index for high-discount transactions
CREATE INDEX IF NOT EXISTS idx_inventory_high_discount 
    ON inventory_daily(product_id, date) 
    WHERE discount > 20;

-- Index for active products (units_sold > 0)
CREATE INDEX IF NOT EXISTS idx_inventory_active_sales 
    ON inventory_daily(store_id, date) 
    WHERE units_sold > 0;

-- ============================================================================
-- SORTING INDEXES
-- ============================================================================

-- Index for revenue-based sorting
CREATE INDEX IF NOT EXISTS idx_inventory_revenue 
    ON inventory_daily(product_id, date DESC);

-- Index for units_sold sorting
CREATE INDEX IF NOT EXISTS idx_inventory_units_sold 
    ON inventory_daily(units_sold DESC, date DESC);

-- ============================================================================
-- PRODUCT TABLE INDEXES
-- ============================================================================

-- Category index (already in create_tables.sql)
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);

-- Seasonality index (already in create_tables.sql)
CREATE INDEX IF NOT EXISTS idx_products_seasonality ON products(seasonality);

-- Brand index
CREATE INDEX IF NOT EXISTS idx_products_brand ON products(brand);

-- Price range index
CREATE INDEX IF NOT EXISTS idx_products_price ON products(price);

-- Composite: Category + Seasonality
CREATE INDEX IF NOT EXISTS idx_products_category_seasonality 
    ON products(category, seasonality);

-- ============================================================================
-- STORE TABLE INDEXES
-- ============================================================================

-- Region index (already in create_tables.sql)
CREATE INDEX IF NOT EXISTS idx_stores_region ON stores(region);

-- City index
CREATE INDEX IF NOT EXISTS idx_stores_city ON stores(city);

-- Composite: Region + Store Type
CREATE INDEX IF NOT EXISTS idx_stores_region_type 
    ON stores(region, store_type);

-- ============================================================================
-- CALENDAR TABLE INDEXES
-- ============================================================================

-- Year + Quarter index (already in create_tables.sql)
CREATE INDEX IF NOT EXISTS idx_calendar_year_quarter ON calendar(year, quarter);

-- Month index
CREATE INDEX IF NOT EXISTS idx_calendar_month ON calendar(month);

-- Weekend flag index
CREATE INDEX IF NOT EXISTS idx_calendar_weekend ON calendar(is_weekend) 
    WHERE is_weekend = TRUE;

-- Holiday flag index
CREATE INDEX IF NOT EXISTS idx_calendar_holiday ON calendar(is_holiday) 
    WHERE is_holiday = TRUE;

-- Composite: Year + Month
CREATE INDEX IF NOT EXISTS idx_calendar_year_month ON calendar(year, month);

-- Day of week index
CREATE INDEX IF NOT EXISTS idx_calendar_day_of_week ON calendar(day_of_week);

-- ============================================================================
-- COVERING INDEXES (Include frequently selected columns)
-- ============================================================================

-- Covering index for common inventory queries
CREATE INDEX IF NOT EXISTS idx_inventory_covering 
    ON inventory_daily(store_id, product_id, date) 
    INCLUDE (inventory_level, units_sold, discount);

-- Covering index for revenue calculations
CREATE INDEX IF NOT EXISTS idx_inventory_revenue_covering 
    ON inventory_daily(date, product_id) 
    INCLUDE (units_sold, discount);

-- ============================================================================
-- PARTIAL INDEXES FOR SPECIFIC USE CASES
-- ============================================================================

-- Index for recent data only (last 90 days)
CREATE INDEX IF NOT EXISTS idx_inventory_recent 
    ON inventory_daily(store_id, product_id, date DESC) 
    WHERE date >= CURRENT_DATE - INTERVAL '90 days';

-- Index for high-value transactions
CREATE INDEX IF NOT EXISTS idx_inventory_high_value 
    ON inventory_daily(product_id, date DESC) 
    WHERE units_sold > 100;

-- ============================================================================
-- GIN INDEXES FOR TEXT SEARCH (if needed)
-- ============================================================================

-- Note: Uncomment if you need full-text search on product names
-- CREATE INDEX IF NOT EXISTS idx_products_name_gin 
--     ON products USING GIN (to_tsvector('english', product_name));

-- ============================================================================
-- STATISTICS UPDATES
-- ============================================================================

-- Update table statistics for query planner
ANALYZE products;
ANALYZE stores;
ANALYZE calendar;
ANALYZE inventory_daily;

-- ============================================================================
-- INDEX MAINTENANCE
-- ============================================================================

-- Check index usage (run periodically to identify unused indexes)
-- SELECT 
--     schemaname,
--     tablename,
--     indexname,
--     idx_scan as index_scans,
--     idx_tup_read as tuples_read,
--     idx_tup_fetch as tuples_fetched
-- FROM pg_stat_user_indexes
-- WHERE schemaname = 'public'
-- ORDER BY idx_scan ASC;

-- Check index sizes
-- SELECT 
--     schemaname,
--     tablename,
--     indexname,
--     pg_size_pretty(pg_relation_size(indexrelid)) as index_size
-- FROM pg_stat_user_indexes
-- WHERE schemaname = 'public'
-- ORDER BY pg_relation_size(indexrelid) DESC;

-- ============================================================================
-- INDEX RECOMMENDATIONS
-- ============================================================================

-- 1. Monitor query performance using EXPLAIN ANALYZE
-- 2. Use pg_stat_statements extension to identify slow queries
-- 3. Review index usage statistics regularly
-- 4. Consider dropping unused indexes to improve write performance
-- 5. Use partial indexes for filtered queries
-- 6. Use covering indexes for frequently accessed columns
-- 7. Consider partitioning large tables by date if needed

