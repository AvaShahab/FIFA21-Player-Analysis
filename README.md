# FIFA21-Player-Analysis
FIFA 21 full EDA — data cleaning, feature engineering &amp; player wage analysis | ALY 6000
# ALY 6000 — FIFA 21 Player Data Analysis

**Course:** ALY 6000 | **Date:** March 15, 2026  
**Author:** Fatemeh Shahabdehkordi  
**Tools:** R, RStudio, tidyverse, ggplot2, stringr  
**Dataset:** FIFA 21 Messy Raw Dataset (Kaggle) — Yagunnersya (2021)  
**Sample:** 2,991 players (sampled from 18,979 using `set.seed(42)`)

---

## Project Overview

A complete three-part exploratory data analysis of FIFA 21 player data 
covering data cleaning, feature engineering, and communication of results. 
The raw dataset was intentionally messy — making it an ideal real-world 
cleaning exercise. 12 variables were selected from 77 original attributes.

---

## Research Questions

| # | Question | Method |
|---|----------|--------|
| Q1 | Do higher-paid players have better overall ratings? | Scatter plot + LOESS curve |
| Q2 | Does preferred foot affect market value? | Boxplot comparison |
| Q3 | Which positions command the highest wages? | Horizontal bar chart |
| Q4 | At what age do players peak in rating? | Scatter plot + career stage boxplots |

---

## Part I — Data Cleaning

The raw dataset contained multiple types of messiness — all resolved 
in R before analysis:

| Column | Problem | Solution |
|--------|---------|----------|
| `Club` | Hidden `\n` characters in names | `str_remove_all()` + `str_squish()` |
| `Height` | Stored as `'176cm'` (text) | `str_remove()` + `as.numeric()` |
| `Weight` | Stored as `'72kg'` (text) | `str_remove()` + `as.numeric()` |
| `Wage` | Mixed formats: `'€560K'` and `'€900'` | `case_when()` with K detection |
| `Value` | Mixed formats: `'€14.5M'` and `'€850K'` | `case_when()` with M/K detection |
| `W.F` | Stored as `'4 ★'` with star symbol | `str_remove_all()` with regex |

**Result:** 2,991 clean rows · 12 columns · 0 missing values  
(Only 9 rows removed — 0.3% data loss from missing height values)

---

## Descriptive Statistics

| Variable | Min | Median | Mean | Max |
|----------|-----|--------|------|-----|
| Overall Rating | 47 | 66 | 65.7 | 92 |
| Weekly Wage (€) | 0 | 3,000 | 8,896 | 350,000 |
| Market Value (€) | 0 | 950,000 | 2,868,175 | 185,500,000 |

---

## Part II — Feature Engineering

Three new variables were created to enable deeper analysis:

**`value_per_rating`** — market value divided by overall rating.  
Lower = better transfer value for money.

**`wage_efficiency`** — rating points earned per €1,000 of weekly wage.  
Higher = more financially efficient player.

**`age_category`** — career stage grouping:

| Career Stage | Count | Avg Rating | Wage Efficiency |
|--------------|-------|------------|-----------------|
| Young (≤23) | 1,222 | 61.9 | 49.9 |
| Prime (24–29) | 1,176 | 67.9 | 28.0 |
| Experienced (30–33) | 446 | 69.2 | 26.3 |
| Veteran (34+) | 156 | 69.6 | 35.7 |

---

## Visualizations (7 Total)

- **Fig 1** — Histogram of overall ratings (peak at 65–66)
- **Fig 2** — Wage vs rating scatter plot with LOESS curve (exponential 
relationship confirmed)
- **Fig 3** — Market value by preferred foot boxplot (left-footed ~9% 
higher median)
- **Fig 4** — Median wage by position horizontal bar chart (CF highest 
but unreliable — n=16)
- **Fig 5** — Age vs overall rating scatter + LOESS (inverted-U, 
peak at 30–34)
- **Fig 6** — Rating by career stage boxplots (Young players widest spread)
- **Fig 7** — Wage efficiency by career stage (Young players ~2x more 
efficient than Prime)

---

## Key Conclusions

**Q1 — Wage & Rating:** Relationship is exponential, not linear. 
Wages stay flat below rating 75, then surge dramatically above 80.

**Q2 — Preferred Foot:** Left-footed players earn ~9% more in median 
value due to rarity (~24% of players). Not a strong predictor of value 
on its own.

**Q3 — Position & Wages:** CF appears highest paid but is unreliable 
(n=16, heavily skewed by Benzema's €350K wage). LWB and CM are more 
reliable top earners. GK earns the least.

**Q4 — Age & Peak:** Players peak around ages 30–34. Rise through 
the 20s is steep; post-35 decline is gradual. Veterans who survive 
to 34+ maintain strong ratings due to survivorship bias.

**Efficiency insight:** Young players (≤23) deliver ~49.9 rating 
points per €1,000 — nearly twice the efficiency of Prime players (28.0). 
Clubs building for the future get far better financial value from 
young talent.

---

## R Packages Used

- `tidyverse` — data manipulation and pipeline operations
- `ggplot2` — all 7 visualizations
- `stringr` — text cleaning (regex, pattern removal)

---

## Files in this Repository

| File | Description |
|------|-------------|
| `Shahabdehkordi_project4.R` | Full R script — cleaning, analysis, plots |
| `Shahabdehkordi_Project4_Report.pdf` | Complete written report with all figures |

---

## Sample Code

```r
# Clean wage column — handle both '€560K' and '€900' formats
df %
  mutate(
    Wage = case_when(
      str_detect(Wage, 'K') ~
        as.numeric(str_remove_all(Wage, '[€K]')) * 1000,
      TRUE ~
        as.numeric(str_remove(Wage, '€'))
    )
  )

# Engineer wage efficiency metric
df %
  mutate(wage_efficiency = round(overall_rating / (wage_eur / 1000), 2))

# Age vs rating with LOESS curve
ggplot(df, aes(x = age, y = overall_rating)) +
  geom_point(alpha = 0.3, color = '#3498db') +
  geom_smooth(method = 'loess', color = 'red') +
  theme_minimal()
```

---

## What I Learned

This project taught me that real-world data is never clean — and that 
data cleaning is not just a preliminary step but a core analytical skill. 
Engineering custom metrics like `wage_efficiency` and `value_per_rating` 
showed me how analysts create new variables to answer questions the 
original data cannot answer directly. The position analysis also taught 
a critical lesson: always check group sizes before interpreting 
group-level statistics.
