
#09-grafico-wue-gravimetrica.R

# 1. Instalar paquetes y cargar librerías

#install.packages("ggh4x")

library(tidyverse)
library(readxl)
library(lubridate)
library (ggh4x)

# 2. Importación de datos






# Validación de registros de lechugas

validar_registros(lechugas)

# Validación de registros de piscinas

validar_registros(piscinas)

# Todo dio OK

# 4.6.3 Validación de correspondencia entre tablas.
# Queremos que los registros sean 1:1 entre lechugas y piscinas

# Correspondencia entre las tablas originales

variables_comunes <- c(
  "season", "treatment", "rep", "pool",
  "date-dat", "date-calendar"
)

# Registros de lechugas sin registro de piscina

lechugas %>%
  anti_join(piscinas, by = variables_comunes) %>%
  nrow()

# Registros de piscinas sin registro de lechuga

piscinas %>%
  anti_join(lechugas, by = variables_comunes) %>%
  nrow()

# En ambos casos es 0.

# Correspondencia entre las tablas validadas

lechugas_validadas %>%
  anti_join(piscinas_validadas, by = variables_comunes) %>%
  nrow()

piscinas_validadas %>%
  anti_join(lechugas_validadas, by = variables_comunes) %>%
  nrow()

# Tenemos 14 registros extras de piscina por eliminación de los 14 registros anómalos de biomasa.

# 4.6.4 Correspondencia a los 28 DAT

lechugas_validadas %>%
  filter(`date-dat` == 28) %>%
  anti_join(piscinas_validadas, by = variables_comunes) %>%
  nrow()

piscinas_validadas %>%
  filter(`date-dat` == 28) %>%
  anti_join(lechugas_validadas, by = variables_comunes) %>%
  nrow()

# Nos interesan los datos a los 28 DAT para este script y tenemos correspondencia total.



# 5. Cálculo del consumo diario de agua por piscina

consumo_agua <- piscinas_validadas %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    consumo_diario_piscina = lag(`ns-volume_pool_l`) -
      `ns-volume_pool_l`
  ) %>%
  ungroup()

view(consumo_agua)

# 5.1 Revisión del consumo diario de agua

consumo_agua %>%
  filter(
    season == "winter",
    treatment == 1,
    rep == 1,
    pool == 1
  ) %>%
  select(
    `date-dat`,
    `total-plants_pool_n`,
    `ns-volume_pool_l`,
    consumo_diario_piscina
  ) %>%
  view()

# 5.2 Validación del consumo diario de agua

summary(consumo_agua$consumo_diario_piscina)

# Cantidad de NA (tendremos un NA en cada DAT 1, en total 64)

sum(is.na(consumo_agua$consumo_diario_piscina))

# Cantidad de consumos negativos

sum(consumo_agua$consumo_diario_piscina < 0, na.rm = TRUE)

# 6. Cálculo del consumo diario y acumulado de agua por planta

# 6.1 Cálculo del consumo diario por planta

consumo_agua <- consumo_agua %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    plantas_dia_anterior = lag(`total-plants_pool_n`),

    consumo_diario_planta = consumo_diario_piscina /
      plantas_dia_anterior
  ) %>%
  ungroup()

# 6.2 Cálculo del consumo acumulado por planta

consumo_agua <- consumo_agua %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    consumo_acumulado_planta = cumsum(
      if_else(`date-dat` == 1, 0, consumo_diario_planta)
    )
  ) %>%
  ungroup()

# 7. Integración de los datos de biomasa y consumo de agua

# 7.1 Unión de las tablas

lechugas_agua <- lechugas_validadas %>%
  left_join(
    consumo_agua %>%
      select(
        all_of(variables_comunes),
        consumo_diario_planta,
        consumo_acumulado_planta
      ),
    by = variables_comunes,
    relationship = "one-to-one"
  )

view(lechugas_agua)

# 7.2 Validación de la unión

# Cantidad de registros

nrow(lechugas_agua)

# Ausencia de NA en el consumo acumulado

!anyNA(lechugas_agua$consumo_acumulado_planta)

# Cantidad de registros a los 28 DAT

lechugas_agua %>%
  filter(`date-dat` == 28) %>%
  nrow()

# 7.3 Consumo acumulado de agua a los 28 DAT

lechugas_agua %>%
  filter(`date-dat` == 28) %>%
  group_by(season, treatment) %>%
  summarise(
    n = n(),
    minimo = min(consumo_acumulado_planta),
    promedio = mean(consumo_acumulado_planta),
    mediana = median(consumo_acumulado_planta),
    maximo = max(consumo_acumulado_planta),
    .groups = "drop"
  ) %>%
  view()

# 8. Cálculo de la WUE gravimétrica

# 8.1 Cálculo de la biomasa total

lechugas_agua <- lechugas_agua %>%
  mutate(
    fw_total = `fresh-weight_leaves_g` +
      `fresh-weight_root_g`,

    dw_total = `dry-weight_leaves_g` +
      `dry-weight_root_g`
  )

# 8.2 Cálculo de las cuatro métricas de WUE gravimétrica

