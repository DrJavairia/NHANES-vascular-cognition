library(tibble)
library(dplyr)
library(ggplot2)
library(gt)
library(gtExtras)

# --- 1. Summary table of unadjusted & adjusted survey-weighted regressions ---
reg_summary <- tribble(
  ~outcome,    ~predictor,        ~beta_crude, ~ci_crude,          ~p_crude, ~beta_adj, ~ci_adj,           ~p_adj,
  "cerad_imm", "Prior Stroke",    -1.809,      "-2.74 to -0.88",   "0.0004", -0.849,    "-1.77 to 0.07",   "0.0685",
  "cerad_imm", "Pulse Pressure",  -0.040,      "-0.051 to -0.029", "<0.001", -0.012,    "-0.025 to 0.001", "0.0667",
  "cerad_imm", "HbA1c (LBXGH)",   -0.480,      "-0.77 to -0.19",   "0.0019", -0.200,    "-0.44 to 0.04",   "0.0920",
  "CFDDS",     "Prior Stroke",   -10.920,      "-13.52 to -8.32",  "<0.001", -6.723,    "-8.98 to -4.47",  "<0.001",
  "CFDDS",     "Pulse Pressure",  -0.205,      "-0.257 to -0.154", "<0.001", -0.059,    "-0.093 to -0.025","0.0016",
  "CFDDS",     "HbA1c (LBXGH)",   -3.234,      "-4.66 to -1.81",   "<0.001", -1.427,    "-2.17 to -0.68",  "0.0007",
  "CFDCSR",    "Prior Stroke",    -0.828,      "-1.27 to -0.39",   "0.0006", -0.367,    "-0.74 to 0.01",   "0.0540",
  "CFDCSR",    "Pulse Pressure",  -0.018,      "-0.024 to -0.012", "<0.001", -0.004,    "-0.010 to 0.003", "0.2795",
  "CFDCSR",    "HbA1c (LBXGH)",   -0.255,      "-0.38 to -0.13",   "0.0002", -0.149,    "-0.26 to -0.04",  "0.0094"
)

gt_reg_table <- reg_summary %>%
  gt(groupname_col = "outcome") %>%
  tab_header(
    title = "Vascular Health and Cognitive Function (NHANES 2011–2014)",
    subtitle = "Survey-weighted linear regression models (unadjusted vs. adjusted)"
  ) %>%
  fmt_number(
    columns = c(beta_crude, beta_adj),
    decimals = 2
  ) %>%
  fmt_number(
    columns = c(beta_crude, beta_adj),
    rows = .data$predictor == "Pulse Pressure",
    decimals = 3
  ) %>%
  cols_label(
    predictor  = "Vascular Predictor",
    beta_crude = "Unadj. Beta",
    ci_crude   = "Unadj. 95% CI",
    p_crude    = "Unadj. p",
    beta_adj   = "Adj. Beta",
    ci_adj     = "Adj. 95% CI",
    p_adj      = "Adj. p"
  ) %>%
  tab_source_note(
    source_note = "Adjusted models control for age, sex, race/ethnicity, and education. Pulse pressure slopes are per 1 mmHg; HbA1c slopes are per 1%."
  ) %>%
  gt_theme_pff()

gt_reg_table


# --- 2. Forest plot of adjusted estimates ---
plot_df <- tribble(
  ~outcome,    ~predictor,       ~beta_adj, ~ci_low,  ~ci_high,
  "cerad_imm", "Prior Stroke",   -0.849,    -1.770,    0.070,
  "cerad_imm", "Pulse Pressure", -0.012,    -0.025,    0.001,
  "cerad_imm", "HbA1c (LBXGH)",  -0.200,    -0.440,    0.040,
  "CFDDS",     "Prior Stroke",   -6.723,    -8.980,   -4.470,
  "CFDDS",     "Pulse Pressure", -0.059,    -0.093,   -0.025,
  "CFDDS",     "HbA1c (LBXGH)",  -1.427,    -2.170,   -0.680,
  "CFDCSR",    "Prior Stroke",   -0.367,    -0.740,    0.010,
  "CFDCSR",    "Pulse Pressure", -0.004,    -0.010,    0.003,
  "CFDCSR",    "HbA1c (LBXGH)",  -0.149,    -0.260,   -0.040
) %>%
  mutate(
    predictor = factor(predictor, levels = c("HbA1c (LBXGH)", "Prior Stroke", "Pulse Pressure")),
    outcome   = factor(outcome, levels = c("cerad_imm", "CFDCSR", "CFDDS"))
  )

forest_plot <- ggplot(plot_df, aes(x = beta_adj, y = predictor)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "gray50") +
  geom_errorbar(
    aes(xmin = ci_low, xmax = ci_high),
    width = 0.2,
    orientation = "y",
    color = "#2C3E50"
  ) +
  geom_point(size = 3, color = "#1B4F72") +
  facet_wrap(~outcome, nrow = 1, scales = "free_x") +
  labs(
    title = "Adjusted Associations of Vascular Markers with Cognitive Scores",
    subtitle = "NHANES 2011–2014 survey-weighted linear regression (95% CIs)",
    x = "Adjusted Beta (95% CI)",
    y = NULL,
    caption = "Adjusted for age, sex, race/ethnicity, and education."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(),
    strip.text = element_text(face = "bold")
  )

forest_plot

ggsave(
  filename = "figures/Plot_NHANES.png",
  plot     = forest_plot,
  width    = 10,
  height   = 4.5,
  dpi      = 300
)