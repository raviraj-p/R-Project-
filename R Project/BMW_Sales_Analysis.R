# ================================================================================
# BMW Sales Data Analysis and Modeling
# ================================================================================
# This script provides comprehensive analysis and modeling for BMW sales data
# ================================================================================

# 1. INSTALL AND LOAD REQUIRED PACKAGES
# ================================================================================
# Uncomment the lines below if you need to install packages
install.packages(c("tidyverse", "caret", "randomForest", "e1071", 
                    "corrplot", "ggplot2", "dplyr", "caTools"))

library(tidyverse)      # Data manipulation and visualization
library(caret)          # Machine learning framework
library(randomForest)   # Random Forest algorithm
library(e1071)          # SVM and other ML algorithms
library(corrplot)       # Correlation plots
library(caTools)        # Data splitting

# 2. LOAD AND EXPLORE DATA
# ================================================================================
cat("\n=== LOADING DATA ===\n")
# Read the CSV file
bmw_data <- read.csv("BMW sales data (2010-2024) (1).csv", stringsAsFactors = FALSE)

# Display basic information
cat("\nDataset Dimensions:\n")
print(dim(bmw_data))

cat("\nFirst few rows:\n")
print(head(bmw_data))

cat("\nData Structure:\n")
str(bmw_data)

cat("\nSummary Statistics:\n")
summary(bmw_data)

cat("\nMissing Values:\n")
print(colSums(is.na(bmw_data)))

cat("\nUnique Values per Column:\n")
print(sapply(bmw_data, function(x) length(unique(x))))

# 3. DATA PREPROCESSING
# ================================================================================
cat("\n=== DATA PREPROCESSING ===\n")

# Convert categorical variables to factors
bmw_data$Model <- as.factor(bmw_data$Model)
bmw_data$Region <- as.factor(bmw_data$Region)
bmw_data$Color <- as.factor(bmw_data$Color)
bmw_data$Fuel_Type <- as.factor(bmw_data$Fuel_Type)
bmw_data$Transmission <- as.factor(bmw_data$Transmission)
bmw_data$Sales_Classification <- as.factor(bmw_data$Sales_Classification)

# Check for any remaining missing values
if(sum(is.na(bmw_data)) > 0) {
  bmw_data <- na.omit(bmw_data)
  cat("Missing values removed\n")
}

cat("\nProcessed data structure:\n")
str(bmw_data)

# 4. EXPLORATORY DATA ANALYSIS (EDA)
# ================================================================================
cat("\n=== EXPLORATORY DATA ANALYSIS ===\n")

# Create visualizations directory
if(!dir.exists("plots")) {
  dir.create("plots")
}

# 4.1 Sales Distribution by Classification
png("plots/01_sales_classification_distribution.png", width=800, height=600)
ggplot(bmw_data, aes(x=Sales_Classification, fill=Sales_Classification)) +
  geom_bar() +
  geom_text(stat='count', aes(label=..count..), vjust=-0.5) +
  labs(title="Distribution of Sales Classification", 
       x="Sales Classification", y="Count") +
  theme_minimal()
dev.off()

# 4.2 Sales Volume by Model
png("plots/02_sales_by_model.png", width=1000, height=600)
bmw_data %>%
  group_by(Model) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  ggplot(aes(x=reorder(Model, -Total_Sales), y=Total_Sales, fill=Model)) +
  geom_bar(stat="identity") +
  labs(title="Total Sales Volume by BMW Model", 
       x="Model", y="Total Sales Volume") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle=45, hjust=1))
dev.off()

# 4.3 Sales Volume by Region
png("plots/03_sales_by_region.png", width=1000, height=600)
bmw_data %>%
  group_by(Region) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  ggplot(aes(x=reorder(Region, -Total_Sales), y=Total_Sales, fill=Region)) +
  geom_bar(stat="identity") +
  labs(title="Total Sales Volume by Region", 
       x="Region", y="Total Sales Volume") +
  theme_minimal()
dev.off()

# 4.4 Price Distribution by Model
png("plots/04_price_distribution_by_model.png", width=1000, height=600)
ggplot(bmw_data, aes(x=Model, y=Price_USD, fill=Model)) +
  geom_boxplot() +
  labs(title="Price Distribution by BMW Model", 
       x="Model", y="Price (USD)") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle=45, hjust=1))
