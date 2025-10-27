# Car Prices Analysis and Prediction System

A comprehensive R-based data analysis and machine learning project for predicting car prices with an interactive Shiny dashboard.

## 📋 Project Overview

This project analyzes a large dataset of car sales to:
- Perform exploratory data analysis (EDA)
- Build a predictive model for car prices
- Provide an interactive web interface for insights and predictions

## 🚀 Features

### 1. Data Analysis (`analysis.R`)
- **Data Cleaning**: Handles missing values, outliers, and data type conversions
- **Feature Engineering**: Creates derived features like car age, price categories, and price differentials
- **Statistical Analysis**: Generates comprehensive summary statistics
- **Model Training**: Trains a Random Forest model to predict car prices
- **Model Evaluation**: Provides metrics including MAE, RMSE, R², and MAPE

### 2. Interactive Dashboard (`app.R`)
- **📊 Dashboard**: Overview with key metrics and visualizations
- **📈 Market Analysis**: Detailed market trends and model performance
- **🤖 Price Predictor**: ML-powered tool to predict car prices
- **📋 Data Explorer**: Interactive table to browse and filter data
- **ℹ️ About**: Project information and documentation

## 📦 Installation

### Prerequisites
- R (version 4.0 or higher)
- RStudio (recommended)

### Required Packages

Install the required R packages:

```r
# Install packages
install.packages(c(
  "tidyverse",      # Data manipulation and visualization
  "lubridate",      # Date handling
  "caret",          # Machine learning
  "randomForest",   # Random forest model
  "corrplot",       # Correlation plots
  "scales",         # Formatting
  "shiny",          # Web framework
  "shinydashboard", # Dashboard layout
  "plotly",         # Interactive plots
  "DT"              # Interactive tables
))
```

## 🎯 Usage

### Step 1: Run the Analysis

First, run the data analysis and model training script:

```r
source("analysis.R")
```

This will:
- Load and clean the `car_prices.csv` data
- Perform exploratory data analysis
- Train a Random Forest model
- Save results to `analysis_results.RData`

**Note**: This may take 5-10 minutes depending on your system.

### Step 2: Launch the Dashboard

Once the analysis is complete, launch the Shiny app:

```r
shiny::runApp("app.R")
```

Or in RStudio, open `app.R` and click the "Run App" button.

## 📊 Dashboard Features

### Dashboard Tab
- **Key Metrics**: Total sales, average price, median price, average mileage
- **Visualizations**: 
  - Price distribution histogram
  - Top manufacturers by volume
  - Average price by body type
  - Price vs odometer scatter plot

### Market Analysis Tab
- Top brands by average price
- Price category distribution
- Model performance metrics
- Feature importance rankings

### Price Predictor Tab
- Enter car specifications:
  - Make, year, body type, transmission
  - Odometer reading, condition rating
  - State, MMR value
- Get instant price predictions
- View confidence intervals
- Compare with MMR values

### Data Explorer Tab
- Browse the complete dataset
- Filter by make, body type, year range, price range
- Interactive table with sorting and search
- Export filtered results

## 📈 Model Details

### Algorithm
- **Model Type**: Random Forest Regressor
- **Target Variable**: Log-transformed selling price
- **Training Size**: 50,000 samples (80/20 train-test split)
- **Number of Trees**: 100

### Features Used
1. **Numerical**: Year, odometer, condition, car age, MMR
2. **Categorical**: Make, body type, transmission, state

### Performance Metrics
The model achieves strong predictive performance:
- **R²**: ~0.95-0.97 (explains 95-97% of price variance)
- **RMSE**: Typically $2,000-$3,000
- **MAE**: Typically $1,500-$2,500
- **MAPE**: ~8-12%

### Feature Importance
Most important factors affecting price:
1. MMR (Manheim Market Report) value
2. Car age
3. Make/Brand
4. Body type
5. Year
6. Odometer reading

## 📁 Project Structure

```
R Project @/
├── car_prices.csv          # Raw data file (not included in repo)
├── analysis.R              # Data analysis and model training script
├── app.R                   # Shiny dashboard application
├── analysis_results.RData  # Generated analysis results (after running analysis.R)
├── README.md               # This file
└── requirements.txt        # R package dependencies
```

## 🎨 Technologies Used

- **R**: Statistical computing and data analysis
- **tidyverse**: Modern data manipulation (dplyr, ggplot2, tidyr, readr)
- **caret**: Machine learning framework
- **randomForest**: Ensemble learning algorithm
- **Shiny**: Interactive web applications
- **shinydashboard**: Dashboard framework
- **plotly**: Interactive visualizations
- **DT**: Interactive data tables

## 📊 Dataset Information

The dataset contains car sales records with the following features:
- **Vehicle Info**: Year, make, model, trim, body type, transmission, VIN
- **Condition**: Condition rating (1-50), odometer reading, color, interior
- **Price Data**: Selling price, MMR value
- **Sale Info**: Sale date, state, seller
- **Size**: 558,738+ records

## 🔍 Key Insights

From the analysis, we discover:
1. **Luxury brands** (BMW, Mercedes, Porsche) command highest average prices
2. **Convertibles and SUVs** tend to be more expensive than sedans
3. **Odometer reading** shows strong negative correlation with price
4. **MMR value** is the strongest predictor of selling price
5. **Car age** significantly impacts depreciation

## 🛠️ Troubleshooting

### Common Issues

**Issue**: "Please run analysis.R first to generate the required data!"
- **Solution**: Run `source("analysis.R")` before launching the Shiny app

**Issue**: Package installation errors
- **Solution**: Update R to the latest version and try again

**Issue**: App runs slowly
- **Solution**: The app uses a sample of 50,000 records for performance. Adjust in `analysis.R` if needed.

**Issue**: Memory errors
- **Solution**: Reduce `sample_size` in `analysis.R` (line 109)

## 📝 Future Enhancements

Potential improvements:
- [ ] Add more sophisticated models (XGBoost, LightGBM)
- [ ] Include model comparison tools
- [ ] Add time series forecasting
- [ ] Implement batch prediction upload
- [ ] Add export functionality for reports
- [ ] Include VIN decoder for automatic feature extraction
- [ ] Add geographical price heatmaps

## 🤝 Contributing

Contributions are welcome! Feel free to:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is provided as-is for educational and analytical purposes.

## 👤 Author

Created with ❤️ using R and Shiny

---

**Happy Analyzing! 🚗💰📊**

"# R-Project-" 
