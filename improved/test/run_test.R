# run_test.R: made-up data, execution test, no result.
# The test of action 8 of the plan, plus the checks of actions 4 to 7:
#   1. no input column name appears in any script but settings.R (action 4);
#   2. the hand counts of test/micro_counts.R (actions 5 and 6);
#   3. two made-up panels (seed 53): planted effect 0 and 0.05 log points; row counts by month against the
#      generator's own counts; the pooled coefficients of equation 3 against the planted values; the reference
#      month and the 13 months of the 2023 term (action 7);
#   4. the planted adopter trend: equation 3 with and without its trend term;
#   5. every alternative switch value at once, to show it runs;
#   6. coverage over REPS further seeds per planted value.
# Usage, from the working folder: Rscript test/run_test.R [REPS]   (REPS default 50; 0 skips step 6)
# Outputs: test/output/MADEUP-execution-test-no-result_test_results.csv and _test_summary.txt.

suppressPackageStartupMessages(library(data.table))
if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
source("code/settings.R")
LABEL <- "made-up data, execution test, no result"
PFX <- "MADEUP-execution-test-no-result_"
args <- commandArgs(trailingOnly = TRUE)
REPS <- if (length(args)) as.integer(args[1]) else 50L
base <- "test/output"
res <- data.table(step = character(), check = character(), expected = character(), got = character(), pass = logical())
add <- function(step, check, expected, got, pass) {
  res <<- rbind(res, data.table(step = step, check = check, expected = as.character(expected),
                                got = as.character(got), pass = pass))
}

# 1. Column names.
names_in <- unique(unlist(lapply(COL, unname)))
for (f in setdiff(list.files("code", pattern = "\\.R$", full.names = TRUE), "code/settings.R")) {
  txt <- sub("#.*$", "", readLines(f))
  hits <- names_in[vapply(names_in, function(n) any(grepl(paste0("\\b", n, "\\b"), txt)), logical(1))]
  add("1 column names", paste("no input column name in", f), "none", if (length(hits)) paste(hits, collapse = " ") else "none",
      length(hits) == 0L)
}

# 2. Hand counts.
mc <- system2("Rscript", "test/micro_counts.R", stdout = TRUE, stderr = FALSE)
add("2 hand counts", "test/micro_counts.R", "ALL PASS", tail(mc, 1), any(grepl("^ALL PASS", mc)))

env_for <- function(dir, override = "") c(paste0("R53_INPUT_DIR=", file.path(dir, "input")),
  paste0("R53_OUTPUT_DIR=", file.path(dir, "output")), paste0("R53_LABEL=", shQuote(LABEL)),
  paste0("R53_SWITCH_OVERRIDE=", override))
make <- function(dir, delta, seed) {
  st <- system2("Rscript", c("test/make_test_panel.R", dir, delta, seed), stdout = FALSE, stderr = FALSE)
  if (st != 0) stop("make_test_panel failed for ", dir)
}
pipeline <- function(dir, override = "", outdir = "output") {
  env <- env_for(dir, override); env[2] <- paste0("R53_OUTPUT_DIR=", file.path(dir, outdir))
  for (s in c("code/01_worker_panel.R", "code/02_workplace_panel.R", "code/03_estimate.R")) {
    st <- system2("Rscript", s, env = env, stdout = FALSE, stderr = FALSE)
    if (st != 0) return(FALSE)
  }
  TRUE
}
rd <- function(p) fread(p, skip = if (startsWith(readLines(p, n = 1L), "#")) 1L else 0L)
est <- function(dir, outdir = "output") rd(file.path(dir, outdir, paste0(PFX, "estimates_eq3_pooled.csv")))
covers <- function(e, ch, oc, tm, value) {
  r <- e[e$chain == ch & e$outcome == oc & e$term == tm]
  list(r = r, ok = nrow(r) == 1L && r$ci_lo <= value && value <= r$ci_hi)
}
fmt <- function(r) sprintf("%.4f [%.4f, %.4f]", r$coef, r$ci_lo, r$ci_hi)

# 3. The two runs of the plan.
targets <- list(
  list(chain = "worker", outcome = "log_earn", planted = "delta"),
  list(chain = "workplace_respondent_rows", outcome = "log_total_hrs", planted = "delta"),
  list(chain = "workplace_cell_rows", outcome = "log_total_hrs", planted = "delta"),
  list(chain = "workplace_respondent_rows", outcome = "log_headcount", planted = "zero"),
  list(chain = "workplace_cell_rows", outcome = "log_headcount", planted = "zero"))
