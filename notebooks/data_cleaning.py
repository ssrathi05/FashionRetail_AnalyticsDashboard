"""
Data Cleaning and Analysis Pipeline for Retail Store Inventory Dataset
Generates cleaned CSVs and data dictionary
"""

import pandas as pd
import numpy as np
from datetime import datetime
import os

# Set paths
RAW_DATA_PATH = '../data/raw/retail_store_inventory.csv'
CLEANED_DATA_PATH = '../data/cleaned/'
REPORTS_PATH = '../reports/'

# Create directories if they don't exist
os.makedirs(CLEANED_DATA_PATH, exist_ok=True)
os.makedirs(REPORTS_PATH, exist_ok=True)

print("Loading raw data...")
df = pd.read_csv(RAW_DATA_PATH)

print(f"Original dataset shape: {df.shape}")
print(f"\nColumns: {list(df.columns)}")

# ============================================================================
# DATA UNDERSTANDING
# ============================================================================
print("\n" + "="*80)
print("DATA UNDERSTANDING")
print("="*80)

data_dict = {
    'column': [],
    'data_type': [],
    'null_count': [],
    'null_percentage': [],
    'unique_values': [],
    'sample_values': [],
    'recommended_type': []
}

for col in df.columns:
    null_count = df[col].isnull().sum()
    null_pct = (null_count / len(df)) * 100
    unique_count = df[col].nunique()
    sample_vals = df[col].dropna().unique()[:5].tolist()
    
    # Determine recommended type
    if df[col].dtype == 'object':
        if unique_count < 20:
            rec_type = 'CATEGORICAL'
        else:
            rec_type = 'TEXT'
    elif 'date' in col.lower() or 'Date' in col:
        rec_type = 'DATE'
    elif df[col].dtype in ['int64', 'float64']:
        if col in ['Price', 'Discount', 'Competitor Pricing', 'Demand Forecast']:
            rec_type = 'DECIMAL/FLOAT'
        else:
            rec_type = 'INTEGER'
    else:
        rec_type = 'UNKNOWN'
    
    data_dict['column'].append(col)
    data_dict['data_type'].append(str(df[col].dtype))
    data_dict['null_count'].append(null_count)
    data_dict['null_percentage'].append(f"{null_pct:.2f}%")
    data_dict['unique_values'].append(unique_count)
    data_dict['sample_values'].append(sample_vals)
    data_dict['recommended_type'].append(rec_type)

data_summary = pd.DataFrame(data_dict)
print("\nData Summary:")
print(data_summary.to_string())

# Categorical value analysis
print("\n" + "-"*80)
print("CATEGORICAL VALUES")
print("-"*80)

categorical_cols = ['Category', 'Region', 'Weather Condition', 'Seasonality', 'Store ID', 'Product ID']
for col in categorical_cols:
    if col in df.columns:
        print(f"\n{col}:")
        print(df[col].value_counts().head(10))

# ============================================================================
# DATA CLEANING
# ============================================================================
print("\n" + "="*80)
print("DATA CLEANING")
print("="*80)

df_clean = df.copy()

# 1. Fix date format
df_clean['Date'] = pd.to_datetime(df_clean['Date'], errors='coerce')
print(f"Date conversion: {df_clean['Date'].isnull().sum()} invalid dates")

# 2. Remove rows with invalid dates
df_clean = df_clean.dropna(subset=['Date'])
print(f"Rows after removing invalid dates: {len(df_clean)}")

# 3. Fix negative inventory (set to 0)
negative_inv = (df_clean['Inventory Level'] < 0).sum()
df_clean.loc[df_clean['Inventory Level'] < 0, 'Inventory Level'] = 0
print(f"Fixed {negative_inv} negative inventory levels")

# 4. Fix negative units sold (set to 0)
negative_sold = (df_clean['Units Sold'] < 0).sum()
df_clean.loc[df_clean['Units Sold'] < 0, 'Units Sold'] = 0
print(f"Fixed {negative_sold} negative units sold")

