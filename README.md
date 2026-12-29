# Loan Prediction and Credit Risk Analysis using R

Descriptive statistical analysis, exploratory data analysis (EDA), and Welch two-sample t-tests examining loan repayment outcomes (Fully Paid vs. Not Fully Paid) across *9,072* loans in *R* and *RStudio*.

## Key Findings
- *Repayment split:* 6,729 loans (74.17%) were Fully Paid and 2,343 (25.83%) were Not Fully Paid.
- *Loan term:* 60 months loans had a higher Not Fully Paid rate (38.99%, n = 2,139) than 36 months loans (21.77%, n = 6,933).
- *Credit risk comparison (Welch t-test):* Not Fully Paid borrowers showed higher mean interest rate (15.905 vs. 12.343, p = 3.277e-145), higher DTI (20.370 vs. 17.685, p = 3.815e-30), higher revolving utilization (50.201 vs. 45.250, p = 2.556e-17), more recent enquiries (0.678 vs. 0.542, p = 4.479e-10), more 2-year delinquencies (0.393 vs. 0.301, p = 2.019e-04), and lower FICO score (692.070 vs. 703.627, p = 1.112e-56). Public records did not differ significantly (0.238 vs. 0.224, p = 0.3065).

## Exploratory Plots
![Not Fully Paid Rate by Loan Term](01_default_rate_by_term.png)
![FICO Score Distribution by Loan Status](02_fico_by_loan_status.png)
![Credit Risk Factors by Repayment Outcome](03_credit_risk_factors.png)
![Not Fully Paid Rate by Employment Length](04_default_by_emp_length.png)

## Conclusion
- Conducted exploratory analysis of loan data covering loan amount, interest rate, loan term, installment amount, employment length, annual income, DTI, FICO score, credit utilization and loan status.
- Analyzed borrower and loan characteristics to understand patterns associated with loan repayment outcomes.
- Examined DTI, delinquency history, public records, recent credit enquiries and revolving credit utilization as factors relevant to borrower repayment behaviour.