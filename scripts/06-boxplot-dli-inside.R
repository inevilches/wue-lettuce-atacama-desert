
#06-boxplot-dli-inside.R
# Evaluación de la Integral Diaria de Luz (DLI) al interior del invernadero y
# comparación de su distribución entre temporadas y tratamientos
# mediante diagramas de caja.
# Usa validación de script 03-validacion-ambiental.R

# 1. Cargar librerías

library(tidyverse)
library(readxl)
library(lubridate)

# 2. Importación de datos

hobo_inside <- read_excel(
  "data/data-raw-hobo-inside.xlsx",
  sheet = "envir-inside"
)

glimpse(hobo_inside)

#view(hobo_inside)

# 3. Revisión de los datos de radiación

# 3.1 Estadística descriptiva

summary(hobo_inside$`radiation_hobo-in_umol-m2-s1`)

# El mínimo es 0,54, cuando esperábamos que fuera 0 durante las noches. Revisamos.

# 3.2 Revisión de la radiación nocturna (entre 00:00 y 04:59)

radiacion_nocturna <- hobo_inside %>%
  mutate(
    hora = hour(`time_hobo-in_hhmmss`)
  ) %>%
  filter(hora %in% 0:4)

summary(radiacion_nocturna$`radiation_hobo-in_umol-m2-s1`)

# Vemos que en la noche, en vez de 0 umol-m2-s1, hay un residuo de 1,2.

# 3.3 Corrección de los valores residuales de radiación.
# Para evitar la acumulación de estos valores residuales en el cálculo del DLI,
# los registros de radiación iguales o inferiores a 1,2 se reemplazan por cero.

radiacion_inside <- hobo_inside %>%
  mutate(
    radiacion_corregida = if_else(
      `radiation_hobo-in_umol-m2-s1` <= 1.2,
      0,
      `radiation_hobo-in_umol-m2-s1`
    )
  )

# validar la corrección

summary(radiacion_inside$radiacion_corregida)

# Comprobación de la radiación nocturna corregida (entre 00:00 y 04:59)

radiacion_inside %>%
  mutate(
    hora = hour(`time_hobo-in_hhmmss`)
  ) %>%
  filter(hora %in% 0:4) %>%
  summarise(
    minimo = min(radiacion_corregida),
    maximo = max(radiacion_corregida)
  )

#Ahora los valores nocturnos son 0 umol m-2 s-1.

# 4. Cálculo del DLI diario
# DLI (Daily Light Integral): cantidad de fotones fotosintéticamente activos por área por día.
# Usamos fórmula para sumar los valores de radiación diarios y transformamos a mol/m2/día.
# 600: segundos por intervalo de medición (10 minutos).
# 10^6: factor de conversión de umol a mol.

dli_inside <- radiacion_inside %>%
  mutate(
    fecha = as.Date(`date_hobo-in_iso`)
  ) %>%
  group_by(fecha) %>%
  summarise(
    dli = sum(radiacion_corregida * 600) / 10^6,
    n_registros = n(),
    .groups = "drop"
  )

dli_inside

# 5. Validación de los datos de DLI

# Cantidad de días
nrow(dli_inside)

# Cantidad de registros por día
count(dli_inside, n_registros)

# Estadística descriptiva del DLI
summary(dli_inside$dli)

# 6. Incorporación de temporada y tratamiento

dli_inside <- dli_inside %>%
  mutate(
    temporada = case_when(
      month(fecha) %in% 5:8 ~ "Invierno",
      month(fecha) %in% c(11, 12, 1, 2) ~ "Verano",
      TRUE ~ NA_character_
    ),
    tratamiento = case_when(
      month(fecha) %in% c(5, 6, 11, 12) ~ "1",
      month(fecha) %in% c(7, 8, 1, 2) ~ "2",
      TRUE ~ NA_character_
    )
  )

# 6.1 Selección de los períodos experimentales

dli_boxplot <- dli_inside %>%
  filter(
    !is.na(temporada),
    !is.na(tratamiento)
  )

# 7. Estadística descriptiva del DLI

dli_resumen <- dli_boxplot %>%
  group_by(temporada, tratamiento) %>%
  summarise(
    n_dias = n(),
    promedio = mean(dli),
    mediana = median(dli),
    desviacion = sd(dli),
    minimo = min(dli),
    q25 = quantile(dli, 0.25),
    q75 = quantile(dli, 0.75),
    maximo = max(dli),
    .groups = "drop"
  )

#view(dli_resumen)
# El máximo es 22,5, por lo que el eje lo dejaremos en 25.

# 8. Creación del boxplot de DLI diario

grafico_dli <- ggplot(
  dli_boxplot,
  aes(x = temporada, y = dli, fill = tratamiento)
) +
  geom_boxplot(
    width = 0.6,
    alpha = 0.4,
    outlier.shape = NA,
    position = position_dodge(width = 0.8)
  ) +
  geom_point(
    aes(color = tratamiento),
    position = position_jitterdodge(
      jitter.width = 0.15,
      dodge.width = 0.8,
      seed = 123
    ),
    alpha = 0.4,
    size = 1.5,
    show.legend = FALSE
  ) +
  stat_summary(
    fun = mean,
    geom = "point",
    shape = 18,
    size = 3,
    color = "black",
    position = position_dodge(width = 0.8),
    show.legend = FALSE
  ) +
  scale_fill_manual(
    values = c("1" = "#0072B2", "2" = "#E69F00")
  ) +
  scale_color_manual(
    values = c("1" = "#0072B2", "2" = "#E69F00")
  ) +
  scale_y_continuous(
    breaks = seq(0, 25, by = 5),
    limits = c(0, 25)
  ) +
  labs(
    x = NULL,
    y = expression(DLI~(mol~m^{-2}~día^{-1})),
    fill = "Tratamiento",
    caption = "Rombo negro: Promedio; Línea horizontal: mediana"
  ) +
  theme_bw() +
  theme(
    legend.position = "bottom",
    legend.title = element_text(size = 14),
    legend.text = element_text(size = 15),
    axis.title.y = element_text(size = 14, face = "bold"),
    axis.text.x = element_text(size = 14, face = "bold"),
    axis.text.y = element_text(size = 12),
    plot.caption = element_text(size = 12),
    panel.grid.minor = element_blank()
  )

grafico_dli

# 9. Guardado del gráfico

# Formato PNG

ggsave(
  "plot/06-boxplot-dli-inside.png",
  plot = grafico_dli,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300
)

# Formato PDF

ggsave(
  "pdf/06-boxplot-dli-inside.pdf",
  plot = grafico_dli,
  width = 8,
  height = 6,
  units = "in"
)

# 10. Cálculo de las diferencias porcentuales
# Se calcula la diferencia absoluta y porcentual del DLI
# promedio entre tratamientos para cada temporada,
# utilizando el tratamiento 1 como valor de referencia.

dli_diferencia_tratamientos <- dli_resumen %>%
  select(temporada, tratamiento, promedio) %>%
  pivot_wider(
    names_from = tratamiento,
    values_from = promedio,
    names_prefix = "T"
  ) %>%
  mutate(
    diferencia_dli = T2 - T1,
    diferencia_porcentual = (diferencia_dli / T1) * 100
  )

dli_diferencia_tratamientos


#Conclusiones

# T2 presenta menor DLI que T1 en invierno, pero mayor en verano.
# T2 es menor que T1 en invierno en un 19,9%,
# mientras que en verano es mayor en un 11,2%
