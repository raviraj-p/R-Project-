# Quick Diagnostic - Check Category Counts
# =========================================
# Run this to see which variable has too many categories

cat("\nChecking categorical variable levels in model_data...\n\n")

# Check if model_data exists
if (!exists("model_data")) {
  cat("ERROR: model_data doesn't exist. Run analysis.R first up to the model_data creation.\n")
} else {
  
  cat("Number of levels in each categorical variable:\n")
  cat("================================================\n")
  
  cat("make:        ", nlevels(model_data$make), "levels\n")
  cat("body:        ", nlevels(model_data$body), "levels\n")
  cat("transmission:", nlevels(model_data$transmission), "levels\n")
  cat("state:       ", nlevels(model_data$state), "levels\n")
  
  cat("\n")
  
  # Show which ones exceed the limit
  if (nlevels(model_data$make) > 53) {
    cat("❌ make has", nlevels(model_data$make), "levels (exceeds 53)\n")
    cat("   Top 10 makes:\n")
    print(head(table(model_data$make), 10))
  }
  
  if (nlevels(model_data$body) > 53) {
    cat("❌ body has", nlevels(model_data$body), "levels (exceeds 53)\n")
    cat("   All body types:\n")
    print(table(model_data$body))
  }
  
  if (nlevels(model_data$transmission) > 53) {
    cat("❌ transmission has", nlevels(model_data$transmission), "levels (exceeds 53)\n")
  }
  
  if (nlevels(model_data$state) > 53) {
    cat("❌ state has", nlevels(model_data$state), "levels (exceeds 53)\n")
    cat("   Top 10 states:\n")
    print(head(table(model_data$state), 10))
  }
  
  cat("\n")
  cat("Random Forest limit: 53 categories per variable\n")
}

