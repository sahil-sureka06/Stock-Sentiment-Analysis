# ============================================================================
# 02_eda.R
# Exploratory Data Analysis (EDA)
# Project: Data Science-Based Stock Trend Prediction Using Sentiment Analysis
# ============================================================================

cat("\n", paste(rep("=", 60), collapse = ""), "\n")
cat("📊 EXPLORATORY DATA ANALYSIS (EDA)\n")
cat(paste(rep("=", 60), collapse = ""), "\n\n")

# ---- 1. Load Data ------------------------------------------------------------

stock_df <- read.csv(file.path(data_dir, "stock_data.csv"), stringsAsFactors = FALSE)
news_data <- read.csv(file.path(data_dir, "financial_news.csv"), stringsAsFactors = FALSE)

stock_df$Date <- as.Date(stock_df$Date)
news_data$Date <- as.Date(news_data$Date)

# ---- 2. Summary Statistics ---------------------------------------------------

cat("📋 Stock Data Summary Statistics:\n")
cat(paste(rep("-", 50), collapse = ""), "\n")

stock_summary <- stock_df %>%
  select(Open, High, Low, Close, Volume, Adjusted) %>%
  summary()
print(stock_summary)

cat("\n📋 Detailed Statistical Measures:\n")
cat(paste(rep("-", 50), collapse = ""), "\n")

detailed_stats <- stock_df %>%
  select(Open, High, Low, Close, Volume) %>%
  summarise(across(everything(), list(
    Mean   = ~round(mean(., na.rm = TRUE), 2),
    Median = ~round(median(., na.rm = TRUE), 2),
    SD     = ~round(sd(., na.rm = TRUE), 2),
    Min    = ~round(min(., na.rm = TRUE), 2),
    Max    = ~round(max(., na.rm = TRUE), 2),
    Skew   = ~round(e1071::skewness(., na.rm = TRUE), 3),
    Kurt   = ~round(e1071::kurtosis(., na.rm = TRUE), 3)
  )))

# Reshape for display
stats_display <- data.frame(
  Metric = c("Open", "High", "Low", "Close", "Volume"),
  Mean   = c(detailed_stats$Open_Mean, detailed_stats$High_Mean, 
             detailed_stats$Low_Mean, detailed_stats$Close_Mean, 
             detailed_stats$Volume_Mean),
  Median = c(detailed_stats$Open_Median, detailed_stats$High_Median,
             detailed_stats$Low_Median, detailed_stats$Close_Median,
             detailed_stats$Volume_Median),
  SD     = c(detailed_stats$Open_SD, detailed_stats$High_SD,
             detailed_stats$Low_SD, detailed_stats$Close_SD,
             detailed_stats$Volume_SD),
  Skewness = c(detailed_stats$Open_Skew, detailed_stats$High_Skew,
               detailed_stats$Low_Skew, detailed_stats$Close_Skew,
               detailed_stats$Volume_Skew),
  Kurtosis = c(detailed_stats$Open_Kurt, detailed_stats$High_Kurt,
               detailed_stats$Low_Kurt, detailed_stats$Close_Kurt,
               detailed_stats$Volume_Kurt)
)

print(stats_display)

cat("\n📋 News Data Summary:\n")
cat(paste(rep("-", 50), collapse = ""), "\n")
cat(sprintf("Total Headlines  : %d\n", nrow(news_data)))
cat(sprintf("Date Range       : %s to %s\n", min(news_data$Date), max(news_data$Date)))
cat(sprintf("Positive News    : %d (%.1f%%)\n", 
            sum(news_data$Category == "positive"),
            100 * mean(news_data$Category == "positive")))
cat(sprintf("Negative News    : %d (%.1f%%)\n", 
            sum(news_data$Category == "negative"),
            100 * mean(news_data$Category == "negative")))
cat(sprintf("Neutral News     : %d (%.1f%%)\n", 
            sum(news_data$Category == "neutral"),
            100 * mean(news_data$Category == "neutral")))

# ---- 3. EDA Visualizations ---------------------------------------------------

# Set custom theme
custom_theme <- theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 15, hjust = 0.5, color = "#2c3e50"),
    plot.subtitle = element_text(hjust = 0.5, color = "#7f8c8d", size = 11),
    axis.title = element_text(face = "bold", color = "#34495e"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#ecf0f1"),
    legend.position = "bottom",
    plot.background = element_rect(fill = "white", color = NA),
    panel.background = element_rect(fill = "white", color = NA)
  )

# --- Plot 1: Stock Price Time Series ---
cat("\n📈 Generating stock price visualization...\n")

