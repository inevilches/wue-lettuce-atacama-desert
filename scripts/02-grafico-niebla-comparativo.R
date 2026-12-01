
#02-grafico-niebla-comparativo.R
# Creación gráfico de barras comparativo de la captación
# promedio de agua niebla al día en las localidades del
# estudio del Fondecyt 13220028.
# Datos obtenidos de Albornoz et al. (2023).

# 1. Cargar librerías

library(readxl)
library(tidyverse)

# 2. Importar datos

niebla <- read_excel(
  "data/data-literature-fog.xlsx"
)
# Revisamos contenido de la planilla

#View(niebla)

# Meses están en inglés. Debemos transformarlos.

# 3. Renombrar columnas y ordenar meses.

# 3.1 Renombrar columnas

names(niebla) <- c(
  "mes",
  "alto_patache",
  "error_alto_patache",
  "falda_verde",
  "error_falda_verde"
)

# 3.2 Ordenar meses y traducirlos a español.

niebla$mes <- factor(
  niebla$mes,
  levels = c(
    "January", "February", "March", "April",
    "May", "June", "July", "August",
    "September", "October", "November", "December"
  ),
  labels = c(
    "Enero", "Febrero", "Marzo", "Abril",
    "Mayo", "Junio", "Julio", "Agosto",
    "Septiembre", "Octubre", "Noviembre", "Diciembre"
  )
)

# Comprobación de ausencia de NA en la variable mes luego de la transformación.

!anyNA(niebla$mes)

# No hay NA.

# 4. Transformación tabla niebla de formato ancho a formato largo.

niebla_largo <- bind_rows(
  niebla %>%
    transmute(
      mes,
      localidad = "Alto Patache",
      promedio = alto_patache,
      error = error_alto_patache
    ),

  niebla %>%
    transmute(
      mes,
      localidad = "Falda Verde",
      promedio = falda_verde,
      error = error_falda_verde
    )
)

#View(niebla_largo)

# 5. Construcción gráfico de barras comparativo.


grafico_niebla_comparativo <- ggplot(
  niebla_largo,
  aes(x = mes, y = promedio, fill = localidad)
) +
  geom_col(
    position = position_dodge(width = 0.8),
    color = "black",
    width = 0.7
  ) +
  geom_errorbar(
    aes(
      ymin = pmax(0, promedio - error),
      ymax = promedio + error
    ),
    position = position_dodge(width = 0.8),
    width = 0.2
  ) +
  scale_fill_manual(
    values = c(
      "Alto Patache" = "#56B4E9",
      "Falda Verde" = "#F0F921"
    )
  ) +
  scale_y_continuous(
    breaks = seq(0, 10, 2),
    expand = expansion(mult = c(0, 0.05))
  ) +
  labs(
    title = NULL,
    x = NULL,
    y = expression("Captación promedio (L " * m^{-2} * " " * day^{-1} * ")"),
    fill = "Localidad"
  ) +
  theme_classic() +
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1,
      size = 14
    ),
    axis.text.y = element_text(size = 14),
    axis.title.x = element_text(size = 14, face = "bold"),
    axis.title.y = element_text(size = 16, face = "bold"),
    legend.position = "bottom",
    legend.title = element_text(size = 14),
    legend.text = element_text(size = 15)

  )

grafico_niebla_comparativo

# 6. Exportación gráfico final.

# Guardar en formato PNG

ggsave(
  filename = "plot/02-grafico-niebla-comparativo.png",
  plot = grafico_niebla_comparativo,
  width = 10,
  height = 6,
  units = "in",
  dpi = 300
)

# Guardar en formato PDF
ggsave(
  filename = "pdf/02-grafico-niebla-comparativo.pdf",
  plot = grafico_niebla_comparativo,
  width = 10,
  height = 6,
  units = "in"
)
