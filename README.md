# Vascular Health and Cognitive Function in Older U.S. Adults (NHANES 2011–2014)

## Clinical Question & Rationale

Vascular disease, arterial stiffness, and chronic dysglycemia are significant modifiable factors contributing to cognitive decline in later life. However, it remains clinically important to understand their relative impact across different cognitive domains. This project evaluates whether self-reported prior stroke (`MCQ160F`), elevated pulse pressure (`BPXSY1 - BPXDI1`), and higher HbA1c levels (`LBXGH`) are independently associated with lower performance in immediate memory, delayed memory, and processing speed/executive function among older U.S. adults (age\>60 years). Understanding which cognitive domains remain most vulnerable to vascular burden after accounting for age and education can help prioritize vascular risk management in aging populations.

## Data Source & Cohort

- **Data Source:** National Health and Nutrition Examination Survey (NHANES), combining two 2-year cycles (**2011–2012** and **2013–2014**).
- **Sample Size & Inclusion Criteria:** Adults aged $\ge 60$ years who completed the Mobile Examination Center (MEC) exam with valid 4-year exam weights (`WTMEC4YR`) and were eligible for the NHANES Cognitive Functioning (`CFQ`) module ($N = 3,472$; `CFQ` is restricted to participants aged $\ge 60$ years by protocol).
- **Exclusion Criteria:** Non-response categories (`"Refused"`, `"Don't know"`, `"Don't Know"`) were recoded to `NA`, and each regression model used complete-case observations available for that model's cognitive outcome, vascular predictor, and covariates.

## Methodology

- **Data Cleaning & Derived Variables:** Factor levels were standardized with `"No"` set as the reference category for prior stroke (`MCQ160F`). Total CERAD immediate recall (`cerad_imm`, range 0–30) was summed across three learning trials (`CFDCST1 + CFDCST2 + CFDCST3`), and pulse pressure (`pulse_pressure`, mmHg) was calculated as `BPXSY1 - BPXDI1`.
- **Survey-Weighted Statistical Analysis:** All descriptive statistics (`svymean()`, `svyby()`) and 18 survey-weighted linear regression models (`svyglm()`, Gaussian family) incorporated NHANES primary sampling units (`SDMVPSU`), strata (`SDMVSTRA`), and 4-year MEC weights (`WTMEC4YR`, `nest = TRUE`).
- **Model Specification & Assumptions:** Unadjusted and multivariable-adjusted models (controlling for age `RIDAGEYR`, sex `RIAGENDR`, race/ethnicity `RIDRETH3`, and education `DMDEDUC2`) were estimated across all three outcomes (`cerad_imm`, `CFDCSR`, `CFDDS`). Survey-weighted generalized linear models assume proper specification of the complex sampling design, linear conditional mean relationships for continuous predictors (`pulse_pressure`, `LBXGH`, `RIDAGEYR`), and independent sampling across strata/PSUs.

## Repository Structure & Workflow

- `scripts/01_data_prep_and_survey.R` =Non-response recoding, derived variables, missingness checks, and `svydesign()` setup.
- `scripts/02_regression_models.R` = Survey-weighted descriptives and 18 unadjusted/adjusted `svyglm()` models.
- `scripts/03_tables_and_plots.R` = Publication-style `gt` summary table and multi-panel `ggplot2` forest plot.
- `figures/` —=Exported figures (`Plot_NHANES.png` and `regression_table.png`).

``` text
NHANES 2011–2014 Older Adults Dataset (N = 3,472)
        │
        ▼
01_data_prep_and_survey.R
  ├─ Recode "Refused", "Don't know", "Don't Know" -> NA
  ├─ Derive cerad_imm & pulse_pressure
  ├─ Set factor reference levels & check missingness
  └─ Define survey design (SDMVPSU, SDMVSTRA, WTMEC4YR)
        │
        ▼
02_regression_models.R
  ├─ Weighted descriptive statistics (svymean, svyby)
  └─ 18 survey-weighted linear models (svyglm: unadjusted & adjusted)
        │
        ▼
03_tables_and_plots.R
  ├─ Summary regression table (gt) -> figures/regression_table.png
  └─ Adjusted forest plot (ggplot2) -> figures/Plot_NHANES.png
```

## Key Findings & Figures

- **Sample Overview:** Among older U.S. adults ($N = 3,472$), the survey-weighted mean age was 69.18 years (SE = 0.19), 54.88% (SE = 0.83%) were female, and 7.67% (SE = 0.51%) reported prior stroke. Weighted mean pulse pressure was 63.12 mmHg (SE = 0.75), mean HbA1c was 5.95% (SE = 0.03), mean `cerad_imm` was 19.72 (SE = 0.23), and mean `CFDDS` was 52.21 (SE = 0.57).
- **Processing Speed & Executive Function (`CFDDS`):** Prior stroke (adjusted $\beta = -6.72$, 95% CI: $-8.98$ to $-4.47$, $p < 0.001$), higher pulse pressure per 1 mmHg (adjusted $\beta = -0.059$, 95% CI: $-0.093$ to $-0.025$, $p = 0.0016$), and higher HbA1c per 1% (adjusted $\beta = -1.43$, 95% CI: $-2.17$ to $-0.68$, $p = 0.0007$) all remained independently associated with lower `CFDDS` scores after covariate adjustment.
- **Episodic Memory (`cerad_imm` & `CFDCSR`):** Crude negative associations attenuated after adjusting for demographics and education for immediate recall (`cerad_imm`: prior stroke $p = 0.0685$, pulse pressure $p = 0.0667$, HbA1c $p = 0.0920$), whereas higher HbA1c remained significantly associated with lower delayed recall (`CFDCSR`: adjusted $\beta = -0.15$, 95% CI: $-0.26$ to $-0.04$, $p = 0.0094$).

![Adjusted Associations Forest Plot](figures/Plot_NHANES.png)

![Survey-Weighted Regression Summary](figures/regression_table.png)

## Clinical Takeaway & Limitations

- **Clinical Takeaway:** Processing speed and executive function (`CFDDS`) demonstrated the strongest, most consistent vulnerability to cerebrovascular and cardiometabolic burden after adjusting for confounders (age, education, race), aligning with subcortical/frontostriatal sensitivity to microvascular and hemodynamic injury.
- **Limitations:**
  1.  Cross-sectional designs do not allow for causal inferences.
  2.  Prior stroke was reported by participants rather than clinically adjudicated.
  3.  Model-specific complete-case handling excluded individuals missing cognitive or biomarker data.

## Author & Research Profiles

- **ResearchGate:** [Fnu Javairia](https://www.researchgate.net/profile/Fnu-Javairia)
