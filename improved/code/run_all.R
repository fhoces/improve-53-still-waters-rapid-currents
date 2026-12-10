# run_all.R: runs the three scripts in order. Run from the folder that holds code/.
if (!file.exists("code/settings.R")) stop("run from the folder that holds code/")
for (s in c("code/01_worker_panel.R", "code/02_workplace_panel.R", "code/03_estimate.R")) {
  cat("==", s, "\n")
  st <- system2("Rscript", s)
  if (st != 0) stop(s, " failed")
}
