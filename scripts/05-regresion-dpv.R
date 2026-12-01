
#05-regresion-dpv.R
#Evaluación de la relación entre el DPV del interior y exterior del invernadero
# mediante regresiones lineales de los promedios horarios de DPV
#Usa validación de script 03-validacion-ambiental.R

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

# 3. Cálculo del DPV usando fórmula de DPV con datos de temperatura y humedad relativa.
# es: presión de vapor de saturación (kPa).
# ea: presión de vapor actual (kPa).
# dpv: déficit de presión de vapor (kPa).

# 3.1 dpv-outside

dpv_outside <- hobo_outside %>%
  mutate(
    es = 0.6108 * exp(
      (17.27 * `temperature_hobo-out_c`) /
        (`temperature_hobo-out_c` + 237.3)
    ),
    ea = es * (`hr_hobo-out_%` / 100),
    dpv = es - ea
  )

# Revisión estadística descriptiva del DPV exterior:

summary(dpv_outside$dpv)

# Comprobación de ausencia de valores negativos y NA

all(dpv_outside$dpv >= 0, na.rm = FALSE)

# 3.2 dpv-inside

dpv_inside <- hobo_inside %>%
  mutate(
    es = 0.6108 * exp(
      (17.27 * `temperature_hobo-in_c`) /
        (`temperature_hobo-in_c` + 237.3)
    ),
    ea = es * (`hr_hobo-in_%` / 100),
    dpv = es - ea
  )

# Revisión estadística descriptiva del DPV interior

summary(dpv_inside$dpv)

# Comprobación de ausencia de valores negativos y NA

all(dpv_inside$dpv >= 0, na.rm = FALSE)

# 4. Promedio DPV por fecha y hora

# 4.1 DPV promedio horario exterior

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

#view(dpv_outside_prom_fechahora)

# 4.2 DPV promedio horario interior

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

#view(dpv_inside_prom_fechahora)


# 4.3 validación de cantidad de datos a utilizar (promedios horarios):
# 304 × 24 = 7.296 registros de promedios horarios por ambiente.

nrow(dpv_outside_prom_fechahora)

nrow(dpv_inside_prom_fechahora)

# Cantidad de registros utilizados por promedio

count(dpv_outside_prom_fechahora, n_registros)

count(dpv_inside_prom_fechahora, n_registros)

# Comprobación de ausencia de NA

!anyNA(dpv_outside_prom_fechahora)

!anyNA(dpv_inside_prom_fechahora)

# Obtenemos que hay 7.296 registros que promediaron su valor horario con 6 datos,
# que es correcto.
# No hay NA.

# Los datos pueden ser utilizados para la comparación horaria del
# DPV interior y exterior del invernadero.

# 5. Unión de tablas de los promedios horarios de DPV exterior e interior
# Los registros deben coincidir 1 a 1 en su fecha y hora

dpv_comparativo <- dpv_outside_prom_fechahora %>%
  inner_join(
    dpv_inside_prom_fechahora,
    by = c("fecha", "hora"),
    relationship = "one-to-one",
    unmatched = "error"
  )

glimpse(dpv_comparativo)

#view(dpv_comparativo)

# 5.2 Validación de la tabla comparativa

# Cantidad de registros obtenidos

nrow(dpv_comparativo)

# Comprobación de ausencia de NA

!anyNA(dpv_comparativo)

# Comprobación de ausencia de combinaciones duplicadas
# de fecha y hora

!anyDuplicated(dpv_comparativo[c("fecha", "hora")])

# Coinciden los 7.296 registros, no hay NA ni duplicados.

# Cada registro contiene el DPV promedio horario del interior
# y exterior del invernadero para una misma fecha y hora.

# Los datos pueden ser utilizados para el análisis de regresión.

# 6. Incorporación de temporada y tratamiento

# 6.1 Asignación de temporada y tratamiento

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

#view(dpv_comparativo)

# 6.2 Validación de temporada y tratamiento
# Vemos la cantidad de datos para ver si lo que aparece al momento de hacer la
# tabla de la regresión coincide.

count(dpv_comparativo, temporada, tratamiento)

# Podemos sumar los registros con tratamiento y temporada:

#sum(1464, 1488, 1464, 1416)

# Obtenemos 1.464 registros sin temporada ni tratamiento:
# Septiembre: 30 días × 24 horas = 720 registros.
# Octubre: 31 días × 24 horas = 744 registros.
# Suma: 1.464 registros horarios.

#Suma total: 1464, 1488, 1464, 1416, 1.464 = 7.296 registros.

# 6.3 Filtrado de registros para el análisis de regresión
# Se excluyen los registros correspondientes a septiembre
# y octubre, que no poseen temporada ni tratamiento asignado.

dpv_regresion <- dpv_comparativo %>%
  filter(
    !is.na(temporada),
    !is.na(tratamiento)
  )

glimpse(dpv_regresion)

#view(dpv_regresion)

