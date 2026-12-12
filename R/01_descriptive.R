# Table 1, appendix tables S5 and S7
kor <- gbd$cause[location_id == ID$korea]
series <- function(meas, sex, met = "Rate", age = ID$age_std, loc = ID$korea)
  gbd$cause[location_id == loc & measure_id == ID$measure[[meas]] & sex_id == ID$sex[[sex]] &
            metric_id == ID$metric[[met]] & age_id == age][order(year)]

table1 <- rbindlist(lapply(names(ID$measure), function(m) {
  n <- series(m, "Both", "Number", ID$age_all); a <- series(m, "Both")
  stopifnot(identical(a$year, 1990:2023))
  e <- eapc(a$year, a$val); g <- function(d, y, v = "val") d[year == y][[v]]
  data.table(measure = m, n1990 = g(n, 1990), n1990_lo = g(n, 1990, "lower"), n1990_hi = g(n, 1990, "upper"),
             n2023 = g(n, 2023), n2023_lo = g(n, 2023, "lower"), n2023_hi = g(n, 2023, "upper"),
             change_pct = 100 * (g(n, 2023) / g(n, 1990) - 1),
             asr1990 = g(a, 1990), asr2023 = g(a, 2023),
             eapc = e[["eapc"]], eapc_lo = e[["lo"]], eapc_hi = e[["hi"]])
}))
fwrite(table1, file.path(out_dir, "table1_burden.csv"))

tableS5 <- rbindlist(lapply(names(ID$measure), function(m) rbindlist(lapply(names(ID$sex), function(s) {
  d <- series(m, s); e <- eapc(d$year, d$val); p <- d[year <= 2019]; q <- eapc(p$year, p$val)
  data.table(measure = m, sex = s, eapc = e[["eapc"]], lo = e[["lo"]], hi = e[["hi"]],
             eapc_2019 = q[["eapc"]], lo_2019 = q[["lo"]], hi_2019 = q[["hi"]])
}))))
fwrite(tableS5, file.path(out_dir, "tableS5_eapc.csv"))

tableS7 <- gbd$cause[measure_id == ID$measure[["DALYs"]] & metric_id == ID$metric[["Rate"]] &
                     age_id == ID$age_std & year == 2023,
                     .(location_id, location = names(ID$location)[match(location_id, ID$location)], sex = names(ID$sex)[sex_id], asr = val, lower, upper)][order(sex, -asr)]
fwrite(tableS7, file.path(out_dir, "tableS7_locations.csv"))
