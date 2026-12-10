# 02_workplace_panel.R: headcount and total hours per survey workplace x survey occupation cell and month,
# built from the job spells of every register worker of the survey workplaces, respondents or not (PAPER
# lines 696 to 698). Both units of switch k, both outcomes of switch l, scope of switch l.
# Output: workplace_cells.csv (cell rows), workplace_respondent_rows.csv (respondent rows) and
# workplace_counts_by_month.csv in OUTPUT_DIR.

if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
source("code/settings.R"); source("code/00_functions.R")

sp <- rename_in(IN$spells, COL$spells)
sp[, `:=`(mon = as.integer(mon), hrs = as.numeric(hrs))]
months <- window_months()
sp <- sp[mon %in% months]                                    # switch c
cw <- unique(rename_in(IN$crosswalk, COL$crosswalk))
if (anyDuplicated(cw$occ)) stop("crosswalk maps one occupation code to two survey occupations")

sv <- code_survey(rename_in(IN$survey, COL$survey))           # switch f; every respondent, adopter or not
pp <- code_people(rename_in(IN$people, COL$people))
cells <- unique(sv[, .(cell, wp, socc)])

# Spells counted for each cell (switch l, scope).
if (SW$l_scope == "own_occupation") {
  sp <- merge(sp, cw, by = "occ")                             # register occupation -> survey occupation
  cs <- merge(sp, cells, by = c("wp", "socc"))
} else if (SW$l_scope == "all_occupations") {
  cs <- merge(sp, cells, by = "wp", allow.cartesian = TRUE)
} else stop("unknown value of switch l: ", SW$l_scope)

# Headcount = distinct persons with a spell in the cell and month; total hours = sum of hours.
cm <- cs[, .(headcount = uniqueN(id), total_hrs = sum(hrs)), by = .(cell, mon)]

# Cell-months with no spell (switch m).
if (SW$m_register_exclusions == "fill_zero") {
  cm <- cm[CJ(cell = cells$cell, mon = months), on = .(cell, mon)]
  cm[is.na(headcount), `:=`(headcount = 0L, total_hrs = 0)]
} else if (SW$m_register_exclusions != "keep") stop("unknown value of switch m: ", SW$m_register_exclusions)

cm[, `:=`(log_headcount = log_outcome(headcount, SW$b_zero_in_log),
          log_total_hrs = log_outcome(total_hrs, SW$b_zero_in_log))]       # switch b
cm[, t := month_index(mon, SW$c_first_month)]
cm <- merge(cm, cells[, .(cell, socc)], by = "cell")

# Unit 1 (switch k): one row per respondent and month, the outcome of the respondent's cell, treatment = the
# respondent's own encouraged answer, the respondent's controls.
rr <- merge(sv[, .(id, cell, enc, adopt, dk)], pp, by = "id")
rr <- merge(rr, cm, by = "cell", allow.cartesian = TRUE)
setorder(rr, id, mon)

# Unit 2 (switch k): one row per cell and month, encouraged by k_cell_encouraged, controls = cell means.
cx <- merge(sv[, .(id, cell, enc)], pp, by = "id")[
  , .(share_enc = mean(enc), age22 = mean(age22), fem = mean(fem), pexp = mean(pexp), n_resp = .N), by = cell]
if (SW$k_cell_encouraged == "any") cx[, enc := as.integer(share_enc > 0)] else
if (SW$k_cell_encouraged == "majority") cx[, enc := as.integer(share_enc > 0.5)] else
  stop("unknown value of switch k_cell_encouraged: ", SW$k_cell_encouraged)
bw <- SW$d_band_width
cx[, `:=`(ageb = floor(age22 / bw), pexpb = floor(pexp / bw))]
cr <- merge(cm, cx, by = "cell")
setorder(cr, cell, mon)

write_out(cr, "workplace_cells.csv")
write_out(rr, "workplace_respondent_rows.csv")
cnt <- merge(
  cr[, .(cell_rows = .N, cell_rows_log_headcount = sum(!is.na(log_headcount)),
         cell_rows_log_total_hrs = sum(!is.na(log_total_hrs))), keyby = mon],
  rr[, .(resp_rows = .N, resp_rows_log_headcount = sum(!is.na(log_headcount)),
         resp_rows_log_total_hrs = sum(!is.na(log_total_hrs))), keyby = mon], by = "mon", all = TRUE)
write_out(cnt, "workplace_counts_by_month.csv")
cat("workplace panel:", nrow(cells), "cells,", sum(cx$enc), "encouraged;", nrow(cr), "cell rows,",
    nrow(rr), "respondent rows\n")