# 7. Regresión lineal del DPV exterior e interior

# 7.1 Agrupación y anidación de los datos

dpv_anidado <- dpv_regresion %>%
  group_by(temporada, tratamiento) %>%
  nest()

dpv_anidado

glimpse(dpv_anidado)

#view(dpv_anidado$data[[1]])

# 7.2 Creación de la función de regresión lineal
# Variable independiente (x): DPV promedio horario exterior.
# Variable dependiente (y): DPV promedio horario interior.

lm_dpv <- function(datos) {
  lm(dpv_inside_prom ~ dpv_outside_prom, data = datos)
}

# 7.3 Aplicación del modelo de regresión lineal
# a cada combinación de temporada y tratamiento

dpv_anidado <- dpv_anidado %>%
  mutate(
    modelo = map(data, lm_dpv)
  )

dpv_anidado

glimpse(dpv_anidado)

# 7.4 Extracción de los coeficientes de las regresiones
# Se utiliza tidy() para extraer los coeficientes
# y sus respectivos indicadores estadísticos.

dpv_anidado <- dpv_anidado %>%
  mutate(
    coeficientes = map(modelo, tidy)
  )

dpv_anidado

glimpse(dpv_anidado)

# 7.5 Extracción de los indicadores de ajuste
# Se utiliza glance() para obtener los indicadores
# de ajuste de cada modelo de regresión lineal.

dpv_anidado <- dpv_anidado %>%
  mutate(
    ajuste = map(modelo, glance)
  )

dpv_anidado

glimpse(dpv_anidado)

# 7.6 Creación de las etiquetas de las regresiones

# 7.6.1 Extracción del intercepto, pendiente y R²

dpv_etiquetas <- dpv_anidado %>%
  ungroup() %>%
  mutate(
    intercepto = map_dbl(coeficientes, ~ .x$estimate[1]),
    pendiente = map_dbl(coeficientes, ~ .x$estimate[2]),
    r2 = map_dbl(ajuste, ~ .x$r.squared)
  ) %>%
  select(temporada, tratamiento, intercepto, pendiente, r2)

dpv_etiquetas

#view(dpv_etiquetas)

# 7.6.2 Creación de etiquetas con glue()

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

#view(dpv_etiquetas)

# 8. Creación del gráfico de regresiones

# 8.1 Determinación de los límites de los ejes

max(dpv_regresion$dpv_outside_prom)

max(dpv_regresion$dpv_inside_prom)

# Se establece un límite máximo común para ambos ejes,
# redondeando hacia arriba al primer decimal.

limite_dpv <- ceiling(
  max(
    dpv_regresion$dpv_outside_prom,
    dpv_regresion$dpv_inside_prom
  ) * 10
) / 10

# 8.2 Definición de la posición de las etiquetas

dpv_etiquetas <- dpv_etiquetas %>%
  mutate(
    posicion_x = 0.2,
    posicion_y = ifelse(
      tratamiento == "1",
      limite_dpv - 0.3,
      limite_dpv - 1.1
    )
  )

# 8.3 Creación del gráfico
# DPV exterior en el eje X y DPV interior en el eje Y.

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
    size = 5.5,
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
    legend.title = element_text(size = 13),
    legend.text = element_text(size = 15),
    axis.title = element_text(size = 13, face = "bold"),
    axis.text = element_text(size = 12),
    strip.text = element_text(size = 13, face = "bold"),
    panel.grid.minor = element_blank()
  )

grafico_dpv_regresion

# 9. Guardado del gráfico

# Guardado en formato PNG

ggsave(
  filename = "plot/05-regresion-dpv.png",
  plot = grafico_dpv_regresion,
  width = 12,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Guardado en formato PDF

ggsave(
  filename = "pdf/05-regresion-dpv.pdf",
  plot = grafico_dpv_regresion,
  width = 12,
  height = 7,
  units = "in",
  bg = "white"
)

# 10. Cálculo de las diferencias porcentuales de DPV
# Se calcula la diferencia porcentual del DPV promedio
# interior respecto al exterior para cada combinación
# de temporada y tratamiento.

dpv_diferencias <- dpv_regresion %>%
  group_by(temporada, tratamiento) %>%
  summarise(
    dpv_exterior = mean(dpv_outside_prom),
    dpv_interior = mean(dpv_inside_prom),
    .groups = "drop"
  ) %>%
  mutate(
    diferencia_dpv = dpv_interior - dpv_exterior,
    diferencia_porcentual =
      (diferencia_dpv / dpv_exterior) * 100
  )

dpv_diferencias

#Conclusiones

# R² sugiere alta relación entre DPV interior y exterior.
# T2 parece ser menos sensible a DPV exterior.
# El DPV promedio interior fue mayor que el exterior en todos los casos
# de temporada y tratamiento (no necesariamente en cada hora).
# En invierno y en verano, el T1 tuvo mayor DPV promedio que el T2.


