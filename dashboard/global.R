# ============================================================================
# global.R - Shared Functions & Data Loading for Shiny Dashboard
# ============================================================================

library(shiny)
library(shinydashboard)
library(tidyverse)
library(plotly)
library(DT)
library(scales)
library(zoo)
library(forecast)

# ---- Load Data ---------------------------------------------------------------
load_project_data <- function() {
  root_dir <- if (dir.exists("data")) getwd() else dirname(getwd())
  data_dir <- file.path(root_dir, "data")
  output_dir <- file.path(root_dir, "output")
  
  list(
    stock = read.csv(file.path(data_dir, "stock_data_enhanced.csv"), stringsAsFactors = FALSE) %>%
      mutate(Date = as.Date(Date)),
    sentiment = read.csv(file.path(data_dir, "daily_sentiment.csv"), stringsAsFactors = FALSE) %>%
      mutate(Date = as.Date(Date)),
    merged = read.csv(file.path(data_dir, "merged_dataset.csv"), stringsAsFactors = FALSE) %>%
      mutate(Date = as.Date(Date)),
    predictions = tryCatch(
      read.csv(file.path(data_dir, "predictions.csv"), stringsAsFactors = FALSE) %>%
        mutate(Date = as.Date(Date)),
      error = function(e) NULL
    ),
    news = read.csv(file.path(data_dir, "financial_news.csv"), stringsAsFactors = FALSE) %>%
      mutate(Date = as.Date(Date)),
    comparison = tryCatch(
      read.csv(file.path(output_dir, "model_comparison.csv"), stringsAsFactors = FALSE),
      error = function(e) NULL
    )
  )
}

# Custom CSS theme
dashboard_css <- "
  .skin-blue .main-header .logo { background-color: #1a1a2e; font-weight: bold; }
  .skin-blue .main-header .navbar { background-color: #16213e; }
  .skin-blue .main-sidebar { background-color: #0f3460; }
  .content-wrapper { background-color: #f5f6fa; }
  .small-box { border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
  .box { border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); border-top: 3px solid #3498db; }
  .box-header { font-weight: bold; }
  .info-box { border-radius: 8px; }
  h3 { color: #2c3e50; font-weight: 600; }
"
