# ============================================================================
# 01_setup_and_data.R
# Setup Environment & Data Collection
# Project: Data Science-Based Stock Trend Prediction Using Sentiment Analysis
# ============================================================================

# ---- 1. Install & Load Required Packages ------------------------------------

required_packages <- c(
  "tidyverse",      # Data manipulation & visualization

"quantmod",       # Stock data from Yahoo Finance
  "tidytext",       # Text mining & sentiment analysis
  "syuzhet",        # Sentiment scoring (NRC, AFINN, Bing)
  "caret",          # Machine learning framework
  "randomForest",   # Random Forest model
  "xgboost",        # XGBoost model
  "forecast",       # ARIMA & time series forecasting
  "corrplot",       # Correlation heatmap
  "plotly",         # Interactive charts
  "scales",         # Axis formatting
  "lubridate",      # Date manipulation
  "e1071",          # SVM & utilities
  "pROC",           # ROC curves
  "ggthemes",       # Additional ggplot2 themes
  "viridis",        # Color palettes
  "reshape2",       # Data reshaping
  "TTR",            # Technical trading rules
  "zoo",            # Time series utilities
  "shiny",          # Interactive dashboard
  "shinydashboard", # Dashboard layout
  "DT"              # Interactive tables
)

# Install missing packages
options(repos = c(CRAN = "https://cloud.r-project.org/"), pkgType = "binary")
install_if_missing <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    cat(sprintf("Installing %s...\n", pkg))
    install.packages(pkg, quiet = TRUE, ask = FALSE)
  }
}

invisible(lapply(required_packages, install_if_missing))

# Load all packages
invisible(lapply(required_packages, library, character.only = TRUE))

cat("✅ All packages loaded successfully.\n")

# ---- 2. Create Data Directory -----------------------------------------------

data_dir <- file.path(getwd(), "data")
output_dir <- file.path(getwd(), "output")
plots_dir <- file.path(getwd(), "output", "plots")

dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(plots_dir, showWarnings = FALSE, recursive = TRUE)

cat("✅ Directory structure created.\n")

# ---- 3. Fetch Stock Market Data (Yahoo Finance via quantmod) ----------------

cat("\n📈 Fetching stock data from Yahoo Finance...\n")

# Define stock symbol and date range
stock_symbol <- "AAPL"
start_date   <- "2020-01-01"
end_date     <- "2024-12-31"

# Fetch OHLCV data
tryCatch({
  getSymbols(stock_symbol, src = "yahoo", from = start_date, to = end_date, auto.assign = TRUE)
  stock_raw <- get(stock_symbol)
  
  # Convert to data frame
  stock_df <- data.frame(
    Date   = index(stock_raw),
    Open   = as.numeric(Op(stock_raw)),
    High   = as.numeric(Hi(stock_raw)),
    Low    = as.numeric(Lo(stock_raw)),
    Close  = as.numeric(Cl(stock_raw)),
    Volume = as.numeric(Vo(stock_raw)),
    Adjusted = as.numeric(Ad(stock_raw))
  )
  
  rownames(stock_df) <- NULL
  
  cat(sprintf("✅ Stock data fetched: %d records for %s (%s to %s)\n",
              nrow(stock_df), stock_symbol, start_date, end_date))
  
}, error = function(e) {
  cat("⚠️  Could not fetch live data. Generating synthetic stock data...\n")
  
  set.seed(42)
  dates <- seq(as.Date(start_date), as.Date(end_date), by = "day")
  dates <- dates[!weekdays(dates) %in% c("Saturday", "Sunday")]
  n <- length(dates)
  
  # Simulate realistic stock price movements (geometric Brownian motion)
  mu <- 0.0003        # daily drift
  sigma <- 0.018      # daily volatility
  S0 <- 75            # initial price
  
  returns <- rnorm(n, mean = mu, sd = sigma)
  prices <- S0 * cumprod(1 + returns)
  
  stock_df <- data.frame(
    Date     = dates,
    Open     = round(prices * runif(n, 0.995, 1.005), 2),
    High     = round(prices * runif(n, 1.005, 1.025), 2),
    Low      = round(prices * runif(n, 0.975, 0.995), 2),
    Close    = round(prices, 2),
    Volume   = round(runif(n, 5e7, 2e8)),
    Adjusted = round(prices, 2)
  )
  
  cat(sprintf("✅ Synthetic stock data generated: %d records\n", nrow(stock_df)))
})

# Save stock data
write.csv(stock_df, file.path(data_dir, "stock_data.csv"), row.names = FALSE)
cat("💾 Stock data saved to data/stock_data.csv\n")

# ---- 4. Generate Financial News Sentiment Dataset ----------------------------

cat("\n📰 Generating financial news sentiment dataset...\n")
cat("   (In production, use Kaggle's 'Daily Financial News for 6000+ Stocks')\n")

set.seed(123)