p1 <- ggplot(stock_df, aes(x = Date)) +
  geom_line(aes(y = Close, color = "Close Price"), linewidth = 0.6) +
  geom_ribbon(aes(ymin = Low, ymax = High), fill = "#3498db", alpha = 0.15) +
  scale_color_manual(values = c("Close Price" = "#2980b9")) +
  labs(
    title = sprintf("Stock Price Movement: %s", stock_symbol),
    subtitle = sprintf("Daily Close Price with High-Low Range (%s to %s)", start_date, end_date),
    x = "Date", y = "Price (USD)", color = ""
  ) +
  scale_y_continuous(labels = dollar_format()) +
  custom_theme

ggsave(file.path(plots_dir, "01_stock_price_timeseries.png"), p1, 
       width = 12, height = 6, dpi = 300, bg = "white")

# --- Plot 2: Trading Volume ---
cat("📊 Generating volume analysis...\n")

p2 <- ggplot(stock_df, aes(x = Date, y = Volume)) +
  geom_bar(stat = "identity", fill = "#27ae60", alpha = 0.7, width = 1) +
  geom_smooth(method = "loess", se = FALSE, color = "#e74c3c", linewidth = 1) +
  labs(
    title = "Trading Volume Over Time",
    subtitle = "Daily trading volume with LOESS smoothing trend",
    x = "Date", y = "Volume"
  ) +
  scale_y_continuous(labels = comma_format()) +
  custom_theme

ggsave(file.path(plots_dir, "02_trading_volume.png"), p2, 
       width = 12, height = 5, dpi = 300, bg = "white")

# --- Plot 3: Daily Returns Distribution ---
cat("📉 Generating returns distribution...\n")

stock_df <- stock_df %>%
  mutate(Daily_Return = (Close - lag(Close)) / lag(Close) * 100)

p3 <- ggplot(stock_df %>% filter(!is.na(Daily_Return)), aes(x = Daily_Return)) +
  geom_histogram(aes(y = after_stat(density)), bins = 60, 
                 fill = "#9b59b6", alpha = 0.7, color = "white") +
  geom_density(color = "#e74c3c", linewidth = 1.2) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#2c3e50", linewidth = 0.8) +
  labs(
    title = "Distribution of Daily Returns",
    subtitle = sprintf("Mean = %.3f%%, SD = %.3f%%", 
                       mean(stock_df$Daily_Return, na.rm = TRUE),
                       sd(stock_df$Daily_Return, na.rm = TRUE)),
    x = "Daily Return (%)", y = "Density"
  ) +
  custom_theme

ggsave(file.path(plots_dir, "03_returns_distribution.png"), p3, 
       width = 10, height = 6, dpi = 300, bg = "white")

# --- Plot 4: Moving Averages ---
cat("📊 Generating moving averages...\n")

stock_df <- stock_df %>%
  mutate(
    MA_20 = zoo::rollmean(Close, k = 20, fill = NA, align = "right"),
    MA_50 = zoo::rollmean(Close, k = 50, fill = NA, align = "right"),
    MA_200 = zoo::rollmean(Close, k = 200, fill = NA, align = "right")
  )

p4 <- ggplot(stock_df, aes(x = Date)) +
  geom_line(aes(y = Close, color = "Close"), linewidth = 0.5, alpha = 0.6) +
  geom_line(aes(y = MA_20, color = "MA-20"), linewidth = 0.8) +
  geom_line(aes(y = MA_50, color = "MA-50"), linewidth = 0.8) +
  geom_line(aes(y = MA_200, color = "MA-200"), linewidth = 0.8) +
  scale_color_manual(values = c(
    "Close" = "#bdc3c7", "MA-20" = "#e74c3c", 
    "MA-50" = "#f39c12", "MA-200" = "#2ecc71"
  )) +
  labs(
    title = "Stock Price with Moving Averages",
    subtitle = "20-day, 50-day, and 200-day moving average overlay",
    x = "Date", y = "Price (USD)", color = "Series"
  ) +
  scale_y_continuous(labels = dollar_format()) +
  custom_theme

ggsave(file.path(plots_dir, "04_moving_averages.png"), p4, 
       width = 12, height = 6, dpi = 300, bg = "white")

# --- Plot 5: Correlation Heatmap ---
cat("🔥 Generating correlation heatmap...\n")

cor_vars <- stock_df %>%
  select(Open, High, Low, Close, Volume, Daily_Return) %>%
  na.omit()

cor_matrix <- cor(cor_vars)

png(file.path(plots_dir, "05_correlation_heatmap.png"), width = 800, height = 700, res = 150)
corrplot(cor_matrix, method = "color", type = "upper",
         col = colorRampPalette(c("#e74c3c", "#ffffff", "#3498db"))(200),
         addCoef.col = "black", number.cex = 0.9,
         tl.col = "#2c3e50", tl.srt = 45, tl.cex = 0.9,
         title = "Feature Correlation Heatmap",
         mar = c(0, 0, 2, 0))
