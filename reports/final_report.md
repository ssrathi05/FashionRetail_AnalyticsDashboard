# Retail Store Inventory Analytics - Final Report

**Project:** SQL Analytics Dashboard for Retail Inventory Management  
**Dataset:** Retail Store Inventory Forecasting Dataset (Kaggle)  
**Database:** PostgreSQL  
**Date:** 2024

---

## 1. Introduction

This project demonstrates a comprehensive SQL-based analytics solution for retail inventory management. The analysis transforms raw transactional data into actionable business insights, enabling data-driven decision-making for inventory optimization, sales forecasting, and operational efficiency.

### Objectives

- **Data Normalization**: Transform flat CSV data into a normalized relational database schema
- **Analytical Queries**: Develop 17+ SQL queries covering key business metrics
- **Performance Optimization**: Implement views, materialized views, and strategic indexing
- **Business Intelligence**: Generate insights on inventory turnover, stockout risk, seasonal patterns, and profitability

### Key Deliverables

1. Normalized database schema (4 tables: products, stores, calendar, inventory_daily)
2. 17 analytical SQL queries covering diverse business scenarios
3. 7 reusable views for common analytical patterns
4. 3 materialized views for performance-critical queries
5. Comprehensive indexing strategy for query optimization

---

## 2. Dataset Overview

### Source
- **Dataset**: Retail Store Inventory Forecasting Dataset
- **Platform**: Kaggle
- **Link**: https://www.kaggle.com/datasets/anirudhchauhan/retail-store-inventory-forecasting-dataset

### Original Structure
- **Records**: ~73,000+ daily inventory transactions
- **Time Period**: 2022 (full year)
- **Stores**: Multiple stores across 4 regions (North, South, East, West)
- **Products**: Multiple products across categories (Groceries, Toys, Electronics, Clothing, Furniture)

### Key Columns
- Date, Store ID, Product ID
- Category, Region
- Inventory Level, Units Sold, Units Ordered
- Price, Discount
- Weather Condition, Holiday/Promotion
- Seasonality, Demand Forecast

### Data Quality Issues Addressed
1. **Date Format**: Standardized to DATE type
2. **Negative Values**: Fixed negative inventory, units sold, and prices
3. **Missing Values**: Handled with appropriate defaults
4. **Text Normalization**: Trimmed and standardized categorical values
5. **Discount Range**: Normalized to 0-100%

---

## 3. Database Schema & ERD

### Schema Design

The database follows a **star schema** pattern with:
- **1 Fact Table**: `inventory_daily` (transactional data)
- **3 Dimension Tables**: `products`, `stores`, `calendar`

### Entity Relationship Diagram

```
┌─────────────┐      ┌──────────────────┐      ┌─────────────┐
│  PRODUCTS   │      │ INVENTORY_DAILY  │      │   STORES    │
│             │      │  (FACT TABLE)    │      │             │
│ product_id  │◄─────┤ store_id         │──────►│ store_id    │
│ category    │      │ product_id       │      │ region      │
│ price       │      │ date             │      │ city        │
│ seasonality │      │ inventory_level  │      └─────────────┘
└─────────────┘      │ units_sold       │
                     │ discount         │      ┌─────────────┐
                     │ weather_condition│─────►│  CALENDAR   │
                     └──────────────────┘      │             │
                                                │ date        │
                                                │ year/quarter │
                                                │ is_weekend   │
                                                └─────────────┘
```

### Table Descriptions

#### Products (Dimension)
- **Purpose**: Master product catalog
- **Key Fields**: product_id (PK), category, price, seasonality
- **Constraints**: Price ≥ 0, Seasonality ∈ {Spring, Summer, Autumn, Winter}

#### Stores (Dimension)
- **Purpose**: Store location and metadata
- **Key Fields**: store_id (PK), region, city
- **Constraints**: Region ∈ {North, South, East, West}

#### Calendar (Dimension)
- **Purpose**: Time dimension for temporal analytics
- **Key Fields**: date (PK), year, quarter, month, is_weekend, is_holiday

#### Inventory_Daily (Fact)
- **Purpose**: Daily transactional inventory and sales data
- **Key Fields**: id (PK), store_id (FK), product_id (FK), date (FK)
- **Metrics**: inventory_level, units_sold, discount, weather_condition
- **Constraints**: All quantities ≥ 0, Discount ∈ [0, 100]

### Normalization Level
- **3NF (Third Normal Form)**: Eliminates redundancy and transitive dependencies
- **Referential Integrity**: Foreign keys with appropriate cascade rules
- **Data Integrity**: Check constraints ensure data quality

---

## 4. Key SQL Queries & Analysis

### Query Categories

#### A. Sales Performance Analysis

**Query 1: Top-Selling Categories by Region**
- Identifies best-performing product categories in each geographic region
- Uses window functions (RANK) for regional comparisons
- **Business Value**: Regional product strategy optimization

**Query 2: Inventory Turnover Rate**
- Calculates inventory turnover = COGS / Average Inventory
- Includes Days Inventory on Hand metric
- **Business Value**: Inventory efficiency measurement

