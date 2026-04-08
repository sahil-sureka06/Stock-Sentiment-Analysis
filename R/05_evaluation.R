# ============================================================================
# 05_evaluation.R
# Model Evaluation & Comparison
# Project: Data Science-Based Stock Trend Prediction Using Sentiment Analysis
# ============================================================================

cat("\n", paste(rep("=", 60), collapse = ""), "\n")
cat("MODEL EVALUATION & COMPARISON\n")
cat(paste(rep("=", 60), collapse = ""), "\n\n")

# ---- 1. Confusion Matrices --------------------------------------------------
cat("Confusion Matrices:\n")
cat(paste(rep("-", 50), collapse = ""), "\n")

cm_lr  <- confusionMatrix(pred_lr, y_test, positive = "UP")
cm_rf  <- confusionMatrix(pred_rf, y_test, positive = "UP")
cm_xgb <- confusionMatrix(pred_xgb, y_test, positive = "UP")

cat("\n--- Logistic Regression ---\n"); print(cm_lr$table)
cat(sprintf("Accuracy: %.4f | Kappa: %.4f\n", cm_lr$overall["Accuracy"], cm_lr$overall["Kappa"]))

cat("\n--- Random Forest ---\n"); print(cm_rf$table)
cat(sprintf("Accuracy: %.4f | Kappa: %.4f\n", cm_rf$overall["Accuracy"], cm_rf$overall["Kappa"]))

cat("\n--- XGBoost ---\n"); print(cm_xgb$table)
cat(sprintf("Accuracy: %.4f | Kappa: %.4f\n", cm_xgb$overall["Accuracy"], cm_xgb$overall["Kappa"]))

# ---- 2. ROC Curves ----------------------------------------------------------
cat("\nGenerating ROC curves...\n")

roc_lr  <- roc(y_test, prob_lr$UP, levels = c("DOWN", "UP"))
roc_rf  <- roc(y_test, prob_rf$UP, levels = c("DOWN", "UP"))
roc_xgb <- roc(y_test, prob_xgb$UP, levels = c("DOWN", "UP"))

roc_data <- rbind(
  data.frame(FPR = 1 - roc_lr$specificities, TPR = roc_lr$sensitivities, Model = sprintf("Logistic (AUC=%.3f)", auc(roc_lr))),
  data.frame(FPR = 1 - roc_rf$specificities, TPR = roc_rf$sensitivities, Model = sprintf("Random Forest (AUC=%.3f)", auc(roc_rf))),
  data.frame(FPR = 1 - roc_xgb$specificities, TPR = roc_xgb$sensitivities, Model = sprintf("XGBoost (AUC=%.3f)", auc(roc_xgb)))
)

p_roc <- ggplot(roc_data, aes(x = FPR, y = TPR, color = Model)) +
  geom_line(linewidth = 1.1) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50") +
  scale_color_manual(values = c("#e74c3c", "#27ae60", "#3498db")) +
  labs(title = "ROC Curves: Model Comparison",
       subtitle = "Classification performance on test set",
       x = "False Positive Rate", y = "True Positive Rate", color = "Model") +
  custom_theme + theme(legend.position = c(0.7, 0.25))

ggsave(file.path(plots_dir, "13_roc_curves.png"), p_roc, width = 8, height = 7, dpi = 300, bg = "white")

# ---- 3. Model Comparison Table ----------------------------------------------
comparison_df <- data.frame(
  Model = c("Logistic Regression", "Random Forest", "XGBoost"),
  Accuracy = c(cm_lr$overall["Accuracy"], cm_rf$overall["Accuracy"], cm_xgb$overall["Accuracy"]),
  Precision = c(cm_lr$byClass["Precision"], cm_rf$byClass["Precision"], cm_xgb$byClass["Precision"]),
  Recall = c(cm_lr$byClass["Recall"], cm_rf$byClass["Recall"], cm_xgb$byClass["Recall"]),
  F1_Score = c(cm_lr$byClass["F1"], cm_rf$byClass["F1"], cm_xgb$byClass["F1"]),
  AUC = c(auc(roc_lr), auc(roc_rf), auc(roc_xgb)),
  Kappa = c(cm_lr$overall["Kappa"], cm_rf$overall["Kappa"], cm_xgb$overall["Kappa"])
)
rownames(comparison_df) <- NULL

cat("\nModel Comparison Summary:\n")
print(round(comparison_df[, -1], 4) %>% cbind(Model = comparison_df$Model, .))

# Add ARIMA row
arima_row <- data.frame(Model = "ARIMA", RMSE = arima_rmse, MAE = arima_mae, MAPE = arima_mape)
cat("\nARIMA Forecasting Metrics:\n"); print(arima_row)

write.csv(comparison_df, file.path(output_dir, "model_comparison.csv"), row.names = FALSE)

# ---- 4. Feature Importance --------------------------------------------------
cat("\nGenerating feature importance plots...\n")

