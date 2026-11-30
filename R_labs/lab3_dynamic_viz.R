# ============================================================================
# ЛАБОРАТОРНАЯ РАБОТА №3
# Глава 15. Динамические визуализации в R
# Источник: https://pozdniakov.github.io/tidy_stats/240-dynamic_viz.html
# ============================================================================

# ----------------------------------------------------------------------------
# 15.1 htmlwidgets — интерфейс к JavaScript-визуализациям
# ----------------------------------------------------------------------------
# Динамические графики строятся на JavaScript (главным образом D3.js).
# Пакет {htmlwidgets} — прослойка между R и JS-библиотеками.
# Он используется разработчиками пакетов; нам важно знать, что графики
# на его основе можно вставлять в Quarto HTML и Shiny.

# ----------------------------------------------------------------------------
# 15.2 Динамические визуализации в plotly
# ----------------------------------------------------------------------------

# install.packages("plotly")  # раскомментируйте при первом запуске
library(plotly)

# Подготовим данные (тот же датасет мета-анализа, что и в Лабе 2)
library(tidyverse)
df <- read_tsv("https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/meta_dataset.txt")
poli <- subset(df, subset = (Design == "Policy Change"))

# СПОСОБ 1: оборачиваем готовый ggplot2-график в ggplotly()
# Появляется интерактив: наведение курсора показывает данные точки.
p <- ggplot(aes(x = Outcome_age, y = Effect_size, size = 1/(SE^2)), data = poli) +
  geom_point(alpha = .55, colour = "#BA1825") +
  geom_smooth(method = "lm") +
  theme_bw() +
  labs(title = "Policy Change (интерактивный ggplotly)")

ggplotly(p)

# ВАЖНО ДЛЯ COLAB: магия %%R (rpy2) не отображает htmlwidgets напрямую.
# В ноутбуке виджет сохраняется в HTML и показывается через Python IFrame:
#   htmlwidgets::saveWidget(ggplotly(p), "/content/plotly_ggplotly.html", selfcontained = TRUE)
#   from IPython.display import IFrame
#   IFrame("/content/plotly_ggplotly.html", width=900, height=600)
# В обычном RStudio достаточно просто ggplotly(p).

# СПОСОБ 2: строим график вручную через plot_ly()
# Пайпы (%>% или |>) вместо '+', эстетики задаются через '~'
poli %>%
  plot_ly(
    x = ~Outcome_age,
    y = ~Effect_size,
    size = ~1/(SE^2),
    color = ~Design,
    type = "scatter",
    mode = "markers",
    marker = list(opacity = 0.55),
    text = ~paste("Исследование:", Study_ID)
  ) %>%
  layout(
    title = "Policy Change (plot_ly вручную)",
    xaxis = list(title = "Age at outcome test (years)"),
    yaxis = list(title = "Gain for 1 year of education (IQ points)")
  )

# Ещё пример: интерактивная гистограмма через plot_ly()
heroes <- read_csv(
  "https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/heroes_information.csv",
  na = c("-", "-99", "NA")
)
weight <- heroes %>% drop_na(Weight) %>% pull(Weight)

plot_ly(x = ~weight, type = "histogram") %>%
  layout(title = "Распределение веса супергероев")

# ----------------------------------------------------------------------------
# 15.3 Другие пакеты для динамической визуализации
# ----------------------------------------------------------------------------
# Список пакетов (установка по желанию):
#   install.packages("echarts4r")  — конкурент plotly, плавная работа
#   install.packages("leaflet")    — интерактивные карты (JS-библиотека Leaflet)
#   install.packages("networkD3")  — интерактивная визуализация сетей
#
# Галерея htmlwidgets: http://gallery.htmlwidgets.org/