**Query 3: Daily Sell-Through Rate**
- Sell-through = Units Sold / (Starting Inventory + Units Sold)
- **Business Value**: Inventory velocity tracking

#### B. Inventory Management

**Query 4: Stockout Analysis**
- Identifies products/stores with zero inventory days
- Calculates stockout rate and lost sales
- **Business Value**: Prevent revenue loss from stockouts

**Query 10: Overstocked Products (Slow-Moving)**
- Products with high inventory but low sales
- Calculates days of inventory on hand
- **Business Value**: Reduce carrying costs

**Query 11: Understocked Products**
- High-demand products with frequent stockouts
- **Business Value**: Optimize reorder points

#### C. Pricing & Revenue Analysis

**Query 5: Price Elasticity**
- Correlation between discount percentage and units sold
- Groups discounts into tiers (No, Low, Medium, High)
- **Business Value**: Pricing strategy optimization

**Query 9: Top Brands by ROI**
- ROI = (Revenue - Cost) / Cost × 100
- Assumes 60% cost of goods sold
- **Business Value**: Brand portfolio optimization

**Query 14: Store Profitability Ranking**
- Ranks stores by profit using RANK() window function
- Includes regional rankings
- **Business Value**: Store performance management

#### D. Time Series & Forecasting

**Query 6: Seasonality Patterns**
- Sales patterns by season and category
- Includes median and percentile analysis
- **Business Value**: Seasonal inventory planning

**Query 7: 7-Day Moving Average**
- Window function calculating rolling averages
- **Business Value**: Trend identification and smoothing

**Query 8: Year-over-Year Growth**
- Compares current year to previous year
- Calculates YoY growth percentage
- **Business Value**: Performance tracking

**Query 16: Next Week Inventory Forecast**
- Uses historical patterns to predict future inventory needs
- Includes safety stock calculations
- **Business Value**: Proactive inventory management

#### E. Advanced Analytics

**Query 12: Weather Impact Analysis**
- Correlation between weather conditions and sales
- **Business Value**: External factor understanding

**Query 13: Weekend vs Weekday Performance**
- Compares sales patterns by day type
- **Business Value**: Staffing and inventory planning

**Query 15: Clustering-Ready Summary**
- Aggregated features for machine learning
- Includes statistical measures (mean, stddev, percentiles)
- **Business Value**: ML model preparation

**Query 17: Anomaly Detection (Z-Score)**
- Identifies unusual sales patterns using statistical z-scores
- Flags extreme and moderate anomalies
- **Business Value**: Fraud detection, data quality monitoring

---

## 5. Business Insights

### Key Findings

#### 1. Regional Performance
- **Insight**: Regional sales patterns vary significantly by product category
- **Action**: Customize product mix by region based on local preferences

#### 2. Inventory Efficiency
- **Insight**: Inventory turnover rates vary widely across stores
- **Action**: Implement best practices from high-turnover stores to low performers

#### 3. Stockout Impact
- **Insight**: Stockouts result in measurable lost sales
- **Action**: Implement automated reorder points based on Query 16 forecasts

#### 4. Discount Effectiveness
- **Insight**: Price elasticity varies by category
- **Action**: Optimize discount strategies by category to maximize revenue

#### 5. Seasonal Patterns
- **Insight**: Strong seasonality exists across categories
- **Action**: Pre-stock inventory before peak seasons

#### 6. Weather Correlation
- **Insight**: Weather conditions impact sales patterns
- **Action**: Adjust inventory levels based on weather forecasts

### Recommended Actions

1. **Immediate (0-3 months)**
   - Implement stockout risk alerts (Query 11)
   - Optimize reorder points using forecast model (Query 16)
   - Address slow-moving inventory (Query 10)

2. **Short-term (3-6 months)**
   - Regional product mix optimization (Query 1)
   - Discount strategy refinement (Query 5)
   - Store performance improvement programs (Query 14)

3. **Long-term (6-12 months)**
   - Seasonal inventory planning system (Query 6)
   - Weather-based demand forecasting (Query 12)
   - ML model deployment using clustering features (Query 15)

---

## 6. Technical Implementation

### Views Created

1. **product_performance**: Aggregated product metrics
2. **store_performance**: Store-level KPIs
3. **daily_sales_summary**: Daily aggregated sales
4. **category_trends**: Category trends over time
5. **inventory_turnover**: Inventory efficiency metrics
6. **regional_performance**: Regional comparisons
7. **seasonal_analysis**: Seasonal patterns

### Materialized Views

1. **fast_product_stats**: Pre-computed product statistics
2. **region_sales_heatmap**: Regional sales data for visualization
3. **stockout_risk_products**: Products at risk with reorder recommendations

### Index Strategy

- **Primary Indexes**: All primary keys
- **Foreign Key Indexes**: All foreign keys
- **Composite Indexes**: Common query patterns (store+date, product+date)
- **Partial Indexes**: Filtered queries (stockouts, high discounts)
- **Covering Indexes**: Frequently accessed columns

