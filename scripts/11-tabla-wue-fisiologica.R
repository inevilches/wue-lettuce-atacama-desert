
#11-tabla-wue-fisiologica.R
# Cálculo y comparación de la Eficiencia del Uso del Agua
# fisiológica a los 28 días después de trasplante,
# según temporada y tratamiento.

# 1. Cargar librerías


library(tidyverse)
library(readxl)

# 2. Ejecución de los scripts de validación

# 2.1 Validación de los datos de lechugas

source("scripts/07-validacion-lechugas.R")

# 2.2 Comprobación de las bases de datos disponibles:

#Son 1792
print(nrow(lechugas))

#Son 1778
print(nrow(lechugas_validadas))




# 11. Crear fórmula WUE fisiológica para el README

# 11.1.1 Crear la imagen WUE instantánea

library(ggplot2)

formula_wue_inst <- ggplot() +
  annotate(
    "text",
    x = 0,
    y = 0,
    label = 'WUE [inst]~"(µmol CO₂ mmol⁻¹ H₂O)"  ==  frac(A,E)',
    parse = TRUE,
    size = 7
  ) +
  theme_void()

formula_wue_inst

# 11.1.2 Crear la imagen WUE intrínseca

library(ggplot2)

formula_wue_intri <- ggplot() +
  annotate(
    "text",
    x = 0,
    y = 0,
    label = 'WUE [intr]~"(µmol CO₂ mmol⁻¹ H₂O)"  ==  frac(A,g[s])',
    parse = TRUE,
    size = 7
  ) +
  theme_void()

formula_wue_intri

# 11.2.1 guardar la imagen WUE instantánea

ggsave(
  "images/11-formula-wue-insta.png",
  plot = formula_wue_inst,
  width = 5,
  height = 1.2,
  dpi = 300,
  bg = "transparent"
)

# 11.2.1 guardar la imagen WUE intrínseca

ggsave(
  "images/12-formula-wue-intri.png",
  plot = formula_wue_intri,
  width = 5,
  height = 1.2,
  dpi = 300,
  bg = "transparent"
)
