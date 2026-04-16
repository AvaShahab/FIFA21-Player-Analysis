#Prepared by : Fatemeh Shahabdehkordi
#Submitted Date : March 15,2026
#FIFA 21

#Part1 CLEANING =====================================================

library(lubridate)
library(tidyverse)
df_raw <- read.csv('fifa21_raw_data_v2.csv')

df<- df_raw %>% select(
  Name,Nationality,Age,
  Club,Height,Weight,Value,
  Wage,X.OVA,Best.Position,Preferred.Foot,W.F
)

set.seed(42)
df <- df %>% sample_n(3000)


df <- df %>% 
  mutate(Club=str_squish(str_remove_all(Club,'\n')))



df %>%
  filter(is.na(as.numeric(str_remove(Height, "cm")))) %>%
  select(Name, Height) %>%
  head(20)

df <- df %>% drop_na(Height)
cat("ows remaining:", nrow(df), "\n")
cat("Height NAs:", sum(is.na(df$Height)), "\n")



df <- df %>%
  mutate(Weight= as.numeric(str_remove(Weight,'kg')))

head(df$Wage,10)
class(df$Wage)

df <- df %>%
  mutate(
    Wage = case_when(
      str_detect(Wage, "K") ~ 
        as.numeric(str_remove_all(Wage, "[€K]")) * 1000,
      TRUE ~ 
        as.numeric(str_remove(Wage, "€"))
    )
  )

df %>%
  arrange(desc(Wage)) %>%
  select(Name, Wage) %>%
  head(10)



df <- df %>%
  mutate(Value = str_remove(Value, "€")) %>%
  mutate(Value = case_when(
    str_detect(Value, "M") ~ as.numeric(str_remove(Value, "M")) * 1e6,
    str_detect(Value, "K") ~ as.numeric(str_remove(Value, "K")) * 1000,
    TRUE ~ as.numeric(Value)
  ))



df <- df %>%
  mutate(W.F = as.numeric(str_remove_all(W.F, "[★\\s]")))


str(df)

df <- df %>%
  mutate(
    Preferred.Foot = as.factor(Preferred.Foot),
    Best.Position  = as.factor(Best.Position),
    Nationality    = as.factor(Nationality)
  )

levels(df$Preferred.Foot)
levels(df$Best.Position)

df <- df %>%
  rename(
    name           = Name,
    nationality    = Nationality,
    age            = Age,
    club           = Club,
    height_cm      = Height,
    weight_kg      = Weight,
    value_eur      = Value,
    wage_eur       = Wage,
    overall_rating = X.OVA,
    best_position  = Best.Position,
    preferred_foot = Preferred.Foot,
    weak_foot      = W.F
  )

colnames(df)

cat("NAs before:\n")
colSums(is.na(df))

cat("Final rows:", nrow(df), "\n")
cat("otal columns:", ncol(df), "\n")
glimpse(df)

#PART 1 Descriptive Statistics
#====================================
#Q1: Do higher paid players have better overall ratings?

summary(df$overall_rating)
summary(df$wage_eur)
summary(df$value_eur)

df %>%
  group_by(best_position) %>%
  summarise(
    avg_rating = round(mean(overall_rating), 1),
    avg_wage   = round(mean(wage_eur), 0),
    avg_value  = round(mean(value_eur), 0),
    n          = n()
  ) %>%
  arrange(desc(avg_wage))

ggplot(df, aes(x = overall_rating)) +
  geom_histogram(binwidth = 2, 
                 fill = "#3498db", 
                 color = "white") +
  labs(
    title    = "Distribution of Player Overall Ratings",
    subtitle = "FIFA 21 — 2,991 Players",
    x        = "Overall Rating",
    y        = "Number of Players"
  ) +
  theme_minimal()

ggplot(df %>% filter(wage_eur > 0), 
       aes(x = overall_rating, y = wage_eur)) +
  geom_point(alpha = 0.4, color = "#3498db") +
  geom_smooth(method = "loess", color = "red") +
  scale_y_continuous(labels = scales::comma,
                     limits = c(0, NA)) +
  labs(
    title    = "Do Higher Rated Players Earn More?",
    subtitle = "FIFA 21 — Wage vs Overall Rating (excl. free agents)",
    x        = "Overall Rating",
    y        = "Weekly Wage (€)"
  ) +
  theme_minimal()

#Q2 Does Preferred Foot Affect Player Value?
#=============================================

df %>%
  filter(value_eur > 0) %>%
  group_by(preferred_foot) %>%
  summarise(
    count        = n(),
    mean_value   = round(mean(value_eur), 0),
    median_value = round(median(value_eur), 0),
    mean_rating  = round(mean(overall_rating), 1)
  )


