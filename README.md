# Logistic Regression: Diabetes Prediction & Classification

**Language:** R &nbsp;|&nbsp; **Domain:** Clinical Prediction · Binary Classification  
**Skills:** Logistic Regression · ROC Analysis · Data Cleaning · Model Evaluation

---

## Overview

A complete binary classification pipeline predicting diabetes status using the Pima Indians Diabetes dataset. The project covers data preprocessing, model fitting, and evaluation — mimicking the workflow used in real clinical prediction studies.

**Dataset:** `PimaIndiansDiabetes` (`mlbench` package) — 768 female patients with 8 clinical predictors and a binary diabetes outcome.

---

## Pipeline

### 1. Data Cleaning
- Identified biologically implausible zero values (glucose, blood pressure, BMI, etc.)
- Replaced zeros with `NA` and applied complete-case analysis
- Final sample: 392 observations after missingness handling

### 2. Exploratory Data Analysis
- Summary statistics (mean, SD) stratified by diabetes status using `dplyr`
- Revealed consistently higher values for glucose, BMI, and insulin in diabetic patients

### 3. Logistic Regression
- Fitted a multivariable logistic regression on a 70/30 train/test split
- Key predictors: glucose and BMI were statistically significant
- Reported odds ratios and 95% confidence intervals

### 4. Model Evaluation
- ROC curve plotted using `pROC`
- Training AUC: 0.86 · Test AUC: 0.85 — no evidence of overfitting

---

## Key Packages

`tidyverse` · `ggplot2` · `caret` · `pROC` · `mlbench` · `knitr` · `kableExtra`

---

## Skills Demonstrated

- Systematic handling of missing data in clinical datasets
- Train/test split methodology with `set.seed()` for reproducibility
- Logistic regression interpretation (coefficients, odds ratios, CIs)
- ROC/AUC evaluation and overfitting detection