# 5. Fix negative units ordered (set to 0)
negative_ordered = (df_clean['Units Ordered'] < 0).sum()
df_clean.loc[df_clean['Units Ordered'] < 0, 'Units Ordered'] = 0
print(f"Fixed {negative_ordered} negative units ordered")

# 6. Normalize category names (trim whitespace, capitalize)
df_clean['Category'] = df_clean['Category'].str.strip().str.title()
print(f"Normalized categories")

# 7. Normalize region names
df_clean['Region'] = df_clean['Region'].str.strip().str.title()
print(f"Normalized regions")

# 8. Normalize weather conditions
df_clean['Weather Condition'] = df_clean['Weather Condition'].str.strip().str.title()
print(f"Normalized weather conditions")

# 9. Normalize seasonality
df_clean['Seasonality'] = df_clean['Seasonality'].str.strip().str.title()
print(f"Normalized seasonality")

# 10. Fix price (ensure non-negative)
negative_price = (df_clean['Price'] < 0).sum()
df_clean.loc[df_clean['Price'] < 0, 'Price'] = 0
print(f"Fixed {negative_price} negative prices")

# 11. Fix discount (ensure 0-100 range)
df_clean['Discount'] = df_clean['Discount'].clip(0, 100)
print(f"Normalized discount to 0-100 range")

# 12. Fix Holiday/Promotion (ensure binary 0/1)
df_clean['Holiday/Promotion'] = df_clean['Holiday/Promotion'].apply(lambda x: 1 if x in [1, '1', True, 'True'] else 0)
print(f"Normalized Holiday/Promotion to binary")

# 13. Fill missing values
print("\nFilling missing values...")
for col in df_clean.columns:
    null_count = df_clean[col].isnull().sum()
    if null_count > 0:
        if df_clean[col].dtype in ['int64', 'float64']:
            df_clean[col].fillna(0, inplace=True)
            print(f"  {col}: Filled {null_count} nulls with 0")
        elif df_clean[col].dtype == 'object':
            df_clean[col].fillna('Unknown', inplace=True)
            print(f"  {col}: Filled {null_count} nulls with 'Unknown'")

print(f"\nFinal cleaned dataset shape: {df_clean.shape}")
print(f"Final null count: {df_clean.isnull().sum().sum()}")

# ============================================================================
# CREATE NORMALIZED TABLES
# ============================================================================
print("\n" + "="*80)
print("CREATING NORMALIZED TABLES")
print("="*80)

# Products table
products = df_clean[['Product ID', 'Category', 'Price', 'Seasonality']].drop_duplicates(subset=['Product ID'])
products = products.rename(columns={'Product ID': 'product_id'})
products['product_name'] = 'Product ' + products['product_id'].str.replace('P', '')
products['category'] = products['Category']
products['subcategory'] = 'General'  # Not in original data
products['brand'] = 'Brand_' + products['product_id'].str[-2:]  # Simulated brand
products['price'] = products['Price']
products['color'] = 'Unknown'  # Not in original data
products['seasonality'] = products['Seasonality']
products['created_at'] = datetime.now().strftime('%Y-%m-%d')
products = products[['product_id', 'product_name', 'category', 'subcategory', 'brand', 'price', 'color', 'seasonality', 'created_at']]
print(f"Products: {len(products)} unique products")

# Stores table
stores = df_clean[['Store ID', 'Region']].drop_duplicates(subset=['Store ID'])
stores = stores.rename(columns={'Store ID': 'store_id', 'Region': 'region'})
stores['store_name'] = 'Store ' + stores['store_id'].str.replace('S', '')
stores['city'] = stores['region'] + ' City'  # Simulated city
stores['store_type'] = 'Retail'  # Default store type
stores = stores[['store_id', 'store_name', 'region', 'city', 'store_type']]
print(f"Stores: {len(stores)} unique stores")