ggplot(df %>% filter(value_eur > 0), 
       aes(x = preferred_foot, 
           y = value_eur, 
           fill = preferred_foot)) +
  geom_boxplot(alpha = 0.7, outlier.shape = NA) +  # hide outliers
  scale_y_continuous(labels = scales::comma,
                     limits = c(0, 20000000)) +     # zoom to 20M
  scale_fill_manual(values = c("#3498db", "#e74c3c")) +
  labs(
    title    = "Does Preferred Foot Affect Player Value?",
    subtitle = "FIFA 21 — Market Value by Preferred Foot (excl. outliers)",
    x        = "Preferred Foot",
    y        = "Market Value (€)",
    fill     = "Preferred Foot"
  ) +
  theme_minimal()


# Q3 Which Position Earns the Most ?
#==========================================

df %>% filter(wage_eur > 0) %>%
  group_by(best_position) %>%
  summarise(median_wage = median (wage_eur)) %>%
  arrange(desc(median_wage)) %>% 
  ggplot(aes(x= reorder (best_position,median_wage),
             y = median_wage,
             fill= median_wage)) +
  geom_col() +
  coord_flip() +
  scale_y_continuous(labels= scales::comma) +
  scale_fill_gradient(low = "#3498db", high = "#e74c3c") +
  labs(
    title    = "Which Position Earns the Most?",
    subtitle = "FIFA 21 — Median Weekly Wage by Position",
    x        = "Position",
    y        = "Median Weekly Wage (€)",
    fill     = "Wage (€)"
  ) +
  theme_minimal()

# Q4 At What Age Do Players Peak?
#=======================================
df %>%
  filter(best_position == "CF", wage_eur > 0) %>%
  select(name, overall_rating, wage_eur) %>%
  arrange(desc(wage_eur))

ggplot(df, aes(x = age, y = overall_rating)) +
  geom_point(alpha = 0.3, color = "#3498db") +
  geom_smooth(method = "loess", color = "red") +
  labs(
    title    = "At What Age Do Players Peak?",
    subtitle = "FIFA 21 — Age vs Overall Rating",
    x        = "Age",
    y        = "Overall Rating"
  ) +
  theme_minimal()

#PART2
#======================================

df <- df %>%
  mutate(value_per_rating = round(value_eur / overall_rating, 0))

df <- df %>%
  mutate(wage_efficiency = round(overall_rating / (wage_eur / 1000), 2))

df <- df %>%
  mutate(
    age_category = case_when(
      age <= 23             ~ "Young (<=23)",
      age >= 24 & age <= 29 ~ "Prime (24-29)",
      age >= 30 & age <= 33 ~ "Experienced (30-33)",
      age > 33              ~ "Veteran (34+)"
    ),
    age_category = factor(age_category,
                          levels = c("Young (<=23)",
                                     "Prime (24-29)",
                                     "Experienced (30-33)",
                                     "Veteran (34+)"))
  )

df %>%
  select(name, age, overall_rating, 
         value_eur, wage_eur,
         value_per_rating, 
         wage_efficiency, 
         age_category) %>%
  head(10)

df <- df %>%
  mutate(
    wage_efficiency = ifelse(
      is.infinite(wage_efficiency), 
      NA, 
      wage_efficiency)
  )



df %>% 
  group_by(age_category) %>%
  summarise(
    count = n(),
    avg_rating = round(mean(overall_rating),1),
    avg_value = round(mean(value_eur),0),
    avg_wage = round(mean(wage_eur),0),
    avg_efficiency = round(mean(wage_efficiency,na.rm= TRUE),2)
  ) %>%
  arrange(age_category)



df %>%
  filter(wage_eur > 0) %>%
  arrange(desc(wage_efficiency)) %>%
  select(name, age,best_position,overall_rating,wage_eur,wage_efficiency) %>%
  head(10)

df %>%
  group_by(best_position, age_category) %>%
  summarise(
    avg_rating = round(mean(overall_rating), 1),
    count      = n(),
    .groups    = "drop"
  ) %>%
  arrange(best_position, age_category)

ggplot(df, aes(x = age_category,
               y = overall_rating,
               fill = age_category)) +
  geom_boxplot(alpha = 0.7) +
  scale_fill_manual(values = c("#3498db","#2ecc71",
                               "#e67e22","#e74c3c")) +
  labs(title    = "How Does Rating Change Across Career Stages?",
       subtitle = "FIFA 21 — Overall Rating by Age Category",
       x        = "Career Stage",
       y        = "Overall Rating",
       fill     = "Career Stage") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

df %>%
  filter(!is.na(wage_efficiency)) %>%
  ggplot(aes(x = age_category,
             y = wage_efficiency,
             fill = age_category)) +
  geom_boxplot(alpha = 0.7,
               outlier.shape = NA) +
  coord_cartesian(ylim = c(0, 100)) +
  scale_fill_manual(values = c("#3498db","#2ecc71",
                               "#e67e22","#e74c3c")) +
  labs(title    = "Which Age Group Gives Best Wage Efficiency?",
       subtitle = "FIFA 21 — Rating per €1000 Wage by Career Stage",
       x        = "Career Stage",
       y        = "Rating per €1000 Wage",
       fill     = "Career Stage") +
  theme_minimal()+
  theme(axis.text.x = element_text(angle = 45, hjust = 1))


#=====================================================================