# Appendix table S6 and figure 6: exploratory ARIMA projection of age-standardised rates
suppressPackageStartupMessages(library(forecast))
proj <- lapply(c(DALYs = "DALYs", Prevalence = "Prevalence", Deaths = "Deaths", Incidence = "Incidence"), function(m) {
  d <- series(m, "Both"); y <- ts(d$val, start = 1990)
  fit <- auto.arima(y, ic = "aicc"); fc <- forecast(fit, h = 27, level = 95)
  o <- arimaorder(fit); k <- sum(o[c("p", "q")])
  lb <- Box.test(residuals(fit), lag = LB_LAG, type = "Ljung-Box", fitdf = if (LB_LAG > k) k else 0)
  list(summary = data.table(measure = m, p = o[["p"]], d = o[["d"]], q = o[["q"]],
                            drift = "drift" %in% names(coef(fit)), aicc = fit$aicc,
                            acf1 = acf(residuals(fit), plot = FALSE)$acf[2], ljung_box_p = lb$p.value,
                            asr2050 = fc$mean[27], pi_lo = fc$lower[27], pi_hi = fc$upper[27]),
       path = data.table(measure = m, year = 2024:2050, asr = as.numeric(fc$mean),
                         pi_lo = as.numeric(fc$lower), pi_hi = as.numeric(fc$upper)))
})
tableS6 <- rbindlist(lapply(proj, `[[`, "summary")); paths <- rbindlist(lapply(proj, `[[`, "path"))
fwrite(tableS6, file.path(out_dir, "tableS6_arima.csv"))
fwrite(paths, file.path(out_dir, "projection_paths.csv"))
