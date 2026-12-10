# make_test_panel.R: made-up data, execution test, no result.
# Builds a made-up panel with known planted effects, in the input layout of settings.R, to show that the
# scripts run from start to end and return what was put in. It is not a stand-in for the Danish registers or
# the surveys, and nothing made from it is a result.
#
# Usage (from the working folder): Rscript test/make_test_panel.R <out_dir> <delta> <seed>
#   delta: planted effect, in log points, on (1) log earnings of adopters from 2022M12 on and (2) log total hours
#          of encouraged cells from 2022M12 on. Log headcount of cells: planted 0.
#   A planted adopter trend of 0.001 log points per month over the whole window is in every run (it is what the
#   trend term of equation 3 should absorb). Age, interacted with the month, shifts earnings, and adopters are
#   younger, so the controls matter.
# Writes <out_dir>/input/ (four input files), <out_dir>/truth_counts_worker.csv and truth_counts_cells.csv
# (row counts by month computed here from the generator's own tables, not from the pipeline), and
# <out_dir>/planted.csv.

suppressPackageStartupMessages(library(data.table))
if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
source("code/settings.R")       # input column names, answer texts and the window only
LABEL <- "made-up data, execution test, no result"
args <- commandArgs(trailingOnly = TRUE)
out <- args[1]; delta <- as.numeric(args[2]); seed <- as.integer(args[3])
set.seed(seed)
TREND <- 0.001

mons <- (function() { m <- integer(48); y <- 2021L; k <- 1L
  for (yy in 2021:2024) for (mm in 1:12) { m[k] <- yy * 100L + mm; k <- k + 1L }; m })()
stopifnot(mons[1] == SW$c_first_month, mons[48] == SW$c_last_month)
tt <- seq_along(mons); post <- as.integer(mons >= 202212L)

soccs <- data.table(socc = c("S01", "S02", "S03"), occ = c("2512", "2411", "4110"))
nwp <- 40L
wps <- data.table(wp = sprintf("W%02d", 1:nwp), enc_wp = rbinom(nwp, 1, 0.45), ncell = 1L + rbinom(nwp, 1, 0.3))
cells <- wps[, .(socc = sample(soccs$socc, ncell)), by = .(wp, enc_wp)]
cells <- merge(cells, soccs, by = "socc")
cells[, cell := paste(wp, socc, sep = "|")]
cells[, `:=`(n_resp = sample(4:8, .N, TRUE), n_co = sample(10:20, .N, TRUE))]
# One cell (in a non-encouraged workplace) has no worker at all in 2024M6.
closed_cell <- cells[enc_wp == 0L][1L, cell]

# Persons.
resp <- cells[, .(k = seq_len(n_resp)), by = .(cell, wp, socc, occ, enc_wp)]
resp[, id := sprintf("R%04d", .I)]
resp[, `:=`(age22 = round(runif(.N, 25, 60)), fem = rbinom(.N, 1, 0.5))]
resp[, pexp := pmax(0, age22 - 22 - sample(0:4, .N, TRUE))]
resp[, adopt := rbinom(.N, 1, plogis(-0.5 + 1.0 * enc_wp - 0.04 * (age22 - 40)))]
other_ans <- c("Allowed but not encouraged", "Not allowed", "No policy", "Don't know")
resp[, q9 := ifelse(enc_wp == 1L, ANSWERS$q9_encouraged, sample(other_ans, .N, TRUE))]
resp[, q5_1 := ifelse(adopt == 1L, sample(ANSWERS$q5_work, .N, TRUE),
                      ifelse(runif(.N) < 0.3, "Yes, only for leisure", "No"))]
resp[, a_i := rnorm(.N, 10 + 0.05 * adopt, 0.3)]
resp[, b_i := rnorm(.N, log(140), 0.1)]
co <- cells[, .(k = seq_len(n_co)), by = .(cell, wp, socc, occ, enc_wp)]
co[, id := sprintf("C%05d", .I)]
oth <- wps[, .(k = 1:3), by = .(wp)]
oth[, `:=`(id = sprintf("O%04d", .I), occ = "9999", cell = NA_character_, enc_wp = NA_integer_)]

