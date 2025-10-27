# Quick Start Guide

Get your Car Prices Analysis Dashboard running in 3 simple steps!

## ⚡ Quick Start (3 Steps)

### Step 1: Install R Packages

Open R or RStudio and run:

```r
source("install_packages.R")
```

This will automatically install all required packages. Takes ~5 minutes.

### Step 2: Run the Complete Project

```r
source("run_project.R")
```

This will:
- ✓ Check for the data file
- ✓ Run the analysis (if needed)
- ✓ Launch the Shiny dashboard

### Step 3: Explore the Dashboard!

The dashboard will open in your browser. Explore:
- 📊 **Dashboard**: Key metrics and trends
- 📈 **Market Analysis**: Detailed insights
- 🤖 **Price Predictor**: Predict any car's price
- 📋 **Data Explorer**: Browse the dataset

---

## 🔧 Alternative: Manual Workflow

If you prefer to run steps manually:

### 1. Install Packages
```r
install.packages(c("tidyverse", "lubridate", "caret", "randomForest", 
                   "corrplot", "scales", "shiny", "shinydashboard", 
                   "plotly", "DT"))
```

### 2. Run Analysis
```r
source("analysis.R")
```

### 3. Launch Dashboard
```r
shiny::runApp("app.R")
```

---

## 📋 System Requirements

- **R**: Version 4.0 or higher
- **RAM**: At least 8GB recommended
- **Disk Space**: ~500MB for packages
- **Data File**: `car_prices.csv` must be in the project directory

---

## 🎯 Expected Outputs

After running `analysis.R`, you'll get:

1. **Console Output**:
   - Data loading statistics
   - Cleaning summary
   - Model training progress
   - Performance metrics

2. **Generated File**:
   - `analysis_results.RData` (contains all results)

3. **Key Metrics** (example):
   - R² ≈ 0.95-0.97
   - RMSE ≈ $2,000-$3,000
   - MAE ≈ $1,500-$2,500
   - MAPE ≈ 8-12%

---

## 🔍 Troubleshooting

### "car_prices.csv not found"
**Solution**: Make sure the CSV file is in the same directory as the R scripts.

### "Package installation failed"
**Solution**: 
```r
# Try installing individually
install.packages("tidyverse")
install.packages("shiny")
# etc.
```

### "Out of memory" error
**Solution**: Edit `analysis.R` and reduce `sample_size` from 50,000 to 20,000:
```r
sample_size <- min(20000, nrow(model_data))  # Line 109
```

### Shiny app won't start
**Solution**: 
1. Check that `analysis_results.RData` exists
2. If not, run `source("analysis.R")` first
3. Try: `shiny::runApp("app.R", port = 8888)`

---

## 💡 Tips

1. **First Time**: Analysis takes 5-10 minutes. Be patient!
2. **Re-running**: Delete `analysis_results.RData` to retrain the model
3. **Performance**: Dashboard uses 50k sample for speed. Full dataset available in Data Explorer
4. **Customization**: Edit `app.R` to change colors, layouts, or add features

---

## 📚 Next Steps

After running the project:

1. **Explore the Dashboard**: Click through all tabs
2. **Try the Predictor**: Enter different car specs
3. **Analyze Trends**: Look at price patterns by make/body type
4. **Read the README**: Detailed documentation in `README.md`

---

## 🆘 Need Help?

Check the main `README.md` for:
- Detailed feature descriptions
- Model architecture
- Dataset information
- Advanced troubleshooting

---

**Enjoy your Car Prices Analysis Dashboard! 🚗💰📊**

