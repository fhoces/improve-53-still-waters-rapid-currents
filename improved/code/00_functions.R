# 00_functions.R: helpers shared by the scripts. Sourced after settings.R. No input column name here.

suppressPackageStartupMessages(library(data.table))

# Read one input file and rename its columns to the internal names given in settings.R (COL).
rename_in <- function(path, map) {
  if (!file.exists(path)) stop("input file not found: ", path)
  first <- readLines(path, n = 1L)
  d <- fread(path, colClasses = "character", skip = if (length(first) && startsWith(first, "#")) 1L else 0L)
  missing <- setdiff(unname(map), names(d))
  if (length(missing)) stop("columns missing in ", path, ": ", paste(missing, collapse = ", "))
  d <- d[, unname(map), with = FALSE]
  setnames(d, unname(map), names(map))
  d
}

# Month index t = 1 for c_first_month, counting calendar months.
month_index <- function(mon, first) {
  y <- mon %/% 100L; m <- mon %% 100L
  fy <- first %/% 100L; fm <- first %% 100L
  (y - fy) * 12L + (m - fm) + 1L
}

# Log outcome under switch b.
log_outcome <- function(x, rule) {
  if (rule == "drop")  return(ifelse(x > 0, log(x), NA_real_))
  if (rule == "log1p") return(log1p(x))
  stop("unknown value of switch b: ", rule)
}

out_path <- function(name) {
  dir.create(OUTPUT_DIR, showWarnings = FALSE, recursive = TRUE)
  file.path(OUTPUT_DIR, paste0(OUT_PREFIX, name))
}

# Write a table; when RUN_LABEL is set the file starts with "# <label>".
write_out <- function(d, name) {
  p <- out_path(name)
  if (nzchar(RUN_LABEL)) {
    writeLines(paste0("# ", RUN_LABEL), p)
    fwrite(d, p, append = TRUE, col.names = TRUE)
  } else fwrite(d, p)
  invisible(p)
}

read_out <- function(name) {
  p <- out_path(name)
  first <- readLines(p, n = 1L)
  fread(p, skip = if (startsWith(first, "#")) 1L else 0L)
}

write_text_out <- function(lines, name) {
  p <- out_path(name)
  writeLines(c(if (nzchar(RUN_LABEL)) paste0("# ", RUN_LABEL), lines), p)
  invisible(p)
}

# Survey answers to the internal indicators adopt and enc (switch f). Returns the survey table with
# adopt (0/1), enc (0/1), dk (0/1); drops "Don't know" respondents when f = "drop".
code_survey <- function(sv) {
  q5 <- grep("^q5_", names(sv), value = TRUE)
  sv[, adopt := as.integer(Reduce(`|`, lapply(.SD, function(a) a %chin% ANSWERS$q5_work))), .SDcols = q5]
  sv[, enc := as.integer(q9 %chin% ANSWERS$q9_encouraged)]
  sv[, dk  := as.integer(q9 %chin% ANSWERS$q9_dont_know)]
  if (SW$f_dont_know == "drop") sv <- sv[dk == 0L]
  else if (SW$f_dont_know != "pool") stop("unknown value of switch f: ", SW$f_dont_know)
  sv[, cell := paste(wp, socc, sep = "|")]
  sv
}

# Controls in 2022 (switches d and e).
code_people <- function(pp) {
  pp[, `:=`(age22 = 2022 - as.numeric(byear), fem = as.numeric(fem), pexp = as.numeric(pexp))]
  if (SW$e_experience_source != "input") stop("unknown value of switch e: ", SW$e_experience_source)
  bw <- SW$d_band_width
  pp[, `:=`(ageb = floor(age22 / bw), pexpb = floor(pexp / bw))]
  pp[, byear := NULL]
  pp
}

window_months <- function() {
  f <- SW$c_first_month; l <- SW$c_last_month
  n <- month_index(l, f)
  m <- f
  out <- integer(n)
  for (k in seq_len(n)) { out[k] <- m; m <- if (m %% 100L == 12L) (m %/% 100L + 1L) * 100L + 1L else m + 1L }
  out
}
