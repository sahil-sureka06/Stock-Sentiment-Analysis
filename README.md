# Data Science-Based Stock Trend Prediction Using Sentiment Analysis & Market Data

## Academic Project (2024-25)

### Overview
This project implements a complete Data Science pipeline that combines stock market data with NLP-based sentiment analysis of financial news headlines to predict stock price movements. It employs multiple machine learning models (Logistic Regression, Random Forest, XGBoost) for trend classification and ARIMA for time series price forecasting.

### Project Structure
```
pds project/
├── R/
│   ├── 01_setup_and_data.R          # Package setup & data collection
│   ├── 02_eda.R                     # Exploratory Data Analysis (9 plots)
│   ├── 03_preprocessing_sentiment.R  # Preprocessing & NLP sentiment scoring
│   ├── 04_modeling.R                # Model training (LR, RF, XGBoost, ARIMA)
│   ├── 05_evaluation.R             # Evaluation & model comparison
│   └── main.R                      # Run complete pipeline
├── dashboard/
│   ├── global.R                    # Shared functions & CSS
│   └── app.R                       # Interactive Shiny dashboard (7 tabs)
├── data/                           # Generated datasets (created by scripts)
├── output/
│   └── plots/                      # Generated visualizations
├── report/
│   └── project_report.md           # Full academic report
└── README.md                       # This file
```

### How to Run

#### Prerequisites
- R (version 4.1+)
- RStudio (recommended)
- Internet connection (for fetching stock data from Yahoo Finance)

#### Step 1: Run the Complete Pipeline
```r
# Open RStudio and set working directory to the project folder
setwd("/path/to/pds project")

# Run the entire pipeline
source("R/main.R")
```

This will:
1. Install all required packages
2. Fetch stock data from Yahoo Finance (AAPL, 2020-2024)
3. Generate financial news sentiment dataset
4. Perform comprehensive EDA with 9+ visualizations
5. Engineer 30+ technical features
6. Perform multi-method NLP sentiment analysis
7. Train 4 models (Logistic Regression, Random Forest, XGBoost, ARIMA)
8. Evaluate and compare all models

#### Step 2: Launch the Interactive Dashboard
```r
setwd("/path/to/pds project")
shiny::runApp("dashboard")
```

### Technologies Used
| Category | Libraries |
|----------|-----------|
| Data Manipulation | tidyverse, lubridate, zoo, reshape2 |
| Stock Data | quantmod, TTR |
| NLP & Sentiment | tidytext, syuzhet |
| Machine Learning | caret, randomForest, xgboost, e1071 |
| Time Series | forecast |
| Visualization | ggplot2, plotly, corrplot, viridis |
| Dashboard | shiny, shinydashboard, DT |
| Evaluation | pROC |

### Dataset
- **Stock Data**: Apple Inc. (AAPL) OHLCV data from Yahoo Finance (2020-2024)
- **Sentiment Data**: Synthetically generated financial news headlines with realistic templates

### Models
| Model | Type | Purpose |
|-------|------|---------|
| Logistic Regression | Classification | Binary trend prediction (UP/DOWN) |
| Random Forest | Classification | Ensemble trend prediction |
| XGBoost | Classification | Gradient boosted trend prediction |
| ARIMA | Time Series | Price level forecasting |

### License
Academic project - for educational purposes only.
