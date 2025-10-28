# BMW Sales Data Analysis Guide

## Overview
This guide will help you analyze the BMW sales dataset and train machine learning models in R using RStudio.

## Prerequisites

### Required R Packages
Before running the analysis, install the required packages by running these commands in RStudio:

```r
install.packages(c("tidyverse", "caret", "randomForest", "e1071", 
                   "corrplot", "ggplot2", "dplyr", "caTools"))
```

## Quick Start

1. **Open RStudio**
2. **Set Working Directory** to your project folder:
   ```r
   setwd("C:/Users/parab/OneDrive/Desktop/R Project")
   ```
3. **Run the analysis script**:
   ```r
   source("BMW_Sales_Analysis.R")
   ```

## What the Script Does

### 1. Data Exploration
- Loads and examines the BMW sales data
- Displays summary statistics
- Checks for missing values
- Shows data structure and dimensions

### 2. Data Visualization (11 plots created)
The script generates visualizations in the `plots/` folder:
- Sales classification distribution
- Sales volume by model
- Sales volume by region
- Price distribution by model
- Sales trend over years (2010-2024)
- Correlation matrix
- Sales by fuel type
- Price vs Mileage analysis
- Variable importance plots
- Model prediction comparisons

### 3. Machine Learning Models

#### Classification Models (Predict if Sales will be HIGH or LOW)
1. **Logistic Regression** - Simple, interpretable baseline model
2. **Random Forest** - Complex model capturing non-linear relationships
3. **Support Vector Machine (SVM)** - Robust classification algorithm

**Key Metrics:**
- Accuracy: How often the model is correct
- Confusion Matrix: Detailed breakdown of predictions
- Variable Importance: Which factors matter most

#### Regression Models (Predict Sales Volume)
1. **Linear Regression** - Predicts exact sales numbers
2. **Random Forest Regression** - Advanced prediction model

**Key Metrics:**
- RMSE (Root Mean Square Error): Average prediction error
- MAE (Mean Absolute Error): Average absolute difference
- R-squared: How well the model explains variation (0-1, higher is better)

#### Price Prediction Model
Predicts BMW vehicle prices based on features like:
- Model, Year, Region
- Fuel Type, Transmission
- Engine Size, Mileage

### 4. Key Insights Extracted
- Top-selling BMW models
- Best-performing regions
- Average price by model
- Fuel type preferences
- Sales trends over time

## Understanding the Results

### Model Performance Interpretation

**Classification Accuracy:**
- 90%+ = Excellent
- 80-90% = Good
- 70-80% = Fair
- <70% = Needs improvement

**Regression R-squared:**
- 0.9+ = Excellent fit
- 0.7-0.9 = Good fit
- 0.5-0.7 = Moderate fit
- <0.5 = Poor fit

### Important Variables
The script identifies which factors most influence sales:
- **Sales_Volume**: Strong indicator of classification
- **Price_USD**: Affects sales patterns
- **Year**: Temporal trends
- **Region**: Geographic preferences
- **Model**: Different models have different appeal

## Using the Models for Predictions

After running the script, three models are saved:
1. `rf_classification_model.rds` - Predicts High/Low sales
2. `rf_regression_model.rds` - Predicts sales volume
3. `price_prediction_model.rds` - Predicts price

### Example: Making New Predictions

```r
# Load a saved model
model <- readRDS("rf_classification_model.rds")

# Create new data
new_car <- data.frame(
  Year = 2024,
  Region = as.factor("North America"),
  Fuel_Type = as.factor("Electric"),
  Transmission = as.factor("Automatic"),
  Engine_Size_L = 2.5,
  Mileage_KM = 50000,
  Price_USD = 85000,
  Sales_Volume = 5000
)

# Make prediction
prediction <- predict(model, new_car)
print(prediction)
```

## Business Insights You Can Extract

### 1. Market Strategy
- Which regions to focus on for maximum sales
- Which models are most profitable
- Optimal pricing strategies

### 2. Inventory Planning
- Predict which models will sell well
- Forecast sales volume for different regions
- Plan production based on trends

### 3. Customer Preferences
- Fuel type trends (Electric vs Petrol vs Diesel)
- Transmission preferences (Manual vs Automatic)
- Color preferences by region

### 4. Pricing Optimization
- Predict fair market price for used BMWs
- Understand how mileage affects price
- Price sensitivity by model and region

## Customizing the Analysis

### Add More Variables
Modify the model formulas to include/exclude variables:
```r
# Example: Add Color to the model
model <- randomForest(Sales_Classification ~ Year + Region + Color + Fuel_Type, 
                      data = train_data)
```

### Tune Model Parameters
```r
# Random Forest with more trees
rf_model <- randomForest(Sales_Classification ~ ., 
                         data = train_data,
                         ntree = 500,  # Increase from 100
                         mtry = 4)     # Number of variables at each split
```

### Filter Data for Specific Analysis
```r
# Analyze only electric vehicles
electric_cars <- bmw_data %>% filter(Fuel_Type == "Electric")

# Analyze specific region
asia_sales <- bmw_data %>% filter(Region == "Asia")

# Recent years only
recent_data <- bmw_data %>% filter(Year >= 2020)
```

## Troubleshooting

### Common Issues

**Issue 1: Package not found**
```r
install.packages("package_name")
```

**Issue 2: File not found**
```r
# Check current working directory
getwd()

# Set correct directory
setwd("your/correct/path")

# List files in directory
list.files()
```

**Issue 3: Memory issues with large dataset**
```r
# Work with a sample
sample_data <- bmw_data[sample(nrow(bmw_data), 10000), ]
```

## Next Steps

1. **Experiment with different models**: Try decision trees, gradient boosting
2. **Feature engineering**: Create new variables (age = 2024 - Year)
3. **Time series analysis**: Analyze trends month-by-month
4. **Segment analysis**: Deep dive into specific models or regions
5. **Predictive analytics**: Build forecasting models for future sales

## Additional Resources

- R Documentation: `?function_name` (e.g., `?randomForest`)
- Caret Package Guide: https://topepo.github.io/caret/
- ggplot2 Visualization: https://ggplot2.tidyverse.org/

## Questions to Answer with This Data

1. What factors most influence high sales?
2. Which BMW models are declining/growing in popularity?
3. How does fuel type preference vary by region?
4. What's the optimal price point for maximum sales?
5. How does mileage affect resale price?
6. Which region shows most growth potential?
7. Are electric vehicles gaining market share?
8. What's the relationship between engine size and price?

---

**Happy Analyzing! 🚗📊**

