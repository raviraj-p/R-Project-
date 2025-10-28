# ================================================================================
# BMW Sales Data - Simple Starter Script for Beginners
# ================================================================================
# This is a simplified version to get started quickly
# Run this first to understand your data before the full analysis
# ================================================================================

# STEP 1: Install packages (run once, then comment out)
# ================================================================================
# Uncomment these lines if you haven't installed the packages yet:
# install.packages("tidyverse")
# install.packages("caret")
# install.packages("randomForest")

# STEP 2: Load Libraries
# ================================================================================
library(tidyverse)
library(caret)
library(randomForest)

# STEP 3: Load Your Data
# ================================================================================
cat("Loading BMW sales data...\n")
bmw_data <- read.csv("BMW sales data (2010-2024) (1).csv")

# Quick look at the data
cat("\n=== DATA OVERVIEW ===\n")
cat(sprintf("Total rows: %d\n", nrow(bmw_data)))
cat(sprintf("Total columns: %d\n", ncol(bmw_data)))
cat("\nColumn names:\n")
print(names(bmw_data))

# Show first 10 rows
cat("\nFirst 10 rows:\n")
print(head(bmw_data, 10))

# STEP 4: Basic Statistics
# ================================================================================
cat("\n=== BASIC STATISTICS ===\n")

# Average price
cat(sprintf("Average BMW Price: $%.2f\n", mean(bmw_data$Price_USD)))
cat(sprintf("Min Price: $%.2f\n", min(bmw_data$Price_USD)))
cat(sprintf("Max Price: $%.2f\n", max(bmw_data$Price_USD)))

# Average sales volume
cat(sprintf("\nAverage Sales Volume: %.0f units\n", mean(bmw_data$Sales_Volume)))

# Sales classification distribution
cat("\nSales Classification:\n")
print(table(bmw_data$Sales_Classification))

# STEP 5: Simple Visualizations
# ================================================================================
cat("\n=== CREATING VISUALIZATIONS ===\n")

# Create a simple bar chart - Sales by Model
barplot(table(bmw_data$Model),
        main = "Number of Records by BMW Model",
        xlab = "Model",
        ylab = "Count",
        col = rainbow(length(unique(bmw_data$Model))),
        las = 2)  # Rotate labels

# Price distribution histogram
hist(bmw_data$Price_USD,
     main = "Distribution of BMW Prices",
     xlab = "Price (USD)",
     col = "lightblue",
     breaks = 30)

# Sales Volume distribution
hist(bmw_data$Sales_Volume,
     main = "Distribution of Sales Volume",
     xlab = "Sales Volume",
     col = "lightgreen",
     breaks = 30)

# STEP 6: Build a Simple Prediction Model
# ================================================================================
cat("\n=== BUILDING A SIMPLE MODEL ===\n")

# Convert categorical variables to factors
bmw_data$Sales_Classification <- as.factor(bmw_data$Sales_Classification)
bmw_data$Region <- as.factor(bmw_data$Region)
bmw_data$Fuel_Type <- as.factor(bmw_data$Fuel_Type)
bmw_data$Transmission <- as.factor(bmw_data$Transmission)

# Split data: 70% training, 30% testing
set.seed(123)  # For reproducibility
train_index <- sample(1:nrow(bmw_data), 0.7 * nrow(bmw_data))
train_data <- bmw_data[train_index, ]
test_data <- bmw_data[-train_index, ]

cat(sprintf("Training data: %d rows\n", nrow(train_data)))
cat(sprintf("Testing data: %d rows\n", nrow(test_data)))

# Build a Random Forest model to predict Sales Classification
cat("\nTraining Random Forest model...\n")
model <- randomForest(Sales_Classification ~ Price_USD + Sales_Volume + 
                      Year + Mileage_KM + Engine_Size_L,
                      data = train_data,
                      ntree = 50)  # Using 50 trees for speed

print(model)

# Make predictions on test data
predictions <- predict(model, test_data)

# Check accuracy
confusion_matrix <- confusionMatrix(predictions, test_data$Sales_Classification)
cat("\n=== MODEL ACCURACY ===\n")
cat(sprintf("Accuracy: %.2f%%\n", confusion_matrix$overall['Accuracy'] * 100))
cat("\nConfusion Matrix:\n")
print(confusion_matrix$table)

# STEP 7: Make a Sample Prediction
# ================================================================================
cat("\n=== EXAMPLE PREDICTION ===\n")

# Create a sample car to predict
sample_car <- data.frame(
  Year = 2023,
  Price_USD = 75000,
  Sales_Volume = 6000,
  Mileage_KM = 30000,
  Engine_Size_L = 3.0
)

# Predict
sample_prediction <- predict(model, sample_car)
cat("\nFor a 2023 BMW with:\n")
cat(sprintf("  - Price: $%.0f\n", sample_car$Price_USD))
cat(sprintf("  - Sales Volume: %.0f\n", sample_car$Sales_Volume))
cat(sprintf("  - Mileage: %.0f KM\n", sample_car$Mileage_KM))
cat(sprintf("  - Engine Size: %.1f L\n", sample_car$Engine_Size_L))
cat(sprintf("\nPredicted Sales Classification: %s\n", sample_prediction))

# STEP 8: Key Insights
# ================================================================================
cat("\n=== KEY INSIGHTS ===\n")

# Top 3 selling models
top_models <- bmw_data %>%
  group_by(Model) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  arrange(desc(Total_Sales)) %>%
  head(3)

cat("\nTop 3 Best-Selling Models:\n")
print(top_models)

# Best region
top_region <- bmw_data %>%
  group_by(Region) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  arrange(desc(Total_Sales)) %>%
  head(1)

cat(sprintf("\nBest Performing Region: %s (%.0f total sales)\n", 
            top_region$Region, top_region$Total_Sales))

# Most popular fuel type
top_fuel <- bmw_data %>%
  count(Fuel_Type) %>%
  arrange(desc(n)) %>%
  head(1)

cat(sprintf("Most Popular Fuel Type: %s (%d vehicles)\n", 
            top_fuel$Fuel_Type, top_fuel$n))

# STEP 9: Save Your Model
# ================================================================================
cat("\n=== SAVING MODEL ===\n")
saveRDS(model, "my_first_bmw_model.rds")
cat("Model saved as 'my_first_bmw_model.rds'\n")
cat("\nTo load it later, use: model <- readRDS('my_first_bmw_model.rds')\n")

cat("\n=== ANALYSIS COMPLETE! ===\n")
cat("\nNext steps:\n")
cat("1. Try changing the model variables\n")
cat("2. Experiment with different predictions\n")
cat("3. Run the full analysis: source('BMW_Sales_Analysis.R')\n")
cat("4. Read the guide: README_Analysis_Guide.md\n\n")

