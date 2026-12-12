# Compare every reproduced table cell with the value printed in the article and appendix.
# A cell matches when it rounds to the printed value (half a unit in the last printed digit).
ref <- fread("reference/published_values.csv", colClasses = list(character = c("key", "column")))
long <- function(d, tab, keys) {
  num <- setdiff(names(d)[vapply(d, is.numeric, TRUE)], keys)
  for (j in num) set(d, j = j, value = as.numeric(d[[j]]))
  m <- melt(d, id.vars = keys, measure.vars = num, variable.name = "column", value.name = "reproduced", variable.factor = FALSE)
  m[, `:=`(table = tab, key = do.call(paste, c(.SD, sep = "|"))), .SDcols = keys][, .(table, key, column, reproduced)]
}
got <- rbind(long(copy(table1), "table1", "measure"),
             long(copy(tableS3)[, total_change := NULL], "tableS3", c("measure", "sex", "component")),
             long(unique(tableS3[, .(measure, sex, total_change)]), "tableS3", c("measure", "sex")),
             long(tableS4[sex == "Both"][, sex := NULL][], "tableS4", c("year", "risk", "metric")),
             long(copy(tableS5), "tableS5", c("measure", "sex")),
             long(tableS7[sex == "Both", .(location, asr)], "tableS7", "location"),
             if (exists("tableS6")) long(copy(tableS6)[, drift := NULL], "tableS6", "measure"))
v <- merge(ref, got, by = c("table", "key", "column"), all.x = TRUE, sort = FALSE)
v[, match := !is.na(reproduced) & abs(reproduced - published) <= 0.5 * 10^(-digits) + 1e-9]
v[, monte_carlo := table == "tableS3" & column %in% c("share_lo", "share_hi")]
fwrite(v, file.path(out_dir, "verification.csv"))
print(v[, .(cells = .N, match = sum(match)), by = .(table, monte_carlo)])
if (nrow(v[match == FALSE])) { cat("\nNot matching:\n"); print(v[match == FALSE], nrows = 200) }
