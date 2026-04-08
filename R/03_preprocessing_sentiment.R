# ============================================================================
# 03_preprocessing_sentiment.R
# Data Preprocessing & Sentiment Analysis
# Project: Data Science-Based Stock Trend Prediction Using Sentiment Analysis
# ============================================================================

cat("\n", paste(rep("=", 60), collapse = ""), "\n")
cat("🔧 DATA PREPROCESSING & SENTIMENT ANALYSIS\n")
cat(paste(rep("=", 60), collapse = ""), "\n\n")

# ---- 1. Load Data ------------------------------------------------------------

stock_df <- read.csv(file.path(data_dir, "stock_data_enhanced.csv"), stringsAsFactors = FALSE)
news_data <- read.csv(file.path(data_dir, "financial_news.csv"), stringsAsFactors = FALSE)

stock_df$Date <- as.Date(stock_df$Date)
news_data$Date <- as.Date(news_data$Date)

# ---- 2. Handle Missing Values ------------------------------------------------

cat("🔍 Checking for missing values...\n\n")

missing_stock <- colSums(is.na(stock_df))
cat("Stock Data Missing Values:\n")
print(missing_stock[missing_stock > 0])

if (sum(is.na(stock_df)) > 0) {
  cat("\n🔧 Imputing missing values using forward-fill (na.locf)...\n")
  numeric_cols <- names(stock_df)[sapply(stock_df, is.numeric)]
  for (col in numeric_cols) {
    stock_df[[col]] <- zoo::na.locf(stock_df[[col]], na.rm = FALSE)
    stock_df[[col]] <- zoo::na.locf(stock_df[[col]], fromLast = TRUE, na.rm = FALSE)
  }
  cat("✅ Missing values imputed.\n")
} else {
  cat("✅ No critical missing values found in stock data.\n")
}

missing_news <- colSums(is.na(news_data))
cat("\nNews Data Missing Values:\n")
print(missing_news)

# ---- 3. Feature Engineering (Stock Data) -------------------------------------

cat("\n🛠️ Engineering technical features...\n")

stock_df <- stock_df %>%
  arrange(Date) %>%
  mutate(
    # --- Price-based features ---
    Daily_Return    = (Close - lag(Close)) / lag(Close) * 100,
    Log_Return      = log(Close / lag(Close)) * 100,
    Price_Range     = High - Low,
    Price_Range_Pct = (High - Low) / Close * 100,
    Gap             = Open - lag(Close),
    Gap_Pct         = (Open - lag(Close)) / lag(Close) * 100,
    
    # --- Moving Averages ---
    MA_5   = zoo::rollmean(Close, k = 5, fill = NA, align = "right"),
    MA_10  = zoo::rollmean(Close, k = 10, fill = NA, align = "right"),
    MA_20  = zoo::rollmean(Close, k = 20, fill = NA, align = "right"),
    MA_50  = zoo::rollmean(Close, k = 50, fill = NA, align = "right"),
    
    # --- Moving Average Signals ---
    MA_5_20_Cross  = ifelse(MA_5 > MA_20, 1, 0),
    MA_10_50_Cross = ifelse(MA_10 > MA_50, 1, 0),
    Price_vs_MA20  = (Close - MA_20) / MA_20 * 100,
    
    # --- Volatility Features ---
    Volatility_5  = zoo::rollapply(Daily_Return, width = 5, FUN = sd, fill = NA, align = "right"),
    Volatility_10 = zoo::rollapply(Daily_Return, width = 10, FUN = sd, fill = NA, align = "right"),
    Volatility_20 = zoo::rollapply(Daily_Return, width = 20, FUN = sd, fill = NA, align = "right"),
    
    # --- Volume Features ---
    Volume_MA_5  = zoo::rollmean(Volume, k = 5, fill = NA, align = "right"),
    Volume_MA_20 = zoo::rollmean(Volume, k = 20, fill = NA, align = "right"),
    Volume_Ratio = Volume / Volume_MA_20,
    
    # --- Momentum Features ---
    ROC_5  = (Close - lag(Close, 5)) / lag(Close, 5) * 100,
    ROC_10 = (Close - lag(Close, 10)) / lag(Close, 10) * 100,
    ROC_20 = (Close - lag(Close, 20)) / lag(Close, 20) * 100,
    
    # --- Lagged Returns ---
    Return_Lag1 = lag(Daily_Return, 1),
    Return_Lag2 = lag(Daily_Return, 2),
    Return_Lag3 = lag(Daily_Return, 3),
    Return_Lag5 = lag(Daily_Return, 5),
    
    # --- Day of Week ---
    DayOfWeek = wday(Date, label = FALSE),
    Month     = month(Date),
    
    # --- Target Variable: Stock Movement (1 = UP, 0 = DOWN) ---
    Target = ifelse(lead(Close) > Close, 1, 0)
  )

