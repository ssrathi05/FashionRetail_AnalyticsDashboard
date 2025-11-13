# Retail Store Inventory Analytics Dashboard

A comprehensive SQL analytics project demonstrating end-to-end data analysis capabilities for retail inventory management. This project transforms raw transactional data into actionable business insights using PostgreSQL.

## 📊 Project Overview

This project analyzes retail store inventory data to provide insights on:
- **Inventory Optimization**: Identify overstocked and understocked products
- **Sales Performance**: Regional and category-level sales analysis
- **Profitability**: Store and product ROI calculations
- **Forecasting**: Demand prediction and inventory planning
- **Anomaly Detection**: Identify unusual sales patterns

## 🎯 Key Features

- ✅ **Normalized Database Schema**: 3NF design with 4 tables (products, stores, calendar, inventory_daily)
- ✅ **17 Analytical SQL Queries**: Covering diverse business scenarios
- ✅ **7 Reusable Views**: Common analytical patterns
- ✅ **3 Materialized Views**: Performance-optimized aggregations
- ✅ **Comprehensive Indexing**: Strategic indexes for query optimization
- ✅ **Data Cleaning Pipeline**: Python script for data preparation
- ✅ **Complete Documentation**: ERD, data dictionary, and final report

## 📁 Project Structure

```
project/
│
├── data/
│   ├── raw/                    # Original CSV files
│   └── cleaned/                # Cleaned CSV files (generated)
│
├── sql/
│   ├── create_tables.sql       # Database schema definition
│   ├── load_data.sql           # Data loading commands
│   ├── analytic_queries.sql    # 17 analytical queries
│   ├── views.sql               # Reusable views
│   ├── materialized_views.sql  # Performance-optimized views
│   ├── indexes.sql             # Index strategy
│   └── erd.md                  # Entity relationship diagram
│
├── notebooks/
│   ├── data_cleaning.py        # Data cleaning pipeline
│   └── exploratory_analysis.ipynb  # Optional Python analysis
│
└── reports/
    ├── data_dictionary.md      # Data documentation
    └── final_report.md         # Comprehensive analysis report
```

## 🚀 Quick Start

### Prerequisites

