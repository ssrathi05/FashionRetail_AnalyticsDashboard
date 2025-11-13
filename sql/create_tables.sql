-- ============================================================================
-- RETAIL STORE INVENTORY ANALYTICS - DATABASE SCHEMA
-- PostgreSQL Database Schema for Normalized Retail Inventory Data
-- ============================================================================

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS inventory_daily CASCADE;
DROP TABLE IF EXISTS calendar CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS stores CASCADE;

-- ============================================================================
-- PRODUCTS TABLE
-- ============================================================================
CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL,
    subcategory VARCHAR(50),
    brand VARCHAR(100),
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    color VARCHAR(50),
    seasonality VARCHAR(20) NOT NULL,
    created_at DATE DEFAULT CURRENT_DATE,
    CONSTRAINT chk_seasonality CHECK (seasonality IN ('Spring', 'Summer', 'Autumn', 'Winter'))
);

COMMENT ON TABLE products IS 'Master product catalog with attributes';
COMMENT ON COLUMN products.product_id IS 'Unique product identifier (e.g., P0001)';
COMMENT ON COLUMN products.price IS 'Product price in currency units';
COMMENT ON COLUMN products.seasonality IS 'Seasonal classification for demand forecasting';

-- ============================================================================
-- STORES TABLE
-- ============================================================================
CREATE TABLE stores (
    store_id VARCHAR(20) PRIMARY KEY,
    store_name VARCHAR(255) NOT NULL,
    region VARCHAR(50) NOT NULL,
    city VARCHAR(100) NOT NULL,
    store_type VARCHAR(50) DEFAULT 'Retail',
    CONSTRAINT chk_region CHECK (region IN ('North', 'South', 'East', 'West'))
);

COMMENT ON TABLE stores IS 'Store location and metadata';
COMMENT ON COLUMN stores.store_id IS 'Unique store identifier (e.g., S001)';
COMMENT ON COLUMN stores.region IS 'Geographic region for regional analysis';

-- ============================================================================
-- CALENDAR TABLE
-- ============================================================================
CREATE TABLE calendar (
    date DATE PRIMARY KEY,
    day_of_week VARCHAR(20) NOT NULL,
    month INTEGER NOT NULL CHECK (month BETWEEN 1 AND 12),
    quarter INTEGER NOT NULL CHECK (quarter BETWEEN 1 AND 4),
    year INTEGER NOT NULL CHECK (year >= 2020),
    is_weekend BOOLEAN NOT NULL DEFAULT FALSE,
    is_holiday BOOLEAN NOT NULL DEFAULT FALSE
);

COMMENT ON TABLE calendar IS 'Date dimension table for time-based analytics';
COMMENT ON COLUMN calendar.is_weekend IS 'Boolean flag for weekend days (Saturday, Sunday)';
COMMENT ON COLUMN calendar.is_holiday IS 'Boolean flag for holiday dates';

-- ============================================================================
-- INVENTORY_DAILY TABLE (FACT TABLE)
-- ============================================================================
CREATE TABLE inventory_daily (
    id SERIAL PRIMARY KEY,
    store_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    date DATE NOT NULL,
    inventory_level INTEGER NOT NULL CHECK (inventory_level >= 0),
    units_sold INTEGER NOT NULL CHECK (units_sold >= 0),
    units_returned INTEGER NOT NULL DEFAULT 0 CHECK (units_returned >= 0),
    replenishment_ordered INTEGER NOT NULL DEFAULT 0 CHECK (replenishment_ordered >= 0),
    discount DECIMAL(5, 2) NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND 100),
    weather_condition VARCHAR(20),
    CONSTRAINT fk_store FOREIGN KEY (store_id) REFERENCES stores(store_id) ON DELETE CASCADE,
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_date FOREIGN KEY (date) REFERENCES calendar(date) ON DELETE RESTRICT,
    CONSTRAINT chk_weather CHECK (weather_condition IN ('Sunny', 'Cloudy', 'Rainy', 'Snowy', NULL))
);

COMMENT ON TABLE inventory_daily IS 'Daily inventory and sales fact table';
COMMENT ON COLUMN inventory_daily.inventory_level IS 'End-of-day inventory count';
COMMENT ON COLUMN inventory_daily.units_sold IS 'Units sold during the day';
COMMENT ON COLUMN inventory_daily.discount IS 'Discount percentage applied (0-100)';
COMMENT ON COLUMN inventory_daily.weather_condition IS 'Weather condition affecting sales';

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================
-- Composite indexes for common query patterns
CREATE INDEX idx_inventory_store_date ON inventory_daily(store_id, date);
CREATE INDEX idx_inventory_product_date ON inventory_daily(product_id, date);
CREATE INDEX idx_inventory_date ON inventory_daily(date);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_seasonality ON products(seasonality);
CREATE INDEX idx_stores_region ON stores(region);
CREATE INDEX idx_calendar_year_quarter ON calendar(year, quarter);

-- ============================================================================
-- CONSTRAINTS AND VALIDATION
-- ============================================================================

-- Ensure no duplicate inventory records for same store/product/date
CREATE UNIQUE INDEX idx_inventory_unique ON inventory_daily(store_id, product_id, date);

-- ============================================================================
-- SAMPLE DATA VALIDATION QUERIES (for testing)
-- ============================================================================

-- Verify referential integrity
-- SELECT COUNT(*) FROM inventory_daily i
-- LEFT JOIN stores s ON i.store_id = s.store_id
-- LEFT JOIN products p ON i.product_id = p.product_id
-- WHERE s.store_id IS NULL OR p.product_id IS NULL;

-- Verify date coverage
-- SELECT MIN(date) as min_date, MAX(date) as max_date, COUNT(DISTINCT date) as unique_dates
-- FROM inventory_daily;

