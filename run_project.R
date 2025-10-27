# Run Car Prices Analysis Project
# ================================
# This script runs the complete workflow

cat("\n")
cat("========================================\n")
cat("  CAR PRICES ANALYSIS PROJECT\n")
cat("========================================\n\n")

# Check if car_prices.csv exists
if (!file.exists("car_prices.csv")) {
  stop("ERROR: car_prices.csv not found in the current directory!")
}

cat("✓ Data file found\n\n")

# Check if analysis results exist
if (!file.exists("analysis_results.RData")) {
  cat("Analysis results not found. Running analysis first...\n")
  cat("This may take 5-10 minutes. Please wait...\n\n")
  
  cat("========================================\n")
  cat("STEP 1: DATA ANALYSIS AND MODEL TRAINING\n")
  cat("========================================\n\n")
  
  source("analysis.R")
  
  cat("\n✓ Analysis complete!\n\n")
} else {
  cat("✓ Analysis results found (analysis_results.RData)\n")
  cat("  To re-run analysis, delete analysis_results.RData\n\n")
}

cat("========================================\n")
cat("STEP 2: LAUNCHING SHINY DASHBOARD\n")
cat("========================================\n\n")

cat("Starting Shiny application...\n")
cat("The dashboard will open in your web browser.\n")
cat("Press Ctrl+C or Esc to stop the application.\n\n")

# Small delay for user to read messages
Sys.sleep(2)

# Launch Shiny app
shiny::runApp("app.R")

