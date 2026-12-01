
#10-grafico-wue-gravimetrica.R
# Cálculo y comparación de la Eficiencia del Uso del Agua
# gravimétrica a los 28 días después de trasplante,
# según temporada y tratamiento.
# Usa lo realizado en script:
#09-validacion-biomasa-agua.R

# 1. Instalar paquetes y cargar librerías

#install.packages("ggh4x")

library(tidyverse)
library(readxl)
library(lubridate)
library (ggh4x)

# 2. Obtención de la base de datos validada

source("scripts/09-validacion-biomasa-agua.R")

# 2.1 Revisión de la base de datos integrada

glimpse(lechugas_agua)

print(nrow(lechugas_agua))

print(ncol(lechugas_agua))


# 3. Cálculo de la biomasa total por planta (suma hojas y raíces)

lechugas_agua <- lechugas_agua %>%
  mutate(
    fw_total = `fresh-weight_leaves_g` + `fresh-weight_root_g`,
    dw_total = `dry-weight_leaves_g` + `dry-weight_root_g`
  )

# 3.1 Revisión de las variables de biomasa total
# Primeros 5 registros

lechugas_agua %>%
  select(
    `fresh-weight_leaves_g`,
    `fresh-weight_root_g`,
    fw_total,
    `dry-weight_leaves_g`,
    `dry-weight_root_g`,
    dw_total
  ) %>%
  head(5) %>%
  print(width = Inf)


# 3.2 Validación de las variables calculadas

# Ausencia de valores NA

print(!anyNA(lechugas_agua$fw_total))

print(!anyNA(lechugas_agua$dw_total))

# Valores positivos de biomasa total

print(all(lechugas_agua$fw_total > 0))

print(all(lechugas_agua$dw_total > 0))

# Coherencia entre peso fresco y seco total

print(all(lechugas_agua$dw_total <= lechugas_agua$fw_total))

# Cantidad de registros y columnas

print(nrow(lechugas_agua))

print(ncol(lechugas_agua))

# 4. Cálculo de la WUE gravimétrica (g/L)
#Calcularemos la WUE con 4 parámetros

# Variable	  - parámetro de biomasa	         - Unidad
#wue_fw_hojas	- Peso fresco de hojas	         -  g/L
#wue_fw_total	- Peso fresco de planta completa -	g/L
#wue_dw_hojas	- Peso seco de hojas	           -  g/L
#wue_dw_total	- Peso seco de planta completa	 -  g/L


# 4. Cálculo de la WUE gravimétrica (g/L)

# 4.1 Cálculo de los cuatro parámetros de WUE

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

# 4.2 Revisión descriptiva de las métricas de WUE

lechugas_wue %>%
  select(
    wue_fw_hojas,
    wue_fw_total,
    wue_dw_hojas,
    wue_dw_total
  ) %>%
  summary() %>%
  print()

# Cantidad de registros y columnas

print(nrow(lechugas_wue))

print(ncol(lechugas_wue))

# 4.3 Coherencia entre las métricas de WUE

lechugas_wue %>%
  filter(`date-dat` > 1) %>%
  summarise(
    fw_ok = all(wue_fw_total > wue_fw_hojas),
    dw_ok = all(wue_dw_total > wue_dw_hojas),
    hojas_ok = all(wue_fw_hojas > wue_dw_hojas),
    total_ok = all(wue_fw_total > wue_dw_total)
  ) %>%
  print()

# 5. Selección de los registros a cosecha (28 DAT)

# 5.1 Selección de los registros DAT 28

wue_cosecha <- lechugas_wue %>%
  filter(`date-dat` == 28)

print(nrow(wue_cosecha))

#view(wue_cosecha)

# 5.2 Validación de los registros a cosecha

wue_cosecha %>%
  group_by(season, treatment, rep) %>%
  summarise(
    n_registros = n(),
    n_piscinas = n_distinct(pool),
    .groups = "drop"
  ) %>%
  print()

# 6. Cálculo de la WUE promedio por repetición
# Promedio de WUE de las ocho piscinas al DAT 28.
# Las piscinas corresponden a pseudorreplicas, por lo que calculamos
# un promedio por repetición experimental.

wue_repeticiones <- wue_cosecha %>%
  group_by(season, treatment, rep) %>%
  summarise(
    n_piscinas = n_distinct(pool),
    wue_fw_hojas = mean(wue_fw_hojas),
    wue_fw_total = mean(wue_fw_total),
    wue_dw_hojas = mean(wue_dw_hojas),
    wue_dw_total = mean(wue_dw_total),
    .groups = "drop"
  )

print(wue_repeticiones, width = Inf)


# 7. Cálculo de la WUE promedio por temporada y tratamiento

