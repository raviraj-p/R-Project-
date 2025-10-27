# Car Prices Analysis and Modeling
# =====================================

# Load required libraries
library(tidyverse)
library(lubridate)
library(caret)
library(randomForest)
library(corrplot)
library(scales)

# Set seed for reproducibility
set.seed(123)

# ========================================
# 1. DATA LOADING AND INITIAL EXPLORATION
# ========================================

cat("Loading car prices data...\n")
car_data <- read_csv("car_prices.csv", 
                     col_types = cols(
                       year = col_integer(),
                       make = col_character(),
                       model = col_character(),
                       trim = col_character(),
                       body = col_character(),
                       transmission = col_character(),
                       vin = col_character(),
                       state = col_character(),
                       condition = col_double(),
                       odometer = col_integer(),
                       color = col_character(),
                       interior = col_character(),
                       seller = col_character(),
                       mmr = col_integer(),
                       sellingprice = col_integer(),
                       saledate = col_character()
                     ))

cat("Data loaded successfully!\n")
cat("Total rows:", nrow(car_data), "\n")
cat("Total columns:", ncol(car_data), "\n\n")

# ========================================
# 2. DATA CLEANING AND PREPROCESSING
# ========================================

cat("Starting data preprocessing...\n")

# STEP 1: Normalize ALL text columns to lowercase and trim whitespace
# This ensures consistency across the entire dataset
cat("Normalizing text fields to lowercase...\n")
car_data_normalized <- car_data %>%
  mutate(
    # Normalize all character/text columns to lowercase and trim whitespace
    make = tolower(trimws(make)),
    model = tolower(trimws(model)),
    trim = tolower(trimws(trim)),
    body = tolower(trimws(body)),
    transmission = tolower(trimws(transmission)),
    vin = tolower(trimws(vin)),
    state = tolower(trimws(state)),
    color = tolower(trimws(color)),
    interior = tolower(trimws(interior)),
    seller = tolower(trimws(seller))
  )

cat("✓ Text normalization complete\n")

# STEP 2: Remove rows with missing critical values and apply business rules
cat("Applying filters and cleaning data...\n")
car_data_clean <- car_data_normalized %>%
  filter(!is.na(sellingprice),
         !is.na(year),
         !is.na(odometer),
         !is.na(mmr),
         sellingprice > 0,
         sellingprice < 200000,  # Remove outliers
         year >= 2000) %>%
  mutate(
    # Clean and convert saledate - remove timezone info that causes parsing issues
    saledate_clean = str_replace(saledate, " GMT.*$", ""),
    saledate_parsed = parse_date_time(saledate_clean, orders = c("a b d Y H:M:S", "Y-m-d"), quiet = TRUE),
    
    # Extract year and month from parsed date, or use default if parsing failed
    sale_year = if_else(is.na(saledate_parsed), year, year(saledate_parsed)),
    sale_month = if_else(is.na(saledate_parsed), 6, month(saledate_parsed)),
    
    # Calculate car age at time of sale (use 0 if negative)
    car_age = pmax(0, sale_year - year),
    
    # Create price categories
    price_category = case_when(
      sellingprice < 10000 ~ "budget",
      sellingprice < 25000 ~ "mid-range",
      sellingprice < 50000 ~ "premium",
      TRUE ~ "luxury"
    ),
    
    # Calculate price difference from MMR
    price_diff = sellingprice - mmr,
    price_diff_pct = (price_diff / mmr) * 100,
    
    # Clean condition (fill missing with median)
    condition = if_else(is.na(condition), median(condition, na.rm = TRUE), condition)
  ) %>%
  # Remove temporary cleaning column
  select(-saledate_clean, -saledate_parsed)

cat("Cleaned data rows:", nrow(car_data_clean), "\n")
cat("Removed rows:", nrow(car_data) - nrow(car_data_clean), "\n\n")

# ========================================
# 3. EXPLORATORY DATA ANALYSIS
# ========================================

cat("Performing exploratory data analysis...\n")

# Summary statistics
summary_stats <- car_data_clean %>%
  summarise(
    mean_price = mean(sellingprice, na.rm = TRUE),
    median_price = median(sellingprice, na.rm = TRUE),
    sd_price = sd(sellingprice, na.rm = TRUE),
    mean_odometer = mean(odometer, na.rm = TRUE),
    median_odometer = median(odometer, na.rm = TRUE),
    mean_age = mean(car_age, na.rm = TRUE),
    total_sales = n()
  )

print("Summary Statistics:")
print(summary_stats)

# Top makes by volume
top_makes <- car_data_clean %>%
  count(make, sort = TRUE) %>%
  head(15)

# Average price by make (top 15)
avg_price_by_make <- car_data_clean %>%
  group_by(make) %>%
  summarise(
    avg_price = mean(sellingprice, na.rm = TRUE),
    median_price = median(sellingprice, na.rm = TRUE),
    count = n()
  ) %>%
  filter(count >= 100) %>%
  arrange(desc(avg_price)) %>%
  head(15)

# Price by body type
price_by_body <- car_data_clean %>%
  filter(!is.na(body)) %>%
  group_by(body) %>%
  summarise(
    avg_price = mean(sellingprice, na.rm = TRUE),
    median_price = median(sellingprice, na.rm = TRUE),
    count = n()
  ) %>%
  arrange(desc(avg_price))

# ========================================
# 4. FEATURE ENGINEERING FOR MODELING
# ========================================

cat("\nPreparing features for modeling...\n")

# Get top makes and states to reduce categorical variable cardinality
# Random Forest can't handle more than 53 categories per variable
# Note: Text is already normalized to lowercase in preprocessing step
top_makes <- car_data_clean %>%
  count(make, sort = TRUE) %>%
  head(40) %>%  # Keep top 40 makes
  pull(make)