dev.off()

# 4.5 Sales Trend Over Years
png("plots/05_sales_trend_over_years.png", width=1000, height=600)
bmw_data %>%
  group_by(Year) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  ggplot(aes(x=Year, y=Total_Sales)) +
  geom_line(color="blue", size=1.2) +
  geom_point(size=3, color="red") +
  labs(title="BMW Sales Trend Over Years (2010-2024)", 
       x="Year", y="Total Sales Volume") +
  theme_minimal()
dev.off()

# 4.6 Correlation Matrix for Numeric Variables
png("plots/06_correlation_matrix.png", width=800, height=800)
numeric_vars <- bmw_data %>% select_if(is.numeric)
cor_matrix <- cor(numeric_vars)
corrplot(cor_matrix, method="color", type="upper", 
         addCoef.col="black", tl.col="black", tl.srt=45,
         title="Correlation Matrix of Numeric Variables")
dev.off()

# 4.7 Sales by Fuel Type
png("plots/07_sales_by_fuel_type.png", width=1000, height=600)
bmw_data %>%
  group_by(Fuel_Type) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  ggplot(aes(x=reorder(Fuel_Type, -Total_Sales), y=Total_Sales, fill=Fuel_Type)) +
  geom_bar(stat="identity") +
  labs(title="Total Sales Volume by Fuel Type", 
       x="Fuel Type", y="Total Sales Volume") +
  theme_minimal()
dev.off()

# 4.8 Price vs Mileage
png("plots/08_price_vs_mileage.png", width=1000, height=600)
ggplot(bmw_data, aes(x=Mileage_KM, y=Price_USD, color=Sales_Classification)) +
  geom_point(alpha=0.5) +
  geom_smooth(method="lm", se=FALSE) +
  labs(title="Price vs Mileage by Sales Classification", 
       x="Mileage (KM)", y="Price (USD)") +
  theme_minimal()
dev.off()

cat("\nAll visualizations saved in 'plots/' directory\n")

# 5. MODEL 1: CLASSIFICATION - PREDICT SALES CLASSIFICATION (HIGH/LOW)
# ================================================================================
cat("\n=== MODEL 1: SALES CLASSIFICATION PREDICTION ===\n")

set.seed(123)  # For reproducibility

# Split data into training and testing sets (70-30 split)
split <- sample.split(bmw_data$Sales_Classification, SplitRatio = 0.7)
train_data <- subset(bmw_data, split == TRUE)
test_data <- subset(bmw_data, split == FALSE)

cat(sprintf("Training set size: %d observations\n", nrow(train_data)))
cat(sprintf("Testing set size: %d observations\n", nrow(test_data)))

# 5.1 Logistic Regression Model
cat("\n--- Logistic Regression Model ---\n")
logistic_model <- glm(Sales_Classification ~ Year + Region + Fuel_Type + 
                      Transmission + Engine_Size_L + Mileage_KM + 
                      Price_USD + Sales_Volume,
                      data = train_data, family = binomial)

cat("\nModel Summary:\n")
print(summary(logistic_model))

# Predictions
logistic_pred <- predict(logistic_model, test_data, type = "response")
logistic_pred_class <- ifelse(logistic_pred > 0.5, "Low", "High")

# Confusion Matrix
logistic_cm <- confusionMatrix(as.factor(logistic_pred_class), 
                               test_data$Sales_Classification)
cat("\nLogistic Regression - Confusion Matrix:\n")
print(logistic_cm)

# 5.2 Random Forest Model
cat("\n--- Random Forest Model ---\n")
rf_model <- randomForest(Sales_Classification ~ Year + Region + Fuel_Type + 
                         Transmission + Engine_Size_L + Mileage_KM + 
                         Price_USD + Sales_Volume,
                         data = train_data, 
                         ntree = 100, 
                         importance = TRUE)

cat("\nRandom Forest Model:\n")
print(rf_model)

# Variable Importance
cat("\nVariable Importance:\n")
importance_df <- as.data.frame(importance(rf_model))
importance_df <- importance_df[order(-importance_df$MeanDecreaseGini), ]
print(importance_df)

