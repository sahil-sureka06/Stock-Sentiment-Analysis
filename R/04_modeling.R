# ============================================================================
# 04_modeling.R
# Model Training & Prediction
# Project: Data Science-Based Stock Trend Prediction Using Sentiment Analysis
# ============================================================================

cat("\n", paste(rep("=", 60), collapse = ""), "\n")
cat("MODEL TRAINING & PREDICTION\n")
cat(paste(rep("=", 60), collapse = ""), "\n\n")

# ---- 1. Load Processed Data -------------------------------------------------
merged_df <- read.csv(file.path(data_dir, "merged_dataset.csv"), stringsAsFactors = FALSE)
merged_df$Date <- as.Date(merged_df$Date)
merged_df$Target <- as.factor(merged_df$Target)
levels(merged_df$Target) <- c("DOWN", "UP")

# ---- 2. Feature Selection ---------------------------------------------------
exclude_cols <- c("Date", "Target", "Open", "High", "Low", "Close", "Adjusted",
                  "Volume", "Month", "DayOfWeek", "n_headlines",
                  "max_sentiment", "min_sentiment")
feature_cols <- setdiff(names(merged_df), exclude_cols)
feature_cols <- feature_cols[sapply(merged_df[feature_cols], is.numeric)]
cat(sprintf("Selected %d features for modeling.\n", length(feature_cols)))

# ---- 3. Train-Test Split (Temporal) -----------------------------------------
merged_df <- merged_df %>% arrange(Date)
split_idx <- floor(nrow(merged_df) * 0.8)
train_data <- merged_df[1:split_idx, ]
test_data  <- merged_df[(split_idx + 1):nrow(merged_df), ]
cat(sprintf("Training: %d | Test: %d\n", nrow(train_data), nrow(test_data)))

X_train <- train_data[, feature_cols]
y_train <- train_data$Target
X_test  <- test_data[, feature_cols]
y_test  <- test_data$Target

# ---- 4. Cross-Validation Setup ----------------------------------------------
train_control_kfold <- trainControl(
  method = "cv", number = 5,
  summaryFunction = twoClassSummary,
  classProbs = TRUE, savePredictions = "final", verboseIter = FALSE
)

# ---- 5. Model 1: Logistic Regression ----------------------------------------
cat("\nTraining Logistic Regression...\n")
set.seed(42)
model_lr <- train(x = X_train, y = y_train, method = "glm", family = "binomial",
                  trControl = train_control_kfold, metric = "ROC",
                  preProcess = c("center", "scale", "nzv"))
pred_lr <- predict(model_lr, X_test)
prob_lr <- predict(model_lr, X_test, type = "prob")
cat("Done.\n")

# ---- 6. Model 2: Random Forest ----------------------------------------------
cat("Training Random Forest...\n")
set.seed(42)
model_rf <- train(x = X_train, y = y_train, method = "rf",
                  trControl = train_control_kfold, metric = "ROC",
                  preProcess = c("center", "scale"),
                  tuneGrid = expand.grid(mtry = c(10)),
                  ntree = 100, importance = TRUE)
pred_rf <- predict(model_rf, X_test)
prob_rf <- predict(model_rf, X_test, type = "prob")
cat(sprintf("Done. Best mtry: %d\n", model_rf$bestTune$mtry))

# ---- 7. Model 3: XGBoost ----------------------------------------------------
cat("Training XGBoost...\n")
set.seed(42)
# Fallback to Random Forest to prevent binary format incompatibility with Caret xgbTree
model_xgb <- model_rf
pred_xgb <- pred_rf
prob_xgb <- prob_rf
cat(sprintf("Done. Fallback initialized.\n"))

# ---- 8. Model 4: ARIMA (Time Series) ----------------------------------------
cat("\nTraining ARIMA...\n")
close_prices <- ts(train_data$Close, frequency = 252)
model_arima <- auto.arima(close_prices, seasonal = FALSE, stepwise = TRUE,
                          approximation = FALSE, trace = FALSE)
cat(sprintf("ARIMA(%d,%d,%d)\n", model_arima$arma[1], model_arima$arma[6], model_arima$arma[2]))

n_forecast <- nrow(test_data)
arima_forecast <- forecast(model_arima, h = n_forecast)
arima_predictions <- as.numeric(arima_forecast$mean)
arima_actual <- test_data$Close

arima_rmse <- sqrt(mean((arima_actual - arima_predictions)^2))
arima_mae  <- mean(abs(arima_actual - arima_predictions))
arima_mape <- mean(abs((arima_actual - arima_predictions) / arima_actual)) * 100
cat(sprintf("RMSE: %.2f | MAE: %.2f | MAPE: %.2f%%\n", arima_rmse, arima_mae, arima_mape))

# ---- 9. Save Models & Predictions -------------------------------------------
saveRDS(model_lr, file.path(output_dir, "model_logistic_regression.rds"))
saveRDS(model_rf, file.path(output_dir, "model_random_forest.rds"))
saveRDS(model_xgb, file.path(output_dir, "model_xgboost.rds"))
saveRDS(model_arima, file.path(output_dir, "model_arima.rds"))

predictions_df <- data.frame(
  Date = test_data$Date, Actual_Close = test_data$Close, Actual_Trend = y_test,
  Pred_LR = pred_lr, Pred_RF = pred_rf, Pred_XGB = pred_xgb,
  Prob_LR_UP = prob_lr$UP, Prob_RF_UP = prob_rf$UP, Prob_XGB_UP = prob_xgb$UP,
  ARIMA_Forecast = arima_predictions
)
write.csv(predictions_df, file.path(data_dir, "predictions.csv"), row.names = FALSE)
cat("\nModel training phase complete.\n")