# Realistic financial news headline templates
positive_templates <- c(
  "%s reports record quarterly earnings, beating analyst expectations",
  "%s shares surge after announcing strategic partnership with tech giant",
  "%s revenue exceeds forecasts, driving investor optimism",
  "Analysts upgrade %s to 'Strong Buy' after positive earnings surprise",
  "%s announces $5 billion stock buyback program",
  "%s launches revolutionary new product line, stock rallies",
  "%s posts strongest growth in five years, market reacts positively",
  "Institutional investors increase %s holdings significantly",
  "%s dividend increase signals management confidence in future growth",
  "%s market share gains accelerate in latest industry report",
  "Breaking: %s secures major government contract worth billions",
  "%s CEO expresses strong confidence in upcoming quarter outlook",
  "%s innovation pipeline drives bullish analyst sentiment",
  "Strong consumer demand boosts %s quarterly performance",
  "%s expands into emerging markets with promising initial results",
  "%s profit margins widen on operational efficiency gains",
  "Wall Street rally pushes %s to new all-time highs",
  "%s cloud computing division reports triple-digit growth",
  "%s supply chain improvements lead to better-than-expected margins",
  "Tech sector boom lifts %s amid strong institutional buying"
)

negative_templates <- c(
  "%s misses earnings estimates, stock drops in after-hours trading",
  "%s faces regulatory investigation, shares decline sharply",
  "Supply chain disruptions impact %s quarterly performance",
  "Analysts downgrade %s citing competitive pressures and margin squeeze",
  "%s announces layoffs amid restructuring, market sentiment turns bearish",
  "%s faces class-action lawsuit over product safety concerns",
  "%s revenue falls short of expectations for second consecutive quarter",
  "Rising interest rates pressure %s valuation, analysts warn",
  "%s market share loss to competitors raises investor concerns",
  "%s guidance cut sends shares tumbling in premarket trading",
  "%s reports unexpected loss, management cites macroeconomic headwinds",
  "Trade tensions create uncertainty for %s international operations",
  "%s product recall raises quality control questions among investors",
  "Insider selling at %s triggers concerns about company outlook",
  "%s debt load under scrutiny as credit rating faces review",
  "%s faces antitrust scrutiny from federal regulators",
  "Consumer spending slowdown impacts %s retail segment significantly",
  "%s cybersecurity breach compromises customer data, stock slides",
  "Inflation concerns weigh on %s cost structure and profitability",
  "%s executive departures raise governance concerns on Wall Street"
)

neutral_templates <- c(
  "%s to report quarterly earnings next week, analysts divided",
  "%s trading volume remains steady amid market consolidation",
  "%s board approves leadership transition plan for 2025",
  "Industry analysts maintain 'Hold' rating on %s stock",
  "%s explores strategic alternatives in competitive landscape",
  "%s completes scheduled maintenance of production facilities",
  "Market awaits %s upcoming product announcement next month",
  "%s files routine SEC quarterly report with updated disclosures",
  "%s participates in annual technology industry conference",
  "%s maintains current dividend policy amid market uncertainty"
)

# Generate dates aligned with stock data
news_dates <- stock_df$Date

# Create multiple headlines per day (1-3)
news_data <- data.frame()
for (d in seq_along(news_dates)) {
  n_headlines <- sample(1:3, 1, prob = c(0.4, 0.4, 0.2))
  
  for (j in 1:n_headlines) {
    # Determine sentiment category (45% positive, 35% negative, 20% neutral)
    sentiment_cat <- sample(c("positive", "negative", "neutral"), 1,
                            prob = c(0.45, 0.35, 0.20))
    
    headline <- switch(sentiment_cat,
      positive = sprintf(sample(positive_templates, 1), stock_symbol),
      negative = sprintf(sample(negative_templates, 1), stock_symbol),
      neutral  = sprintf(sample(neutral_templates, 1), stock_symbol)
    )
    
    news_data <- rbind(news_data, data.frame(
      Date      = news_dates[d],
      Headline  = headline,
      Category  = sentiment_cat,
      stringsAsFactors = FALSE
    ))
  }
}

# Save news dataset
write.csv(news_data, file.path(data_dir, "financial_news.csv"), row.names = FALSE)

cat(sprintf("✅ Financial news dataset generated: %d headlines\n", nrow(news_data)))
cat(sprintf("   Distribution: Positive=%d, Negative=%d, Neutral=%d\n",
            sum(news_data$Category == "positive"),
            sum(news_data$Category == "negative"),
            sum(news_data$Category == "neutral")))
cat("💾 News data saved to data/financial_news.csv\n")

# ---- 5. Quick Data Preview --------------------------------------------------

cat("\n" , paste(rep("=", 60), collapse = ""), "\n")
cat("📊 DATA COLLECTION SUMMARY\n")
cat(paste(rep("=", 60), collapse = ""), "\n\n")

cat("Stock Data Sample:\n")
print(head(stock_df, 5))

cat("\nNews Data Sample:\n")
print(head(news_data[, c("Date", "Headline", "Category")], 5))

cat("\n✅ Data collection phase complete.\n")