# Inventory daily table
inventory = df_clean.copy()
inventory['id'] = range(1, len(inventory) + 1)
inventory['store_id'] = inventory['Store ID']
inventory['product_id'] = inventory['Product ID']
inventory['date'] = inventory['Date'].dt.strftime('%Y-%m-%d')
inventory['inventory_level'] = inventory['Inventory Level'].astype(int)
inventory['units_sold'] = inventory['Units Sold'].astype(int)
inventory['units_returned'] = 0  # Not in original data, set to 0
inventory['replenishment_ordered'] = inventory['Units Ordered'].astype(int)
inventory['discount'] = inventory['Discount'].astype(float)
inventory['weather_condition'] = inventory['Weather Condition']
inventory_daily = inventory[['id', 'store_id', 'product_id', 'date', 'inventory_level', 
                             'units_sold', 'units_returned', 'replenishment_ordered', 
                             'discount', 'weather_condition']]
print(f"Inventory daily: {len(inventory_daily)} records")

# Calendar table
calendar = pd.DataFrame({
    'date': pd.date_range(start=df_clean['Date'].min(), end=df_clean['Date'].max(), freq='D')
})
calendar['date'] = calendar['date'].dt.strftime('%Y-%m-%d')
calendar['day_of_week'] = pd.to_datetime(calendar['date']).dt.day_name()
calendar['month'] = pd.to_datetime(calendar['date']).dt.month
calendar['quarter'] = pd.to_datetime(calendar['date']).dt.quarter
calendar['year'] = pd.to_datetime(calendar['date']).dt.year
calendar['is_weekend'] = pd.to_datetime(calendar['date']).dt.dayofweek.isin([5, 6]).astype(int)
calendar['is_holiday'] = 0  # Simplified - would need holiday calendar in production
print(f"Calendar: {len(calendar)} dates")

# ============================================================================
# EXPORT CLEANED DATA
# ============================================================================
print("\n" + "="*80)
print("EXPORTING CLEANED DATA")
print("="*80)

products.to_csv(f'{CLEANED_DATA_PATH}products.csv', index=False)
print(f"✓ Exported products.csv ({len(products)} rows)")

stores.to_csv(f'{CLEANED_DATA_PATH}stores.csv', index=False)
print(f"✓ Exported stores.csv ({len(stores)} rows)")

inventory_daily.to_csv(f'{CLEANED_DATA_PATH}inventory.csv', index=False)
print(f"✓ Exported inventory.csv ({len(inventory_daily)} rows)")

calendar.to_csv(f'{CLEANED_DATA_PATH}calendar.csv', index=False)
print(f"✓ Exported calendar.csv ({len(calendar)} rows)")

# ============================================================================
# CREATE DATA DICTIONARY
# ============================================================================
print("\n" + "="*80)
print("CREATING DATA DICTIONARY")
print("="*80)

data_dict_md = f"""# Data Dictionary

## Dataset Overview
- **Source**: Kaggle - Retail Store Inventory Forecasting Dataset
- **Original Records**: {len(df):,}
- **Cleaned Records**: {len(df_clean):,}
- **Date Range**: {df_clean['Date'].min()} to {df_clean['Date'].max()}

## Original Columns

{data_summary.to_markdown(index=False)}

## Categorical Value Details

### Category
{df_clean['Category'].value_counts().to_string()}

### Region
{df_clean['Region'].value_counts().to_string()}

### Weather Condition
{df_clean['Weather Condition'].value_counts().to_string()}

### Seasonality
{df_clean['Seasonality'].value_counts().to_string()}

### Store ID
{df_clean['Store ID'].nunique()} unique stores

### Product ID
{df_clean['Product ID'].nunique()} unique products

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
"""

with open(f'{REPORTS_PATH}data_dictionary.md', 'w') as f:
    f.write(data_dict_md)

print(f"✓ Created data_dictionary.md")

print("\n" + "="*80)
print("DATA CLEANING COMPLETE!")
print("="*80)

