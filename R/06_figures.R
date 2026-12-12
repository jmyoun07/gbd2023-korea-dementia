# Figures 1-6 redrawn from the same data. Layout and styling differ from the published artwork.
library(ggplot2)
fig_dir <- file.path(out_dir, "figures"); dir.create(fig_dir, showWarnings = FALSE)
save_fig <- function(p, n, w = 7, h = 4.5) ggsave(file.path(fig_dir, n), p + theme_minimal(base_size = 11), width = w, height = h, dpi = 200, bg = "white")
asr <- rbindlist(lapply(c("Prevalence", "DALYs", "Deaths"), function(m) rbindlist(lapply(names(ID$sex), function(s)
  series(m, s)[, .(measure = m, sex = s, year, val)]))))
asr[, measure := factor(measure, c("Prevalence", "DALYs", "Deaths"))]
save_fig(ggplot(asr, aes(year, val, colour = sex)) + annotate("rect", xmin = 2020, xmax = 2023, ymin = -Inf, ymax = Inf, alpha = .12) +
  geom_line() + facet_wrap(~measure, scales = "free_y") + labs(x = NULL, y = "ASR per 100 000", colour = NULL), "figure1_asr.png", 9, 3.5)
lab <- c("<5", paste(seq(5, 90, 5), seq(9, 94, 5), sep = "-"), "95+")
age <- gbd$cause[location_id == ID$korea & measure_id == 2L & sex_id == 3L & metric_id == 3L & age_id %in% ID$age5 & year %in% c(1990, 2023) & val > 0]
age[, age := factor(lab[match(age_id, ID$age5)], lab)]
save_fig(ggplot(age, aes(age, val, colour = factor(year), group = year)) + geom_line() + geom_point() + scale_y_log10() +
  labs(x = "Age (years)", y = "DALYs per 100 000 (log scale)", colour = NULL), "figure2_age.png")
save_fig(ggplot(tableS3, aes(sex, share_pct, fill = component)) + geom_col(position = "dodge") +
  geom_errorbar(aes(ymin = share_lo, ymax = share_hi), position = position_dodge(.9), width = .2) + facet_wrap(~measure) +
  labs(x = NULL, y = "Share of total change (%)", fill = NULL), "figure3_decomposition.png")
save_fig(ggplot(tableS4[sex == "Both" & metric == "Number"], aes(year, val, colour = risk)) + geom_line() +
  labs(x = NULL, y = "Attributable DALYs", colour = NULL), "figure4_risk.png")
save_fig(ggplot(tableS7[sex == "Both"], aes(asr, reorder(location, asr))) + geom_col() +
  labs(x = "DALY ASR per 100 000, 2023", y = NULL), "figure5_locations.png")
if (exists("paths")) save_fig(ggplot(paths[measure == "DALYs"], aes(year, asr)) + geom_ribbon(aes(ymin = pi_lo, ymax = pi_hi), alpha = .2) +
  geom_line(linetype = 2) + geom_line(data = series("DALYs", "Both"), aes(year, val)) +
  labs(x = NULL, y = "DALY ASR per 100 000"), "figure6_projection.png")
