# Generate Standalone Visualizations
# ====================================
# This script creates publication-ready visualizations
# Run after analysis.R completes

library(tidyverse)
library(scales)
library(gridExtra)

# Check if analysis results exist
if (!file.exists("analysis_results.RData")) {
  stop("Please run analysis.R first!")
}

# Load results
load("analysis_results.RData")

# Create output directory for plots
if (!dir.exists("visualizations")) {
  dir.create("visualizations")
}

cat("Generating visualizations...\n\n")

# ========================================
# 1. Price Distribution
# ========================================

cat("1. Creating price distribution plot...\n")

p1 <- car_data_clean %>%
  ggplot(aes(x = sellingprice)) +
  geom_histogram(bins = 60, fill = "#3c8dbc", color = "white", alpha = 0.8) +
  geom_vline(aes(xintercept = mean(sellingprice)), 
             color = "red", linetype = "dashed", size = 1) +
  geom_vline(aes(xintercept = median(sellingprice)), 
             color = "darkgreen", linetype = "dashed", size = 1) +
  scale_x_continuous(labels = dollar_format(), 
                     breaks = seq(0, 100000, 10000)) +
  scale_y_continuous(labels = comma_format()) +
  labs(title = "Distribution of Car Selling Prices",
       subtitle = "Red: Mean | Green: Median",
       x = "Selling Price",
       y = "Frequency") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        plot.subtitle = element_text(size = 12, color = "gray30"),
        axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("visualizations/01_price_distribution.png", p1, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 2. Top Manufacturers
# ========================================

cat("2. Creating top manufacturers plot...\n")

p2 <- top_makes %>%
  head(15) %>%
  ggplot(aes(x = reorder(make, n), y = n, fill = n)) +
  geom_col() +
  geom_text(aes(label = comma(n)), hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_y_continuous(labels = comma_format(), 
                     expand = expansion(mult = c(0, 0.15))) +
  scale_fill_gradient(low = "#3c8dbc", high = "#001f3f") +
  labs(title = "Top 15 Car Manufacturers by Sales Volume",
       x = "",
       y = "Number of Sales") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        legend.position = "none",
        panel.grid.major.y = element_blank())

ggsave("visualizations/02_top_manufacturers.png", p2, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 3. Average Price by Make
# ========================================

cat("3. Creating average price by make plot...\n")

p3 <- avg_price_by_make %>%
  ggplot(aes(x = reorder(make, avg_price), y = avg_price, fill = avg_price)) +
  geom_col() +
  geom_text(aes(label = dollar(round(avg_price, 0))), 
            hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_y_continuous(labels = dollar_format(),
                     expand = expansion(mult = c(0, 0.15))) +
  scale_fill_gradient(low = "#00c0ef", high = "#dd4b39") +
  labs(title = "Top 15 Premium Brands by Average Selling Price",
       subtitle = "Minimum 100 sales",
       x = "",
       y = "Average Selling Price") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        plot.subtitle = element_text(size = 12, color = "gray30"),
        legend.position = "none",
        panel.grid.major.y = element_blank())

ggsave("visualizations/03_avg_price_by_make.png", p3, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 4. Price by Body Type
# ========================================

cat("4. Creating price by body type plot...\n")

p4 <- price_by_body %>%
  ggplot(aes(x = reorder(body, avg_price), y = avg_price, fill = body)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = dollar(round(avg_price, 0))), 
            hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_y_continuous(labels = dollar_format(),
                     expand = expansion(mult = c(0, 0.15))) +
  scale_fill_brewer(palette = "Set3") +
  labs(title = "Average Selling Price by Vehicle Body Type",
       x = "",
       y = "Average Selling Price") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        panel.grid.major.y = element_blank())

ggsave("visualizations/04_price_by_body.png", p4, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 5. Price vs Odometer
# ========================================

cat("5. Creating price vs odometer plot...\n")

sample_for_plot <- car_data_clean %>%
  sample_n(min(10000, nrow(car_data_clean)))

p5 <- sample_for_plot %>%
  ggplot(aes(x = odometer, y = sellingprice)) +
  geom_point(alpha = 0.3, color = "#3c8dbc", size = 1) +
  geom_smooth(method = "lm", color = "red", se = TRUE, size = 1.5) +
  scale_x_continuous(labels = comma_format()) +
  scale_y_continuous(labels = dollar_format()) +
  labs(title = "Relationship: Odometer Reading vs Selling Price",
       subtitle = paste("Sample of", comma(nrow(sample_for_plot)), "vehicles"),
       x = "Odometer Reading (miles)",
       y = "Selling Price") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        plot.subtitle = element_text(size = 12, color = "gray30"))

ggsave("visualizations/05_price_vs_odometer.png", p5, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 6. Feature Importance
# ========================================

cat("6. Creating feature importance plot...\n")

p6 <- var_importance_df %>%
  head(10) %>%
  ggplot(aes(x = reorder(Variable, Importance), y = Importance, fill = Importance)) +
  geom_col() +
  geom_text(aes(label = round(Importance, 1)), 
            hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  scale_fill_gradient(low = "#f39c12", high = "#dd4b39") +
  labs(title = "Top 10 Most Important Features for Price Prediction",
       subtitle = "Random Forest Model - Variable Importance",
       x = "",
       y = "Importance Score") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        plot.subtitle = element_text(size = 12, color = "gray30"),
        legend.position = "none",
        panel.grid.major.y = element_blank())

ggsave("visualizations/06_feature_importance.png", p6, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 7. Price Categories
# ========================================

cat("7. Creating price categories plot...\n")

category_data <- car_data_clean %>%
  count(price_category) %>%
  mutate(pct = n / sum(n) * 100,
         price_category = factor(price_category, 
                                levels = c("Budget", "Mid-range", "Premium", "Luxury")))

p7 <- category_data %>%
  ggplot(aes(x = "", y = pct, fill = price_category)) +
  geom_bar(stat = "identity", width = 1, color = "white") +
  coord_polar("y", start = 0) +
  geom_text(aes(label = paste0(round(pct, 1), "%")), 
            position = position_stack(vjust = 0.5),
            size = 5, color = "white", fontface = "bold") +
  scale_fill_manual(values = c("#00c0ef", "#3c8dbc", "#f39c12", "#dd4b39")) +
  labs(title = "Distribution of Vehicles by Price Category",
       fill = "Price Category") +
  theme_void() +
  theme(plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
        legend.position = "right")

ggsave("visualizations/07_price_categories.png", p7, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 8. Year vs Price
# ========================================

cat("8. Creating year vs price plot...\n")

year_price <- car_data_clean %>%
  group_by(year) %>%
  summarise(
    avg_price = mean(sellingprice, na.rm = TRUE),
    median_price = median(sellingprice, na.rm = TRUE),
    count = n()
  ) %>%
  filter(count >= 100)

p8 <- year_price %>%
  ggplot(aes(x = year)) +
  geom_line(aes(y = avg_price, color = "Average"), size = 1.5) +
  geom_line(aes(y = median_price, color = "Median"), size = 1.5) +
  geom_point(aes(y = avg_price, color = "Average"), size = 3) +
  geom_point(aes(y = median_price, color = "Median"), size = 3) +
  scale_y_continuous(labels = dollar_format()) +
  scale_color_manual(values = c("Average" = "#dd4b39", "Median" = "#00a65a")) +
  labs(title = "Average and Median Selling Price by Model Year",
       x = "Model Year",
       y = "Selling Price",
       color = "Metric") +
  theme_minimal() +
  theme(plot.title = element_text(size = 16, face = "bold"),
        legend.position = "top")

ggsave("visualizations/08_year_vs_price.png", p8, 
       width = 10, height = 6, dpi = 300)

# ========================================
# 9. Model Performance Summary
# ========================================

cat("9. Creating model performance summary...\n")

metrics_data <- data.frame(
  Metric = c("R²", "RMSE", "MAE", "MAPE"),
  Value = c(r_squared, rmse, mae, mape),
  Label = c(
    sprintf("%.4f", r_squared),
    sprintf("$%s", format(round(rmse, 0), big.mark = ",")),
    sprintf("$%s", format(round(mae, 0), big.mark = ",")),
    sprintf("%.2f%%", mape)
  )
)

p9 <- ggplot(metrics_data, aes(x = Metric, y = 1, label = Label)) +
  geom_tile(aes(fill = Metric), color = "white", size = 2) +
  geom_text(size = 10, fontface = "bold", color = "white") +
  scale_fill_manual(values = c("#00c0ef", "#3c8dbc", "#f39c12", "#dd4b39")) +
  labs(title = "Model Performance Metrics",
       subtitle = "Random Forest Regression Model") +
  theme_void() +
  theme(plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
        plot.subtitle = element_text(size = 12, color = "gray30", hjust = 0.5),
        legend.position = "none",
        axis.text.x = element_text(size = 12, face = "bold"))

ggsave("visualizations/09_model_performance.png", p9, 
       width = 10, height = 4, dpi = 300)

# ========================================
# 10. Combined Dashboard
# ========================================

cat("10. Creating combined dashboard...\n")

# Create a combined view
dashboard <- grid.arrange(
  arrangeGrob(p1, p2, ncol = 2),
  arrangeGrob(p3, p4, ncol = 2),
  nrow = 2,
  top = textGrob("Car Prices Analysis Dashboard", 
                gp = gpar(fontsize = 20, fontface = "bold"))
)

ggsave("visualizations/10_dashboard_combined.png", dashboard, 
       width = 16, height = 12, dpi = 300)

# ========================================
# Summary
# ========================================

cat("\n========================================\n")
cat("✓ All visualizations generated!\n")
cat("========================================\n\n")
cat("Files saved in 'visualizations/' directory:\n")
cat("  01_price_distribution.png\n")
cat("  02_top_manufacturers.png\n")
cat("  03_avg_price_by_make.png\n")
cat("  04_price_by_body.png\n")
cat("  05_price_vs_odometer.png\n")
cat("  06_feature_importance.png\n")
cat("  07_price_categories.png\n")
cat("  08_year_vs_price.png\n")
cat("  09_model_performance.png\n")
cat("  10_dashboard_combined.png\n\n")
cat("Use these high-resolution images for presentations or reports!\n")

