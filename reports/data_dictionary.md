# Data Dictionary

## Dataset Overview
- **Source**: Kaggle - Retail Store Inventory Forecasting Dataset
- **Original Records**: 73,100
- **Cleaned Records**: 73,100
- **Date Range**: 2022-01-01 00:00:00 to 2024-01-01 00:00:00

## Original Columns

| column             | data_type   |   null_count | null_percentage   |   unique_values | sample_values                                                          | recommended_type   |
|:-------------------|:------------|-------------:|:------------------|----------------:|:-----------------------------------------------------------------------|:-------------------|
| Date               | object      |            0 | 0.00%             |             731 | ['2022-01-01', '2022-01-02', '2022-01-03', '2022-01-04', '2022-01-05'] | TEXT               |
| Store ID           | object      |            0 | 0.00%             |               5 | ['S001', 'S002', 'S003', 'S004', 'S005']                               | CATEGORICAL        |
| Product ID         | object      |            0 | 0.00%             |              20 | ['P0001', 'P0002', 'P0003', 'P0004', 'P0005']                          | TEXT               |
| Category           | object      |            0 | 0.00%             |               5 | ['Groceries', 'Toys', 'Electronics', 'Furniture', 'Clothing']          | CATEGORICAL        |
| Region             | object      |            0 | 0.00%             |               4 | ['North', 'South', 'West', 'East']                                     | CATEGORICAL        |
| Inventory Level    | int64       |            0 | 0.00%             |             451 | [231, 204, 102, 469, 166]                                              | INTEGER            |
| Units Sold         | int64       |            0 | 0.00%             |             498 | [127, 150, 65, 61, 14]                                                 | INTEGER            |
| Units Ordered      | int64       |            0 | 0.00%             |             181 | [55, 66, 51, 164, 135]                                                 | INTEGER            |
| Demand Forecast    | float64     |            0 | 0.00%             |           31608 | [135.47, 144.04, 74.02, 62.18, 9.26]                                   | DECIMAL/FLOAT      |
| Price              | float64     |            0 | 0.00%             |            8999 | [33.5, 63.01, 27.99, 32.72, 73.64]                                     | DECIMAL/FLOAT      |
| Discount           | int64       |            0 | 0.00%             |               5 | [20, 10, 0, 5, 15]                                                     | DECIMAL/FLOAT      |
| Weather Condition  | object      |            0 | 0.00%             |               4 | ['Rainy', 'Sunny', 'Cloudy', 'Snowy']                                  | CATEGORICAL        |
| Holiday/Promotion  | int64       |            0 | 0.00%             |               2 | [0, 1]                                                                 | INTEGER            |
| Competitor Pricing | float64     |            0 | 0.00%             |            9751 | [29.69, 66.16, 31.32, 34.74, 68.95]                                    | DECIMAL/FLOAT      |
| Seasonality        | object      |            0 | 0.00%             |               4 | ['Autumn', 'Summer', 'Winter', 'Spring']                               | CATEGORICAL        |

## Categorical Value Details

### Category
Category
Furniture      14699
Toys           14643
Clothing       14626
Groceries      14611
Electronics    14521

### Region
Region
East     18349
South    18297
North    18228
West     18226

### Weather Condition
Weather Condition
Sunny     18290
Rainy     18278
Snowy     18272
Cloudy    18260

### Seasonality
Seasonality
Spring    18317
Summer    18305
Winter    18285
Autumn    18193

### Store ID
5 unique stores

### Product ID
20 unique products

## Data Quality Issues Fixed

1. **Date Format**: Converted to proper DATE format
2. **Negative Values**: Fixed negative inventory, units sold, units ordered
3. **Price Validation**: Ensured non-negative prices
4. **Discount Range**: Normalized to 0-100%
5. **Missing Values**: Filled with appropriate defaults
6. **Text Normalization**: Trimmed and standardized categorical values

## Normalized Schema

### Products Table
- product_id (PK)
- product_name
- category
- subcategory
- brand
- price
- color
- seasonality
- created_at

### Stores Table
- store_id (PK)
- store_name
- region
- city
- store_type

### Inventory Daily Table
- id (PK)
- store_id (FK)
- product_id (FK)
- date
- inventory_level
- units_sold
- units_returned
- replenishment_ordered
- discount
- weather_condition

### Calendar Table
- date (PK)
- day_of_week
- month
- quarter
- year
- is_weekend
- is_holiday
