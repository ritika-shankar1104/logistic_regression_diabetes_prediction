install.packages("https://cran.r-project.org/src/contrib/Archive/ElemStatLearn/ElemStatLearn_2015.6.26.2.tar.gz", 
                repos = NULL, type = "source")
library(ElemStatLearn)
library(dplyr)
library(tidyr)
library(ggplot2)
library(knitr)
library(kableExtra)
library(caret)  
library(pROC)
install.packages("mlbench")
library(mlbench)
library(tidyverse) 
data("PimaIndiansDiabetes") 
df <- PimaIndiansDiabetes 
str(df)
#replace 0 values to NA #also ensure it makes biological sense
zero_to_na_vars <- c("glucose", "pressure", "triceps", "insulin", "mass") 
df <- df %>% 
  mutate(across(all_of(zero_to_na_vars), ~ ifelse(.x == 0, NA, .x)))
df_clean <- na.omit(df) #remove rows containing NA
nrow(df_clean) #only 392 observations - reduction in sample size

# Summary statistics by diabetes status 
summary_stats <- df_clean %>%
  group_by(diabetes) %>%
  summarise(across(where(is.numeric), 
                   list(mean = ~mean(.x), sd = ~sd(.x)),
                   .names = "{.col}_{.fn}"))
print(t(summary_stats)) #Variable are high in diabetic patients

#visualization plots
#biggest jump - glucose, pressure, insulin, mass, 
ggplot(df_clean, aes(x = diabetes, y = glucose, fill = diabetes)) + 
  geom_boxplot() +
  ggtitle("Glucose Levels by Diabetes Status") +
  theme_minimal()

ggplot(df_clean, aes(x = diabetes, y = mass, fill = diabetes)) + 
  geom_boxplot() + 
  ggtitle("BMI (Mass) by Diabetes Status") +
  theme_minimal()

ggplot(df_clean, aes(x = diabetes, y = insulin, fill = diabetes)) + 
  geom_boxplot() + 
  ggtitle("Insulin by Diabetes Status") +
  theme_minimal()

ggplot(df_clean, aes(x = diabetes, y = pressure, fill = diabetes)) + 
  geom_boxplot() + 
  ggtitle("Pressure by Diabetes Status") +
  theme_minimal()


#glucose levels, blood pressure, BMI, insulin and age 

#model
model_diabetes <- glm( diabetes ~ pregnant + glucose + pressure + triceps + insulin + mass + pedigree + age, data = df_clean, family = binomial ) 
summary(model_diabetes) #glucose,BMI,pedigree significant estimate is positive so increases probability of diabetes


  #odds ratio
OR <- exp(coef(model_diabetes))
CI <- exp(confint(model_diabetes))
results_table <- cbind(OR, CI)
round(results_table, 3)

#non significant - pregnant, pressure, triceps, insulin and age

model_diabetes_significant <- glm( diabetes ~ glucose + mass + pedigree, data = df_clean, family = binomial ) 
summary(model_diabetes_significant) 

AIC(model_diabetes, model_diabetes_significant) #AIC is lower in full model
#even though AIC is lower in full model the final model was chosen to be reduced model
#due to simplicity, and focus on significant predicitors.

anova(model_diabetes,model_diabetes_significant) #significant complex is better

# 1. Get probabilities for both models
prob_full <- predict(model_diabetes, type = "response")
prob_reduced <- predict(model_diabetes_significant, type = "response")

# 2. Create ROC objects for both
roc_full <- roc(df_clean$diabetes, prob_full)
roc_reduced <- roc(df_clean$diabetes, prob_reduced)

# 3. Perform the DeLong Test
roc_test_result <- roc.test(roc_full, roc_reduced, method = "delong")
print(roc_test_result) #full model is significantly better

#odds ratio
OR_reduced <- exp(coef(model_diabetes_significant))
CI_reduced <- exp(confint(model_diabetes_significant))
results_table_red <- cbind(OR_reduced, CI_reduced)
round(results_table_red, 3) #genetic highly associated, glucose and BMI are associated

#predicted probability
probs <- predict(model_diabetes_significant, type = "response")

#0.5 threshold
preds <- ifelse(probs > 0.5, "pos", "neg")
preds <- factor(preds, levels = c("neg", "pos"))

#confusion matrix
conf_matrix <- table(Predicted = preds, Actual = df_clean$diabetes)
print(conf_matrix)

#extract values
TN <- conf_matrix[1,1]
FN <- conf_matrix[1,2]
FP <- conf_matrix[2,1]
TP <- conf_matrix[2,2]

#want sensitibity high
sensitivity <- TP / (TP + FN) #of all people who actually have diabetes what percentage did the model catch
specificity <- TN / (TN + FP) #percentage of healthy people which the model predicts healthy
sensitivity #0.561 #this is low
specificity #0.893 #doesn't produce false alarms often
PPV <- TP / (TP + FP)
NPV <- TN / (TN + FN)
Accuracy <- (TP + TN) / (TP + TN + FP + FN)
PPV
NPV
Accuracy

# Create a clean summary table for your report
performance_metrics <- data.frame(
  Metric = c("Sensitivity (Recall)", "Specificity", "PPV (Precision)", "NPV", "Accuracy"),
  Value = c(sensitivity, specificity, PPV, NPV, Accuracy)
)

print(performance_metrics)
#would recommend different threshold as 0.05 leads low sensitivity
library(pROC)
roc_obj <- roc(df_clean$diabetes, probs)
#ROC curve
plot(roc_obj, 
     main = "ROC Curve for Diabetes Prediction", 
     col = "blue", 
     lwd = 2, 
     print.auc = TRUE)

#optimal threshold Youden's J index
#youden's  J= Sensitivity + specificity - 1
best_coords <- coords(roc_obj, "best", best.method = "youden")
print(best_coords) #threshold 0.362 better for screening tool


#final comparison plot
plot(roc_full, col="red", lwd=2, main="Model Comparison: Full vs. Reduced")
plot(roc_reduced, col="blue", lwd=2, add=TRUE, lty=2)
legend("bottomright", 
       legend=c(paste("Full (AUC:", round(auc(roc_full), 2), ")"), 
                paste("Reduced (AUC:", round(auc(roc_reduced), 2), ")")), 
       col=c("red", "blue"), lty=c(1,2), lwd=2)
ci.auc(roc_reduced)
#not a huge difference

