# How much do the simulation intervals in table S3 move between seeds? Needs the GBD data.
# Usage: Rscript tests/seed_variation.R [data_dir]
a <- commandArgs(trailingOnly = TRUE); out_dir <- tempdir(); SEED <- 1L; N_DRAWS <- 1000L
source("R/functions.R"); gbd <- read_gbd(if (length(a)) a[1] else "data/raw"); source("R/02_decomposition.R")
r <- rbindlist(lapply(1:200, function(s) { set.seed(s); run_decomposition()[, .(key = paste(measure, sex, component, sep = "|"), share_lo, share_hi)] }))
r <- melt(r, id.vars = "key", variable.name = "column", variable.factor = FALSE)
ref <- fread("reference/published_values.csv")[table == "tableS3" & column %in% c("share_lo", "share_hi")]
s <- merge(ref, r[, .(seed_min = min(value), seed_median = median(value), seed_max = max(value)), by = .(key, column)], by = c("key", "column"))
s[, within := published >= round(seed_min) & published <= round(seed_max)]
fwrite(s[, .(key, column, published, seed_min, seed_median, seed_max, within)], "reference/seed_variation.csv")
print(s[, .(key, column, published, seed_min, seed_median, seed_max, within)]); cat(sum(s$within), "of", nrow(s), "within the range over 200 seeds\n")