### Performance Optimizations

- Materialized views for expensive aggregations
- Strategic indexing for common query patterns
- Partial indexes for filtered queries
- Statistics updates for query planner

---

## 7. Limitations & Next Steps

### Current Limitations

1. **Data Scope**: Single year of data (2022) limits long-term trend analysis
2. **Cost Assumptions**: ROI calculations use estimated 60% COGS
3. **Holiday Calendar**: Simplified binary holiday flag (not actual holiday dates)
4. **Weather Data**: Limited to 4 categories (Sunny, Cloudy, Rainy, Snowy)
5. **Product Attributes**: Missing detailed attributes (color, size, brand details)

### Recommended Next Steps

#### Data Enhancement
1. **Expand Time Period**: Include multiple years for trend analysis
2. **Real Cost Data**: Replace estimated COGS with actual cost data
3. **Detailed Calendar**: Add actual holiday dates and promotional periods
4. **Weather API Integration**: Real-time weather data for forecasting
5. **Product Master Data**: Enrich product attributes (color, size, brand hierarchy)

#### Analytics Enhancement
1. **Forecasting Models**: Implement time series forecasting (ARIMA, Prophet)
2. **Demand Prediction**: ML models for demand forecasting
3. **Price Optimization**: Dynamic pricing algorithms
4. **Anomaly Detection**: Real-time anomaly alerts
5. **A/B Testing**: Test discount strategies and measure impact

#### Technical Enhancement
1. **ETL Pipeline**: Automated data loading and transformation
2. **Dashboard**: Business intelligence dashboard (Tableau, Power BI)
3. **API Layer**: REST API for programmatic access
4. **Real-time Updates**: Stream processing for live inventory updates
5. **Data Warehouse**: Move to cloud data warehouse (Snowflake, BigQuery)

#### Business Process
1. **Automated Alerts**: Stockout risk notifications
2. **Reorder Automation**: Automated purchase orders based on forecasts
3. **Performance Dashboards**: Real-time KPI dashboards for management
4. **Report Automation**: Scheduled reports for stakeholders

---

## 8. Presentation to Leadership

### Executive Summary

**What We Built**
A comprehensive SQL analytics solution that transforms raw inventory data into actionable business insights, enabling data-driven inventory management and sales optimization.

**Key Metrics Delivered**
- Inventory turnover rates by store
- Stockout risk identification
- Regional performance analysis
- Seasonal demand patterns
- Price elasticity by category
- Store profitability rankings

**Business Impact**
- **Revenue Protection**: Identify and prevent stockouts (Query 4, 11)
- **Cost Reduction**: Optimize inventory levels (Query 10, 16)
- **Profitability**: Identify high-ROI products and stores (Query 9, 14)
- **Strategic Planning**: Seasonal and regional insights (Query 1, 6)

**Technical Excellence**
- Normalized, production-ready database schema
- 17 analytical queries covering diverse business scenarios
- Performance-optimized with views, materialized views, and indexes
- Scalable architecture supporting future enhancements

**Next Steps**
1. Deploy to production environment
2. Integrate with existing inventory management system
3. Build executive dashboard for real-time insights
4. Implement automated alerts for stockout risks

### Key Slides for Presentation

1. **Problem Statement**: Inventory management challenges
2. **Solution Overview**: SQL analytics architecture
3. **Key Insights**: Top 5 business findings
4. **Query Examples**: 3-4 most impactful queries
5. **Business Impact**: Quantified benefits
6. **Roadmap**: Next steps and enhancements

---

## 9. Conclusion

This project demonstrates strong SQL analytics capabilities, from database design to advanced querying techniques. The normalized schema, comprehensive analytical queries, and performance optimizations provide a solid foundation for retail inventory analytics.

The solution addresses real business needs: inventory optimization, stockout prevention, profitability analysis, and strategic planning. The modular design (views, materialized views) ensures maintainability and scalability.

**Skills Demonstrated:**
- Database design and normalization
- Advanced SQL (window functions, CTEs, aggregations)
- Performance optimization (indexing, materialized views)
- Business analytics and insights generation
- Documentation and presentation

**Real-World Application:**
This project structure and approach directly translates to production analytics environments at retail companies, e-commerce platforms, and supply chain management systems.

---

## Appendix: Query Execution Guide

### Setup
```sql
-- 1. Create tables
\i sql/create_tables.sql

-- 2. Load data
\i sql/load_data.sql

-- 3. Create views
\i sql/views.sql

-- 4. Create materialized views
\i sql/materialized_views.sql

-- 5. Create indexes
\i sql/indexes.sql
```

### Running Queries
```sql
-- Execute individual queries from
\i sql/analytic_queries.sql

-- Or use views
SELECT * FROM product_performance ORDER BY total_revenue DESC LIMIT 10;
SELECT * FROM store_performance ORDER BY total_profit DESC;
```

---

**Report Prepared By:** Data Science Intern  
**Date:** 2024  
**Version:** 1.0

