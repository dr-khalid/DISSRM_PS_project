/*==============================================================================
DISSRM Project - Stata Analysis Script
================================================================================
Project: Dynamic Integrated System for Statistical Risk Management
Author: Dr. Khalid
Date: November 6, 2025
Description: Main statistical analysis script for DISSRM project

This script performs:
1. Data import and preparation
2. Descriptive statistics
3. Regression analysis
4. Model diagnostics
5. Results export for visualization

Prerequisites:
- Cleaned data exported from Jupyter notebook
- Data file: ../data/processed/dissrm_data_for_stata.csv
==============================================================================*/

// Clear memory and set working directory
clear all
set more off
capture log close

// Set working directory to project root
cd "`c(pwd)'"

// Start log file
log using "data/results/dissrm_analysis_log.log", replace

/*------------------------------------------------------------------------------
1. DATA IMPORT AND SETUP
------------------------------------------------------------------------------*/

// Import cleaned data from CSV
import delimited "data/processed/dissrm_data_for_stata.csv", clear

// Display data structure
describe
summarize

// Label variables for better output
label variable id "Unique identifier"
label variable risk_factor_1 "Primary risk factor"
label variable risk_factor_2 "Secondary risk factor"
label variable outcome_variable "Binary outcome (0/1)"
label variable control_var "Control variable"
label variable risk_score "Composite risk score"

// Encode string variables if needed
encode control_var, generate(control_var_num)
label variable control_var_num "Control variable (numeric)"

/*------------------------------------------------------------------------------
2. DESCRIPTIVE STATISTICS
------------------------------------------------------------------------------*/

// Generate comprehensive descriptive statistics
tabstat risk_factor_1 risk_factor_2 risk_score outcome_variable, ///
    statistics(mean sd min max p25 p50 p75 n) columns(statistics)

// Cross-tabulation of outcome by control variable
tabulate control_var outcome_variable, chi2

// Save descriptive statistics
tabstat risk_factor_1 risk_factor_2 risk_score outcome_variable, ///
    statistics(mean sd min max p25 p50 p75 n) columns(statistics) ///
    save

matrix desc_stats = r(StatTotal)
matrix list desc_stats

/*------------------------------------------------------------------------------
3. REGRESSION ANALYSIS
------------------------------------------------------------------------------*/

// Model 1: Simple logistic regression
logistic outcome_variable risk_factor_1
estimates store model1

// Display odds ratios
logistic, or

// Model 2: Multiple logistic regression
logistic outcome_variable risk_factor_1 risk_factor_2 i.control_var_num
estimates store model2

// Display odds ratios
logistic, or

// Model 3: Full model with interaction
logistic outcome_variable c.risk_factor_1##c.risk_factor_2 i.control_var_num
estimates store model3

// Compare models
estimates table model1 model2 model3, b(%9.3f) se(%9.3f) stats(N ll aic bic)

/*------------------------------------------------------------------------------
4. MODEL DIAGNOSTICS
------------------------------------------------------------------------------*/

// Hosmer-Lemeshow goodness-of-fit test (for model2)
estimates restore model2
estat gof, group(10)

// ROC analysis
lroc
graph export "outputs/figures/roc_curve.png", replace

// Residual analysis
predict residuals, residuals
predict fitted_values, pr

// Export residuals for plotting in Python
preserve
keep id residuals fitted_values
export delimited "data/results/model_diagnostics.csv", replace
restore

/*------------------------------------------------------------------------------
5. RESULTS EXPORT
------------------------------------------------------------------------------*/

// Export regression coefficients
estimates restore model2
matrix coef_matrix = e(b)'
matrix se_matrix = vecdiag(cholesky(diag(vecdiag(e(V)))))'
matrix results = coef_matrix, se_matrix

// Save coefficient results
preserve
clear
svmat results
rename results1 coefficient
rename results2 std_error
generate variable = ""
replace variable = "risk_factor_1" in 1
replace variable = "risk_factor_2" in 2
replace variable = "control_var_B" in 3
replace variable = "control_var_C" in 4
replace variable = "_cons" in 5
order variable coefficient std_error
export delimited "data/results/regression_coefficients.csv", replace
restore

// Generate predicted probabilities
predict predicted_prob, pr
export delimited id risk_factor_1 risk_factor_2 outcome_variable predicted_prob ///
    using "data/results/predicted_probabilities.csv", replace

/*------------------------------------------------------------------------------
6. ADDITIONAL ANALYSIS
------------------------------------------------------------------------------*/

// Marginal effects
margins, dydx(*) post
marginsplot, recast(scatter) title("Marginal Effects")
graph export "outputs/figures/marginal_effects.png", replace

// Predicted probabilities by risk factors
margins, at(risk_factor_1=(20(10)80)) post
marginsplot, recast(line) title("Predicted Probability by Risk Factor 1")
graph export "outputs/figures/predicted_prob_rf1.png", replace

/*------------------------------------------------------------------------------
7. SUMMARY AND CLEANUP
------------------------------------------------------------------------------*/

// Display final model summary
estimates restore model2
display "Final Model Summary:"
logistic, or

// Save final estimates
estimates save "data/results/final_model", replace

// Close log file
log close

display "Analysis completed successfully!"
display "Results saved in data/results/ directory"
display "Figures saved in outputs/figures/ directory"
display "Return to Jupyter notebook for visualization"