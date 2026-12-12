# Appendix table S4 and figure 4
tableS4 <- gbd$risk[location_id == ID$korea & measure_id == ID$measure[["DALYs"]] & rei_id %in% ID$risk &
                    age_id == ID$age_all & metric_id %in% ID$metric[c("Number", "Percent")],
                    .(year, sex = names(ID$sex)[sex_id], risk = names(ID$risk)[match(rei_id, ID$risk)],
                      metric = names(ID$metric)[metric_id], val, lower, upper)]
tableS4[metric == "Percent", c("val", "lower", "upper") := .(100 * val, 100 * lower, 100 * upper)]
setorder(tableS4, metric, sex, risk, year)
fwrite(tableS4, file.path(out_dir, "tableS4_risk.csv"))
