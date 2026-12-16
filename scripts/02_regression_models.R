library(survey)

# --- 1. Descriptive statistics (survey-weighted) ---

# Weighted means & standard errors for continuous variables
svymean(~RIDAGEYR + pulse_pressure + BPXSY1 + BPXDI1 + LBXGH + cerad_imm + CFDDS,
        design = nhanes_design,
        na.rm = TRUE)

# Weighted proportions for categorical variables
svymean(~MCQ160F + RIAGENDR + RIDRETH3 + DMDEDUC2,
        design = nhanes_design,
        na.rm = TRUE)

# Weighted means of cognitive & vascular variables by prior stroke status
svyby(~cerad_imm + CFDDS + pulse_pressure + LBXGH,
      by = ~MCQ160F,
      design = nhanes_design,
      FUN = svymean,
      na.rm = TRUE)


# --- 2. Regression models: CERAD Immediate Recall (cerad_imm) ---

# Prior stroke (MCQ160F) -> cerad_imm
mod_stroke_unadjusted <- svyglm(cerad_imm ~ MCQ160F, design = nhanes_design)
summary(mod_stroke_unadjusted)
confint(mod_stroke_unadjusted)

mod_stroke_adj <- svyglm(
  cerad_imm ~ MCQ160F + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_stroke_adj)
confint(mod_stroke_adj)

# Pulse pressure -> cerad_imm
mod_pp_unadjusted <- svyglm(cerad_imm ~ pulse_pressure, design = nhanes_design)
summary(mod_pp_unadjusted)
confint(mod_pp_unadjusted)

mod_pp_adj <- svyglm(
  cerad_imm ~ pulse_pressure + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_pp_adj)
confint(mod_pp_adj)

# HbA1c (LBXGH) -> cerad_imm
mod_LBXGH_unadjusted <- svyglm(cerad_imm ~ LBXGH, design = nhanes_design)
summary(mod_LBXGH_unadjusted)
confint(mod_LBXGH_unadjusted)

mod_LBXGH_adj <- svyglm(
  cerad_imm ~ LBXGH + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_LBXGH_adj)
confint(mod_LBXGH_adj)


# --- 3. Regression models: Digit Symbol Substitution (CFDDS) ---

# Prior stroke (MCQ160F) -> CFDDS
mod_CFDDS_unadjusted <- svyglm(CFDDS ~ MCQ160F, design = nhanes_design)
summary(mod_CFDDS_unadjusted)
confint(mod_CFDDS_unadjusted)

mod_CFDDS_adj <- svyglm(
  CFDDS ~ MCQ160F + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_CFDDS_adj)
confint(mod_CFDDS_adj)

# Pulse pressure -> CFDDS
mod_CFDDS_pp_unadjusted <- svyglm(CFDDS ~ pulse_pressure, design = nhanes_design)
summary(mod_CFDDS_pp_unadjusted)
confint(mod_CFDDS_pp_unadjusted)

mod_CFDDS_pp_adj <- svyglm(
  CFDDS ~ pulse_pressure + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_CFDDS_pp_adj)
confint(mod_CFDDS_pp_adj)

# HbA1c (LBXGH) -> CFDDS
mod_CFDDS_LBXGH_unadjusted <- svyglm(CFDDS ~ LBXGH, design = nhanes_design)
summary(mod_CFDDS_LBXGH_unadjusted)
confint(mod_CFDDS_LBXGH_unadjusted)

mod_CFDDS_LBXGH_adj <- svyglm(
  CFDDS ~ LBXGH + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_CFDDS_LBXGH_adj)
confint(mod_CFDDS_LBXGH_adj)


# --- 4. Regression models: CERAD Delayed Recall (CFDCSR) ---

# Prior stroke (MCQ160F) -> CFDCSR
mod_CFDCSR_stroke_unadjusted <- svyglm(CFDCSR ~ MCQ160F, design = nhanes_design)
summary(mod_CFDCSR_stroke_unadjusted)
confint(mod_CFDCSR_stroke_unadjusted)

mod_CFDCSR_stroke_adj <- svyglm(
  CFDCSR ~ MCQ160F + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_CFDCSR_stroke_adj)
confint(mod_CFDCSR_stroke_adj)

# Pulse pressure -> CFDCSR
mod_CFDCSR_pp_unadjusted <- svyglm(CFDCSR ~ pulse_pressure, design = nhanes_design)
summary(mod_CFDCSR_pp_unadjusted)
confint(mod_CFDCSR_pp_unadjusted)

mod_CFDCSR_pp_adj <- svyglm(
  CFDCSR ~ pulse_pressure + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_CFDCSR_pp_adj)
confint(mod_CFDCSR_pp_adj)

# HbA1c (LBXGH) -> CFDCSR
mod_CFDCSR_LBXGH_unadjusted <- svyglm(CFDCSR ~ LBXGH, design = nhanes_design)
summary(mod_CFDCSR_LBXGH_unadjusted)
confint(mod_CFDCSR_LBXGH_unadjusted)

mod_CFDCSR_LBXGH_adj <- svyglm(
  CFDCSR ~ LBXGH + RIDAGEYR + RIAGENDR + RIDRETH3 + DMDEDUC2,
  design = nhanes_design
)
summary(mod_CFDCSR_LBXGH_adj)
confint(mod_CFDCSR_LBXGH_adj)

