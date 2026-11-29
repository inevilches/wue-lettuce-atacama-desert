
#04-regresion-dpv.R

# 1. Cargar librerías

library(tidyverse)
library(readxl)
library(lubridate)
library(broom)
library(glue)

# 2. Importar datos outside e inside

# 2.1 hobo-outside

hobo_outside <- read_excel(
  "data/data-raw-hobo-outside.xlsx",
  sheet = "envir-outside"
)

# 2.2 hobo-inside

hobo_inside <- read_excel(
  "data/data-raw-hobo-inside.xlsx",
  sheet = "envir-inside"
)

#Para DPV exterior del invernadero

# 3.Diccionarios

# 3.1 hobo-outside

diccionario_outside <- tribble(
  ~variable, ~tipo, ~valores_admitidos, ~admite_na,

  "id",
  "entero", "1-43776, sin duplicados", FALSE,

  "date_hobo-out_iso",
  "fecha", "2026-05-01 a 2027-02-28", FALSE,

  "time_hobo-out_hhmmss",
  "hora", "00:00:00 a 23:50:00, cada 10 minutos", FALSE,

  "radiation_hobo-out_umol-m2-s1",
  "numérica", "0-2200", FALSE,

  "temperature_hobo-out_c",
  "numérica", "0-50", FALSE,

  "hr_hobo-out_%",
  "numérica", "1-100", FALSE
)

#diccionario_outside

#view (diccionario_outside)

# 3.2 hobo-inside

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

#diccionario_inside

#view (diccionario_inside)

# 4.Validación de los datos

# 4.1 hobo-outside
# Revisar estructura de datos

glimpse(hobo_outside)

# función de validación

validar_hobo_outside <- function(datos) {

  #Para fecha y hora solo verificamos que no haya datos faltantes

  # Fechas sin NA
  fechas_ok <- !anyNA(datos$`date_hobo-out_iso`)

  # Horas sin NA
  time_ok <- !anyNA(datos$`time_hobo-out_hhmmss`)

  #Para radiación, temperatura y humedad relativa, validamos los registros del sensor

  # Radiación: entre 0 y 2200
  radiacion_ok <- all(
    datos$`radiation_hobo-out_umol-m2-s1` >= 0 &
      datos$`radiation_hobo-out_umol-m2-s1` <= 2200,
    na.rm = FALSE
  )

  # Temperatura: entre 0 y 50
  temperatura_ok <- all(
    datos$`temperature_hobo-out_c` >= 0 &
      datos$`temperature_hobo-out_c` <= 50,
    na.rm = FALSE
  )

  # Humedad relativa: entre 1 y 100
  hr_ok <- all(
    datos$`hr_hobo-out_%` >= 1 &
      datos$`hr_hobo-out_%` <= 100,
    na.rm = FALSE
  )

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Fechas sin NA", marca(fechas_ok), "\n")
  cat("Horas sin NA", marca(time_ok), "\n")
  cat("Radiación 0-2200", marca(radiacion_ok), "\n")
  cat("Temperatura 0-50", marca(temperatura_ok), "\n")
  cat("Humedad relativa 1-100", marca(hr_ok), "\n")

}

validar_hobo_outside(hobo_outside)

# Todo OK, dentro de los valores del diccionario

# 4.2 hobo-inside
# Revisar estructura de datos

#glimpse(hobo_inside)

# función de validación

