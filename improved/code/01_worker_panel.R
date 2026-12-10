# 01_worker_panel.R: from job spells to one row per 2024 respondent and month, with the survey answers and
# the controls, in the sample of the worker regressions (switches a, b, c, d, e, f, g, m in settings.R).
# Output: worker_panel.csv and worker_counts_by_month.csv in OUTPUT_DIR.

if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
source("code/settings.R"); source("code/00_functions.R")

sp <- rename_in(IN$spells, COL$spells)
sp[, `:=`(mon = as.integer(mon), earn = as.numeric(earn), hrs = as.numeric(hrs))]
months <- window_months()
sp <- sp[mon %in% months]                                   # switch c

sv <- code_survey(rename_in(IN$survey, COL$survey))          # switch f
pp <- code_people(rename_in(IN$people, COL$people))          # switches d, e

# Worker sample (switch g): adopters against non-encouraged non-adopters.
if (SW$g_worker_sample != "adopters_vs_nonencouraged_nonadopters") stop("unknown value of switch g")
sv_w <- sv[adopt == 1L | (adopt == 0L & enc == 0L)]

# Respondents' own spells at any workplace, to one value per person and month (switch a).
sp <- sp[id %chin% sv_w$id]
if (SW$a_job_aggregation == "sum") {
  wm <- sp[, .(earn = sum(earn), hrs = sum(hrs)), by = .(id, mon)]
} else if (SW$a_job_aggregation == "main") {
  setorder(sp, id, mon, -earn)
  wm <- sp[, .(earn = earn[1L], hrs = hrs[1L]), by = .(id, mon)]
} else stop("unknown value of switch a: ", SW$a_job_aggregation)

# Months with no spell (switch m).
if (SW$m_register_exclusions == "fill_zero") {
  grid <- CJ(id = unique(sv_w$id), mon = months)
  wm <- wm[grid, on = .(id, mon)]
  wm[is.na(earn), `:=`(earn = 0, hrs = 0)]
} else if (SW$m_register_exclusions != "keep") stop("unknown value of switch m: ", SW$m_register_exclusions)

# Log outcomes (switch b).
wm[, `:=`(log_earn = log_outcome(earn, SW$b_zero_in_log), log_hrs = log_outcome(hrs, SW$b_zero_in_log))]

# Survey answers and controls.
n0 <- uniqueN(wm$id)
wm <- merge(wm, sv_w[, .(id, cell, socc, wp, adopt, enc, dk)], by = "id")
wm <- merge(wm, pp, by = "id")
if (uniqueN(wm$id) < n0) message("respondents left out for missing controls: ", n0 - uniqueN(wm$id))
wm[, t := month_index(mon, SW$c_first_month)]
setorder(wm, id, mon)

write_out(wm, "worker_panel.csv")
cnt <- wm[, .(rows = .N, rows_log_earn = sum(!is.na(log_earn)), rows_log_hrs = sum(!is.na(log_hrs))), keyby = mon]
write_out(cnt, "worker_counts_by_month.csv")
cat("worker panel:", nrow(wm), "rows,", uniqueN(wm$id), "respondents,", sum(wm[, .(a = adopt[1]), by = id]$a),
    "adopters\n")