# Calculate RSI (Relative Strength Index)
calculate_rsi <- function(price, n = 14) {
  delta <- diff(price)
  gain <- ifelse(delta > 0, delta, 0)
  loss <- ifelse(delta < 0, -delta, 0)
  
  avg_gain <- zoo::rollmean(gain, k = n, fill = NA, align = "right")
  avg_loss <- zoo::rollmean(loss, k = n, fill = NA, align = "right")
  
  rs <- avg_gain / avg_loss
  rsi <- 100 - (100 / (1 + rs))
  
  return(c(NA, rsi))  # prepend NA for the diff offset
}

stock_df$RSI_14 <- calculate_rsi(stock_df$Close, 14)

# Bollinger Bands
stock_df <- stock_df %>%
  mutate(
    BB_Middle = MA_20,
    BB_Upper  = MA_20 + 2 * Volatility_20 * Close / 100,
    BB_Lower  = MA_20 - 2 * Volatility_20 * Close / 100,
    BB_Width  = (BB_Upper - BB_Lower) / BB_Middle * 100,
    BB_Position = (Close - BB_Lower) / (BB_Upper - BB_Lower)
  )

cat(sprintf("✅ %d technical features engineered.\n", 
            ncol(stock_df) - 7))  # subtract original columns

# ---- 4. Sentiment Analysis (NLP) --------------------------------------------

cat("\n🧠 Performing NLP-based Sentiment Analysis...\n")

# --- Method 1: Lexicon-based using tidytext ---

# Tokenize headlines
news_tokens <- news_data %>%
  mutate(headline_id = row_number()) %>%
  unnest_tokens(word, Headline) %>%
  anti_join(stop_words, by = "word")  # Remove stop words

# AFINN Sentiment Scores (Skipped to avoid interactive prompts)
# afinn_scores <- news_tokens %>%
#   inner_join(get_sentiments("afinn"), by = "word") %>%
#   group_by(headline_id, Date) %>%
#   summarise(
#     afinn_score = sum(value),
#     afinn_words = n(),
#     .groups = "drop"
#   )

# Bing Sentiment (positive/negative word counts)
bing_scores <- news_tokens %>%
  inner_join(get_sentiments("bing"), by = "word") %>%
  count(headline_id, Date, sentiment) %>%
  pivot_wider(names_from = sentiment, values_from = n, values_fill = 0) %>%
  mutate(
    bing_score = positive - negative,
    bing_ratio = positive / (positive + negative + 1)
  )

# NRC Emotion Lexicon (Skipped to avoid interactive prompts)
# nrc_scores <- news_tokens %>%
#   inner_join(get_sentiments("nrc"), by = "word") %>%
#   count(headline_id, Date, sentiment) %>%
#   pivot_wider(names_from = sentiment, values_from = n, values_fill = 0)

cat("✅ Lexicon-based sentiment analysis complete.\n")

# --- Method 2: Syuzhet Sentiment Scores ---

cat("🧠 Computing Syuzhet sentiment scores...\n")

news_data$syuzhet_score <- get_sentiment(news_data$Headline, method = "syuzhet")
news_data$nrc_score     <- get_sentiment(news_data$Headline, method = "nrc")
news_data$bing_score_s  <- get_sentiment(news_data$Headline, method = "bing")
news_data$afinn_score_s <- get_sentiment(news_data$Headline, method = "afinn")

# Compute Normalized Sentiment Score (ensemble of methods)
news_data <- news_data %>%
  mutate(
    sentiment_ensemble = (scale(syuzhet_score) + scale(nrc_score) + 
                          scale(bing_score_s) + scale(afinn_score_s)) / 4
  )

cat("✅ Syuzhet multi-method sentiment scoring complete.\n")

# ---- 5. Aggregate Daily Sentiment Scores ------------------------------------

cat("\n📊 Aggregating daily sentiment scores...\n")

daily_sentiment <- news_data %>%
  group_by(Date) %>%
  summarise(
    n_headlines          = n(),
    mean_syuzhet         = mean(syuzhet_score, na.rm = TRUE),
    mean_nrc             = mean(nrc_score, na.rm = TRUE),
    mean_bing            = mean(bing_score_s, na.rm = TRUE),
    mean_afinn           = mean(afinn_score_s, na.rm = TRUE),
    mean_ensemble        = mean(sentiment_ensemble, na.rm = TRUE),
    sd_sentiment         = sd(syuzhet_score, na.rm = TRUE),
    max_sentiment        = max(syuzhet_score, na.rm = TRUE),
    min_sentiment        = min(syuzhet_score, na.rm = TRUE),
    sentiment_range      = max_sentiment - min_sentiment,
    pct_positive         = mean(Category == "positive"),
    pct_negative         = mean(Category == "negative"),
    sentiment_dominance  = pct_positive - pct_negative,
    .groups = "drop"
  )

# Add lagged sentiment features
daily_sentiment <- daily_sentiment %>%
  arrange(Date) %>%
  mutate(
    sentiment_lag1 = lag(mean_ensemble, 1),
    sentiment_lag2 = lag(mean_ensemble, 2),
    sentiment_lag3 = lag(mean_ensemble, 3),
    sentiment_ma3  = zoo::rollmean(mean_ensemble, k = 3, fill = NA, align = "right"),
    sentiment_ma7  = zoo::rollmean(mean_ensemble, k = 7, fill = NA, align = "right"),
    sentiment_momentum = mean_ensemble - sentiment_lag1
  )