# Plot Variable Importance
png("plots/09_random_forest_importance.png", width=1000, height=600)
varImpPlot(rf_model, main="Variable Importance in Random Forest Model")
dev.off()

# Predictions
rf_pred <- predict(rf_model, test_data)
rf_cm <- confusionMatrix(rf_pred, test_data$Sales_Classification)
cat("\nRandom Forest - Confusion Matrix:\n")
print(rf_cm)

# 5.3 Support Vector Machine (SVM)
cat("\n--- Support Vector Machine Model ---\n")
svm_model <- svm(Sales_Classification ~ Year + Region + Fuel_Type + 
                 Transmission + Engine_Size_L + Mileage_KM + 
                 Price_USD + Sales_Volume,
                 data = train_data, 
                 kernel = "radial")

# Predictions
svm_pred <- predict(svm_model, test_data)
svm_cm <- confusionMatrix(svm_pred, test_data$Sales_Classification)
cat("\nSVM - Confusion Matrix:\n")
print(svm_cm)

# 6. MODEL 2: REGRESSION - PREDICT SALES VOLUME
# ================================================================================
cat("\n=== MODEL 2: SALES VOLUME PREDICTION ===\n")

# Prepare data for regression
train_reg <- train_data
test_reg <- test_data

# 6.1 Linear Regression Model
cat("\n--- Linear Regression Model ---\n")
linear_model <- lm(Sales_Volume ~ Year + Region + Fuel_Type + Model +
                   Transmission + Engine_Size_L + Mileage_KM + Price_USD,
                   data = train_reg)

cat("\nLinear Model Summary:\n")
print(summary(linear_model))

# Predictions
linear_pred <- predict(linear_model, test_reg)

# Evaluation Metrics
linear_rmse <- sqrt(mean((test_reg$Sales_Volume - linear_pred)^2))
linear_mae <- mean(abs(test_reg$Sales_Volume - linear_pred))
linear_r2 <- summary(linear_model)$r.squared

cat(sprintf("\nLinear Regression Performance:\n"))
cat(sprintf("RMSE: %.2f\n", linear_rmse))
cat(sprintf("MAE: %.2f\n", linear_mae))
cat(sprintf("R-squared: %.4f\n", linear_r2))

# Plot Actual vs Predicted
png("plots/10_linear_regression_predictions.png", width=1000, height=600)
plot(test_reg$Sales_Volume, linear_pred, 
     main="Linear Regression: Actual vs Predicted Sales Volume",
     xlab="Actual Sales Volume", ylab="Predicted Sales Volume",
     pch=19, col=rgb(0,0,1,0.3))
abline(0, 1, col="red", lwd=2)
dev.off()

# 6.2 Random Forest Regression
cat("\n--- Random Forest Regression ---\n")
rf_reg_model <- randomForest(Sales_Volume ~ Year + Region + Fuel_Type + Model +
                              Transmission + Engine_Size_L + Mileage_KM + Price_USD,
                              data = train_reg,
                              ntree = 100,
                              importance = TRUE)

print(rf_reg_model)

# Predictions
rf_reg_pred <- predict(rf_reg_model, test_reg)

# Evaluation Metrics
rf_rmse <- sqrt(mean((test_reg$Sales_Volume - rf_reg_pred)^2))
rf_mae <- mean(abs(test_reg$Sales_Volume - rf_reg_pred))
rf_r2 <- 1 - (sum((test_reg$Sales_Volume - rf_reg_pred)^2) / 
              sum((test_reg$Sales_Volume - mean(test_reg$Sales_Volume))^2))

cat(sprintf("\nRandom Forest Regression Performance:\n"))
cat(sprintf("RMSE: %.2f\n", rf_rmse))
cat(sprintf("MAE: %.2f\n", rf_mae))
cat(sprintf("R-squared: %.4f\n", rf_r2))

# 7. MODEL 3: REGRESSION - PREDICT PRICE
# ================================================================================
cat("\n=== MODEL 3: PRICE PREDICTION ===\n")

# Linear Regression for Price
price_model <- lm(Price_USD ~ Year + Region + Fuel_Type + Model +
                  Transmission + Engine_Size_L + Mileage_KM,
                  data = train_reg)