# Person-month table: presence, earnings, hours.
pm_r <- resp[, .(mon = mons, t = tt, post = post), by = .(id, cell, wp, occ, enc_wp, adopt, age22, a_i, b_i)]
pm_r[, log_e := a_i + 0.0004 * (age22 - 40) * t + TREND * adopt * t + delta * adopt * post + rnorm(.N, 0, 0.05)]
pm_r[, log_h := b_i + delta * enc_wp * post + rnorm(.N, 0, 0.05)]
pm_c <- co[, .(mon = mons, t = tt, post = post), by = .(id, cell, wp, occ, enc_wp)]
pm_c[, log_e := rnorm(.N, 10, 0.3)]
pm_c[, log_h := rnorm(.N, log(140), 0.1) + delta * enc_wp * post]
pm_o <- oth[, .(mon = mons, t = tt, post = post), by = .(id, cell, wp, occ, enc_wp)]
pm_o[, `:=`(log_e = rnorm(.N, 10, 0.3), log_h = rnorm(.N, log(140), 0.1))]
pm <- rbindlist(list(pm_r[, .(id, cell, wp, occ, enc_wp, mon, log_e, log_h)],
                     pm_c[, .(id, cell, wp, occ, enc_wp, mon, log_e, log_h)],
                     pm_o[, .(id, cell, wp, occ, enc_wp, mon, log_e, log_h)]))
pm[, u := runif(.N)]
pm[, present := u >= 0.03]                                    # 3% of person-months with no spell
pm[present & u < 0.04, zero := TRUE]                         # 1% with a spell of zero earnings and hours
pm[is.na(zero), zero := FALSE]
pm[!is.na(cell) & cell == closed_cell & mon == 202406L, present := FALSE]
pm[, `:=`(earn = ifelse(zero, 0, round(exp(log_e))), hrs = ifelse(zero, 0, exp(log_h)))]

# Spells: 10% of present person-months are split into two spells at the same workplace (60/40).
sp <- pm[present == TRUE, .(id, wp, mon, occ, earn, hrs)]
sp[, split := runif(.N) < 0.10]
sp2 <- sp[split == TRUE][, `:=`(earn = earn * 0.4, hrs = hrs * 0.4)]
sp[split == TRUE, `:=`(earn = earn * 0.6, hrs = hrs * 0.6)]
sp <- rbind(sp, sp2)[, split := NULL]
setorder(sp, id, mon)

# Truth: row counts by month, from the person-month table.
rt <- merge(pm[substr(id, 1, 1) == "R"], resp[, .(id, q9)], by = "id")
rt[, enc := as.integer(q9 == ANSWERS$q9_encouraged)]
rt <- merge(rt, resp[, .(id, adopt)], by = "id")
rt <- rt[adopt == 1L | enc == 0L]                              # item g (Don't know pooled)
truth_w <- rt[, .(rows = sum(present), rows_log_earn = sum(present & !zero)), keyby = mon]
ct <- pm[!is.na(cell) & present == TRUE, .(hc = uniqueN(id)), by = .(cell, mon)]
truth_c <- ct[hc > 0, .(cell_rows = .N), keyby = mon]
truth_c <- merge(data.table(mon = mons), truth_c, all.x = TRUE)[is.na(cell_rows), cell_rows := 0L]

# Write the inputs in the layout of settings.R.
inp <- file.path(out, "input"); dir.create(inp, recursive = TRUE, showWarnings = FALSE)
writeLines(LABEL, file.path(out, "LABEL.txt"))
wl <- function(d, f) { p <- file.path(out, f); writeLines(paste("#", LABEL), p); fwrite(d, p, append = TRUE, col.names = TRUE) }
# Every input file starts with the line "# made-up data, execution test, no result" (the code skips it).
s_out <- copy(sp); setnames(s_out, names(COL$spells), unname(COL$spells))
wl(s_out, "input/job_spells.csv")
sv <- resp[, .(id, wp, socc, q5_1, q5_2 = "No", q5_3 = "No", q5_4 = "No", q5_5 = "No", q5_6 = "No", q9)]
setnames(sv, names(COL$survey), unname(COL$survey)); wl(sv, "input/survey_2024.csv")
pp <- resp[, .(id, byear = 2022 - age22, fem, pexp)]
setnames(pp, names(COL$people), unname(COL$people)); wl(pp, "input/people.csv")
cw <- copy(soccs[, .(occ, socc)]); setnames(cw, names(COL$crosswalk), unname(COL$crosswalk))
wl(cw, "input/occupation_crosswalk.csv")
wl(truth_w, "truth_counts_worker.csv"); wl(truth_c, "truth_counts_cells.csv")
wl(data.table(item = c("delta_log_earnings_adopters_post", "delta_log_total_hours_encouraged_cells_post",
                       "delta_log_headcount_cells_post", "adopter_trend_per_month", "seed", "respondents",
                       "cells", "encouraged_workplaces", "closed_cell_2024M6"),
              value = c(delta, delta, 0, TREND, seed, nrow(resp), nrow(cells), sum(wps$enc_wp), closed_cell)),
   "planted.csv")
cat("made-up panel:", nrow(resp), "respondents,", nrow(co), "co-workers,", nrow(cells), "cells,",
    nrow(sp), "spells; delta =", delta, "\n")
