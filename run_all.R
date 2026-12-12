# Usage: Rscript run_all.R [data_dir] [output_dir]
a <- commandArgs(trailingOnly = TRUE)
data_dir <- if (length(a) >= 1) a[1] else "data/raw"
out_dir  <- if (length(a) >= 2) a[2] else "output"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
SEED <- 2023L; N_DRAWS <- 1000L; LB_LAG <- 10L
source("R/functions.R")
gbd <- read_gbd(data_dir)
message("Rows: cause ", nrow(gbd$cause), ", risk ", nrow(gbd$risk), ", population ", nrow(gbd$pop))
source("R/01_descriptive.R")
source("R/02_decomposition.R")
source("R/03_risk.R")
if (requireNamespace("forecast", quietly = TRUE)) source("R/04_projection.R") else
  warning("Package 'forecast' is not installed; the projection step was skipped.")
if (!identical(Sys.getenv("GBD_SKIP_VERIFY"), "1")) {
  source("R/05_verify.R")
  source("R/06_figures.R")
}
writeLines(capture.output(sessionInfo()), file.path(out_dir, "session_info.txt"))
