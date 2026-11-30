
#03-heatmap-dpv-comparativo.R

# 1. Instalar paquete para mapa de calor y cargar librerías

#install.packages("legendry")

library(tidyverse)
library(readxl)
library(lubridate)
library(legendry)

# 2. Importar datos outside e inside
# Los datos ambientales fueron previamente validados
# en el script 03-validacion-ambiental.R.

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
# calculamos DPV para cada registro y lo incorporamos a una tabla.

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

summary(dpv_outside$dpv)

#View(dpv_outside)

# No hay NA y todos los valores son mayores a 0:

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

summary(dpv_inside$dpv)

#view(dpv_inside)

# No hay NA y todos los valores son mayores a 0:

all(dpv_inside$dpv >= 0, na.rm = FALSE)

# 4. Promedio DPV por mes y hora
# Promediamos las mediciones horarias para cada día.

# 4.1 dpv-outside

dpv_outside_prom_meshora <- dpv_outside %>%
  mutate(
    mes = floor_date(`date_hobo-out_iso`, unit = "month"),
    hora = hour(`time_hobo-out_hhmmss`)
  ) %>%
  group_by(mes, hora) %>%
  summarise(
    dpv_prom = mean(dpv),
    .groups = "drop"
  )

glimpse(dpv_outside_prom_meshora)
#view(dpv_outside_prom_meshora)

# 4.2 dpv-inside

dpv_inside_prom_meshora <- dpv_inside %>%
  mutate(
    mes = floor_date(`date_hobo-in_iso`, unit = "month"),
    hora = hour(`time_hobo-in_hhmmss`)
  ) %>%
  group_by(mes, hora) %>%
  summarise(
    dpv_prom = mean(dpv),
    .groups = "drop"
  )

glimpse(dpv_inside_prom_meshora)
#View(dpv_inside_prom_meshora)

# 5. Construcción del mapa de calor comparativo

# 5.1 Unión de los datos de DPV interior y exterior en una sola tabla.

dpv_comparativo <- bind_rows(
  dpv_outside_prom_meshora %>%
    mutate(ambiente = "exterior"),

  dpv_inside_prom_meshora %>%
    mutate(ambiente = "interior")
)

glimpse(dpv_comparativo)

#view(dpv_comparativo)

# 5.2 Orden de los ambientes para la visualización del heatmap.

dpv_comparativo <- dpv_comparativo %>%
  mutate(
    ambiente = factor(
      ambiente,
      levels = c("exterior", "interior")
    )
  )

# Comprobamos número de registros luego de la unión de las tablas:
# 10 meses x 24 horas x 2 ambientes = 240 registros por ambiente.
# 240 es la cantidad de celdas en el heatmap.

count(dpv_comparativo, ambiente)

# Comprobamos los límites para crear la escala y la leyenda del heatmap.

range(dpv_comparativo$dpv_prom)

# 5.3 Construcción del mapa de calor comparativo

# Tratamientos

tratamientos <- tibble(
  ambiente = "exterior",
  inicio = c(0.6, 2.6, 6.6, 8.6),
  fin = c(2.4, 4.4, 8.4, 10.4),
  centro = c(1.5, 3.5, 7.5, 9.5),
  tratamiento = c("T1", "T2", "T1", "T2"),
  color = c("#0072B2", "#E69F00",
            "#0072B2", "#E69F00")
)

# Temporadas

temporadas <- tibble(
  ambiente = "exterior",
  centro = c(2.5, 8.5),
  temporada = c("Invierno", "Verano")
)

# 5.4. Construcción del mapa de calor comparativo

