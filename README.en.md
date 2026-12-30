# What Explains National Happiness? (R)

[Türkçe](README.md) | **English**

A multiple linear regression study of the happiness scores of 156 countries in the 2019 World Happiness Report. It covers variable selection, an interaction term, assumption checks and how well the model does on unseen countries.

## Key results

- **Social support has the strongest association with happiness.** Its standardised coefficient is 0.41, followed by income (0.26), health (0.26) and freedom (0.20).
- **The role of income depends on social support.** Where support is high, the slope of income is 1.20. Where it is low, the slope is 0.23 and cannot be told apart from zero.
- **The finding is robust:** the interaction term was significant in all 1,000 random splits of the data.
- **The model explains about 79% of the variation in scores** (cross-validated R² 0.79, typical error 0.51 points).

![Interaction of income and social support](figures/06_etkilesim.png)

*x: contribution of income to the score, y: predicted happiness. Grey, blue, orange: low, average and high social support.*

## Data

[World Happiness Report 2019](https://worldhappiness.report/ed/2019/), [Kaggle](https://www.kaggle.com/datasets/unsdsn/world-happiness) version (CC0). 156 countries, no missing values.

> **Important detail:** the columns are not raw income or life expectancy. They are the **contributions to the score** that the report estimated for each factor. Coefficients therefore cannot be read as "one more dollar of income", and a value of 0 means the lowest level, not missing data.

## Model comparison

| Model | AIC (training) | CV RMSE | CV R² |
|---|---|---|---|
| **Base + income x social support** | **182.4** | **0.513** | **0.786** |
| Base + income squared | 190.6 | 0.533 | 0.769 |
| Base (income, support, health, freedom) | 192.3 | 0.550 | 0.754 |
| Full (6 variables) | 195.4 | 0.552 | 0.753 |

## Final model

| Term | Coefficient | 95% CI | p | Std. coefficient |
|---|---|---|---|---|
| Intercept | 5.16 | 5.03 to 5.29 | < 0.001 | |
| Income | 0.71 | 0.20 to 1.22 | 0.007 | 0.26 |
| Social support | 1.45 | 0.84 to 2.06 | < 0.001 | 0.41 |
| Healthy life expectancy | 1.13 | 0.36 to 1.89 | 0.004 | 0.26 |
| Freedom | 1.51 | 0.71 to 2.32 | < 0.001 | 0.20 |
| Income x social support | 1.54 | 0.65 to 2.42 | < 0.001 | 0.18 |

By raw coefficients, freedom (1.51) looks like the most important factor. That is an artefact of scale: freedom scores vary within a narrow range. Once standardised, freedom ranks **last** among the four factors.

The residuals are consistent with normality (p = 0.26). The constant variance test is borderline (p = 0.07), so the results were also checked with robust (HC3) standard errors; every term stayed significant. Removing the six most influential countries does not change the conclusions.

## A single test result can mislead

![Test performance across 1,000 splits](figures/05_ayrim_dagilimi.png)

The first train/test split gave a test R² of 0.85, better than on the training data (0.78). Repeating the exercise over 1,000 splits showed that this was a lucky split: only 4% do as well. A realistic expectation is **0.78**, with a plausible range of 0.66 to 0.87.

## Run it yourself

1. Clone the repository and open `world-happiness-regression-r.Rproj` in RStudio.
2. Install the packages once: `source("paketler.R", encoding = "UTF-8")`
3. Run the analysis: `source("calistir.R", encoding = "UTF-8")`

It takes under a minute. Code comments and figure labels are in Turkish.

## Limitations

- The results show association, not causation.
- The predictors are contribution scores derived from the report's own model. A model on raw values would be easier to interpret.
- The data covers one year and country averages, so it says nothing about individuals.

## Source

Helliwell, J., Layard, R., & Sachs, J. (2019). *World Happiness Report 2019*. New York: Sustainable Development Solutions Network.

*Started as a group assignment for a regression course. In this version the code was restructured, the interpretations were corrected, and robustness and validation analyses were added.*

**Yasin Dişikara** · [GitHub](https://github.com/yasindisikara41)
