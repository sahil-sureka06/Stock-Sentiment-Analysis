# ============================================================================
# main.R
# Master Script - Run Complete Pipeline
# Project: Data Science-Based Stock Trend Prediction Using Sentiment Analysis
# ============================================================================

cat("================================================================\n")
cat("  Stock Trend Prediction Using Sentiment Analysis & Market Data\n")
cat("  Complete Data Science Pipeline\n")
cat("================================================================\n\n")

start_time <- Sys.time()

# Set working directory to project root
# setwd("/path/to/pds project")  # Uncomment and set your path

# ---- Run Pipeline Steps Sequentially ----

cat("STEP 1/5: Setup & Data Collection\n")
source("R/01_setup_and_data.R")

cat("\n\nSTEP 2/5: Exploratory Data Analysis\n")
source("R/02_eda.R")

cat("\n\nSTEP 3/5: Preprocessing & Sentiment Analysis\n")
source("R/03_preprocessing_sentiment.R")

cat("\n\nSTEP 4/5: Model Training\n")
source("R/04_modeling.R")

cat("\n\nSTEP 5/5: Model Evaluation\n")
source("R/05_evaluation.R")

# ---- Pipeline Summary ----
end_time <- Sys.time()
elapsed <- difftime(end_time, start_time, units = "mins")

cat("\n\n================================================================\n")
cat("  PIPELINE COMPLETE\n")
cat("================================================================\n")
cat(sprintf("  Total execution time: %.1f minutes\n", as.numeric(elapsed)))
cat(sprintf("  Stock symbol: %s\n", stock_symbol))
cat(sprintf("  Date range: %s to %s\n", start_date, end_date))
cat(sprintf("  Total observations: %d\n", nrow(merged_df)))
cat(sprintf("  Features engineered: %d\n", length(feature_cols)))
cat(sprintf("  Models trained: 4 (LR, RF, XGBoost, ARIMA)\n"))
cat("================================================================\n")
cat("\nOutputs:\n")
cat("  data/       - Raw and processed datasets\n")
cat("  output/     - Trained models and comparison results\n")
cat("  output/plots/ - All visualizations (17 plots)\n")
cat("\nTo launch the dashboard, run:\n")
cat("  shiny::runApp('dashboard')\n")
cat("================================================================\n")
