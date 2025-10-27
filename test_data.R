# Data Diagnostic Script
# ======================
# Run this script to check if your data loads correctly

cat("\n")
cat("========================================\n")
cat("  CAR PRICES DATA DIAGNOSTIC\n")
cat("========================================\n\n")

# Load required libraries
cat("Loading libraries...\n")
suppressPackageStartupMessages({
  library(tidyverse)
  library(lubridate)
})

# Check if file exists
cat("\n1. Checking if car_prices.csv exists...\n")
if (!file.exists("car_prices.csv")) {
  stop("ERROR: car_prices.csv not found in current directory!")
} else {
  cat("   ✓ File found!\n")
  file_info <- file.info("car_prices.csv")
  cat("   File size:", round(file_info$size / 1024 / 1024, 2), "MB\n")
}

# Load a sample of data
cat("\n2. Loading first 1000 rows...\n")
sample_data <- read_csv("car_prices.csv", n_max = 1000, show_col_types = FALSE)
cat("   ✓ Data loaded successfully!\n")
cat("   Rows:", nrow(sample_data), "\n")
cat("   Columns:", ncol(sample_data), "\n")

# Show column names
cat("\n3. Column names:\n")
print(names(sample_data))

# Check data types
cat("\n4. Data types:\n")
str(sample_data)

# Check for missing values
cat("\n5. Missing values in key columns:\n")
missing_summary <- sample_data %>%
  summarise(
    missing_sellingprice = sum(is.na(sellingprice)),
    missing_year = sum(is.na(year)),
    missing_odometer = sum(is.na(odometer)),
    missing_mmr = sum(is.na(mmr)),
    missing_make = sum(is.na(make))
  )
print(missing_summary)

# Test date parsing
cat("\n6. Testing date parsing...\n")
cat("   Sample date values:\n")
print(head(sample_data$saledate, 3))

cat("\n   Attempting to parse dates...\n")
test_dates <- sample_data %>%
  mutate(
    saledate_clean = str_replace(saledate, " GMT.*$", ""),
    saledate_parsed = parse_date_time(saledate_clean, 
                                       orders = c("a b d Y H:M:S", "Y-m-d"), 
                                       quiet = TRUE)
  )

successful_parses <- sum(!is.na(test_dates$saledate_parsed))
cat("   Successfully parsed:", successful_parses, "out of", nrow(test_dates), "dates\n")
cat("   Success rate:", round(successful_parses / nrow(test_dates) * 100, 2), "%\n")

if (successful_parses > 0) {
  cat("   ✓ Date parsing working!\n")
  cat("   Sample parsed dates:\n")
  print(head(test_dates$saledate_parsed[!is.na(test_dates$saledate_parsed)], 3))
} else {
  cat("   ✗ Date parsing failed!\n")
}

# Check price range
cat("\n7. Price statistics:\n")
price_stats <- sample_data %>%
  filter(!is.na(sellingprice), sellingprice > 0) %>%
  summarise(
    min_price = min(sellingprice),
    max_price = max(sellingprice),
    mean_price = mean(sellingprice),
    median_price = median(sellingprice)
  )
print(price_stats)

# Check year range
cat("\n8. Year range:\n")
year_range <- sample_data %>%
  filter(!is.na(year)) %>%
  summarise(
    min_year = min(year),
    max_year = max(year)
  )
print(year_range)

# Check top makes
cat("\n9. Top 10 makes in sample:\n")
top_makes <- sample_data %>%
  count(make, sort = TRUE) %>%
  head(10)
print(top_makes)

# Estimate how many rows will survive filtering
cat("\n10. Estimating data after filtering:\n")
filtered_sample <- sample_data %>%
  filter(!is.na(sellingprice),
         !is.na(year),
         !is.na(odometer),
         !is.na(mmr),
         sellingprice > 0,
         sellingprice < 200000,
         year >= 2000)

survival_rate <- nrow(filtered_sample) / nrow(sample_data)
cat("   Rows after filtering:", nrow(filtered_sample), "out of", nrow(sample_data), "\n")
cat("   Survival rate:", round(survival_rate * 100, 2), "%\n")

# Estimate for full dataset
cat("\n11. Projection for full dataset:\n")
full_file_size <- file.info("car_prices.csv")$size
estimated_rows <- round(full_file_size / 150)  # Rough estimate: 150 bytes per row
estimated_after_filter <- round(estimated_rows * survival_rate)

cat("   Estimated total rows:", format(estimated_rows, big.mark = ","), "\n")
cat("   Estimated after filtering:", format(estimated_after_filter, big.mark = ","), "\n")

if (estimated_after_filter < 100) {
  cat("   ✗ WARNING: May not have enough data for training!\n")
} else if (estimated_after_filter < 10000) {
  cat("   ⚠ CAUTION: Limited data - consider adjusting filters\n")
} else {
  cat("   ✓ Sufficient data for training!\n")
}

# Final summary
cat("\n========================================\n")
cat("DIAGNOSTIC SUMMARY\n")
cat("========================================\n")

issues_found <- 0

if (successful_parses / nrow(test_dates) < 0.5) {
  cat("⚠ Date parsing has low success rate\n")
  issues_found <- issues_found + 1
}

if (estimated_after_filter < 10000) {
  cat("⚠ Limited data after filtering\n")
  issues_found <- issues_found + 1
}

if (missing_summary$missing_sellingprice > nrow(sample_data) * 0.1) {
  cat("⚠ High rate of missing prices\n")
  issues_found <- issues_found + 1
}

if (issues_found == 0) {
  cat("\n✓ All checks passed! Your data looks good.\n")
  cat("  You can proceed with: source('analysis.R')\n")
} else {
  cat("\n", issues_found, "potential issue(s) found.\n")
  cat("  The analysis may still work, but results could be limited.\n")
}

cat("\n========================================\n\n")