# 7.1 Transformación de los datos a formato largo

wue_largo <- wue_repeticiones %>%
  pivot_longer(
    cols = starts_with("wue_"),
    names_to = "metrica",
    values_to = "wue"
  )

print(wue_largo, n = 32)


# 7.2 Cálculo del promedio y desviación estándar
# entre las dos repeticiones experimentales

wue_resumen <- wue_largo %>%
  group_by(season, treatment, metrica) %>%
  summarise(
    n_repeticiones = n(),
    promedio = mean(wue),
    desviacion = sd(wue),
    .groups = "drop"
  )

print(wue_resumen, n = 16)


# 7.3 Validación de los resultados obtenidos
# previo a la construcción del gráfico.

# Cantidad de registros

print(nrow(wue_resumen))

# Dos repeticiones por temporada, tratamiento y métrica

print(all(wue_resumen$n_repeticiones == 2))

# Promedios finitos y positivos

print(all(is.finite(wue_resumen$promedio) &
            wue_resumen$promedio > 0))

# Desviaciones estándar finitas y no negativas

print(all(is.finite(wue_resumen$desviacion) &
            wue_resumen$desviacion >= 0))


# 8. Construcción del gráfico de WUE gravimétrica a los 28 DAT

# 8.1 Preparación de los datos para la visualización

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
      labels = c("1", "2")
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

print(wue_grafico, n = 16, width = Inf)


# 8.2 Construcción del gráfico de WUE gravimétrica
# Recordar activar librería
# library(ggh4x)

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
        breaks = seq(0, 80, 20),
        expand = expansion(mult = c(0, 0.05))
      ),
      scale_y_continuous(
        limits = c(0, 80),
        breaks = seq(0, 80, 20),
        expand = expansion(mult = c(0, 0.05))
      ),
      scale_y_continuous(
        limits = c(0, 4),
        breaks = seq(0, 4, 1),
        expand = expansion(mult = c(0, 0.05))
      ),
      scale_y_continuous(
        limits = c(0, 4),
        breaks = seq(0, 4, 1),
        expand = expansion(mult = c(0, 0.05))
      )
    )
  ) +
  scale_fill_manual(
    values = c(
      "1" = "#0072B2",
      "2" = "#E69F00"
    )
  ) +
  labs(
    x = NULL,
    y = "g/L",
    fill = "Tratamiento",
    caption = "Barras de error: desviación estándar entre repeticiones (n = 2)"
  ) +
  theme_bw() +
  theme(
    legend.position = "bottom",
    legend.title = element_text(size = 14),
    legend.text = element_text(size = 13),

    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),

    strip.text = element_text(size = 16, face = "bold"),

    axis.text.x = element_text(size = 16, color = "black"),
    axis.text.y = element_text(size = 16, color = "black"),
    axis.title.y = element_text(size = 16, face = "bold"),

    plot.caption = element_text(size = 15)
  )

print(grafico_wue)


# 9. Exportación del gráfico

# 9.1 Exportación en formato PNG

ggsave(
  filename = "plot/10-grafico-wue-gravimetrica.png",
  plot = grafico_wue,
  width = 12,
  height = 9,
  units = "in",
  dpi = 300
)

# 9.2 Exportación en formato PDF

ggsave(
  filename = "pdf/10-grafico-wue-gravimetrica.pdf",
  plot = grafico_wue,
  width = 12,
  height = 9,
  units = "in"
)


# 10. Comparación porcentual de la WUE entre tratamientos

# 10.1 Cálculo de las diferencias porcentuales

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

print(wue_comparacion, width = Inf)

#Conclusiones

# Independientemente de la métrica de biomasa utilizada,
# el tratamiento 2 presentó una mayor WUE gravimétrica
# en ambas temporadas.

# En invierno, el promedio de la WUE del tratamiento 2 fue entre
# un 37,4 y un 38,3 % superior a la del tratamiento 1.

# En verano, esta diferencia fue de entre un 46,3 y un 47,1 %.

# La mayor WUE gravimétrica se obtuvo en verano, tratamiento 2.



# 11. Crear fórmula WUE gravimétrica para el README

# 11.1 Crear la imagen

library(ggplot2)

formula_wue_grav <- ggplot() +
  annotate(
    "text",
    x = 0,
    y = 0,
    label = 'WUE[grav] == frac("Biomasa (g)", "Consumo hídrico (L)")',
    parse = TRUE,
    size = 7
  ) +
  theme_void()

formula_wue_grav

# 11.2 Guardar la imagen

ggsave(
  "images/10-formula-wue-grav.png",
  plot = formula_wue_grav,
  width = 5,
  height = 1.2,
  dpi = 300,
  bg = "transparent"
)
