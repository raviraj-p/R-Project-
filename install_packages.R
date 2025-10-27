# Install Required Packages
# ===========================
# Run this script once to install all required packages

cat("Installing required R packages...\n")
cat("This may take several minutes.\n\n")

# List of required packages
packages <- c(
  "tidyverse",
  "lubridate",
  "caret",
  "randomForest",
  "corrplot",
  "scales",
  "shiny",
  "shinydashboard",
  "plotly",
  "DT"
)

# Function to install packages if not already installed
install_if_missing <- function(package) {
  if (!require(package, character.only = TRUE, quietly = TRUE)) {
    cat(paste("Installing:", package, "...\n"))
    install.packages(package, dependencies = TRUE)
    cat(paste("✓", package, "installed successfully!\n\n"))
  } else {
    cat(paste("✓", package, "already installed\n"))
  }
}

# Install each package
for (pkg in packages) {
  tryCatch({
    install_if_missing(pkg)
  }, error = function(e) {
    cat(paste("✗ Error installing", pkg, ":", e$message, "\n"))
  })
}

cat("\n========================================\n")
cat("Package installation complete!\n")
cat("========================================\n\n")

# Verify installations
cat("Verifying installations...\n")
all_installed <- TRUE

for (pkg in packages) {
  if (require(pkg, character.only = TRUE, quietly = TRUE)) {
    cat(paste("✓", pkg, "\n"))
  } else {
    cat(paste("✗", pkg, "- FAILED\n"))
    all_installed <- FALSE
  }
}

cat("\n========================================\n")
if (all_installed) {
  cat("✓ All packages installed successfully!\n")
  cat("You can now run: source('analysis.R')\n")
} else {
  cat("✗ Some packages failed to install.\n")
  cat("Please try installing them manually.\n")
}
cat("========================================\n")

