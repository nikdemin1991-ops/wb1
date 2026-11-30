# ============================================================================
# ЛАБОРАТОРНАЯ РАБОТА №2
# Глава 14. Грамматика графики ggplot2
# Источник: https://pozdniakov.github.io/tidy_stats/230-ggplot2.html
# ============================================================================

library(tidyverse)

# ----------------------------------------------------------------------------
# 14.3 Пример №0: пайчарт с распределением по полу
# ----------------------------------------------------------------------------

heroes <- read_csv(
  "https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/heroes_information.csv",
  na = c("-", "-99", "NA")
)

# Пустой объект ggplot: создаётся, но ничего не рисует
almost_empty_ggplot <- ggplot(data = heroes)
almost_empty_ggplot

# Барплот: geom_bar() сам считает частоты (stat = "count")
ggplot(data = heroes) +
  geom_bar(aes(x = Gender, fill = Gender))

# Собираем все столбики в один (x = "")
ggplot(data = heroes) +
  geom_bar(aes(x = "", fill = Gender))

# Параметры геома задаются ВНЕ aes()
ggplot(data = heroes) +
  geom_bar(aes(x = "", fill = Gender), width = .2)

# Пайчарт = барплот в полярной системе координат!
ggplot(data = heroes) +
  geom_bar(aes(x = "", fill = Gender)) +
  coord_polar(theta = "y")

# Финальный вид: минималистичная тема + заголовок
ggplot(data = heroes) +
  geom_bar(aes(x = "", fill = Gender)) +
  coord_polar(theta = "y") +
  theme_void() +
  labs(title = "Gender distributions for superheroes")

# ----------------------------------------------------------------------------
# 14.4 Пример №1: мета-анализ образования и интеллекта
# ----------------------------------------------------------------------------

# Данные мета-анализа Ritchie & Tucker-Drob (2018)
df <- read_tsv("https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/meta_dataset.txt")
df  # 142 строки, 17 колонок

# Разделяем на два квазиэкспериментальных плана
cpiq <- subset(df, subset = (Design == "Control Prior IQ"))
poli <- subset(df, subset = (Design == "Policy Change"))

# Пошаговое построение графика (каждый шаг добавляет слой)

# Шаг 1: данные
ggplot(data = poli)

# Шаг 2: эстетики по умолчанию (появились оси и шкалы)
ggplot(aes(x = Outcome_age, y = Effect_size), data = poli)

# Шаг 3: геом точек
ggplot(aes(x = Outcome_age, y = Effect_size), data = poli) +
  geom_point()

# Шаг 4: размер точек = точность исследования (1/SE^2)
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point()

# Шаг 5: прозрачность точек (борьба с оверплоттингом)
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55)

# Шаг 6: цвет через HEX-код
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825")

# Шаг 7: регрессионная линия с доверительным интервалом (лоess по умолчанию)
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth()

# Шаг 8: method = "lm" — прямая вместо кривой
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth(method = "lm")

# Шаг 9: цвет линии
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth(method = "lm", colour = "#BA1825")

# Шаг 10: цвет заливки доверительной области (fill, а не colour!)
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825")

# Шаг 11: тоньше линия
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5)

# Шаг 12: прозрачность всей регрессионной области
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25)

# Шаг 13: линия на нуле
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0) +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25)

# Шаг 14: пунктирная линия нуля
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25)

# Шаг 15: вручную заданные деления оси x
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25)

# Шаг 16: убираем легенду (в новых версиях ggplot2 лучше guides(size = "none"))
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  guides(size = "none") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25)

# Шаг 17: подписи осей и заголовок (\n — перенос строки)
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  xlab("Age at outcome test (years)") +
  ylab("Gain for 1 year of education\n(IQ points)") +
  guides(size = "none") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25) +
  ggtitle("Policy Change")

# Шаг 18: тема theme_bw() + центрирование заголовка
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  theme_bw() +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  xlab("Age at outcome test (years)") +
  ylab("Gain for 1 year of education\n(IQ points)") +
  guides(size = "none") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25) +
  ggtitle("Policy Change") +
  theme(plot.title = element_text(hjust = 0.5))

# --- Фасетки: делим график по колонке Design ---
# Горизонтально
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = df) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  theme_bw() +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  xlab("Age at outcome test (years)") +
  ylab("Gain for 1 year of education\n(IQ points)") +
  guides(size = "none") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25) +
  theme(plot.title = element_text(hjust = 0.5)) +
  facet_wrap(~Design)

# Исключаем третий план и ставим графики друг над другом
ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)),
       data = df %>% filter(Design != "School Age Cutoff")) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_hline(yintercept = 0, linetype = "dotted") +
  theme_bw() +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  xlab("Age at outcome test (years)") +
  ylab("Gain for 1 year of education\n(IQ points)") +
  guides(size = "none") +
  geom_smooth(method = "lm", colour = "#BA1825", fill = "#BA1825", size = .5, alpha = .25) +
  theme(plot.title = element_text(hjust = 0.5)) +
  facet_grid(Design ~ .)

# Раскрашиваем графики в разные цвета через эстетики + палитру Brewer
meta_2_gg <-
  ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2),
             colour = Design, fill = Design),
         data = df %>% filter(Design != "School Age Cutoff")) +
  geom_point(alpha = .55) +
  geom_hline(yintercept = 0, linetype = "dotted") +
  theme_bw() +
  scale_x_continuous(breaks = c(20, 30, 40, 50, 60, 70, 80)) +
  xlab("Age at outcome test (years)") +
  ylab("Gain for 1 year of education\n(IQ points)") +
  guides(size = FALSE, colour = FALSE, fill = FALSE) +
  geom_smooth(method = "lm", size = .5, alpha = .25) +
  ggtitle("Effect of education as a function of age at the outcome test") +
  theme(plot.title = element_text(hjust = 0.5)) +
  facet_grid(Design ~ .) +
  scale_colour_brewer(palette = "Set1") +
  scale_fill_brewer(palette = "Set1")
meta_2_gg

# ----------------------------------------------------------------------------
# 14.5 Расширения ggplot2: пакет hrbrthemes (дополнительные темы)
# ----------------------------------------------------------------------------

# install.packages("hrbrthemes")  # раскомментируйте при первом запуске
library(hrbrthemes)
meta_2_gg +
  theme_ipsum()
