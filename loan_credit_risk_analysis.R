# Loan Prediction and Credit Risk Analysis using R
# Author: Tithi Mitra | 5-Year Integrated M.Sc. in Statistics, University of Kalyani

# 1. Load CSV file and remove empty separator columns
df <- read.csv(file.choose(), header = T, check.names = FALSE)
empty_col <- trimws(names(df)) == "" | is.na(names(df)) | grepl("^X(\\.[0-9]+)?$", names(df))
df <- df[, !empty_col]

fico_col <- intersect(c("_FICO_SCORE", "X_FICO_SCORE", "FICO_SCORE"), names(df))[1]
df$fico_score <- suppressWarnings(as.numeric(df[[fico_col]]))
df[[fico_col]] <- NULL

num_cols <- c("loan_amnt", "funded_amnt", "int_rate", "installment", "Ann_inc",
              "dti", "delinq_2yrs", "inq_last_6mths", "pub_rec", "revol_bal", "revol_util")
for (col in num_cols) df[[col]] <- suppressWarnings(as.numeric(df[[col]]))

df$term_clean <- trimws(as.character(df$term))
df$term_months <- suppressWarnings(as.numeric(gsub("[^0-9]", "", df$term_clean)))
emp_lvls <- c("< 1 year", "1 year", "2 years", "3 years", "4 years",
              "5 years", "6 years", "7 years", "8 years", "9 years", "10+ years")
df$emp_length_clean <- factor(trimws(as.character(df$emp_length)), levels = emp_lvls)
df$loan_status <- factor(trimws(as.character(df$loan_status)), levels = c("Fully Paid", "Not Fully Paid"))
df$default_flag <- ifelse(df$loan_status == "Not Fully Paid", 1, 0)

# 2. Descriptive statistics table
core_vars <- c("loan_amnt", "int_rate", "term_months", "installment", "Ann_inc",
               "dti", "fico_score", "revol_util", "delinq_2yrs", "inq_last_6mths", "pub_rec")
desc_table <- do.call(rbind, lapply(core_vars, function(v) {
  x <- df[[v]]
  data.frame(
    variable = v, n = sum(!is.na(x)),
    mean = round(mean(x, na.rm = TRUE), 2), sd = round(sd(x, na.rm = TRUE), 2),
    median = round(median(x, na.rm = TRUE), 2), iqr = round(IQR(x, na.rm = TRUE), 2),
    min = round(min(x, na.rm = TRUE), 2), max = round(max(x, na.rm = TRUE), 2)
  )
}))
print(desc_table, row.names = FALSE)

# 3. Repayment summaries by status, term, and employment length
st_cnt <- table(df$loan_status)
status_summary <- data.frame(
  loan_status = names(st_cnt), n = as.integer(st_cnt),
  percentage = round(as.numeric(prop.table(st_cnt)) * 100, 2)
)
print(status_summary, row.names = FALSE)

term_rate <- tapply(df$default_flag, df$term_clean, function(x) round(mean(x, na.rm = TRUE) * 100, 2))
by_term <- data.frame(
  term_clean = names(term_rate),
  loans = as.integer(table(df$term_clean)[names(term_rate)]),
  default_rate_pct = as.numeric(term_rate)
)
print(by_term, row.names = FALSE)

emp_rate <- tapply(df$default_flag, df$emp_length_clean, function(x) round(mean(x, na.rm = TRUE) * 100, 2))
by_emp <- data.frame(
  emp_length_clean = names(emp_rate),
  loans = as.integer(table(df$emp_length_clean)[names(emp_rate)]),
  default_rate_pct = as.numeric(emp_rate)
)
print(by_emp, row.names = FALSE)

# 4. Welch two-sample t-tests for credit risk factors
risk_vars <- c("dti", "delinq_2yrs", "pub_rec", "inq_last_6mths", "revol_util", "fico_score", "int_rate")
ttest_results <- do.call(rbind, lapply(risk_vars, function(v) {
  tt <- t.test(df[[v]] ~ df$loan_status)
  data.frame(
    variable = v,
    mean_fully_paid = round(unname(tt$estimate[1]), 3),
    mean_not_fully_paid = round(unname(tt$estimate[2]), 3),
    t_statistic = round(unname(tt$statistic), 3),
    p_value = signif(tt$p.value, 4)
  )
}))
print(ttest_results, row.names = FALSE)

# 5. Exploratory plots
bp <- barplot(by_term$default_rate_pct, names.arg = by_term$term_clean,
              col = c("lightblue", "deeppink"),
              ylim = c(0, max(by_term$default_rate_pct, na.rm = TRUE) * 1.25),
              main = "Not Fully Paid Rate by Loan Term",
              xlab = "Loan Term", ylab = "Not Fully Paid (%)")
text(bp, by_term$default_rate_pct, labels = paste0(by_term$default_rate_pct, "%"), pos = 3)

boxplot(fico_score ~ loan_status, data = df, col = c("lightgreen", "gold"),
        main = "FICO Score Distribution by Loan Status",
        xlab = "Loan Status", ylab = "FICO Score")

old_par <- par(mfrow = c(2, 3), mar = c(4, 4, 3, 1))
for (v in c("dti", "revol_util", "inq_last_6mths", "delinq_2yrs", "pub_rec")) {
  boxplot(df[[v]] ~ df$loan_status, col = c("lightyellow", "deeppink"),
          main = v, xlab = "", ylab = "Value", names = c("Paid", "Not Paid"))
}
par(old_par)

old_par <- par(mar = c(7, 4, 4, 2))
plot(seq_len(nrow(by_emp)), by_emp$default_rate_pct, type = "b", pch = 21, lwd = 2,
     col = "blue", bg = "deeppink", cex = 1.2, xaxt = "n",
     main = "Not Fully Paid Rate by Employment Length",
     xlab = "", ylab = "Not Fully Paid (%)")
axis(1, at = seq_len(nrow(by_emp)), labels = by_emp$emp_length_clean, las = 2)
par(old_par)

# Conclusion
# - Conducted exploratory analysis of loan data covering loan amount, interest rate, loan term, installment amount, employment length, annual income, DTI, FICO score, credit utilization and loan status.
# - Analyzed borrower and loan characteristics to understand patterns associated with loan repayment outcomes.
# - Examined DTI, delinquency history, public records, recent credit enquiries and revolving credit utilization as factors relevant to borrower repayment behaviour.