heatmap_dpv_comparativo <- ggplot(
  dpv_comparativo,
  aes(
    x = factor(mes),
    y = hora,
    fill = dpv_prom
  )
) +

  geom_tile() +

  # Líneas de los tratamientos
  geom_segment(
    data = tratamientos,
    aes(
      x = inicio,
      xend = fin,
      y = 24.2,
      yend = 24.2,
      colour = color
    ),
    inherit.aes = FALSE,
    linewidth = 1
  ) +

  # Etiquetas de los tratamientos
  geom_text(
    data = tratamientos,
    aes(
      x = centro,
      y = 25.8,
      label = tratamiento,
      colour = color
    ),
    inherit.aes = FALSE,
    size = 3
  ) +

  # Etiquetas de las temporadas
  geom_text(
    data = temporadas,
    aes(
      x = centro,
      y = 28,
      label = temporada
    ),
    inherit.aes = FALSE,
    fontface = "bold",
    size = 3
  ) +

  # Colores de los tratamientos
  scale_colour_identity() +

  # Separación de los ambientes
  facet_wrap(
    ~ ambiente,
    ncol = 1,
    scales = "free_y",
    space = "free_y",
    labeller = as_labeller(
      c(
        exterior = "Exterior",
        interior = "Interior"
      )
    )
  ) +

  # Escala de colores del DPV
  scale_fill_viridis_c(
    option = "plasma",
    limits = c(0, 5),
    breaks = seq(0, 5, 0.5)
  ) +

  # Formato del eje Y
  scale_y_continuous(
    breaks = seq(0, 23, 3),
    labels = function(x) sprintf("%02d:00", x),
    expand = expansion(add = c(0, 1.5))
  ) +

  # Formato del eje X
  scale_x_discrete(
    labels = c(
      "May\n2026", "Jun\n2026", "Jul\n2026",
      "Ago\n2026", "Sep\n2026", "Oct\n2026",
      "Nov\n2026", "Dic\n2026", "Ene\n2027",
      "Feb\n2027"
    ),
    guide = legendry::guide_axis_nested(),
    expand = c(0, 0)
  ) +

  # Títulos y etiquetas
  labs(
    title = "Déficit de Presión de Vapor - Alto Patache",
    subtitle = "Exterior v/s Interior invernadero",
    x = NULL,
    y = NULL,
    fill = "DPV (kPa)"
  ) +

  # Estética del gráfico
  theme_minimal() +
  theme(
    panel.grid = element_blank(),
    strip.text = element_text(
      face = "bold",
      size = 10
    ),
    panel.spacing = unit(0.4, "cm"),
    legend.key.height = unit(0.7, "cm")
  )

heatmap_dpv_comparativo

# 6. Exportación del gráfico comparativo

# Guardar en formato PNG

ggsave(
  filename = "plot/04-heatmap-dpv-comparativo.png",
  plot = heatmap_dpv_comparativo,
  width = 10,
  height = 9,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Guardar en formato PDF

ggsave(
  filename = "pdf/04-heatmap-dpv-comparativo.pdf",
  plot = heatmap_dpv_comparativo,
  width = 10,
  height = 9,
  units = "in",
  bg = "white"
)

# 7. Cálculo de diferencias porcentuales DPV

# 7.1 DPV promedio mensual por ambiente

dpv_mensual <- dpv_comparativo %>%
  group_by(mes, ambiente) %>%
  summarise(
    dpv_prom_mensual = mean(dpv_prom),
    .groups = "drop"
  )

View(dpv_mensual)

# 7.2 Diferencias porcentuales de DPV por mes

dpv_diferencias <- dpv_mensual %>%
  pivot_wider(
    names_from = ambiente,
    values_from = dpv_prom_mensual
  ) %>%
  mutate(
    diferencia_kpa = interior - exterior,
    diferencia_porcentual =
      ((interior - exterior) / exterior) * 100
  )

View(dpv_diferencias)

# Conclusiones:

#En todos los meses el DPV promedio mensual fue mayor
#al interior del invernadero respecto al exterior.
#La mayor diferencia % es en diciembre (54.7%)
#La menor diferencia % es en julio (12.6%)

# 8. Creación de figuras intermedias vacías.
# Para mantener el orden numérico de la carpeta /plot y /pdf con el script,
# se crea un documento con la numeración del script anterior a este que no
# tiene figura en esas carpetas.

file.create("plot/03-sin-figura.txt")
file.create("pdf/03-sin-figura.txt")
