# Entity Relationship Diagram (ERD)

## Retail Store Inventory Analytics Database Schema

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          DATABASE: retail_analytics                      │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────────┐
│      PRODUCTS        │
├──────────────────────┤
│ PK product_id        │
│    product_name      │
│    category          │
│    subcategory       │
│    brand             │
│    price             │
│    color             │
│    seasonality       │
│    created_at        │
└──────────────────────┘
         │
         │ 1
         │
         │ N
         │
┌──────────────────────┐      ┌──────────────────────┐
│   INVENTORY_DAILY    │      │       STORES         │
│   (FACT TABLE)       │      ├──────────────────────┤
├──────────────────────┤      │ PK store_id          │
│ PK id                │      │    store_name        │
│ FK store_id ────────┼──────┤    region            │
│ FK product_id ───────┼──┐   │    city             │
│ FK date ─────────────┼──┼───┤    store_type       │
│    inventory_level   │  │   └──────────────────────┘
│    units_sold        │  │
│    units_returned    │  │
│    replenishment_    │  │
│      ordered         │  │
│    discount          │  │
│    weather_condition │  │
└──────────────────────┘  │
                          │
                          │ N
                          │
                          │ 1
         ┌────────────────┘
         │
┌──────────────────────┐
│      CALENDAR        │
├──────────────────────┤
│ PK date              │
│    day_of_week       │
│    month             │
│    quarter           │
│    year              │
│    is_weekend        │
│    is_holiday        │
└──────────────────────┘
```

## Relationship Details

### 1. Products → Inventory_Daily (One-to-Many)
- **Cardinality**: One product can have many daily inventory records
- **Foreign Key**: `inventory_daily.product_id` → `products.product_id`
- **Cascade**: ON DELETE CASCADE (if product deleted, inventory records deleted)

### 2. Stores → Inventory_Daily (One-to-Many)
- **Cardinality**: One store can have many daily inventory records
- **Foreign Key**: `inventory_daily.store_id` → `stores.store_id`
- **Cascade**: ON DELETE CASCADE (if store deleted, inventory records deleted)

### 3. Calendar → Inventory_Daily (One-to-Many)
- **Cardinality**: One date can have many inventory records (across stores/products)
- **Foreign Key**: `inventory_daily.date` → `calendar.date`
- **Cascade**: ON DELETE RESTRICT (cannot delete date with inventory records)

## Table Descriptions

### Products (Dimension Table)
- **Purpose**: Master product catalog
- **Key Attributes**: Product identifiers, category, pricing, seasonality
- **Business Rules**: 
  - Price must be non-negative
  - Seasonality must be one of: Spring, Summer, Autumn, Winter

### Stores (Dimension Table)
- **Purpose**: Store location and metadata
- **Key Attributes**: Store identifiers, geographic region, city
- **Business Rules**:
  - Region must be one of: North, South, East, West

### Calendar (Dimension Table)
- **Purpose**: Time dimension for temporal analytics
- **Key Attributes**: Date, day attributes, holiday flags
- **Business Rules**:
  - Month: 1-12
  - Quarter: 1-4
  - Year: >= 2020

### Inventory_Daily (Fact Table)
- **Purpose**: Daily transactional inventory and sales data
- **Key Attributes**: Inventory levels, sales, returns, replenishment, discounts
- **Business Rules**:
  - All quantity fields must be non-negative
  - Discount must be between 0-100
  - Unique constraint on (store_id, product_id, date)
  - Weather condition must be one of: Sunny, Cloudy, Rainy, Snowy, or NULL

## Index Strategy

### Primary Indexes
- All primary keys are automatically indexed

### Composite Indexes
1. `idx_inventory_store_date`: For store-level time series queries
2. `idx_inventory_product_date`: For product-level time series queries
3. `idx_inventory_date`: For date-based filtering
4. `idx_products_category`: For category-based product queries
5. `idx_stores_region`: For regional analysis
6. `idx_calendar_year_quarter`: For quarterly reporting

### Unique Indexes
- `idx_inventory_unique`: Ensures no duplicate records for same store/product/date

## Data Flow

```
Raw CSV Data
    ↓
Data Cleaning Pipeline
    ↓
Normalized Tables:
  - products.csv
  - stores.csv
  - inventory.csv
  - calendar.csv
    ↓
PostgreSQL COPY Commands
    ↓
Normalized Database Schema
    ↓
Analytical Queries & Views
```

## Normalization Level

**3NF (Third Normal Form)**
- All tables are normalized to eliminate redundancy
- Dimension tables separate from fact table
- Foreign keys maintain referential integrity
- No transitive dependencies

## Query Patterns Supported

1. **Time Series Analysis**: Calendar + Inventory_Daily
2. **Product Performance**: Products + Inventory_Daily
3. **Store Performance**: Stores + Inventory_Daily
4. **Regional Analysis**: Stores + Inventory_Daily
5. **Seasonal Analysis**: Products + Calendar + Inventory_Daily
6. **Weather Impact**: Inventory_Daily (weather_condition)
7. **Inventory Turnover**: Inventory_Daily aggregated by time periods

