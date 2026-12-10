# micro_counts.R: made-up data, execution test, no result.
# A tiny made-up input of 8 persons, 3 workplaces and 2 months, small enough to count by hand. Runs
# 01_worker_panel.R and 02_workplace_panel.R on it under several switch values and compares the row counts by
# month (and a few values) with the counts worked out by hand, written below. Checks of actions 5 and 6.
# Run from the working folder: Rscript test/micro_counts.R

if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
suppressPackageStartupMessages(library(data.table))
source("code/settings.R")   # for the input column names only
LABEL <- "made-up data, execution test, no result"
base <- "test/output/MADEUP-execution-test-no-result_micro"
inp <- file.path(base, "input"); dir.create(inp, recursive = TRUE, showWarnings = FALSE)

# Persons (P = respondent): P1 W1 adopter, encouraged; P2 W1 non-adopter, encouraged (left out of the worker
# sample, item g); P3 W2 non-adopter, "Don't know"; P4 W2 adopter, "No policy"; P5 W1 co-worker; P6 W1 co-worker
# in another occupation; P7 W2 co-worker; P8 W3 non-adopter, "Not allowed". All respondents in survey occupation S01.
spells <- data.table(
  id   = c("P1","P1","P1", "P2","P2", "P3","P3", "P4", "P5","P5", "P6","P6", "P7", "P8"),
  wp   = c("W1","W1","W1", "W1","W1", "W2","W2", "W2", "W1","W1", "W1","W1", "W2", "W3"),
  mon  = c(202211,202212,202212, 202211,202212, 202211,202212, 202212, 202211,202212, 202211,202212, 202211, 202211),
  occ  = c("2512","2512","2512", "2512","2512", "2512","2512", "2512", "2512","2512", "9999","9999", "2512", "2512"),
  earn = c(1000,600,400, 800,800, 900,0, 700, 1000,1000, 500,500, 1000, 500),
  hrs  = c(100,60,40, 80,80, 90,0, 70, 100,100, 50,50, 100, 50))
setnames(spells, names(COL$spells), unname(COL$spells))
no <- "No"
survey <- data.table(id = c("P1","P2","P3","P4","P8"), wp = c("W1","W1","W2","W2","W3"), socc = "S01",
  q5_1 = c("Yes, only for work", no, "Yes, only for leisure", no, no),
  q5_2 = c(no, no, no, "Yes, for work and leisure", no), q5_3 = no, q5_4 = no, q5_5 = no, q5_6 = no,
  q9 = c("Allowed and encouraged", "Allowed and encouraged", "Don't know", "No policy", "Not allowed"))
setnames(survey, names(COL$survey), unname(COL$survey))
people <- data.table(id = c("P1","P2","P3","P4","P8"), byear = c(1980,1975,1990,1985,1970), fem = c(1,0,1,0,1),
                     pexp = c(20,25,10,15,30))
setnames(people, names(COL$people), unname(COL$people))
cw <- data.table(occ = c("2512","2411","4110"), socc = c("S01","S02","S03"))
setnames(cw, names(COL$crosswalk), unname(COL$crosswalk))
wl <- function(d, f) { p <- file.path(inp, f); writeLines(paste("#", LABEL), p); fwrite(d, p, append = TRUE, col.names = TRUE) }
wl(spells, "job_spells.csv"); wl(survey, "survey_2024.csv"); wl(people, "people.csv"); wl(cw, "occupation_crosswalk.csv")
writeLines(LABEL, file.path(base, "LABEL.txt"))

run <- function(name, override_lines) {
  out <- file.path(base, name)
  ov <- file.path(base, paste0("override_", name, ".R"))
  writeLines(c(paste("#", LABEL), override_lines), ov)
  env <- c(paste0("R53_INPUT_DIR=", inp), paste0("R53_OUTPUT_DIR=", out), paste0("R53_LABEL=", shQuote(LABEL)),
           paste0("R53_SWITCH_OVERRIDE=", ov))
  for (s in c("code/01_worker_panel.R", "code/02_workplace_panel.R")) {
    st <- system2("Rscript", s, env = env, stdout = FALSE, stderr = FALSE)
    if (st != 0) stop(name, ": ", s, " failed")
  }
  rd <- function(f) { p <- file.path(out, paste0("MADEUP-execution-test-no-result_", f)); fread(p, skip = 1L) }
  list(w = rd("worker_counts_by_month.csv"), p = rd("worker_panel.csv"), c = rd("workplace_counts_by_month.csv"),
       cells = rd("workplace_cells.csv"))
}

