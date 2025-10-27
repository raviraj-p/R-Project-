# FIXED VERSION - Run This Now!
# ================================
# The analysis.R file has been updated to fix BOTH errors:
# 
# FIXES APPLIED:
# 1. Fixed date parsing issues (removed GMT timezone causing failures)
# 2. Normalized all text to lowercase (prevent duplicate categories)
# 3. Reduced categorical variables to max 40 categories (RF limit is 53)
#    - Top 40 makes kept, others grouped as "other"
#    - Top 40 states kept, others grouped as "other"
# 4. Added validation checks before training
# 5. Added detailed diagnostics output
#
# ================================

cat("\n")
cat("========================================\n")
cat("  RUNNING FIXED ANALYSIS\n")
cat("========================================\n\n")

# Clear any existing data to ensure fresh start
rm(list = ls())
gc()

cat("✓ Environment cleared\n")
cat("✓ Starting fresh analysis with fixes\n\n")

# Run the updated analysis
source("analysis.R")

cat("\n")
cat("========================================\n")
cat("  ANALYSIS COMPLETE!\n")
cat("========================================\n\n")

cat("Next step: Launch the dashboard\n")
cat("Run: shiny::runApp('app.R')\n\n")

