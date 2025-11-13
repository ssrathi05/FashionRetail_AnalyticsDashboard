-- ============================================================================
-- RETAIL STORE INVENTORY ANALYTICS - DATA LOADING SCRIPT
-- PostgreSQL COPY commands to load cleaned CSV data
-- ============================================================================

-- Note: Update file paths to match your actual data directory structure
-- For PostgreSQL, use absolute paths or relative paths from PostgreSQL data directory

-- ============================================================================
-- STEP 1: Load Products Table
-- ============================================================================
COPY products (
    product_id,
    product_name,
    category,
    subcategory,
    brand,
    price,
    color,
    seasonality,
    created_at
)
FROM '/data/cleaned/products.csv'
WITH (FORMAT CSV, HEADER true, DELIMITER ',');

-- Verify products loaded
SELECT COUNT(*) as products_loaded FROM products;

-- ============================================================================
-- STEP 2: Load Stores Table
-- ============================================================================
COPY stores (
    store_id,
    store_name,
    region,
    city,
    store_type
)
FROM '/data/cleaned/stores.csv'
WITH (FORMAT CSV, HEADER true, DELIMITER ',');

-- Verify stores loaded
SELECT COUNT(*) as stores_loaded FROM stores;

-- ============================================================================
-- STEP 3: Load Calendar Table
-- ============================================================================
COPY calendar (
    date,
    day_of_week,
    month,
    quarter,
    year,
    is_weekend,
    is_holiday
)
FROM '/data/cleaned/calendar.csv'
WITH (FORMAT CSV, HEADER true, DELIMITER ',');

-- Verify calendar loaded
SELECT COUNT(*) as dates_loaded, MIN(date) as min_date, MAX(date) as max_date FROM calendar;

-- ============================================================================
-- STEP 4: Load Inventory Daily Table (Fact Table)
-- ============================================================================
-- Note: This is the largest table, may take longer to load
COPY inventory_daily (
    id,
    store_id,
    product_id,
    date,
    inventory_level,
    units_sold,
    units_returned,
    replenishment_ordered,
    discount,
    weather_condition
)
FROM '/data/cleaned/inventory.csv'
WITH (FORMAT CSV, HEADER true, DELIMITER ',');

-- Verify inventory loaded
SELECT COUNT(*) as inventory_records_loaded FROM inventory_daily;

-- ============================================================================
-- STEP 5: Data Quality Checks
-- ============================================================================

-- Check referential integrity
SELECT 
    'Referential Integrity Check' as check_type,
    COUNT(*) as orphaned_records
FROM inventory_daily i
LEFT JOIN stores s ON i.store_id = s.store_id
LEFT JOIN products p ON i.product_id = p.product_id
LEFT JOIN calendar c ON i.date = c.date
WHERE s.store_id IS NULL 
   OR p.product_id IS NULL 
   OR c.date IS NULL;

-- Check data ranges
SELECT 
    'Inventory Level Range' as metric,
    MIN(inventory_level) as min_val,
    MAX(inventory_level) as max_val,
    AVG(inventory_level)::INTEGER as avg_val
FROM inventory_daily
UNION ALL
SELECT 
    'Units Sold Range' as metric,
    MIN(units_sold) as min_val,
    MAX(units_sold) as max_val,
    AVG(units_sold)::INTEGER as avg_val
FROM inventory_daily
UNION ALL
SELECT 
    'Discount Range' as metric,
    MIN(discount)::INTEGER as min_val,
    MAX(discount)::INTEGER as max_val,
    AVG(discount)::INTEGER as avg_val
FROM inventory_daily;

-- Check date coverage
SELECT 
    'Date Coverage' as metric,
    MIN(date) as start_date,
    MAX(date) as end_date,
    MAX(date) - MIN(date) as days_span,
    COUNT(DISTINCT date) as unique_dates
FROM inventory_daily;

-- Check store coverage
SELECT 
    'Store Coverage' as metric,
    COUNT(DISTINCT store_id) as unique_stores,
    COUNT(*) as total_records
FROM inventory_daily;

-- Check product coverage
SELECT 
    'Product Coverage' as metric,
    COUNT(DISTINCT product_id) as unique_products,
    COUNT(*) as total_records
FROM inventory_daily;

-- ============================================================================
-- STEP 6: Update Statistics (for query optimization)
-- ============================================================================
ANALYZE products;
ANALYZE stores;
ANALYZE calendar;
ANALYZE inventory_daily;

-- ============================================================================
-- LOADING COMPLETE
-- ============================================================================
SELECT 
    'Data Loading Complete' as status,
    (SELECT COUNT(*) FROM products) as products,
    (SELECT COUNT(*) FROM stores) as stores,
    (SELECT COUNT(*) FROM calendar) as calendar_dates,
    (SELECT COUNT(*) FROM inventory_daily) as inventory_records;