- PostgreSQL 12+ installed and running
- Python 3.7+ (for data cleaning)
- Access to the dataset from [Kaggle](https://www.kaggle.com/datasets/anirudhchauhan/retail-store-inventory-forecasting-dataset)

### Setup Steps

1. **Clone or download the project**
   ```bash
   cd FashionRetail_AnalyticsDashboard
   ```

2. **Set up Python virtual environment (recommended)**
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

3. **Prepare the data**
   ```bash
   # Place your CSV file in data/raw/
   # Run the cleaning script (with venv activated)
   cd notebooks
   python data_cleaning.py
   cd ..
   ```

4. **Create the database**
   ```sql
   CREATE DATABASE retail_analytics;
   \c retail_analytics
   ```

5. **Create tables**
   ```sql
   \i sql/create_tables.sql
   ```

6. **Load data**
   ```sql
   -- Update file paths in load_data.sql to match your system
   \i sql/load_data.sql
   ```

7. **Create views and indexes**
   ```sql
   \i sql/views.sql
   \i sql/materialized_views.sql
   \i sql/indexes.sql
   ```

8. **Run analytical queries**
   ```sql
   \i sql/analytic_queries.sql
   ```

## 📈 Example Insights

### Top-Selling Categories by Region
```sql
SELECT * FROM product_performance 
ORDER BY total_revenue DESC 
LIMIT 10;
```

### Store Profitability Ranking
```sql
SELECT * FROM store_performance 
ORDER BY total_profit DESC;
```

### Stockout Risk Products
```sql
SELECT * FROM stockout_risk_products 
WHERE risk_level = 'Critical Risk' 
ORDER BY stockout_rate_pct DESC;
```

## 🔍 Analytical Queries Included

1. **Top-selling product categories by region**
2. **Inventory turnover rate per store**
3. **Daily sell-through rate**
4. **Stockout analysis**
5. **Price elasticity (discount vs sales)**
6. **Seasonality patterns per category**
7. **7-day moving average of units sold**
8. **Year-over-year revenue growth**
9. **Top brands with highest ROI**
10. **Most overstocked products (slow-moving)**
11. **Understocked products (high demand, low supply)**
12. **Weather impact on sales**
13. **Weekend vs weekday performance**
14. **Ranking stores by profitability**
15. **Clustering-ready summary table**
16. **Next week inventory forecast**
17. **Anomaly detection using z-score**

## 🛠️ Tools & Technologies

- **Database**: PostgreSQL 12+
- **SQL**: Advanced SQL with window functions, CTEs, aggregations
- **Python**: Data cleaning and preprocessing (pandas)
- **Documentation**: Markdown

## 📊 Dataset Information

- **Source**: [Kaggle - Retail Store Inventory Forecasting Dataset](https://www.kaggle.com/datasets/anirudhchauhan/retail-store-inventory-forecasting-dataset)
- **Records**: ~73,000+ daily inventory transactions
- **Time Period**: 2022 (full year)
- **Stores**: Multiple stores across 4 regions
- **Products**: Multiple categories (Groceries, Toys, Electronics, Clothing, Furniture)

## 💡 Why This Project Demonstrates Strong Analytics Skills

### 1. **Database Design**
- Normalized schema (3NF) with proper relationships
- Foreign keys and constraints for data integrity
- Optimized data types for analytics

### 2. **Advanced SQL**
- Window functions (RANK, LAG, moving averages)
- Common Table Expressions (CTEs)
- Complex aggregations and joins
- Statistical functions (z-score, percentiles)

### 3. **Performance Optimization**
- Strategic indexing for query performance
- Materialized views for expensive aggregations
- Covering indexes for common queries
- Query optimization techniques

### 4. **Business Analytics**
- Real-world business metrics (inventory turnover, ROI, sell-through)
- Time series analysis and forecasting
- Anomaly detection
- Regional and seasonal analysis

### 5. **Production Readiness**
- Data cleaning pipeline
- Error handling and validation
- Documentation and comments
- Scalable architecture

## 🎓 Learning Outcomes

This project demonstrates:
- ✅ End-to-end analytics pipeline (data → cleaning → database → analysis)
- ✅ SQL expertise (advanced queries, optimization)
- ✅ Database design (normalization, indexing)
- ✅ Business acumen (retail analytics, inventory management)
- ✅ Documentation skills (reports, data dictionary)

## 📝 Real-World Applications

This project structure and approach directly applies to:
- **Retail Analytics**: Inventory optimization, sales analysis
- **E-commerce**: Demand forecasting, stock management
- **Supply Chain**: Inventory turnover, reorder point optimization
- **Business Intelligence**: KPI dashboards, performance tracking
- **Data Science**: Feature engineering, ML model preparation

## 📚 Documentation

- **[ERD Diagram](sql/erd.md)**: Entity relationship diagram
- **[Data Dictionary](reports/data_dictionary.md)**: Column descriptions and data types
- **[Final Report](reports/final_report.md)**: Comprehensive analysis and insights

## 🔄 Data Cleaning Pipeline

The `notebooks/data_cleaning.py` script:
- Validates and cleans raw data
- Fixes negative values and missing data
- Normalizes categorical values
- Creates normalized CSV files for database loading
- Generates data dictionary

## 📊 Views & Materialized Views

### Views (Real-time)
- `product_performance`: Product-level metrics
- `store_performance`: Store-level KPIs
- `daily_sales_summary`: Daily aggregated sales
- `category_trends`: Category trends over time
- `inventory_turnover`: Inventory efficiency metrics
- `regional_performance`: Regional comparisons
- `seasonal_analysis`: Seasonal patterns

### Materialized Views (Pre-computed)
- `fast_product_stats`: Fast product lookups
- `region_sales_heatmap`: Regional heatmap data
- `stockout_risk_products`: Stockout risk analysis

## 🚦 Next Steps

1. **Deploy to Production**: Set up automated data pipeline
2. **Build Dashboard**: Create BI dashboard (Tableau, Power BI)
3. **ML Integration**: Use Query 15 features for ML models
4. **Real-time Updates**: Stream processing for live inventory
5. **Expand Analysis**: Add more years of data for trend analysis

## 📄 License

This project is for educational and portfolio purposes.

## 👤 Author

Data Science Intern - Analytics Portfolio Project

## 🙏 Acknowledgments

- Dataset provided by [Kaggle](https://www.kaggle.com/)
- PostgreSQL community for excellent documentation

---

**Note**: This project is designed to showcase SQL analytics capabilities for data science internship applications. All queries are production-ready and follow best practices for database design and query optimization.