top_states <- car_data_clean %>%
  count(state, sort = TRUE) %>%
  head(40) %>%  # Keep top 40 states
  pull(state)

cat("Keeping top", length(top_makes), "makes and", length(top_states), "states, grouping others as 'other'\n")

# Prepare modeling dataset
model_data <- car_data_clean %>%
  filter(!is.na(make), !is.na(body), !is.na(transmission), !is.na(state)) %>%
  mutate(
    # Log transform target variable for better model performance
    log_sellingprice = log(sellingprice + 1),
    
    # Group less common makes and states into "other"
    make = if_else(make %in% top_makes, make, "other"),
    state = if_else(state %in% top_states, state, "other"),
    
    # Encode categorical variables as factors
    make = factor(make),
    body = factor(body),
    transmission = factor(transmission),
    state = factor(state)
  ) %>%
  select(year, odometer, condition, car_age, mmr, 
         make, body, transmission, state, sellingprice, log_sellingprice)

# Remove any remaining NAs
model_data <- na.omit(model_data)

cat("Model dataset prepared with", nrow(model_data), "rows\n")

# Debug: Check number of factor levels
cat("Checking categorical variable levels:\n")
cat("  make:        ", nlevels(model_data$make), "levels\n")
cat("  body:        ", nlevels(model_data$body), "levels\n")
cat("  transmission:", nlevels(model_data$transmission), "levels\n")
cat("  state:       ", nlevels(model_data$state), "levels\n")

# Check if we have enough data
if (nrow(model_data) < 100) {
  stop("ERROR: Not enough data after cleaning. Only ", nrow(model_data), " rows remaining. 
       Please check your car_prices.csv file and date format.")
}

# Check for categorical variables with too many levels
max_levels_allowed <- 53
if (nlevels(model_data$make) > max_levels_allowed) {
  stop("ERROR: 'make' has ", nlevels(model_data$make), " levels (max: ", max_levels_allowed, ")")
}
if (nlevels(model_data$body) > max_levels_allowed) {
  stop("ERROR: 'body' has ", nlevels(model_data$body), " levels (max: ", max_levels_allowed, ")")
}
if (nlevels(model_data$transmission) > max_levels_allowed) {
  stop("ERROR: 'transmission' has ", nlevels(model_data$transmission), " levels (max: ", max_levels_allowed, ")")
}
if (nlevels(model_data$state) > max_levels_allowed) {
  stop("ERROR: 'state' has ", nlevels(model_data$state), " levels (max: ", max_levels_allowed, ")")
}
cat("✓ All categorical variables within Random Forest limits\n")

# ========================================
# 5. MODEL TRAINING
# ========================================

cat("\nTraining predictive model...\n")

# Sample for faster training (use 50,000 rows, or less if dataset is smaller)
sample_size <- min(50000, nrow(model_data))
cat("Using sample size of", sample_size, "rows for training\n")

# Ensure we have enough data for sampling
if (sample_size < 100) {
  stop("ERROR: Not enough data for model training. Need at least 100 rows, have ", sample_size)
}

model_sample <- model_data %>%
  sample_n(sample_size)

# Split into train and test sets (80/20)
train_index <- createDataPartition(model_sample$log_sellingprice, p = 0.8, list = FALSE)
train_data <- model_sample[train_index, ]
test_data <- model_sample[-train_index, ]

cat("Training set size:", nrow(train_data), "\n")
cat("Test set size:", nrow(test_data), "\n")

# Train Random Forest model
cat("\nTraining Random Forest model (this may take a few minutes)...\n")

rf_model <- randomForest(
  log_sellingprice ~ year + odometer + condition + car_age + mmr + 
                     make + body + transmission + state,
  data = train_data,
  ntree = 100,
  mtry = 4,
  importance = TRUE,
  na.action = na.omit
)

cat("Model training complete!\n")

# ========================================
# 6. MODEL EVALUATION
# ========================================

cat("\nEvaluating model performance...\n")

# Make predictions
predictions <- predict(rf_model, test_data)
predictions_original <- exp(predictions) - 1  # Transform back from log scale

# Calculate metrics
actual <- test_data$sellingprice
mae <- mean(abs(predictions_original - actual))
rmse <- sqrt(mean((predictions_original - actual)^2))
r_squared <- cor(predictions_original, actual)^2
mape <- mean(abs((actual - predictions_original) / actual)) * 100

cat("\nModel Performance Metrics:\n")
cat("MAE (Mean Absolute Error):", round(mae, 2), "\n")
cat("RMSE (Root Mean Square Error):", round(rmse, 2), "\n")
cat("R-squared:", round(r_squared, 4), "\n")
cat("MAPE (Mean Absolute Percentage Error):", round(mape, 2), "%\n")

# Variable importance
var_importance <- importance(rf_model)
var_importance_df <- data.frame(
  Variable = rownames(var_importance),
  Importance = var_importance[, 1]
) %>%
  arrange(desc(Importance))

cat("\nTop 10 Most Important Features:\n")
print(head(var_importance_df, 10))

# ========================================
# 7. SAVE RESULTS FOR SHINY APP
# ========================================

cat("\nSaving results for Shiny application...\n")

# Save cleaned data sample for app (50,000 rows)
app_data_sample <- car_data_clean %>%
  sample_n(min(50000, nrow(car_data_clean)))

save(
  car_data_clean,
  app_data_sample,
  summary_stats,
  top_makes,
  avg_price_by_make,
  price_by_body,
  rf_model,
  var_importance_df,
  mae, rmse, r_squared, mape,
  file = "analysis_results.RData"
)

cat("\nAnalysis complete! Results saved to analysis_results.RData\n")
cat("You can now run the Shiny app using: shiny::runApp('app.R')\n")