cat(sprintf("✅ Daily sentiment aggregated: %d unique dates\n", nrow(daily_sentiment)))

# ---- 6. Merge Stock Data + Sentiment Data ------------------------------------

cat("\n🔗 Merging stock and sentiment datasets...\n")

merged_df <- stock_df %>%
  inner_join(daily_sentiment, by = "Date")

cat(sprintf("✅ Merged dataset: %d observations × %d features\n", 
            nrow(merged_df), ncol(merged_df)))

# ---- 7. Sentiment Visualization ----------------------------------------------

cat("\n📊 Generating sentiment analysis visualizations...\n")

# Sentiment Score Distribution
p_sent1 <- ggplot(news_data, aes(x = syuzhet_score, fill = Category)) +
  geom_histogram(bins = 40, alpha = 0.7, color = "white", position = "identity") +
  scale_fill_manual(values = c(
    "positive" = "#27ae60", "negative" = "#e74c3c", "neutral" = "#f39c12"
  )) +
  labs(
    title = "Distribution of Sentiment Scores by Category",
    subtitle = "Syuzhet sentiment scoring method",
    x = "Sentiment Score", y = "Count", fill = "Category"
  ) +
  custom_theme

ggsave(file.path(plots_dir, "10_sentiment_score_distribution.png"), p_sent1,
       width = 10, height = 6, dpi = 300, bg = "white")

# Sentiment vs Stock Price
p_sent2 <- ggplot(merged_df, aes(x = Date)) +
  geom_line(aes(y = scale(Close), color = "Stock Price (scaled)"), linewidth = 0.7) +
  geom_line(aes(y = sentiment_ma7, color = "Sentiment (7d MA)"), linewidth = 0.7) +
  scale_color_manual(values = c(
    "Stock Price (scaled)" = "#2980b9", "Sentiment (7d MA)" = "#e74c3c"
  )) +
  labs(
    title = "Sentiment Score vs Stock Price Over Time",
    subtitle = "7-day moving average of ensemble sentiment score overlaid with normalized price",
    x = "Date", y = "Normalized Value", color = ""
  ) +
  custom_theme

ggsave(file.path(plots_dir, "11_sentiment_vs_price.png"), p_sent2,
       width = 12, height = 6, dpi = 300, bg = "white")

# Word Frequency Analysis
top_words <- news_tokens %>%
  count(word, sort = TRUE) %>%
  head(20)

p_words <- ggplot(top_words, aes(x = reorder(word, n), y = n)) +
  geom_col(fill = "#3498db", alpha = 0.85) +
  coord_flip() +
  labs(
    title = "Top 20 Most Frequent Words in Financial News",
    subtitle = "After stopword removal",
    x = "Word", y = "Frequency"
  ) +
  custom_theme

ggsave(file.path(plots_dir, "12_word_frequency.png"), p_words,
       width = 10, height = 7, dpi = 300, bg = "white")

# ---- 8. Handle NAs in Merged Data & Final Cleanup ----------------------------

cat("\n🧹 Final data cleanup...\n")

# Remove rows with NA target
merged_df <- merged_df %>% filter(!is.na(Target))

# Remove rows with excessive NAs (from rolling calculations)
na_threshold <- ncol(merged_df) * 0.3
merged_df <- merged_df[rowSums(is.na(merged_df)) < na_threshold, ]

# Fill remaining NAs with column medians (for numeric columns)
numeric_cols <- names(merged_df)[sapply(merged_df, is.numeric)]
for (col in numeric_cols) {
  if (any(is.na(merged_df[[col]]))) {
    merged_df[[col]][is.na(merged_df[[col]])] <- median(merged_df[[col]], na.rm = TRUE)
  }
}

# Ensure Target is factor for classification
merged_df$Target <- as.factor(merged_df$Target)

cat(sprintf("✅ Final dataset: %d observations × %d features\n", 
            nrow(merged_df), ncol(merged_df)))
cat(sprintf("   Target distribution: UP=%d (%.1f%%), DOWN=%d (%.1f%%)\n",
            sum(merged_df$Target == 1), 100 * mean(merged_df$Target == 1),
            sum(merged_df$Target == 0), 100 * mean(merged_df$Target == 0)))

# ---- 9. Save Processed Data --------------------------------------------------

write.csv(merged_df, file.path(data_dir, "merged_dataset.csv"), row.names = FALSE)
write.csv(daily_sentiment, file.path(data_dir, "daily_sentiment.csv"), row.names = FALSE)

cat("\n💾 Processed data saved:\n")
cat("   - data/merged_dataset.csv\n")
cat("   - data/daily_sentiment.csv\n")

cat("\n✅ Preprocessing & Sentiment Analysis complete.\n")