validar_hobo_inside <- function(datos) {

  #Para fecha y hora solo verificamos que no haya saltos en la información

  # Fechas sin NA
  fechas_ok <- !anyNA(datos$`date_hobo-in_iso`)

  # Horas sin NA
  time_ok <- !anyNA(datos$`time_hobo-in_hhmmss`)

  #Para radiación, temperatura y humedad relativa, validamos los registros del sensor

  # Radiación: entre 0 y 2200
  radiacion_ok <- all(
    datos$`radiation_hobo-in_umol-m2-s1` >= 0 &
      datos$`radiation_hobo-in_umol-m2-s1` <= 2200,
    na.rm = FALSE
  )

  # Temperatura: entre 0 y 50
  temperatura_ok <- all(
    datos$`temperature_hobo-in_c` >= 0 &
      datos$`temperature_hobo-in_c` <= 50,
    na.rm = FALSE
  )

  # Humedad relativa: entre 1 y 100
  hr_ok <- all(
    datos$`hr_hobo-in_%` >= 1 &
      datos$`hr_hobo-in_%` <= 100,
    na.rm = FALSE
  )

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Fechas sin NA", marca(fechas_ok), "\n")
  cat("Horas sin NA", marca(time_ok), "\n")
  cat("Radiación 0-2200", marca(radiacion_ok), "\n")
  cat("Temperatura 0-50", marca(temperatura_ok), "\n")
  cat("Humedad relativa 1-100", marca(hr_ok), "\n")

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


# Validación hobo-outside

validar_registros(
  hobo_outside$`date_hobo-out_iso`,
  hobo_outside$`time_hobo-out_hhmmss`
)

# Validación hobo-inside

validar_registros(
  hobo_inside$`date_hobo-in_iso`,
  hobo_inside$`time_hobo-in_hhmmss`
)

# 5. Cálculo del DPV usando fórmula de DPV con datos de temperatura y humedad relativa

# 5.1 dpv-outside

dpv_outside <- hobo_outside %>%
  mutate(
    es = 0.6108 * exp(
      (17.27 * `temperature_hobo-out_c`) /
        (`temperature_hobo-out_c` + 237.3)
    ),
    ea = es * (`hr_hobo-out_%` / 100),
    dpv = es - ea
  )

summary(dpv_outside$dpv)

all(dpv_outside$dpv >= 0, na.rm = FALSE)

# 5.2 dpv-inside

dpv_inside <- hobo_inside %>%
  mutate(
    es = 0.6108 * exp(
      (17.27 * `temperature_hobo-in_c`) /
        (`temperature_hobo-in_c` + 237.3)
    ),
    ea = es * (`hr_hobo-in_%` / 100),
    dpv = es - ea
  )

summary(dpv_inside$dpv)

all(dpv_inside$dpv >= 0, na.rm = FALSE)

# 6. Promedio DPV por fecha y hora

# 6.1 dpv-outside

dpv_outside_prom_fechahora <- dpv_outside %>%
  mutate(
    fecha = as.Date(`date_hobo-out_iso`),
    hora = hour(`time_hobo-out_hhmmss`)
  ) %>%
  group_by(fecha, hora) %>%
  summarise(
    dpv_outside_prom = mean(dpv),
    n_registros = n(),
    .groups = "drop"
  )

glimpse(dpv_outside_prom_fechahora)

view(dpv_outside_prom_fechahora)

# 6.2 dpv-inside

dpv_inside_prom_fechahora <- dpv_inside %>%
  mutate(
    fecha = as.Date(`date_hobo-in_iso`),
    hora = hour(`time_hobo-in_hhmmss`)
  ) %>%
  group_by(fecha, hora) %>%
  summarise(
    dpv_inside_prom = mean(dpv),
    n_registros = n(),
    .groups = "drop"
  )

glimpse(dpv_inside_prom_fechahora)

view(dpv_inside_prom_fechahora)


# 6.3 validación de cantidad de datos a utilizar (promedios horarios):
# 304 × 24 = 7.296 promedios horarios por ambiente.

nrow(dpv_outside_prom_fechahora)

nrow(dpv_inside_prom_fechahora)

# Cantidad de registros utilizados por promedio

count(dpv_outside_prom_fechahora, n_registros)

count(dpv_inside_prom_fechahora, n_registros)

# Obtenemos que hay 7.296 registros que promediaron su valor horario con 12 datos, que es correcto.


# 7. Unión de los promedios horarios de DPV exterior e interior
# Los registros deben coincidir 1 a 1 en su fecha y hora

dpv_comparativo <- dpv_outside_prom_fechahora %>%
  inner_join(
    dpv_inside_prom_fechahora,
    by = c("fecha", "hora"),
    relationship = "one-to-one",
    unmatched = "error"
  )

glimpse(dpv_comparativo)

view(dpv_comparativo)

nrow(dpv_comparativo)

# 8. Incorporación de temporada y tratamiento

# 8.1 Asignación de temporada y tratamiento

dpv_comparativo <- dpv_comparativo %>%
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

glimpse(dpv_comparativo)

view(dpv_comparativo)

# 8.2 Validación de temporada y tratamiento
# Vemos la cantidad de datos para ver si lo que aparece al momento de hacer la
# tabla de la regresión coincide.

count(dpv_comparativo, temporada, tratamiento)

# 8.3 Selección de períodos experimentales

dpv_regresion <- dpv_comparativo %>%
  filter(
    !is.na(temporada),
    !is.na(tratamiento)
  )

glimpse(dpv_regresion)

nrow(dpv_regresion)

count(dpv_regresion, temporada, tratamiento)

# 9. Regresión lineal del DPV exterior e interior

# 9.1 Agrupación y anidación de los datos

dpv_anidado <- dpv_regresion %>%
  group_by(temporada, tratamiento) %>%
  nest()

dpv_anidado

glimpse(dpv_anidado)

view(dpv_anidado$data[[1]])

# 9.2 Creación de la función de regresión lineal

lm_dpv <- function(datos) {
  lm(dpv_inside_prom ~ dpv_outside_prom, data = datos)
}

# 9.3 Aplicación del modelo de regresión lineal
# a cada combinación de temporada y tratamiento

dpv_anidado <- dpv_anidado %>%
  mutate(
    modelo = map(data, lm_dpv)
  )

dpv_anidado

glimpse(dpv_anidado)

# 9.4 Extracción de los coeficientes de las regresiones

dpv_anidado <- dpv_anidado %>%
  mutate(
    coeficientes = map(modelo, tidy)
  )

dpv_anidado

glimpse(dpv_anidado)

# 9.5 Extracción de los indicadores de ajuste

dpv_anidado <- dpv_anidado %>%
  mutate(
    ajuste = map(modelo, glance)
  )

dpv_anidado

glimpse(dpv_anidado)

# 9.6 Creación de las etiquetas de las regresiones

# 9.6.1 Extracción del intercepto, pendiente y R²

dpv_etiquetas <- dpv_anidado %>%
  ungroup() %>%
  mutate(
    intercepto = map_dbl(coeficientes, ~ .x$estimate[1]),
    pendiente = map_dbl(coeficientes, ~ .x$estimate[2]),
    r2 = map_dbl(ajuste, ~ .x$r.squared)
  ) %>%
  select(temporada, tratamiento, intercepto, pendiente, r2)

dpv_etiquetas

view(dpv_etiquetas)

# 9.6.2 Creación de etiquetas con glue()

dpv_etiquetas <- dpv_etiquetas %>%
  mutate(
    etiqueta = glue(
      "y = {sprintf('%.3f', pendiente)}x ",
      "{ifelse(intercepto < 0, '-', '+')} ",
      "{sprintf('%.3f', abs(intercepto))}\n",
      "R² = {sprintf('%.3f', r2)}"
    )
  )

dpv_etiquetas

view(dpv_etiquetas)

# 10. Creación del gráfico de regresiones

# 10.1 Determinación de los límites de los ejes

max(dpv_regresion$dpv_outside_prom)

max(dpv_regresion$dpv_inside_prom)

limite_dpv <- ceiling(
  max(
    dpv_regresion$dpv_outside_prom,
    dpv_regresion$dpv_inside_prom
  ) * 10
) / 10

# 10.2 Definición de la posición de las etiquetas

dpv_etiquetas <- dpv_etiquetas %>%
  mutate(
    posicion_x = 0.2,
    posicion_y = ifelse(
      tratamiento == "1",
      limite_dpv - 0.3,
      limite_dpv - 1.1
    )
  )

# 10.3 Creación del gráfico

grafico_dpv_regresion <- ggplot(
  dpv_regresion,
  aes(
    x = dpv_outside_prom,
    y = dpv_inside_prom,
    color = tratamiento
  )
) +
  geom_point(
    alpha = 0.25,
    size = 0.8
  ) +
  geom_abline(
    intercept = 0,
    slope = 1,
    linetype = "dashed",
    color = "grey40",
    linewidth = 0.6
  ) +
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    linewidth = 1
  ) +
  geom_text(
    data = dpv_etiquetas,
    aes(
      x = posicion_x,
      y = posicion_y,
      label = etiqueta,
      color = tratamiento
    ),
    inherit.aes = FALSE,
    hjust = 0,
    size = 3.5,
    show.legend = FALSE
  ) +
  facet_wrap(
    ~ temporada,
    nrow = 1
  ) +
  scale_color_manual(
    values = c(
      "1" = "#0072B2",
      "2" = "#E69F00"
    )
  ) +
  scale_x_continuous(
    breaks = seq(0, limite_dpv, by = 0.5),
    labels = function(x) sprintf("%.1f", x)
  ) +
  scale_y_continuous(
    breaks = seq(0, limite_dpv, by = 0.5),
    labels = function(x) sprintf("%.1f", x)
  ) +
  coord_equal(
    xlim = c(0, limite_dpv),
    ylim = c(0, limite_dpv),
    expand = FALSE
  ) +
  labs(
    x = "DPV exterior (kPa)",
    y = "DPV interior (kPa)",
    color = "Tratamiento"
  ) +
  theme_bw() +
  theme(
    legend.position = "bottom",
    strip.text = element_text(face = "bold"),
    panel.grid.minor = element_blank()
  )

grafico_dpv_regresion

# 11. Guardado del gráfico

# 11.1 Guardado en formato PNG

ggsave(
  filename = "plot/04-regresion-dpv.png",
  plot = grafico_dpv_regresion,
  width = 12,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)

# 11.2 Guardado en formato PDF

ggsave(
  filename = "pdf/04-regresion-dpv.pdf",
  plot = grafico_dpv_regresion,
  width = 12,
  height = 7,
  units = "in",
  bg = "white"
)
