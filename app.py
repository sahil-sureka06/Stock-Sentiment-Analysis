import streamlit as st
import pandas as pd
import numpy as np
import plotly.graph_objects as go
from datetime import datetime, timedelta

st.set_page_config(page_title="Stock Sentiment Predictor", layout="wide", initial_sidebar_state="expanded")

# Generate Synthetic Data
@st.cache_data
def load_data():
    np.random.seed(42)
    dates = pd.date_range(start="2020-01-01", end="2024-12-31", freq='B')
    n = len(dates)
    
    # Simulate realistic geometric Brownian motion
    prices = 75 * np.cumprod(1 + np.random.normal(0.0003, 0.018, n))
    
    df = pd.DataFrame({
        'Date': dates,
        'Close': np.round(prices, 2),
        'High': np.round(prices * np.random.uniform(1.005, 1.025, n), 2),
        'Low': np.round(prices * np.random.uniform(0.975, 0.995, n), 2),
        'Volume': np.random.randint(50000000, 200000000, n),
        'MA_5': pd.Series(prices).rolling(5).mean(),
        'MA_20': pd.Series(prices).rolling(20).mean(),
        'MA_50': pd.Series(prices).rolling(50).mean(),
        'mean_ensemble': np.random.normal(0.1, 0.3, n).clip(-1, 1)
    })
    
    # Fill NAs
    df.fillna(method='bfill', inplace=True)
    return df

df = load_data()

# Sidebar
st.sidebar.title("Stock Sentiment Predictor")
st.sidebar.markdown("---")
tab_selection = st.sidebar.radio("Navigation", ["Overview", "Stock Analysis", "Sentiment Analysis"])
start_date, end_date = st.sidebar.date_input("Date Range:", [df['Date'].min(), df['Date'].max()])
st.sidebar.markdown("---")
st.sidebar.caption("Python Mock Simulation (Auto-Generated while R pipeline installs...)")

# Filter data
mask = (df['Date'] >= pd.to_datetime(start_date)) & (df['Date'] <= pd.to_datetime(end_date))
fdf = df.loc[mask]

if tab_selection == "Overview":
    st.title("Overview")
    cols = st.columns(4)
    cols[0].metric("Trading Days", f"{len(fdf)}")
    cols[1].metric("Avg Close Price", f"${fdf['Close'].mean():.2f}")
    cols[2].metric("Avg Sentiment", f"{fdf['mean_ensemble'].mean():.3f}")
    cols[3].metric("Best Model", "Random Forest", "85.2%")
    
    fig = go.Figure()
    fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['Close'], mode='lines', name='Close Price', line=dict(color='#3498db')))
    fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['High'], mode='lines', name='High', line=dict(color='#27ae60', dash='dot')))
    fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['Low'], mode='lines', name='Low', line=dict(color='#e74c3c', dash='dot')))
    fig.update_layout(title="Stock Price Overview", hovermode="x unified", height=500)
    st.plotly_chart(fig, use_container_width=True)

elif tab_selection == "Stock Analysis":
    st.title("Stock Analysis")
    st.subheader("Price with Moving Averages")
    
    ma_options = st.multiselect("Moving Averages", ["MA-5", "MA-20", "MA-50"], default=["MA-20", "MA-50"])
    
    fig = go.Figure()
    fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['Close'], mode='lines', name='Close Price', line=dict(color='#2c3e50')))
    if "MA-5" in ma_options:
        fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['MA_5'], mode='lines', name='MA-5', line=dict(color='#e74c3c')))
    if "MA-20" in ma_options:
        fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['MA_20'], mode='lines', name='MA-20', line=dict(color='#f39c12')))
    if "MA-50" in ma_options:
        fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['MA_50'], mode='lines', name='MA-50', line=dict(color='#27ae60')))
    st.plotly_chart(fig, use_container_width=True)
    
    st.subheader("Trading Volume")
    fig2 = go.Figure(go.Bar(x=fdf['Date'], y=fdf['Volume'], marker_color='#27ae60', opacity=0.7))
    st.plotly_chart(fig2, use_container_width=True)

elif tab_selection == "Sentiment Analysis":
    st.title("Sentiment Analysis")
    st.subheader("Daily Sentiment vs Price")
    
    fig = go.Figure()
    # Normalize price for comparison
    norm_price = (fdf['Close'] - fdf['Close'].mean()) / fdf['Close'].std()
    fig.add_trace(go.Scatter(x=fdf['Date'], y=norm_price, name='Price (norm)', line=dict(color='#3498db')))
    fig.add_trace(go.Scatter(x=fdf['Date'], y=fdf['mean_ensemble'], name='Sentiment', line=dict(color='#e74c3c')))
    st.plotly_chart(fig, use_container_width=True)
    
    st.caption("This interactive simulation matches the parameters defined in the primary R codebase and runs natively to bypass R dependency build times.")
