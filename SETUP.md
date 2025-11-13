# Setup Guide

## Quick Setup Instructions

### 1. Set Up Python Environment

**Option A: Virtual Environment (Recommended)**
```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows PowerShell:
.\venv\Scripts\Activate.ps1
# Windows CMD:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install pandas numpy
```

**Option B: Base Environment (Not Recommended)**
```bash
# Install directly to base Python (not recommended)
pip install pandas numpy
```

**Note**: Using a virtual environment is recommended to avoid conflicts with other projects.

### 2. Prepare Data

```bash
# Ensure raw CSV is in data/raw/
# If not, copy it:
cp data/retail_store_inventory.csv data/raw/retail_store_inventory.csv

# Run data cleaning script (optional - generates cleaned CSVs)
cd notebooks
python data_cleaning.py
cd ..
```

### 3. Database Setup

```sql
-- Connect to PostgreSQL
psql -U postgres

-- Create database
CREATE DATABASE retail_analytics;

-- Connect to database
\c retail_analytics

-- Create tables
\i sql/create_tables.sql

-- Load data (update file paths first!)
\i sql/load_data.sql

-- Create views
\i sql/views.sql

-- Create materialized views
\i sql/materialized_views.sql

-- Create indexes
\i sql/indexes.sql
```

### 4. Update File Paths

Before running `load_data.sql`, update the file paths to match your system:

```sql
-- Windows example:
FROM 'C:/Users/YourName/Desktop/FashionRetail_AnalyticsDashboard/data/cleaned/products.csv'

-- Linux/Mac example:
FROM '/path/to/project/data/cleaned/products.csv'
```

### 5. Run Queries

```sql
-- Run all analytical queries
\i sql/analytic_queries.sql

-- Or run individual queries from the file
```

### 6. Verify Setup

```sql
-- Check data loaded
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM stores;
SELECT COUNT(*) FROM inventory_daily;
SELECT COUNT(*) FROM calendar;

-- Test a view
SELECT * FROM product_performance LIMIT 5;
```

## Troubleshooting

### Issue: "File not found" when loading data
- **Solution**: Update absolute paths in `sql/load_data.sql`

### Issue: "ModuleNotFoundError: No module named 'pandas'"
- **Solution**: Install pandas: `pip install pandas`

### Issue: Foreign key constraint violations
- **Solution**: Ensure dimension tables (products, stores, calendar) are loaded before fact table (inventory_daily)

### Issue: Materialized views not refreshing
- **Solution**: Run `REFRESH MATERIALIZED VIEW view_name;` after data updates

## Next Steps

1. Review the [README.md](README.md) for project overview
2. Check [reports/final_report.md](reports/final_report.md) for detailed analysis
3. Explore [sql/analytic_queries.sql](sql/analytic_queries.sql) for SQL examples
4. Review [sql/erd.md](sql/erd.md) for database schema

