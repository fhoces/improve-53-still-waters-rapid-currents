# 03_estimate.R: equations 2 and 3 of the paper (PDF p. 24) with fixest, for every chain:
#   worker      : worker_panel.csv, outcomes log earnings and log hours, treatment = adopter (Figure 5, Figure 7 (a))
#   workplace_respondent_rows : outcomes log headcount and log total hours of the cell, treatment = own
#                 encouraged answer, fixed effects by switch k_fe_respondent_rows (Figure 8, Figure 7 (c))
#   workplace_cell_rows       : the same outcomes, one row per cell and month, cell fixed effects
# Equation 2: Y_it = sum_tau lambda_1tau X_i 1{t=tau} + sum_{tau != 2022M11} beta_tau A_i 1{t=tau} + alpha_i + e_it
# Equation 3: Y_it = sum_tau lambda_1tau X_i 1{t=tau} + lambda_2 A_i t + sum_{y=2023}^{2024} beta_y A_i 1{y(t)=y}
#             + alpha_i + e_it, with 2022M12 in the 2023 term (footnote 13).
# X_i: survey occupation (as survey occupation x month fixed effects, PAPER line 702), age, gender and potential
# experience in 2022 (lines 707 to 708), each with its own coefficient in every month (switch d).
# Standard errors: one-way clustered on the survey workplace x survey occupation cell (switch j).
# Output: estimates_eq3_pooled.csv, estimates_eq2_monthly.csv, estimates_summary.txt in OUTPUT_DIR.

if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
source("code/settings.R"); source("code/00_functions.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)

ref_t <- month_index(SW$c_ref_month, SW$c_first_month)
if (SW$j_cluster != "cell") stop("unknown value of switch j: ", SW$j_cluster)

add_terms <- function(d) {
  y23 <- SW$i_year_terms$y2023; y24 <- SW$i_year_terms$y2024
  d[, `:=`(treat_y2023 = treat * (mon >= y23[1] & mon <= y23[2]),
           treat_y2024 = treat * (mon >= y24[1] & mon <= y24[2]),
           treat_trend = treat * t)]
  # Check: the 2023 term covers 13 months, the 2024 term 12 (switch i).
  n23 <- uniqueN(d[mon >= y23[1] & mon <= y23[2], mon]); n24 <- uniqueN(d[mon >= y24[1] & mon <= y24[2], mon])
  if (n23 != 13L || n24 != 12L) stop("year terms cover ", n23, " and ", n24, " months, expected 13 and 12")
  d
}

controls_rhs <- function() {
  if (SW$d_control_form == "linear") return(list(rhs = "i(t, age22) + i(t, fem) + i(t, pexp)", fe = ""))
  if (SW$d_control_form == "bands")  return(list(rhs = "i(t, fem)", fe = " + ageb^t + pexpb^t"))
  stop("unknown value of switch d: ", SW$d_control_form)
}

fit <- function(d, y, fe, eq) {
  ct <- controls_rhs()
  if (eq == 2L) {
    rhs <- paste0("i(t, treat, ref = ", ref_t, ") + ", ct$rhs)
  } else {
    trend <- switch(SW$h_trend, linear = "treat_trend + ", none = "", stop("unknown value of switch h"))
    rhs <- paste0(trend, "treat_y2023 + treat_y2024 + ", ct$rhs)
  }
  f <- as.formula(paste0(y, " ~ ", rhs, " | ", fe, " + socc^t", ct$fe))
  feols(f, data = d, cluster = ~cell)
}

tidy <- function(m, keep) {
  cf <- coef(m); se <- se(m); ci <- confint(m, level = CONF_LEVEL)
  k <- grep(keep, names(cf))
  data.table(term = names(cf)[k], coef = unname(cf[k]), se = unname(se[k]),
             ci_lo = ci[k, 1], ci_hi = ci[k, 2], n_obs = nobs(m))
}

chains <- list(
  list(chain = "worker", file = "worker_panel.csv", treat = "adopt",
       outcomes = c("log_earn", "log_hrs"), fe = "id"),
  list(chain = "workplace_respondent_rows", file = "workplace_respondent_rows.csv", treat = "enc",
       outcomes = c("log_headcount", "log_total_hrs"),
       fe = switch(SW$k_fe_respondent_rows, respondent = "id", workplace = "cell",
                   stop("unknown value of switch k_fe_respondent_rows"))),
  list(chain = "workplace_cell_rows", file = "workplace_cells.csv", treat = "enc",
       outcomes = c("log_headcount", "log_total_hrs"), fe = "cell")
)

eq3 <- list(); eq2 <- list()
for (ch in chains) {
  d <- read_out(ch$file)
  d[, treat := get(ch$treat)]
  d <- add_terms(d)
  for (y in ch$outcomes) {
    m3 <- fit(d, y, ch$fe, 3L)
    r3 <- tidy(m3, "^treat_")
    r3[, n_clusters := uniqueN(d[!is.na(get(y)), cell])]
    r3[, n_months_y2023 := uniqueN(d[treat_y2023 == 1, mon])]
    eq3[[length(eq3) + 1L]] <- cbind(data.table(chain = ch$chain, fixed_effect = ch$fe, outcome = y), r3)
    m2 <- fit(d, y, ch$fe, 2L)
    r2 <- tidy(m2, ":treat$")
    r2[, n_clusters := uniqueN(d[!is.na(get(y)), cell])]
    # Check: the reference month has no coefficient.
    if (any(grepl(paste0("^t::", ref_t, ":"), r2$term))) stop("reference month carries a coefficient")
    if (nrow(r2) != length(window_months()) - 1L) message("note: ", ch$chain, " ", y, ": ", nrow(r2),
                                                           " monthly terms estimated (some months empty)")
    r2[, t := as.integer(sub("^t::(-?[0-9]+):treat$", "\\1", term))]
    r2[, mon := window_months()[t]]
    eq2[[length(eq2) + 1L]] <- cbind(data.table(chain = ch$chain, fixed_effect = ch$fe, outcome = y), r2)
  }
}
eq3 <- rbindlist(eq3); eq2 <- rbindlist(eq2)
eq3[, inside_bound := ci_lo > -BOUND & ci_hi < BOUND]
eq2[, inside_bound := ci_lo > -BOUND & ci_hi < BOUND]
write_out(eq3, "estimates_eq3_pooled.csv")
write_out(eq2, "estimates_eq2_monthly.csv")

fmt <- function(x) formatC(x, format = "f", digits = 4)
lines <- c(sprintf("Equation 3, pooled; %s%% intervals; bound plus and minus %s; switches: a=%s b=%s d=%s f=%s h=%s k=%s/%s l=%s m=%s",
                   100 * CONF_LEVEL, BOUND, SW$a_job_aggregation, SW$b_zero_in_log, SW$d_control_form,
                   SW$f_dont_know, SW$h_trend, SW$k_fe_respondent_rows, SW$k_cell_encouraged, SW$l_scope,
                   SW$m_register_exclusions))
for (i in seq_len(nrow(eq3))) {
  r <- eq3[i]
  if (r$term == "treat_trend") next
  lines <- c(lines, sprintf("%-26s %-14s %-12s coef %s  se %s  [%s, %s]  both ends inside +-%s: %s",
                            r$chain, r$outcome, r$term, fmt(r$coef), fmt(r$se), fmt(r$ci_lo), fmt(r$ci_hi),
                            BOUND, if (r$inside_bound) "yes" else "no"))
}
write_text_out(lines, "estimates_summary.txt")
cat(lines, sep = "\n")