dev.off()

# --- Plot 6: Candlestick (Monthly) ---
cat("🕯️ Generating candlestick chart...\n")

monthly_df <- stock_df %>%
  mutate(Month = floor_date(Date, "month")) %>%
  group_by(Month) %>%
  summarise(
    Open  = first(Open),
    High  = max(High),
    Low   = min(Low),
    Close = last(Close),
    .groups = "drop"
  ) %>%
  mutate(Direction = ifelse(Close >= Open, "Up", "Down"))

p6 <- ggplot(monthly_df, aes(x = Month)) +
  geom_segment(aes(xend = Month, y = Low, yend = High, color = Direction), linewidth = 0.5) +
  geom_rect(aes(xmin = Month - 10, xmax = Month + 10,
                ymin = pmin(Open, Close), ymax = pmax(Open, Close),
                fill = Direction), alpha = 0.9) +
  scale_fill_manual(values = c("Up" = "#27ae60", "Down" = "#e74c3c")) +
  scale_color_manual(values = c("Up" = "#27ae60", "Down" = "#e74c3c")) +
  labs(
    title = "Monthly Candlestick Chart",
    subtitle = "OHLC aggregated by month",
    x = "Date", y = "Price (USD)"
  ) +
  scale_y_continuous(labels = dollar_format()) +
  custom_theme

ggsave(file.path(plots_dir, "06_candlestick_monthly.png"), p6, 
       width = 12, height = 6, dpi = 300, bg = "white")

# --- Plot 7: News Sentiment Distribution ---
cat("📰 Generating sentiment distribution...\n")

p7 <- ggplot(news_data, aes(x = Category, fill = Category)) +
  geom_bar(alpha = 0.85, width = 0.6) +
  geom_text(stat = "count", aes(label = after_stat(count)), vjust = -0.5, fontface = "bold") +
  scale_fill_manual(values = c(
    "positive" = "#27ae60", "negative" = "#e74c3c", "neutral" = "#f39c12"
  )) +
  labs(
    title = "Distribution of News Sentiment Categories",
    subtitle = "Financial news headlines classified by sentiment",
    x = "Sentiment Category", y = "Count"
  ) +
  custom_theme +
  theme(legend.position = "none")

ggsave(file.path(plots_dir, "07_sentiment_distribution.png"), p7, 
       width = 8, height = 6, dpi = 300, bg = "white")

# --- Plot 8: Monthly News Sentiment Trends ---
cat("📊 Generating sentiment trends...\n")

monthly_sentiment <- news_data %>%
  mutate(Month = floor_date(Date, "month")) %>%
  count(Month, Category) %>%
  group_by(Month) %>%
  mutate(Proportion = n / sum(n))

p8 <- ggplot(monthly_sentiment, aes(x = Month, y = Proportion, fill = Category)) +
  geom_area(alpha = 0.75) +
  scale_fill_manual(values = c(
    "positive" = "#27ae60", "negative" = "#e74c3c", "neutral" = "#f39c12"
  )) +
  labs(
    title = "Monthly Sentiment Composition Over Time",
    subtitle = "Proportion of positive, negative, and neutral headlines",
    x = "Date", y = "Proportion", fill = "Sentiment"
  ) +
  scale_y_continuous(labels = percent_format()) +
  custom_theme

ggsave(file.path(plots_dir, "08_sentiment_trends.png"), p8, 
       width = 12, height = 5, dpi = 300, bg = "white")

# --- Plot 9: Volatility Analysis ---
cat("📊 Generating volatility analysis...\n")

stock_df <- stock_df %>%
  mutate(
    Volatility_20 = zoo::rollapply(Daily_Return, width = 20, FUN = sd, 
                                    fill = NA, align = "right", na.rm = TRUE)
  )

p9 <- ggplot(stock_df %>% filter(!is.na(Volatility_20)), aes(x = Date, y = Volatility_20)) +
  geom_line(color = "#e74c3c", linewidth = 0.6) +
  geom_smooth(method = "loess", se = TRUE, color = "#2980b9", fill = "#3498db", alpha = 0.2) +
  labs(
    title = "20-Day Rolling Volatility",
    subtitle = "Standard deviation of daily returns (rolling window)",
    x = "Date", y = "Volatility (%)"
  ) +
  custom_theme

ggsave(file.path(plots_dir, "09_volatility_analysis.png"), p9, 
       width = 12, height = 5, dpi = 300, bg = "white")

# ---- 4. Save Enhanced Stock Data ----------------------------------------------

write.csv(stock_df, file.path(data_dir, "stock_data_enhanced.csv"), row.names = FALSE)

cat("\n✅ EDA complete. All plots saved to output/plots/\n")
cat(sprintf("   Total visualizations generated: 9\n"))
