#load packages : 

install.packages("nhanesA")
library(nhanesA)

install.packages("tidyverse")
library(tidyverse)

install.packages("survey")
library(survey)

#load datsets (2011-2012, g) : 

demo_g <- nhanes("DEMO_G")
cfq_g  <- nhanes("CFQ_G")
bpx_g  <- nhanes("BPX_G")
ghb_g  <- nhanes("GHB_G")   # Optional: Glycohemoglobin (HbA1c)
mcq_g  <- nhanes("MCQ_G")   # Optional: Medical Conditions (Stroke history)


#joining using SEQN : 

cog_vasc_g <- inner_join (demo_g ,cfq_g , by = "SEQN") %>%  #contains rows with common id (SEQN) and has all columns from both datsets 
  left_join(bpx_g, by = "SEQN") %>%
  left_join(ghb_g, by = "SEQN") %>%
  left_join(mcq_g, by = "SEQN")


View(cog_vasc_g)

#load 2013-2014 , h datasets: 

demo_h <- nhanes("DEMO_H")
cfq_h  <- nhanes("CFQ_H")
bpx_h  <- nhanes("BPX_H")
ghb_h  <- nhanes("GHB_H")
mcq_h  <- nhanes("MCQ_H")

#merge datsets using SEQN : 
cog_vasc_h <- demo_h %>%
  inner_join(cfq_h, by = "SEQN") %>%
  left_join(bpx_h, by = "SEQN") %>%
  left_join(ghb_h, by = "SEQN") %>%
  left_join(mcq_h, by = "SEQN")

View(cog_vasc_h)

# Defining the exact columns I need for my analysis
keep_vars <- c(
  "SEQN", "SDDSRVYR", "WTMEC2YR", "SDMVPSU", "SDMVSTRA", # Survey design & ID
  "RIDAGEYR", "RIAGENDR", "RIDRETH3", "DMDEDUC2",        # Demographics
  "CFDDS", "CFDCST1", "CFDCST2", "CFDCST3", "CFDCSR",    # Cognitive scores
  "BPXSY1", "BPXDI1", "LBXGH", "MCQ160F"                 # Vascular predictors
)

# Subset both datasets to those exact columns
g_clean <- cog_vasc_g[, keep_vars]
h_clean <- cog_vasc_h[, keep_vars]

cog_vasc_full <- bind_rows(g_clean, h_clean)

#create 4-year survey weights
cog_vasc_full$WTMEC4YR <- cog_vasc_full$WTMEC2YR / 2

View(cog_vasc_full)

#Load / inspect source dataset ---
dim(cog_vasc_full)
str(cog_vasc_full)
summary(cog_vasc_full$RIDAGEYR)

# Inspect factor levels and non-response / NA counts
levels(cog_vasc_full$DMDEDUC2)
levels(cog_vasc_full$MCQ160F)
unique(cog_vasc_full$DMDEDUC2)
unique(cog_vasc_full$MCQ160F)

cog_vasc_full %>%
  summarise(across(where(is.factor), list(
    Refused  = ~ sum(as.character(.x) == "Refused", na.rm = TRUE),
    DontKnow = ~ sum(as.character(.x) == "Don't know", na.rm = TRUE),
    TotalNA  = ~ sum(is.na(.x))
  )))

# --- Stage 1: Recode non-response categories to NA ---

cog_vasc_clean <- cog_vasc_full %>%
  mutate(across(
    where(is.factor),
    ~ as.character(.x) %>%
      na_if("Refused") %>%
      na_if("Don't know") %>%
      na_if("Don't Know") %>%
      factor(levels = levels(.x))
  ))

table(cog_vasc_clean$DMDEDUC2, useNA = "ifany")
table(cog_vasc_clean$MCQ160F, useNA = "ifany")

# --- Stage 2: Derive cognitive and vascular variables ---
cog_vasc_clean <- cog_vasc_clean %>%
  mutate(
    cerad_imm      = CFDCST1 + CFDCST2 + CFDCST3, # Total CERAD immediate recall (0-30)
    pulse_pressure = BPXSY1 - BPXDI1              # Arterial pulse pressure (mmHg)
  )

summary(cog_vasc_clean$cerad_imm)
summary(cog_vasc_clean$pulse_pressure)

# --- Stage 3: Set factor reference levels and drop unused levels ---
cog_vasc_clean <- cog_vasc_clean %>%
  mutate(
    MCQ160F  = relevel(droplevels(MCQ160F), ref = "No"),
    DMDEDUC2 = droplevels(DMDEDUC2)
  )

levels(cog_vasc_clean$MCQ160F)
table(cog_vasc_clean$MCQ160F, useNA = "ifany")
table(cog_vasc_clean$DMDEDUC2, useNA = "ifany")

# --- Stage 4: Missingness check ---
colSums(is.na(cog_vasc_clean))
percentage_missing <- colMeans(is.na(cog_vasc_clean)) * 100
percentage_missing

# --- Stage 5: Complex survey design object ---
nhanes_design <- svydesign(
  id      = ~SDMVPSU,
  strata  = ~SDMVSTRA,
  weights = ~WTMEC4YR,
  nest    = TRUE,
  data    = cog_vasc_clean
)

summary(nhanes_design)