
#05-boxplot-dli-inside.R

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

# 3.Diccionarios

# 3.1 hobo-inside

diccionario_inside <- tribble(
  ~variable, ~tipo, ~valores_admitidos, ~admite_na,

  "id",
  "entero", "1-43776, sin duplicados", FALSE,

  "date_hobo-in_iso",
  "fecha", "2026-05-01 a 2027-02-28", FALSE,

  "time_hobo-in_hhmmss",
  "hora", "00:00:00 a 23:50:00, cada 10 minutos", FALSE,

  "radiation_hobo-in_umol-m2-s1",
  "numérica", "0-2200", FALSE,

  "temperature_hobo-in_c",
  "numérica", "0-50", FALSE,

  "hr_hobo-in_%",
  "numérica", "1-100", FALSE
)

diccionario_inside

#view (diccionario_inside)

# 4.Validación de los datos

# 4.1 hobo-inside
# Revisar estructura de datos

#glimpse(hobo_inside)

# función de validación

validar_hobo_inside <- function(datos) {

  #Para fecha y hora solo verificamos que no haya valores NA

  # Fechas sin NA
  fechas_ok <- !anyNA(datos$`date_hobo-in_iso`)

  # Horas sin NA
  time_ok <- !anyNA(datos$`time_hobo-in_hhmmss`)

  #Para radiación, validamos los registros del sensor

  # Radiación: entre 0 y 2200
  radiacion_ok <- all(
    datos$`radiation_hobo-in_umol-m2-s1` >= 0 &
      datos$`radiation_hobo-in_umol-m2-s1` <= 2200,
    na.rm = FALSE
  )

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Fechas sin NA", marca(fechas_ok), "\n")
  cat("Horas sin NA", marca(time_ok), "\n")
  cat("Radiación 0-2200", marca(radiacion_ok), "\n")

}

validar_hobo_inside (hobo_inside)

# Todo OK, dentro de los valores del diccionario

# 4.3 Validación de cantidad de registros y duplicados

#Del 1 de may 26 hasta 28 de feb 27, mediciones cada 10 minutos:
# 304 días x 6 registros/hora x 24 horas = 43.776 registros

validar_registros <- function(fecha, hora) {

  fecha_hora <- paste(
    as.Date(fecha),
    format(hora, "%H:%M:%S")
  )

  cantidad_ok <- length(fecha_hora) == 43776

  #que no hayan registros duplicados, ni de fecha ni de hora:
  duplicados_ok <- !anyDuplicated(fecha_hora)

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Cantidad de registros:", marca(cantidad_ok), "\n")
  cat("Sin duplicados:", marca(duplicados_ok), "\n")
}


# Validación hobo-inside

validar_registros(
  hobo_inside$`date_hobo-in_iso`,
  hobo_inside$`time_hobo-in_hhmmss`
)

# 5. Revisión de los datos de radiación

# 5.1 Estadística descriptiva

summary(hobo_inside$`radiation_hobo-in_umol-m2-s1`)

# 5.2 Revisión de la radiación nocturna

radiacion_nocturna <- hobo_inside %>%
  mutate(
    hora = hour(`time_hobo-in_hhmmss`)
  ) %>%
  filter(hora %in% 0:4)

summary(radiacion_nocturna$`radiation_hobo-in_umol-m2-s1`)

# Vemos que en la noche, en vez de 0 umol-m2-s1, hay un residuo de 1,2.

# 5.3 Corrección de los valores residuales de radiación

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

radiacion_inside %>%
  mutate(
    hora = hour(`time_hobo-in_hhmmss`)
  ) %>%
  filter(hora %in% 0:4) %>%
  summarise(
    minimo = min(radiacion_corregida),
    maximo = max(radiacion_corregida)
  )

# 6. Cálculo del DLI diario
# DLI ) Daily Light Integral, cantidad de fotones fotosintéticamente activos por área por día.
# Usamos fórmula para sumar los valores de radiación diarios y transformamos a mol/m2/día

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

# 7. Validación de los datos de DLI

# Cantidad de días
nrow(dli_inside)

# Cantidad de registros por día
count(dli_inside, n_registros)

# Estadística descriptiva del DLI
summary(dli_inside$dli)

# 8. Incorporación de temporada y tratamiento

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

# 8.1 Selección de los períodos experimentales

dli_boxplot <- dli_inside %>%
  filter(
    !is.na(temporada),
    !is.na(tratamiento)
  )

# 9. Estadística descriptiva del DLI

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

view(dli_resumen)

# 10. Creación del boxplot de DLI diario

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
    panel.grid.minor = element_blank()
  )

grafico_dli

# 11. Guardado del gráfico

# Formato PNG

ggsave(
  "plot/05-boxplot-dli-inside.png",
  plot = grafico_dli,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300
)

# Formato PDF

ggsave(
  "pdf/05-boxplot-dli-inside.pdf",
  plot = grafico_dli,
  width = 8,
  height = 6,
  units = "in"
)
