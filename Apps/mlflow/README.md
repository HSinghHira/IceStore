---
site: https://mlflow.org/
source: https://github.com/mlflow/mlflow
screenshots: [Experiment]
keywords: [mlflow, machine learning, experiment tracking, model registry, mlops, llm tracing]
---

# MLflow

MLflow is a platform for machine learning and AI work. Track experiments, parameters and metrics, compare runs, store models in a registry, and trace and evaluate LLM apps and agents. This app runs the MLflow tracking server and web UI on your home server.

## Features

- Experiment tracking with charts
- Model registry
- Tracing and evaluation for LLM apps
- Stores artifacts on the server
- Python, R, Java and REST clients

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8191.
2. On your computer, set MLFLOW_TRACKING_URI=http://[ZIMAOS-IP-ADDRESS]:8191.
3. Log a run from Python with mlflow.start_run().

## Before you install

Start the installation. It is ready in about half a minute. The server has no login. Keep it on your home network. Runs and artifacts are kept in /DATA/AppData/mlflow/data.
