# ================================================================================
# BMW Sales Dashboard Launcher
# ================================================================================
# Run this script to launch the interactive dashboard
# ================================================================================

cat("
╔══════════════════════════════════════════════════════════════════════╗
║                   BMW SALES ANALYTICS DASHBOARD                      ║
║                         Launcher Script                              ║
╚══════════════════════════════════════════════════════════════════════╝
\n")

# Check if required packages are installed
required_packages <- c("shiny", "shinydashboard", "DT", "plotly", 
                       "tidyverse", "randomForest", "caret")

cat("Checking required packages...\n")

missing_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]

if(length(missing_packages) > 0) {
  cat("\nMissing packages detected:", paste(missing_packages, collapse = ", "), "\n")
  cat("Installing missing packages...\n\n")
  
  install.packages(missing_packages, dependencies = TRUE)
  
  cat("\n✓ All packages installed successfully!\n\n")
} else {
  cat("✓ All required packages are already installed!\n\n")
}

# Check if CSV file exists
if(!file.exists("BMW sales data (2010-2024) (1).csv")) {
  cat("⚠ WARNING: BMW sales data CSV file not found!\n")
  cat("Please make sure 'BMW sales data (2010-2024) (1).csv' is in this directory.\n")
  cat("Current directory:", getwd(), "\n")
  stop("Data file not found")
}

cat("✓ Data file found!\n\n")

# Launch the dashboard
cat("
═══════════════════════════════════════════════════════════════════════
                        LAUNCHING DASHBOARD...
═══════════════════════════════════════════════════════════════════════

The dashboard will open in your default web browser.
Training machine learning models... Please wait 30-60 seconds.

Once loaded, you'll see:
  📊 Interactive dashboards
  📈 Beautiful visualizations  
  🤖 AI prediction tools
  💰 Price estimator
  🔮 Sales forecaster

Press Ctrl+C in this console to stop the server.

═══════════════════════════════════════════════════════════════════════
\n")

# Run the Shiny app
library(shiny)
runApp("app.R", launch.browser = TRUE)

