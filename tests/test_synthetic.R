# Checks the functions and the whole pipeline on made-up numbers. No GBD data used.
source("R/functions.R"); set.seed(1)
A <- ID$age5; n <- length(A)
c0 <- prop.table(rexp(n)); c1 <- prop.table(rexp(n)); r0 <- rexp(n) / 100; r1 <- rexp(n) / 100
s <- shapley3(4e7, c0, r0, 5e7, c1, r1)[1, ]
# independent check: average over all 3! orderings
perms <- list(c(1,2,3), c(1,3,2), c(2,1,3), c(2,3,1), c(3,1,2), c(3,2,1)); acc <- numeric(3)
Tt <- function(z) (if (z[1]) 5e7 else 4e7) * sum((if (z[2]) c1 else c0) * (if (z[3]) r1 else r0))
for (p in perms) { z <- c(FALSE, FALSE, FALSE); for (i in p) { b <- Tt(z); z[i] <- TRUE; acc[i] <- acc[i] + (Tt(z) - b) / 6 } }
stopifnot(all.equal(unname(s), acc), all.equal(sum(s), 5e7 * sum(c1 * r1) - 4e7 * sum(c0 * r0)))
stopifnot(all.equal(shapley3(1e6, c0, r0, 2e6, c0, r0)[1, ], c(growth = 1e6 * sum(c0 * r0), ageing = 0, rate = 0)))
stopifnot(all.equal(unname(eapc(1990:2023, 100 * 1.01^(0:33))[1]), 1))
d <- draw_lognormal(c(0, 10), c(0, 5), c(0, 20), 2e5)
stopifnot(all(d[1, ] == 0), all(abs(quantile(d[2, ], c(.025, .5, .975)) / c(5, 10, 20) - 1) < .02))
# pipeline
td <- file.path(tempdir(), "raw"); od <- file.path(tempdir(), "out"); dir.create(td, showWarnings = FALSE)
g <- CJ(measure_id = 1:6, location_id = 68L, sex_id = 1:3, age_id = c(A, 22L, 27L), cause_id = 543L, metric_id = c(1L, 3L), year = 1990:2023)
g[, val := exp(rnorm(.N, 0, .02)) * measure_id * (1 + age_id / 50) * 100][, `:=`(lower = val * .6, upper = val * 1.6, location_name = "X")]
k <- CJ(measure_id = 2L, location_id = 68L, sex_id = 1:3, age_id = 22L, cause_id = 543L, rei_id = c(99L, 105L, 108L), metric_id = 1:2, year = 1990:2023)
k[, `:=`(val = .1, lower = .05, upper = .2, location_name = "X")]
p <- CJ(measure_id = 44L, location_id = 68L, sex_id = 1:3, age_id = c(A, 22L), metric_id = 1L, year = 1990:2023)
p[, `:=`(val = 1e6 * runif(.N), location_name = "X")][, `:=`(lower = val, upper = val)]
fwrite(g, file.path(td, "a.csv")); fwrite(g[year == 2000], file.path(td, "b.csv")); fwrite(k, file.path(td, "c.csv")); fwrite(p, file.path(td, "d.csv"))
Sys.setenv(GBD_SKIP_VERIFY = "1")  # made-up numbers cannot match the article
rs <- file.path(R.home("bin"), "Rscript")
stopifnot(system2(rs, c("run_all.R", shQuote(td), shQuote(od))) == 0,
          all(file.exists(file.path(od, c("table1_burden.csv", "tableS3_decomposition.csv", "tableS4_risk.csv", "tableS5_eapc.csv", "tableS7_locations.csv")))))
cat("All tests passed\n")