res <- data.table(check = character(), expected = character(), got = character(), pass = logical())
chk <- function(what, expected, got) {
  res <<- rbind(res, data.table(check = what, expected = paste(expected, collapse = " "),
                                got = paste(got, collapse = " "), pass = isTRUE(all.equal(expected, got))))
}

# Default switches. Hand count, worker sample (item g) = P1, P3, P4, P8 (P2 is an encouraged non-adopter).
# 2022M11: P1 1000, P3 900, P8 500, P4 no spell        -> rows 3, log earnings 3
# 2022M12: P1 600+400, P3 0 (dropped from log), P4 700 -> rows 3, log earnings 2; P8 no spell
d <- run("default", character(0))
chk("default worker rows by month", c(3L, 3L), d$w$rows)
chk("default worker log-earnings rows by month", c(3L, 2L), d$w$rows_log_earn)
chk("default P1 2022M12 earnings summed (switch a)", 1000, d$p[id == "P1" & mon == 202212, earn])
# Cells W1|S01, W2|S01, W3|S01, own occupation (P6 is in 9999, not counted):
# 2022M11: W1 = P1, P2, P5 (3); W2 = P3, P7 (2); W3 = P8 (1)        -> 3 cell rows
# 2022M12: W1 = P1 (two spells, one person), P2, P5 (3); W2 = P3 (zero-hour spell counts), P4 (2); W3 none
#          -> 2 cell rows. Respondent rows: 5 respondents in 2022M11, 4 in 2022M12 (P8's cell is empty).
chk("default cell rows by month", c(3L, 2L), d$c$cell_rows)
chk("default respondent rows by month", c(5L, 4L), d$c$resp_rows)
chk("default W1 headcount 2022M12", 3L, d$cells[cell == "W1|S01" & mon == 202212, headcount])
chk("default W2 total hours 2022M12", 70, d$cells[cell == "W2|S01" & mon == 202212, total_hrs])
chk("default W1 total hours 2022M11", 280, d$cells[cell == "W1|S01" & mon == 202211, total_hrs])
chk("default cells encouraged (any): W1 yes, W2 no, W3 no", c(1L, 0L, 0L),
    d$cells[mon == 202211][order(cell), enc])

# f = "drop": P3 ("Don't know") leaves. 2022M11: P1, P8 -> 2; 2022M12: P1, P4 -> 2.
f <- run("f_drop", 'SW$f_dont_know <- "drop"')
chk("f=drop worker rows by month", c(2L, 2L), f$w$rows)
# Respondent rows: P1, P2, P4, P8 (P3 stays a register worker of W2, so W2 still has a headcount);
# 2022M11: all four -> 4; 2022M12: P1, P2, P4 -> 3 (P8's cell is empty).
chk("f=drop respondent rows by month", c(4L, 3L), f$c$resp_rows)

# m = "fill_zero" with b = "log1p": every worker of the sample in every month of the window 2021M1 to 2024M12
# (48 months, switch c), so 4 rows in each of the 48 months; every cell in every month, 3 in each.
m <- run("m_fill_b_log1p", c('SW$m_register_exclusions <- "fill_zero"', 'SW$b_zero_in_log <- "log1p"'))
chk("m=fill_zero,b=log1p worker log rows by month", rep(4L, 48L), m$w$rows_log_earn)
chk("m=fill_zero,b=log1p cell rows by month", rep(3L, 48L), m$c$cell_rows_log_headcount)

# a = "main": P1 2022M12 earnings = the larger spell, 600.
a <- run("a_main", 'SW$a_job_aggregation <- "main"')
chk("a=main P1 2022M12 earnings", 600, a$p[id == "P1" & mon == 202212, earn])

# l = "all_occupations": W1 also counts P6: 4 in each month.
l <- run("l_all", 'SW$l_scope <- "all_occupations"')
chk("l=all_occupations W1 headcount by month", c(4L, 4L), l$cells[cell == "W1|S01"][order(mon), headcount])

# k_cell_encouraged = "majority": W1 has 2 of 2 encouraged -> 1; W2 0 of 2; W3 0 of 1.
k <- run("k_majority", 'SW$k_cell_encouraged <- "majority"')
chk("k=majority cells encouraged", c(1L, 0L, 0L), k$cells[mon == 202211][order(cell), enc])

out <- file.path(base, "MADEUP-execution-test-no-result_micro_counts_check.csv")
writeLines(paste("#", LABEL), out); fwrite(res, out, append = TRUE, col.names = TRUE)
print(res)
cat(if (all(res$pass)) "ALL PASS" else "FAILURES", "(", sum(res$pass), "of", nrow(res), ")\n")