cat("\nPrice Prediction Model Summary:\n")
print(summary(price_model))

# Predictions
price_pred <- predict(price_model, test_reg)

# Evaluation Metrics
price_rmse <- sqrt(mean((test_reg$Price_USD - price_pred)^2))
price_mae <- mean(abs(test_reg$Price_USD - price_pred))
price_r2 <- summary(price_model)$r.squared

cat(sprintf("\nPrice Prediction Performance:\n"))
cat(sprintf("RMSE: $%.2f\n", price_rmse))
cat(sprintf("MAE: $%.2f\n", price_mae))
cat(sprintf("R-squared: %.4f\n", price_r2))

# Plot Actual vs Predicted
png("plots/11_price_prediction.png", width=1000, height=600)
plot(test_reg$Price_USD, price_pred,
     main="Price Prediction: Actual vs Predicted",
     xlab="Actual Price (USD)", ylab="Predicted Price (USD)",
     pch=19, col=rgb(0,0,1,0.3))
abline(0, 1, col="red", lwd=2)
dev.off()

# 8. MODEL COMPARISON AND SUMMARY
# ================================================================================
cat("\n=== MODEL COMPARISON SUMMARY ===\n\n")

cat("CLASSIFICATION MODELS (Predicting Sales Classification):\n")
cat(sprintf("%-25s Accuracy: %.4f\n", "Logistic Regression:", 
            logistic_cm$overall['Accuracy']))
cat(sprintf("%-25s Accuracy: %.4f\n", "Random Forest:", 
            rf_cm$overall['Accuracy']))
cat(sprintf("%-25s Accuracy: %.4f\n", "SVM:", 
            svm_cm$overall['Accuracy']))

cat("\nREGRESSION MODELS (Predicting Sales Volume):\n")
cat(sprintf("%-25s RMSE: %.2f, R²: %.4f\n", "Linear Regression:", 
            linear_rmse, linear_r2))
cat(sprintf("%-25s RMSE: %.2f, R²: %.4f\n", "Random Forest:", 
            rf_rmse, rf_r2))

cat("\nREGRESSION MODEL (Predicting Price):\n")
cat(sprintf("%-25s RMSE: $%.2f, R²: %.4f\n", "Linear Regression:", 
            price_rmse, price_r2))

# 9. KEY INSIGHTS AND RECOMMENDATIONS
# ================================================================================
cat("\n=== KEY INSIGHTS ===\n\n")

# Top selling models
top_models <- bmw_data %>%
  group_by(Model) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  arrange(desc(Total_Sales)) %>%
  head(3)

cat("Top 3 Best-Selling Models:\n")
print(top_models)

# Best performing regions
top_regions <- bmw_data %>%
  group_by(Region) %>%
  summarise(Total_Sales = sum(Sales_Volume)) %>%
  arrange(desc(Total_Sales)) %>%
  head(3)

cat("\nTop 3 Best-Performing Regions:\n")
print(top_regions)

# Average price by model
avg_price <- bmw_data %>%
  group_by(Model) %>%
  summarise(Avg_Price = mean(Price_USD)) %>%
  arrange(desc(Avg_Price))

cat("\nAverage Price by Model:\n")
print(avg_price)

# Fuel type preferences
fuel_preference <- bmw_data %>%
  group_by(Fuel_Type) %>%
  summarise(Count = n(), Total_Sales = sum(Sales_Volume)) %>%
  arrange(desc(Total_Sales))

cat("\nFuel Type Distribution:\n")
print(fuel_preference)

cat("\n=== ANALYSIS COMPLETE ===\n")
cat("\nAll plots have been saved in the 'plots/' directory.\n")
cat("Models have been trained and evaluated.\n")
cat("You can now use these models for predictions on new data.\n\n")

# 10. SAVE MODELS FOR FUTURE USE
# ================================================================================
cat("Saving models...\n")
saveRDS(rf_model, "rf_classification_model.rds")
saveRDS(rf_reg_model, "rf_regression_model.rds")
saveRDS(price_model, "price_prediction_model.rds")
cat("Models saved successfully!\n")
cat("\nTo load models later, use:\n")
cat("  model <- readRDS('rf_classification_model.rds')\n\n")