lechugas_wue <- lechugas_agua %>%
  mutate(
    wue_fw_hojas = if_else(
      consumo_acumulado_planta > 0,
      `fresh-weight_leaves_g` / consumo_acumulado_planta,
      NA_real_
    ),

    wue_fw_total = if_else(
      consumo_acumulado_planta > 0,
      fw_total / consumo_acumulado_planta,
      NA_real_
    ),

    wue_dw_hojas = if_else(
      consumo_acumulado_planta > 0,
      `dry-weight_leaves_g` / consumo_acumulado_planta,
      NA_real_
    ),

    wue_dw_total = if_else(
      consumo_acumulado_planta > 0,
      dw_total / consumo_acumulado_planta,
      NA_real_
    )
  )

view(lechugas_wue)

# 9. WUE gravimétrica a los 28 DAT

# 9.1 Selección de los registros a cosecha

wue_cosecha <- lechugas_wue %>%
  filter(`date-dat` == 28)

view(wue_cosecha)

# 9.2 Cálculo de la WUE promedio por repetición

wue_repeticiones <- wue_cosecha %>%
  group_by(season, treatment, rep) %>%
  summarise(
    n_piscinas = n(),
    wue_fw_hojas = mean(wue_fw_hojas),
    wue_fw_total = mean(wue_fw_total),
    wue_dw_hojas = mean(wue_dw_hojas),
    wue_dw_total = mean(wue_dw_total),
    .groups = "drop"
  )

view(wue_repeticiones)

# 10. Cálculo de los promedios y desviaciones estándar

# 10.1 Transformación de los datos a formato largo

wue_largo <- wue_repeticiones %>%
  pivot_longer(
    cols = starts_with("wue_"),
    names_to = "metrica",
    values_to = "wue"
  )

view(wue_largo)

nrow(wue_largo)

# 10.2 Cálculo de los promedios y desviaciones estándar

wue_resumen <- wue_largo %>%
  group_by(season, treatment, metrica) %>%
  summarise(
    n_repeticiones = n(),
    promedio = mean(wue),
    desviacion = sd(wue),
    .groups = "drop"
  )

view(wue_resumen)

nrow(wue_resumen)

# 11. Construcción del gráfico de WUE gravimétrica a los 28 DAT

# 11.1 Preparación de las variables para el gráfico

wue_grafico <- wue_resumen %>%
  mutate(
    temporada = factor(
      season,
      levels = c("winter", "summer"),
      labels = c("Invierno", "Verano")
    ),

    tratamiento = factor(
      treatment,
      levels = c(1, 2),
      labels = c("Tratamiento 1", "Tratamiento 2")
    ),

    metrica = factor(
      metrica,
      levels = c(
        "wue_fw_hojas",
        "wue_fw_total",
        "wue_dw_hojas",
        "wue_dw_total"
      ),
      labels = c(
        "a) Peso fresco de hojas",
        "b) Peso fresco total",
        "c) Peso seco de hojas",
        "d) Peso seco total"
      )
    )
  )

view(wue_grafico)

# 11.2 Construcción del gráfico de barras

grafico_wue <- ggplot(
  wue_grafico,
  aes(
    x = temporada,
    y = promedio,
    fill = tratamiento
  )
) +
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) +
  geom_errorbar(
    aes(
      ymin = promedio - desviacion,
      ymax = promedio + desviacion
    ),
    position = position_dodge(width = 0.8),
    width = 0.2
  ) +
  facet_wrap(
    vars(metrica),
    ncol = 2,
    scales = "free_y"
  ) +
  facetted_pos_scales(
    y = list(
      scale_y_continuous(
        limits = c(0, 80),
        breaks = seq(0, 80, 20)
      ),
      scale_y_continuous(
        limits = c(0, 80),
        breaks = seq(0, 80, 20)
      ),
      scale_y_continuous(
        limits = c(0, 4),
        breaks = seq(0, 4, 1)
      ),
      scale_y_continuous(
        limits = c(0, 4),
        breaks = seq(0, 4, 1)
      )
    )
  ) +
  scale_fill_manual(
    values = c(
      "Tratamiento 1" = "#0072B2",
      "Tratamiento 2" = "#E69F00"
    )
  ) +
  labs(
    x = NULL,
    y = "WUE gravimétrica (g/L)",
    fill = "Tratamiento",
    caption = "Barras de error: desviación estándar entre repeticiones (n = 2)"
  ) +
  theme_bw() +
  theme(
    legend.position = "bottom",
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    strip.text = element_text(face = "bold")
  )

grafico_wue

# 12. Guardar el gráfico

# Formato PNG

ggsave(
  filename = "plot/06-grafico-wue-gravimetrica.png",
  plot = grafico_wue,
  width = 12,
  height = 9,
  units = "in",
  dpi = 300
)

# Formato PDF

ggsave(
  filename = "pdf/06-grafico-wue-gravimetrica.pdf",
  plot = grafico_wue,
  width = 12,
  height = 9,
  units = "in"
)

# 13. Comparación porcentual entre tratamientos

wue_comparacion <- wue_resumen %>%
  select(season, treatment, metrica, promedio) %>%
  pivot_wider(
    names_from = treatment,
    values_from = promedio,
    names_prefix = "T"
  ) %>%
  mutate(
    diferencia_porcentual = ((T2 - T1) / T1) * 100
  )

view(wue_comparacion)
