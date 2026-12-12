# Dementia burden in South Korea, 1990-2023 (GBD 2023): analysis code

Archived version: https://doi.org/10.5281/zenodo.25113315

R code that reproduces the tables in:

> Burden of Alzheimer's disease and other dementias in South Korea, 1990–2023, with decomposition and projections to 2050: an analysis of GBD 2023 estimates. (Manuscript in preparation.)

## About this code

The scripts originally used for the manuscript were not kept. This code was written in December 2026 from the methods in the article and its appendix, with the help of an AI coding assistant (Claude, Anthropic), and then run on GBD data downloaded again from the same query links. It is therefore an independent re-implementation, not the original scripts.

Result of comparing it with the numbers printed in the manuscript (`output/verification.csv`):

| Values | Cells | Match at printed precision |
|---|---|---|
| Table 1 and appendix tables S3-S7, all values that do not depend on random numbers | 257 | 257 |
| Table S3, simulation interval limits | 36 | 15 |

The simulation intervals come from 1000 random draws, and the original seed is not known. All 36 published limits lie within the range obtained over 200 seeds (`reference/seed_variation.csv`, made by `tests/seed_variation.R`).

## Getting the data

GBD data are not included. They are free for non-commercial use from the Institute for Health Metrics and Evaluation (IHME), after registration and under IHME's terms. Download these queries with "IDs and names" selected, and put the ZIP files in `data/raw/`:

| Query | Content | Link |
|---|---|---|
| Q1 | Dementia burden, nine locations | https://vizhub.healthdata.org/gbd-results?params=gbd-api-2023-permalink/ba114ea092479cb2dc03da5130b4d4f1 |
| Q1b | Dementia burden by age, South Korea | https://vizhub.healthdata.org/gbd-results?params=gbd-api-2023-permalink/b1d57117d9695fafc23e5adcd1aac931 |
| Q2 | Dementia burden attributable to three risks | https://vizhub.healthdata.org/gbd-results?params=gbd-api-2023-permalink/8a3a4f01e44fea0cfdf4ea72860acb63 |
| Population | GBD estimate "Population"; South Korea; all age groups; male, female, both; 1990 and 2023 (no saved link) | https://vizhub.healthdata.org/gbd-results/ |

## Running

R 4.3 or later with `data.table`, `forecast` and `ggplot2`:

```
Rscript tests/test_synthetic.R   # checks on made-up numbers, no GBD data needed
Rscript run_all.R                # writes everything to output/
```

| Script | Output |
|---|---|
| `R/01_descriptive.R` | Table 1, tables S5 and S7 |
| `R/02_decomposition.R` | Table S3 (three-factor Shapley decomposition, equivalent to Das Gupta) |
| `R/03_risk.R` | Table S4 |
| `R/04_projection.R` | Table S6 (ARIMA selected by AICc; Ljung-Box lag 10) |
| `R/05_verify.R` | Comparison with the published values |
| `R/06_figures.R` | Figures 1-6 from the same data; styling differs from the published figures |

GBD reports no dementia deaths below age 40 and zero dementia DALYs at those ages. The decomposition treats these rates as zero.

## Licence

Code: MIT (see `LICENSE`). The licence does not cover the numbers derived from GBD.

The IHME user agreement does not allow GBD data sets to be redistributed, so this repository holds only calculated results (`output/`) and the values printed in the manuscript (`reference/`). Tables and figures that mainly repeat GBD estimates are written when you run the code, but are not stored here. These numbers remain subject to IHME's terms, including the limit to non-commercial use.

Source: Institute for Health Metrics and Evaluation. Used with permission. All rights reserved.

Data source: Global Burden of Disease Collaborative Network. Global Burden of Disease Study 2023 (GBD 2023) Results. Seattle, United States: Institute for Health Metrics and Evaluation (IHME), 2024. https://vizhub.healthdata.org/gbd-results/