for (delta in c(0, 0.05)) {
  dir <- file.path(base, paste0(PFX, "panel_delta_", delta))
  make(dir, delta, 53L)
  ok <- pipeline(dir)
  add("3 runs", paste("pipeline runs, delta", delta), "TRUE", ok, ok)
  if (!ok) next
  tw <- rd(file.path(dir, "truth_counts_worker.csv"))
  gw <- rd(file.path(dir, "output", paste0(PFX, "worker_counts_by_month.csv")))
  m <- merge(tw, gw, by = "mon", suffixes = c("_truth", "_got"), all = TRUE)
  add("3 runs", paste("worker rows by month = generator count, delta", delta), "48 months equal",
      sum(m$rows_truth == m$rows_got, na.rm = TRUE), isTRUE(all(m$rows_truth == m$rows_got)))
  add("3 runs", paste("worker log-earnings rows by month = generator count, delta", delta), "48 months equal",
      sum(m$rows_log_earn_truth == m$rows_log_earn_got, na.rm = TRUE),
      isTRUE(all(m$rows_log_earn_truth == m$rows_log_earn_got)))
  tc <- rd(file.path(dir, "truth_counts_cells.csv"))
  gc <- rd(file.path(dir, "output", paste0(PFX, "workplace_counts_by_month.csv")))
  mc2 <- merge(tc, gc[, .(mon, cell_rows_got = cell_rows)], by = "mon", all = TRUE)
  add("3 runs", paste("cell rows by month = generator count, delta", delta), "48 months equal",
      sum(mc2$cell_rows == mc2$cell_rows_got, na.rm = TRUE), isTRUE(all(mc2$cell_rows == mc2$cell_rows_got)))
  e <- est(dir)
  add("3 runs", paste("2023 term covers 13 months, delta", delta), 13, unique(e$n_months_y2023),
      all(e$n_months_y2023 == 13L))
  e2 <- rd(file.path(dir, "output", paste0(PFX, "estimates_eq2_monthly.csv")))
  add("3 runs", paste("no coefficient for the reference month 2022M11, delta", delta), 0,
      sum(e2$mon == SW$c_ref_month), !any(e2$mon == SW$c_ref_month))
  for (tg in targets) for (term in c("treat_y2023", "treat_y2024")) {
    v <- if (tg$planted == "delta") delta else 0
    cv <- covers(e, tg$chain, tg$outcome, term, v)
    add("3 runs", paste(tg$chain, tg$outcome, term, "interval holds the planted value"), v, fmt(cv$r), cv$ok)
  }
}

# 4. Planted trend: delta 0.05 panel, equation 3 without its trend term (h = "none", not the paper).
dir <- file.path(base, paste0(PFX, "panel_delta_0.05"))
ov <- file.path(base, paste0(PFX, "override_h_none.R"))
writeLines(c(paste("#", LABEL), 'SW$h_trend <- "none"'), ov)
ok <- pipeline(dir, ov, "output_h_none")
if (ok) {
  e0 <- est(dir, "output_h_none"); e1 <- est(dir)
  for (term in c("treat_y2023", "treat_y2024")) {
    c1 <- covers(e1, "worker", "log_earn", term, 0.05); c0 <- covers(e0, "worker", "log_earn", term, 0.05)
    add("4 trend", paste("worker log_earn", term, "with the trend term holds 0.05"), 0.05, fmt(c1$r), c1$ok)
    add("4 trend", paste("worker log_earn", term, "without the trend term misses 0.05 (trend not absorbed)"),
        "interval misses 0.05", fmt(c0$r), !c0$ok)
  }
} else add("4 trend", "pipeline runs with h = none", "TRUE", FALSE, FALSE)

# 5. Every alternative switch value at once.
ov <- file.path(base, paste0(PFX, "override_alternatives.R"))
writeLines(c(paste("#", LABEL), 'SW$a_job_aggregation <- "main"', 'SW$b_zero_in_log <- "log1p"',
             'SW$m_register_exclusions <- "fill_zero"', 'SW$d_control_form <- "bands"', 'SW$f_dont_know <- "drop"',
             'SW$k_fe_respondent_rows <- "workplace"', 'SW$k_cell_encouraged <- "majority"',
             'SW$l_scope <- "all_occupations"'), ov)
ok <- pipeline(dir, ov, "output_alternatives")
add("5 alternatives", "pipeline runs with a=main b=log1p m=fill_zero d=bands f=drop k=workplace/majority l=all_occupations",
    "TRUE", ok, ok)

# 6. Coverage over further seeds.
if (REPS > 0L) {
  cov <- list()
  for (delta in c(0, 0.05)) for (s in seq_len(REPS)) {
    dir <- file.path(base, "coverage_tmp")
    unlink(dir, recursive = TRUE)
    make(dir, delta, 1000L + s)
    if (!pipeline(dir)) next
    e <- est(dir)[chain == "worker" & outcome == "log_earn" & term %in% c("treat_y2023", "treat_y2024")]
    e[, `:=`(delta = delta, seed = 1000L + s)]
    cov[[length(cov) + 1L]] <- e
  }
  unlink(file.path(base, "coverage_tmp"), recursive = TRUE)
  cov <- rbindlist(cov)
  cov[, holds := ci_lo <= delta & delta <= ci_hi]
  cs <- cov[, .(runs = .N, mean_coef = mean(coef), share_holding = mean(holds)), by = .(delta, term)]
  p <- file.path(base, paste0(PFX, "coverage.csv"))
  writeLines(paste("#", LABEL), p); fwrite(cov, p, append = TRUE, col.names = TRUE)
  for (i in seq_len(nrow(cs))) add("6 coverage", sprintf("worker log_earn %s, delta %s, %d seeds: mean and share of 95%% intervals holding delta",
                                                          cs$term[i], cs$delta[i], cs$runs[i]),
                                   "mean near delta, share near 0.95",
                                   sprintf("mean %.4f, share %.2f", cs$mean_coef[i], cs$share_holding[i]),
                                   abs(cs$mean_coef[i] - cs$delta[i]) < 0.005 && cs$share_holding[i] >= 0.85)
}

p <- file.path(base, paste0(PFX, "test_results.csv"))
writeLines(paste("#", LABEL), p); fwrite(res, p, append = TRUE, col.names = TRUE)
summ <- c(paste("#", LABEL), sprintf("%-4s %-5s %s | expected %s | got %s", ifelse(res$pass, "PASS", "FAIL"),
          substr(res$step, 1, 1), res$check, res$expected, res$got),
          sprintf("%d of %d checks pass", sum(res$pass), nrow(res)))
writeLines(summ, file.path(base, paste0(PFX, "test_summary.txt")))
cat(summ, sep = "\n")
