# ============================================================================
# app.R - Interactive Shiny Dashboard
# Stock Trend Prediction Using Sentiment Analysis & Market Data
# ============================================================================

source("global.R")

# ---- UI Definition -----------------------------------------------------------
ui <- dashboardPage(
  skin = "blue",
  
  dashboardHeader(
    title = "Stock Sentiment Predictor",
    titleWidth = 280
  ),
  
  dashboardSidebar(
    width = 280,
    sidebarMenu(
      id = "tabs",
      menuItem("Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("Stock Analysis", tabName = "stock", icon = icon("chart-line")),
      menuItem("Sentiment Analysis", tabName = "sentiment", icon = icon("newspaper")),
      menuItem("Model Predictions", tabName = "predictions", icon = icon("brain")),
      menuItem("Model Comparison", tabName = "comparison", icon = icon("balance-scale")),
      menuItem("ARIMA Forecast", tabName = "forecast", icon = icon("chart-area")),
      menuItem("Data Explorer", tabName = "data", icon = icon("table")),
      hr(),
      # Date range filter
      dateRangeInput("date_range", "Date Range:",
                     start = "2020-01-01", end = "2024-12-31"),
      hr(),
      div(style = "padding: 10px; color: #ecf0f1; font-size: 11px;",
          p("Built with R Shiny"),
          p("Data Science Project 2024-25")
      )
    )
  ),
  
  dashboardBody(
    tags$head(tags$style(HTML(dashboard_css))),
    
    tabItems(
      # ---- Tab 1: Overview ----
      tabItem(tabName = "overview",
        fluidRow(
          valueBoxOutput("vb_total_days", width = 3),
          valueBoxOutput("vb_avg_price", width = 3),
          valueBoxOutput("vb_avg_sentiment", width = 3),
          valueBoxOutput("vb_best_model", width = 3)
        ),
        fluidRow(
          box(title = "Stock Price Overview", width = 8, status = "primary",
              solidHeader = TRUE, plotlyOutput("overview_price", height = "400px")),
          box(title = "Key Statistics", width = 4, status = "info",
              solidHeader = TRUE,
              tableOutput("overview_stats"))
        ),
        fluidRow(
          box(title = "Project Pipeline", width = 12, status = "success",
              solidHeader = TRUE,
              HTML("<div style='text-align:center; padding:20px;'>
                <h4>Data Science Pipeline Architecture</h4>
                <div style='display:flex; justify-content:center; align-items:center; flex-wrap:wrap; gap:5px; margin:20px;'>
                  <span style='background:#3498db;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>Data Collection</span>
                  <span style='font-size:24px;color:#7f8c8d;'>&rarr;</span>
                  <span style='background:#e74c3c;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>Preprocessing</span>
                  <span style='font-size:24px;color:#7f8c8d;'>&rarr;</span>
                  <span style='background:#f39c12;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>Sentiment (NLP)</span>
                  <span style='font-size:24px;color:#7f8c8d;'>&rarr;</span>
                  <span style='background:#27ae60;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>Feature Merge</span>
                  <span style='font-size:24px;color:#7f8c8d;'>&rarr;</span>
                  <span style='background:#9b59b6;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>ML Models</span>
                  <span style='font-size:24px;color:#7f8c8d;'>&rarr;</span>
                  <span style='background:#1abc9c;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>Prediction</span>
                  <span style='font-size:24px;color:#7f8c8d;'>&rarr;</span>
                  <span style='background:#2c3e50;color:white;padding:10px 15px;border-radius:8px;font-weight:bold;'>Dashboard</span>
                </div>
              </div>"))
        )
      ),
      
      # ---- Tab 2: Stock Analysis ----
      tabItem(tabName = "stock",
        fluidRow(
          box(title = "Stock Price with Moving Averages", width = 12,
              status = "primary", solidHeader = TRUE,
              checkboxGroupInput("ma_select", "Moving Averages:", inline = TRUE,
                                 choices = c("MA-5" = "MA_5", "MA-20" = "MA_20", "MA-50" = "MA_50"),
                                 selected = c("MA_20", "MA_50")),
              plotlyOutput("stock_price_ma", height = "450px"))
        ),
        fluidRow(
          box(title = "Trading Volume", width = 6, status = "info", solidHeader = TRUE,
              plotlyOutput("stock_volume", height = "350px")),
          box(title = "Daily Returns Distribution", width = 6, status = "warning", solidHeader = TRUE,
              plotlyOutput("returns_dist", height = "350px"))
        ),
        fluidRow(
          box(title = "Volatility Analysis (20-Day Rolling)", width = 12,
              status = "danger", solidHeader = TRUE,
              plotlyOutput("volatility", height = "350px"))
        )
      ),
      
      # ---- Tab 3: Sentiment Analysis ----
      tabItem(tabName = "sentiment",
        fluidRow(
          box(title = "Daily Sentiment Score Over Time", width = 8,
              status = "primary", solidHeader = TRUE,
              selectInput("sent_method", "Sentiment Method:",
                          c("Ensemble" = "mean_ensemble", "Syuzhet" = "mean_syuzhet",
                            "AFINN" = "mean_afinn", "Bing" = "mean_bing", "NRC" = "mean_nrc")),
              plotlyOutput("sentiment_timeline", height = "400px")),
          box(title = "Sentiment Category Distribution", width = 4,
              status = "success", solidHeader = TRUE,
              plotlyOutput("sentiment_pie", height = "400px"))
        ),
        fluidRow(
          box(title = "Sentiment vs Stock Price", width = 12,
              status = "info", solidHeader = TRUE,
              plotlyOutput("sentiment_vs_price", height = "400px"))
        ),
        fluidRow(
          box(title = "Monthly Sentiment Composition", width = 12,
              status = "warning", solidHeader = TRUE,
              plotlyOutput("sentiment_monthly", height = "350px"))
        )
      ),
      
      # ---- Tab 4: Model Predictions ----
      tabItem(tabName = "predictions",
        fluidRow(
          box(title = "Prediction Results", width = 12, status = "primary",
              solidHeader = TRUE,
              selectInput("pred_model", "Select Model:",
                          c("Logistic Regression" = "Pred_LR",
                            "Random Forest" = "Pred_RF",
                            "XGBoost" = "Pred_XGB")),
              plotlyOutput("prediction_chart", height = "450px"))
        ),
        fluidRow(
          box(title = "Prediction Probability Distribution", width = 6,
              status = "info", solidHeader = TRUE,
              plotlyOutput("pred_prob_dist", height = "350px")),
          box(title = "Rolling Prediction Accuracy", width = 6,
              status = "success", solidHeader = TRUE,
              plotlyOutput("rolling_accuracy", height = "350px"))
        )
      ),
      
      # ---- Tab 5: Model Comparison ----
      tabItem(tabName = "comparison",
        fluidRow(
          box(title = "Model Performance Comparison", width = 12,
              status = "primary", solidHeader = TRUE,
              plotlyOutput("model_comparison_chart", height = "400px"))
        ),
        fluidRow(
          box(title = "Detailed Metrics", width = 6, status = "info",
              solidHeader = TRUE, DTOutput("comparison_table")),
          box(title = "Feature Importance (Top Model)", width = 6,
              status = "success", solidHeader = TRUE,
              plotlyOutput("feature_importance", height = "400px"))
        )
      ),
      
      # ---- Tab 6: ARIMA Forecast ----
      tabItem(tabName = "forecast",
        fluidRow(
          box(title = "ARIMA Time Series Forecast", width = 12,
              status = "primary", solidHeader = TRUE,
              plotlyOutput("arima_forecast_plot", height = "450px"))
        ),
        fluidRow(
          box(title = "Forecast Error Analysis", width = 6, status = "warning",
              solidHeader = TRUE,
              plotlyOutput("forecast_error", height = "350px")),
          box(title = "Forecast Metrics", width = 6, status = "info",
              solidHeader = TRUE, tableOutput("arima_metrics"))
        )
      ),
      
      # ---- Tab 7: Data Explorer ----
      tabItem(tabName = "data",
        fluidRow(
          box(title = "Merged Dataset Explorer", width = 12, status = "primary",
              solidHeader = TRUE,
              selectInput("data_cols", "Select Columns:", choices = NULL, multiple = TRUE),
              DTOutput("data_table"))
        )
      )
    )
  )
)

# ---- Server Logic ------------------------------------------------------------
server <- function(input, output, session) {
  
  # Load data reactively
  project_data <- reactive({
    tryCatch(load_project_data(), error = function(e) {
      showNotification(paste("Error loading data:", e$message), type = "error")
      NULL
    })
  })
  
  # Filtered data by date range
  filtered_stock <- reactive({
    req(project_data())
    project_data()$stock %>%
      filter(Date >= input$date_range[1] & Date <= input$date_range[2])
  })
  
  filtered_sentiment <- reactive({
    req(project_data())
    project_data()$sentiment %>%
      filter(Date >= input$date_range[1] & Date <= input$date_range[2])
  })
  
  # ---- Value Boxes ----
  output$vb_total_days <- renderValueBox({
    d <- filtered_stock()
    valueBox(nrow(d), "Trading Days", icon = icon("calendar"), color = "blue")
  })
  
  output$vb_avg_price <- renderValueBox({
    d <- filtered_stock()
    valueBox(sprintf("$%.2f", mean(d$Close, na.rm = TRUE)), "Avg Close Price",
             icon = icon("dollar-sign"), color = "green")
  })
  
  output$vb_avg_sentiment <- renderValueBox({
    d <- filtered_sentiment()
    avg_s <- mean(d$mean_ensemble, na.rm = TRUE)
    valueBox(sprintf("%.3f", avg_s), "Avg Sentiment",
             icon = icon("smile"), color = ifelse(avg_s >= 0, "olive", "red"))
  })
  
  output$vb_best_model <- renderValueBox({
    comp <- project_data()$comparison
    if (!is.null(comp)) {
      best <- comp$Model[which.max(comp$Accuracy)]
      acc <- max(comp$Accuracy)
      valueBox(sprintf("%.1f%%", acc * 100), best, icon = icon("trophy"), color = "purple")
    } else {
      valueBox("N/A", "Best Model", icon = icon("trophy"), color = "purple")
    }
  })
  
  # ---- Overview Tab ----
  output$overview_price <- renderPlotly({
    d <- filtered_stock()
    plot_ly(d, x = ~Date) %>%
      add_trace(y = ~Close, type = "scatter", mode = "lines",
                line = list(color = "#3498db", width = 1.5), name = "Close Price") %>%
      add_trace(y = ~High, type = "scatter", mode = "lines",
                line = list(color = "#27ae60", width = 0.5, dash = "dot"), name = "High") %>%
      add_trace(y = ~Low, type = "scatter", mode = "lines",
                line = list(color = "#e74c3c", width = 0.5, dash = "dot"), name = "Low") %>%
      layout(title = "", xaxis = list(title = "Date"),
             yaxis = list(title = "Price (USD)", tickprefix = "$"),
             hovermode = "x unified", legend = list(orientation = "h", y = -0.15))
  })
  
  output$overview_stats <- renderTable({
    d <- filtered_stock()
    data.frame(
      Metric = c("Total Days", "Start Price", "End Price", "Min Price",
                  "Max Price", "Total Return", "Avg Daily Volume"),
      Value = c(
        as.character(nrow(d)),
        sprintf("$%.2f", first(d$Close)),
        sprintf("$%.2f", last(d$Close)),
        sprintf("$%.2f", min(d$Close)),
        sprintf("$%.2f", max(d$Close)),
        sprintf("%.1f%%", (last(d$Close)/first(d$Close) - 1) * 100),
        format(round(mean(d$Volume)), big.mark = ",")
      )
    )
  })
  
  # ---- Stock Analysis Tab ----
  output$stock_price_ma <- renderPlotly({
    d <- filtered_stock()
    p <- plot_ly(d, x = ~Date) %>%
      add_trace(y = ~Close, type = "scatter", mode = "lines",
                line = list(color = "#2c3e50", width = 1), name = "Close")
    
    if ("MA_5" %in% input$ma_select)
      p <- p %>% add_trace(y = ~MA_5, type = "scatter", mode = "lines",
                           line = list(color = "#e74c3c", width = 1.2), name = "MA-5")
    if ("MA_20" %in% input$ma_select)
      p <- p %>% add_trace(y = ~MA_20, type = "scatter", mode = "lines",
                           line = list(color = "#f39c12", width = 1.2), name = "MA-20")
    if ("MA_50" %in% input$ma_select)
      p <- p %>% add_trace(y = ~MA_50, type = "scatter", mode = "lines",
                           line = list(color = "#27ae60", width = 1.2), name = "MA-50")
    
    p %>% layout(xaxis = list(title = ""), yaxis = list(title = "Price ($)", tickprefix = "$"),
                 hovermode = "x unified", legend = list(orientation = "h", y = -0.1))
  })
  
  output$stock_volume <- renderPlotly({
    d <- filtered_stock()
    plot_ly(d, x = ~Date, y = ~Volume, type = "bar",
            marker = list(color = "#27ae60", opacity = 0.7)) %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Volume"))
  })
  
  output$returns_dist <- renderPlotly({
    d <- filtered_stock() %>% filter(!is.na(Daily_Return))
    plot_ly(d, x = ~Daily_Return, type = "histogram", nbinsx = 50,
            marker = list(color = "#9b59b6", opacity = 0.7)) %>%
      layout(xaxis = list(title = "Daily Return (%)"), yaxis = list(title = "Count"))
  })
  
  output$volatility <- renderPlotly({
    d <- filtered_stock() %>% filter(!is.na(Volatility_20))
    plot_ly(d, x = ~Date, y = ~Volatility_20, type = "scatter", mode = "lines",
            line = list(color = "#e74c3c", width = 1.2)) %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Volatility (%)"))
  })
  
  # ---- Sentiment Tab ----
  output$sentiment_timeline <- renderPlotly({
    d <- filtered_sentiment()
    col <- input$sent_method
    plot_ly(d, x = ~Date, y = ~get(col), type = "scatter", mode = "lines",
            line = list(color = "#3498db", width = 1.2), name = "Sentiment") %>%
      add_trace(y = ~rollmean(get(col), 7, fill = NA, align = "right"),
                line = list(color = "#e74c3c", width = 2), name = "7d MA") %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Sentiment Score"),
             hovermode = "x unified")
  })
  
  output$sentiment_pie <- renderPlotly({
    d <- project_data()$news %>%
      filter(Date >= input$date_range[1] & Date <= input$date_range[2])
    counts <- table(d$Category)
    plot_ly(labels = names(counts), values = as.numeric(counts), type = "pie",
            marker = list(colors = c("#e74c3c", "#f39c12", "#27ae60")),
            textinfo = "label+percent") %>%
      layout(showlegend = FALSE)
  })
  
  output$sentiment_vs_price <- renderPlotly({
    d <- project_data()$merged %>%
      filter(Date >= input$date_range[1] & Date <= input$date_range[2])
    plot_ly(d, x = ~Date) %>%
      add_trace(y = ~scale(Close), type = "scatter", mode = "lines",
                line = list(color = "#3498db", width = 1.2), name = "Price (norm)") %>%
      add_trace(y = ~mean_ensemble, type = "scatter", mode = "lines",
                line = list(color = "#e74c3c", width = 1.2), name = "Sentiment") %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Normalized Value"),
             hovermode = "x unified", legend = list(orientation = "h", y = -0.1))
  })
  
  output$sentiment_monthly <- renderPlotly({
    d <- project_data()$news %>%
      filter(Date >= input$date_range[1] & Date <= input$date_range[2]) %>%
      mutate(Month = floor_date(Date, "month")) %>%
      count(Month, Category)
    plot_ly(d, x = ~Month, y = ~n, color = ~Category, type = "bar",
            colors = c("negative" = "#e74c3c", "neutral" = "#f39c12", "positive" = "#27ae60")) %>%
      layout(barmode = "stack", xaxis = list(title = ""), yaxis = list(title = "Count"),
             legend = list(orientation = "h", y = -0.15))
  })
  
  # ---- Predictions Tab ----
  output$prediction_chart <- renderPlotly({
    preds <- project_data()$predictions
    req(preds)
    col <- input$pred_model
    preds$Predicted <- preds[[col]]
    preds$Correct <- preds$Predicted == preds$Actual_Trend
    
    colors <- ifelse(preds$Correct, "#27ae60", "#e74c3c")
    
    plot_ly(preds, x = ~Date) %>%
      add_trace(y = ~Actual_Close, type = "scatter", mode = "lines",
                line = list(color = "#2c3e50", width = 1.5), name = "Actual Price") %>%
      add_markers(y = ~Actual_Close, color = ~Correct,
                  colors = c("TRUE" = "#27ae60", "FALSE" = "#e74c3c"),
                  marker = list(size = 5), name = ~ifelse(Correct, "Correct", "Wrong")) %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Price ($)", tickprefix = "$"),
             hovermode = "x unified")
  })
  
  output$pred_prob_dist <- renderPlotly({
    preds <- project_data()$predictions
    req(preds)
    plot_ly(alpha = 0.6) %>%
      add_histogram(x = preds$Prob_LR_UP, name = "Logistic", marker = list(color = "#e74c3c")) %>%
      add_histogram(x = preds$Prob_RF_UP, name = "Random Forest", marker = list(color = "#27ae60")) %>%
      add_histogram(x = preds$Prob_XGB_UP, name = "XGBoost", marker = list(color = "#3498db")) %>%
      layout(barmode = "overlay", xaxis = list(title = "P(UP)"), yaxis = list(title = "Count"),
             legend = list(orientation = "h", y = -0.15))
  })
  
  output$rolling_accuracy <- renderPlotly({
    preds <- project_data()$predictions
    req(preds)
    preds <- preds %>%
      mutate(
        C_LR = as.numeric(Pred_LR == Actual_Trend),
        C_RF = as.numeric(Pred_RF == Actual_Trend),
        C_XGB = as.numeric(Pred_XGB == Actual_Trend),
        RA_LR = rollmean(C_LR, 20, fill = NA, align = "right"),
        RA_RF = rollmean(C_RF, 20, fill = NA, align = "right"),
        RA_XGB = rollmean(C_XGB, 20, fill = NA, align = "right")
      )
    plot_ly(preds, x = ~Date) %>%
      add_trace(y = ~RA_LR, type = "scatter", mode = "lines", name = "Logistic",
                line = list(color = "#e74c3c")) %>%
      add_trace(y = ~RA_RF, type = "scatter", mode = "lines", name = "RF",
                line = list(color = "#27ae60")) %>%
      add_trace(y = ~RA_XGB, type = "scatter", mode = "lines", name = "XGBoost",
                line = list(color = "#3498db")) %>%
      add_trace(y = rep(0.5, nrow(preds)), type = "scatter", mode = "lines",
                line = list(color = "gray", dash = "dash"), name = "Baseline") %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Accuracy", tickformat = ".0%"),
             hovermode = "x unified", legend = list(orientation = "h", y = -0.15))
  })
  
  # ---- Model Comparison Tab ----
  output$model_comparison_chart <- renderPlotly({
    comp <- project_data()$comparison
    req(comp)
    comp_long <- comp %>%
      select(Model, Accuracy, Precision, Recall, F1_Score, AUC) %>%
      pivot_longer(-Model, names_to = "Metric", values_to = "Value")
    plot_ly(comp_long, x = ~Metric, y = ~Value, color = ~Model, type = "bar",
            colors = c("#e74c3c", "#27ae60", "#3498db")) %>%
      layout(barmode = "group", xaxis = list(title = ""),
             yaxis = list(title = "Score", range = c(0, 1)),
             legend = list(orientation = "h", y = -0.15))
  })
  
  output$comparison_table <- renderDT({
    comp <- project_data()$comparison
    req(comp)
    datatable(comp %>% mutate(across(where(is.numeric), ~round(., 4))),
              options = list(pageLength = 5, dom = "t"), rownames = FALSE)
  })
  
  output$feature_importance <- renderPlotly({
    model_path <- file.path(getwd(), "output", "model_random_forest.rds")
    if (file.exists(model_path)) {
      model <- readRDS(model_path)
      imp <- varImp(model)$importance
      imp$Feature <- rownames(imp)
      imp <- imp %>% arrange(desc(Overall)) %>% head(15)
      plot_ly(imp, x = ~Overall, y = ~reorder(Feature, Overall), type = "bar",
              orientation = "h", marker = list(color = "#27ae60")) %>%
        layout(xaxis = list(title = "Importance"), yaxis = list(title = ""))
    }
  })
  
  # ---- ARIMA Forecast Tab ----
  output$arima_forecast_plot <- renderPlotly({
    preds <- project_data()$predictions
    req(preds)
    plot_ly(preds, x = ~Date) %>%
      add_trace(y = ~Actual_Close, type = "scatter", mode = "lines",
                line = list(color = "#2c3e50", width = 1.5), name = "Actual") %>%
      add_trace(y = ~ARIMA_Forecast, type = "scatter", mode = "lines",
                line = list(color = "#e74c3c", width = 1.5, dash = "dash"), name = "ARIMA") %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Price ($)", tickprefix = "$"),
             hovermode = "x unified", legend = list(orientation = "h", y = -0.15))
  })
  
  output$forecast_error <- renderPlotly({
    preds <- project_data()$predictions
    req(preds)
    preds$Error <- preds$Actual_Close - preds$ARIMA_Forecast
    plot_ly(preds, x = ~Date, y = ~Error, type = "scatter", mode = "lines+markers",
            line = list(color = "#f39c12"), marker = list(size = 3, color = "#f39c12")) %>%
      add_trace(y = rep(0, nrow(preds)), type = "scatter", mode = "lines",
                line = list(color = "gray", dash = "dash"), showlegend = FALSE) %>%
      layout(xaxis = list(title = ""), yaxis = list(title = "Error ($)"), showlegend = FALSE)
  })
  
  output$arima_metrics <- renderTable({
    preds <- project_data()$predictions
    req(preds)
    err <- preds$Actual_Close - preds$ARIMA_Forecast
    data.frame(
      Metric = c("RMSE", "MAE", "MAPE", "Mean Error", "Max Error"),
      Value = c(
        sprintf("$%.2f", sqrt(mean(err^2))),
        sprintf("$%.2f", mean(abs(err))),
        sprintf("%.2f%%", mean(abs(err / preds$Actual_Close)) * 100),
        sprintf("$%.2f", mean(err)),
        sprintf("$%.2f", max(abs(err)))
      )
    )
  })
  
  # ---- Data Explorer Tab ----
  observe({
    d <- project_data()$merged
    req(d)
    updateSelectInput(session, "data_cols",
                      choices = names(d),
                      selected = c("Date", "Close", "Volume", "Daily_Return",
                                   "mean_ensemble", "Target"))
  })
  
  output$data_table <- renderDT({
    d <- project_data()$merged
    req(d)
    cols <- input$data_cols
    if (length(cols) > 0) d <- d[, cols, drop = FALSE]
    datatable(d, options = list(pageLength = 15, scrollX = TRUE),
              rownames = FALSE, filter = "top")
  })
}

# ---- Run App -----------------------------------------------------------------
shinyApp(ui = ui, server = server)