# Random Forest importance
rf_imp <- varImp(model_rf)$importance
if (!"Overall" %in% colnames(rf_imp)) rf_imp$Overall <- rowMeans(rf_imp)
rf_imp$Feature <- rownames(rf_imp)
rf_imp <- rf_imp %>% arrange(desc(Overall)) %>% head(20)

p_imp_rf <- ggplot(rf_imp, aes(x = reorder(Feature, Overall), y = Overall)) +
  geom_col(fill = "#27ae60", alpha = 0.85) + coord_flip() +
  labs(title = "Feature Importance: Random Forest", subtitle = "Top 20 most important features",
       x = "Feature", y = "Importance") + custom_theme

ggsave(file.path(plots_dir, "14_feature_importance_rf.png"), p_imp_rf, width = 10, height = 7, dpi = 300, bg = "white")

# XGBoost importance
xgb_imp <- varImp(model_xgb)$importance
if (!"Overall" %in% colnames(xgb_imp)) xgb_imp$Overall <- rowMeans(xgb_imp)
xgb_imp$Feature <- rownames(xgb_imp)
xgb_imp <- xgb_imp %>% arrange(desc(Overall)) %>% head(20)

p_imp_xgb <- ggplot(xgb_imp, aes(x = reorder(Feature, Overall), y = Overall)) +
  geom_col(fill = "#3498db", alpha = 0.85) + coord_flip() +
  labs(title = "Feature Importance: XGBoost", subtitle = "Top 20 most important features",
       x = "Feature", y = "Importance") + custom_theme

ggsave(file.path(plots_dir, "15_feature_importance_xgb.png"), p_imp_xgb, width = 10, height = 7, dpi = 300, bg = "white")

# ---- 5. ARIMA Forecast Plot -------------------------------------------------
forecast_df <- data.frame(
  Date = test_data$Date, Actual = arima_actual, Forecast = arima_predictions,
  Lower_80 = as.numeric(arima_forecast$lower[,1]), Upper_80 = as.numeric(arima_forecast$upper[,1]),
  Lower_95 = as.numeric(arima_forecast$lower[,2]), Upper_95 = as.numeric(arima_forecast$upper[,2])
)

p_arima <- ggplot(forecast_df, aes(x = Date)) +
  geom_ribbon(aes(ymin = Lower_95, ymax = Upper_95), fill = "#3498db", alpha = 0.15) +
  geom_ribbon(aes(ymin = Lower_80, ymax = Upper_80), fill = "#3498db", alpha = 0.3) +
  geom_line(aes(y = Actual, color = "Actual"), linewidth = 0.7) +
  geom_line(aes(y = Forecast, color = "ARIMA Forecast"), linewidth = 0.7, linetype = "dashed") +
  scale_color_manual(values = c("Actual" = "#2c3e50", "ARIMA Forecast" = "#e74c3c")) +
  labs(title = "ARIMA Price Forecast vs Actual",
       subtitle = sprintf("RMSE: %.2f | MAPE: %.2f%%", arima_rmse, arima_mape),
       x = "Date", y = "Price (USD)", color = "") +
  scale_y_continuous(labels = dollar_format()) + custom_theme

ggsave(file.path(plots_dir, "16_arima_forecast.png"), p_arima, width = 12, height = 6, dpi = 300, bg = "white")

# ---- 6. Prediction Accuracy Over Time ---------------------------------------
pred_timeline <- predictions_df %>%
  mutate(Date = as.Date(Date),
         Correct_LR  = ifelse(Pred_LR == Actual_Trend, 1, 0),
         Correct_RF  = ifelse(Pred_RF == Actual_Trend, 1, 0),
         Correct_XGB = ifelse(Pred_XGB == Actual_Trend, 1, 0))

accuracy_rolling <- pred_timeline %>%
  mutate(
    Acc_LR_20  = zoo::rollmean(Correct_LR, k = 20, fill = NA, align = "right"),
    Acc_RF_20  = zoo::rollmean(Correct_RF, k = 20, fill = NA, align = "right"),
    Acc_XGB_20 = zoo::rollmean(Correct_XGB, k = 20, fill = NA, align = "right")
  )

p_acc <- ggplot(accuracy_rolling %>% filter(!is.na(Acc_LR_20)), aes(x = Date)) +
  geom_line(aes(y = Acc_LR_20, color = "Logistic"), linewidth = 0.8) +
  geom_line(aes(y = Acc_RF_20, color = "Random Forest"), linewidth = 0.8) +
  geom_line(aes(y = Acc_XGB_20, color = "XGBoost"), linewidth = 0.8) +
  geom_hline(yintercept = 0.5, linetype = "dashed", color = "gray50") +
  scale_color_manual(values = c("Logistic" = "#e74c3c", "Random Forest" = "#27ae60", "XGBoost" = "#3498db")) +
  labs(title = "Rolling 20-Day Prediction Accuracy", x = "Date", y = "Accuracy", color = "Model") +
  scale_y_continuous(labels = percent_format()) + custom_theme

ggsave(file.path(plots_dir, "17_rolling_accuracy.png"), p_acc, width = 12, height = 5, dpi = 300, bg = "white")

cat("\nEvaluation complete. All visualizations saved.\n")
