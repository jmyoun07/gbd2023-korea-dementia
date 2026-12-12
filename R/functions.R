# Core functions. No GBD data are needed to source this file.
suppressPackageStartupMessages(library(data.table))

ID <- list(
  cause = 543L, korea = 68L, global = 1L,
  measure = c(Deaths = 1L, DALYs = 2L, YLDs = 3L, YLLs = 4L, Prevalence = 5L, Incidence = 6L),
  metric = c(Number = 1L, Percent = 2L, Rate = 3L),
  sex = c(Male = 1L, Female = 2L, Both = 3L),
  age_all = 22L, age_std = 27L,
  # <5, 5-9 ... 75-79, 80-84, 85-89, 90-94, 95+
  age5 = c(1L, 6:20, 30L, 31L, 32L, 235L),
  location = c("Global" = 1L, "China" = 6L, "Taiwan (Province of China)" = 8L, "Japan" = 67L, "South Korea" = 68L, "Singapore" = 69L,
               "Australia" = 71L, "United Kingdom" = 95L, "USA" = 102L),
  risk = c("High fasting plasma glucose" = 105L, "High body-mass index" = 108L, "Smoking" = 99L))

# Read every CSV (zipped or not) in a folder and sort rows into the three sources
# used here: cause estimates, risk-attributable estimates, and population.
read_gbd <- function(dir) {
  f <- list.files(dir, "\\.(csv|zip)$", full.names = TRUE, recursive = TRUE, ignore.case = TRUE)
  if (!length(f)) stop("No CSV or ZIP files in ", dir, ". See README, 'Getting the data'.")
  out <- rbindlist(lapply(f, function(x) {
    if (grepl("zip$", x, ignore.case = TRUE)) {
      td <- tempfile("gbd"); dir.create(td); on.exit(unlink(td, recursive = TRUE))
      inner <- grep("\\.csv$", unzip(x, list = TRUE)$Name, value = TRUE, ignore.case = TRUE)
      return(rbindlist(lapply(inner, function(i) fread(unzip(x, i, exdir = td, junkpaths = TRUE))), fill = TRUE))
    }
    fread(x)
  }), fill = TRUE)
  for (v in c("rei_id", "cause_id")) if (!v %in% names(out)) out[, (v) := NA_integer_]
  key <- c("measure_id", "location_id", "sex_id", "age_id", "cause_id", "rei_id", "metric_id", "year")
  need <- c(key, "val", "lower", "upper")
  if (length(m <- setdiff(need, names(out)))) stop("Missing columns: ", paste(m, collapse = ", "))
  # Q1 and Q1b overlap; overlapping rows must agree before one copy is dropped
  clash <- out[, .(d = max(val) - min(val), s = max(abs(val))), by = key][d > 1e-6 * pmax(s, 1e-12)]
  if (nrow(clash)) stop(nrow(clash), " duplicated keys carry different values; check the downloads.")
  out <- unique(out, by = key)
  list(cause = out[cause_id == ID$cause & is.na(rei_id) & measure_id != 44L],
       risk  = out[cause_id == ID$cause & !is.na(rei_id)],
       pop   = out[measure_id == 44L])
}

# Estimated annual percentage change from ln(rate) = a + b * year
eapc <- function(year, rate) {
  m <- lm(log(rate) ~ year)
  b <- unname(coef(m)[2]); ci <- unname(confint(m)[2, ])
  100 * (exp(c(eapc = b, lo = ci[1], hi = ci[2])) - 1)
}

# Exact three-factor Shapley decomposition of T = N * sum(c_a * r_a).
# r0 and r1 are matrices (age x draw); N and c are fixed. Returns draw x component.
shapley3 <- function(N0, c0, r0, N1, c1, r1) {
  r0 <- as.matrix(r0); r1 <- as.matrix(r1)
  v <- function(n, c, r) (if (n) N1 else N0) * colSums((if (c) c1 else c0) * (if (r) r1 else r0))
  V <- function(s) v("n" %in% s, "c" %in% s, "r" %in% s)
  f <- c("n", "c", "r")
  res <- sapply(f, function(i) {
    o <- setdiff(f, i)
    (V(i) - V(NULL)) / 3 + (V(c(i, o[1])) - V(o[1])) / 6 +
      (V(c(i, o[2])) - V(o[2])) / 6 + (V(f) - V(o)) / 3
  })
  matrix(res, ncol = 3, dimnames = list(NULL, c("growth", "ageing", "rate")))
}

# Lognormal draws matched to a 95% UI. Zero point estimates stay at zero.
draw_lognormal <- function(val, lower, upper, n) {
  ok <- val > 0 & lower > 0 & upper > 0
  out <- matrix(0, length(val), n)
  out[!ok, ] <- val[!ok]
  if (any(ok)) {
    sdlog <- (log(upper[ok]) - log(lower[ok])) / (2 * qnorm(0.975))
    out[ok, ] <- rlnorm(sum(ok) * n, log(val[ok]), sdlog)
  }
  out
}
