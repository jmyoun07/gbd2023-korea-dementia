# Appendix table S3 and figure 3. The seed makes the simulation intervals repeatable.
set.seed(SEED)
decompose <- function(meas, sex) {
  g <- function(y) {
    r <- gbd$cause[location_id == ID$korea & measure_id == ID$measure[[meas]] & sex_id == ID$sex[[sex]] &
                   metric_id == ID$metric[["Rate"]] & age_id %in% ID$age5 & year == y]
    p <- gbd$pop[location_id == ID$korea & sex_id == ID$sex[[sex]] & metric_id == ID$metric[["Number"]] &
                 age_id %in% ID$age5 & year == y]
    r <- r[match(ID$age5, age_id)]; p <- p[match(ID$age5, age_id)]
    # GBD reports no dementia deaths below age 40 (first 8 groups) and zero DALYs there; treat as zero
    young <- seq_along(ID$age5) <= 8 & is.na(r$val)
    r[young, c("val", "lower", "upper") := 0]
    if (anyNA(r$val) || anyNA(p$val)) stop("Missing age groups: ", meas, " ", sex, " ", y)
    list(N = sum(p$val), c = p$val / sum(p$val), r = r$val / 1e5, lo = r$lower / 1e5, hi = r$upper / 1e5)
  }
  a <- g(1990); b <- g(2023)
  pt <- shapley3(a$N, a$c, a$r, b$N, b$c, b$r)[1, ]; tot <- sum(pt)
  direct <- b$N * sum(b$c * b$r) - a$N * sum(a$c * a$r)
  stopifnot(abs(tot - direct) < 1e-6 * abs(direct))            # components sum exactly
  d <- shapley3(a$N, a$c, draw_lognormal(a$r, a$lo, a$hi, N_DRAWS),
                b$N, b$c, draw_lognormal(b$r, b$lo, b$hi, N_DRAWS))
  share <- 100 * d / rowSums(d); q <- function(x) quantile(x, c(.025, .975), names = FALSE)
  rbindlist(lapply(names(pt), function(k) data.table(
    measure = meas, sex = sex, total_change = tot, component = k, contribution = pt[[k]],
    contribution_lo = q(d[, k])[1], contribution_hi = q(d[, k])[2],
    share_pct = 100 * pt[[k]] / tot, share_lo = q(share[, k])[1], share_hi = q(share[, k])[2])))
}
run_decomposition <- function() rbindlist(lapply(c("DALYs", "Deaths"), function(m)
  rbindlist(lapply(c("Male", "Female", "Both"), function(s) decompose(m, s)))))
tableS3 <- run_decomposition()
fwrite(tableS3, file.path(out_dir, "tableS3_decomposition.csv"))
