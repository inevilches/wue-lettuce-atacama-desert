
#11-tabla-wue-fisiologica.R
# Cálculo y comparación de la Eficiencia del Uso del Agua
# fisiológica a los 28 días después de trasplante,
# según temporada y tratamiento.
# considerar WUE instantánea (A/E) y
# WUE intrínseca (A/gs).
# Usa lo realizado en script:
# 07-validacion-lechugas.R.

# 1. Cargar librerías

library(tidyverse)
library(readxl)

# Para exportar tablas

library(gridExtra)
library(grid)

# 2. Ejecución de los scripts de validación

# 2.1 Validación de los datos de lechugas

source("scripts/07-validacion-lechugas.R")

# 3. Seleccionar datos correspondientes a los 28 DAT

# 3.1 Filtrar datos

lechugas_fisiologia <- lechugas_validadas %>%
  filter(`date-dat` == 28)

# 3.2 Visualizar datos

glimpse(lechugas_fisiologia)

#View(lechugas_fisiologia)

# 3.3 Validar cantidad y distribución de los datos (64 registros)

count(lechugas_fisiologia <- lechugas_validadas %>%
        filter(`date-dat` == 28)
)

# Comprobamos que todas las mesas están incluidas.

lechugas_fisiologia %>%
  count(season, treatment, rep)

# 4. Validación de las variables fisiológicas

# 4.1 Revisar distribución y magnitud de los datos

lechugas_fisiologia %>%
  select(
    `a_leaves_umol-m2-s1`,
    `e_leaves_mmol-m2-s1`,
    `gs_leaves_mol-m2-s1`
  ) %>%
  summary()

# 4.2 Validar ausencia de datos faltantes

print(!anyNA(lechugas_fisiologia$`a_leaves_umol-m2-s1`))

print(!anyNA(lechugas_fisiologia$`e_leaves_mmol-m2-s1`))

print(!anyNA(lechugas_fisiologia$`gs_leaves_mol-m2-s1`))

# 4.3 Validar valores positivos de E y gs
# para evitar divisiones por cero o denominadores negativos.

print(all(lechugas_fisiologia$`e_leaves_mmol-m2-s1` > 0))

print(all(lechugas_fisiologia$`gs_leaves_mol-m2-s1` > 0))


# 5. Cálculo de la WUE fisiológica

# 5.1 Calcular WUE instantánea e intrínseca
# para cada planta evaluada a los 28 DAT.
#
# WUE instantánea: umol CO2 / mmol H2O
# WUE intrínseca: umol CO2 / mol H2O

lechugas_fisiologia <- lechugas_fisiologia %>%
  mutate(
    wue_inst = `a_leaves_umol-m2-s1` /
      `e_leaves_mmol-m2-s1`,

    wue_intri = `a_leaves_umol-m2-s1` /
      `gs_leaves_mol-m2-s1`
  )

# 5.2 Revisar distribución y magnitud de los indicadores

lechugas_fisiologia %>%
  select(wue_inst, wue_intri) %>%
  summary()

# 5.3 Visualizar variables fisiológicas y WUE calculadas

lechugas_fisiologia %>%
  select(
    season,
    treatment,
    rep,
    pool,
    `date-dat`,
    `a_leaves_umol-m2-s1`,
    `e_leaves_mmol-m2-s1`,
    `gs_leaves_mol-m2-s1`,
    wue_inst,
    wue_intri
  ) %>%
  View()

# 6. Obtener promedios por repetición

# 6.1 Calcular promedios de las variables fisiológicas
# y de ambos indicadores de WUE

wue_fisiologica_rep <- lechugas_fisiologia %>%
  group_by(season, treatment, rep) %>%
  summarise(
    n_piscinas = n_distinct(pool),
    a_prom = mean(`a_leaves_umol-m2-s1`),
    e_prom = mean(`e_leaves_mmol-m2-s1`),
    gs_prom = mean(`gs_leaves_mol-m2-s1`),
    wue_inst_prom = mean(wue_inst),
    wue_intri_prom = mean(wue_intri),
    .groups = "drop"
  )

# Visualizar promedios por repetición

print(wue_fisiologica_rep)

# 7. Obtener promedios y desviaciones estándar

# 7.1 Calcular promedios y desviaciones estándar
# entre repeticiones para cada combinación de
# temporada y tratamiento.

wue_fisiologica_resumen <- wue_fisiologica_rep %>%
  group_by(season, treatment) %>%
  summarise(
    n_rep = n_distinct(rep),

    a_media = mean(a_prom),
    a_sd = sd(a_prom),

    e_media = mean(e_prom),
    e_sd = sd(e_prom),

    gs_media = mean(gs_prom),
    gs_sd = sd(gs_prom),

    wue_inst_media = mean(wue_inst_prom),
    wue_inst_sd = sd(wue_inst_prom),

    wue_intri_media = mean(wue_intri_prom),
    wue_intri_sd = sd(wue_intri_prom),

    .groups = "drop"
  )


# Visualizar resultados por temporada y tratamiento

print(wue_fisiologica_resumen)

# 8. Comparación porcentual entre tratamientos ----

# 8.1 Calcular diferencias porcentuales del tratamiento 2
# respecto al tratamiento 1 para cada temporada.

wue_fisiologica_diferencias <- wue_fisiologica_resumen %>%
  select(
    season,
    treatment,
    a_media,
    e_media,
    gs_media,
    wue_inst_media,
    wue_intri_media
  ) %>%
  pivot_wider(
    names_from = treatment,
    values_from = ends_with("_media"),
    names_prefix = "T"
  ) %>%
  mutate(
    a_dif_pct = (a_media_T2 - a_media_T1) /
      a_media_T1 * 100,

    e_dif_pct = (e_media_T2 - e_media_T1) /
      e_media_T1 * 100,

    gs_dif_pct = (gs_media_T2 - gs_media_T1) /
      gs_media_T1 * 100,

    wue_inst_dif_pct = (wue_inst_media_T2 - wue_inst_media_T1) /
      wue_inst_media_T1 * 100,

    wue_intri_dif_pct = (wue_intri_media_T2 - wue_intri_media_T1) /
      wue_intri_media_T1 * 100
  )


# Visualizar diferencias porcentuales

wue_fisiologica_diferencias %>%
  select(season, ends_with("_dif_pct")) %>%
  print(width = Inf)

# 9. Generar tabla de resultados de WUE fisiológica

# 9.1 Crear tabla de presentación con los valores
# promedio y desviación estándar entre repeticiones.

tabla_wue_fisiologica <- wue_fisiologica_resumen %>%
  mutate(
    temporada = recode(
      season,
      "winter" = "Invierno",
      "summer" = "Verano"
    ),
    temporada = factor(
      temporada,
      levels = c("Invierno", "Verano")
    )
  ) %>%
  arrange(temporada, treatment) %>%
  transmute(
    Temporada = temporada,
    Tratamiento = treatment,
    A = sprintf("%.2f ± %.2f", a_media, a_sd),
    E = sprintf("%.2f ± %.2f", e_media, e_sd),
    gs = sprintf("%.3f ± %.3f", gs_media, gs_sd),
    WUE_inst = sprintf("%.2f ± %.2f",
                       wue_inst_media, wue_inst_sd),
    WUE_intri = sprintf("%.2f ± %.2f",
                        wue_intri_media, wue_intri_sd)
  )

# Visualizar tabla de presentación

print(tabla_wue_fisiologica, width = Inf)

View(tabla_wue_fisiologica)

# 10. Exportar tabla de WUE fisiológica

# 10.1 Incorporar unidades de medida

tabla_wue_fisiologica <- tabla_wue_fisiologica %>%
  rename(
    `A (µmol CO₂ m⁻² s⁻¹)` = A,
    `E (mmol H₂O m⁻² s⁻¹)` = E,
    `gs (mol H₂O m⁻² s⁻¹)` = gs,
    `WUE inst. (µmol CO₂ mmol⁻¹ H₂O)` = WUE_inst,
    `WUE intri. (µmol CO₂ mol⁻¹ H₂O)` = WUE_intri
  )

# 10.2 Generar tabla en formato Markdown

tabla_markdown <- c(
  paste0("| ", paste(names(tabla_wue_fisiologica),
                     collapse = " | "), " |"),

  paste0("| ", paste(rep(":---:", ncol(tabla_wue_fisiologica)),
                     collapse = " | "), " |"),

  apply(tabla_wue_fisiologica, 1, function(fila) {
    paste0("| ", paste(fila, collapse = " | "), " |")
  })
)

cat(tabla_markdown, sep = "\n")


# 10.3 Exportar tabla

# 10.3.1 En formato Markdown

writeLines(
  tabla_markdown,
  "plot/11-tabla-wue-fisiologica.md"
)

# 10.3.2 Crear tabla gráfica de WUE fisiológica

#install.packages("gridExtra")


tabla_wue_fisio <- tableGrob(
  tabla_wue_fisiologica,

  cols = c(
    '"Temporada"',
    '"Tratamiento"',
    'atop(A, (mu*mol~CO[2]~m^{-2}~s^{-1}))',
    'atop(E, (mmol~H[2]*O~m^{-2}~s^{-1}))',
    'atop(g[s], (mol~H[2]*O~m^{-2}~s^{-1}))',
    'atop(WUE[inst], (mu*mol~CO[2]~mmol^{-1}~H[2]*O))',
    'atop(WUE[intri], (mu*mol~CO[2]~mol^{-1}~H[2]*O))'
  ),

  rows = NULL,

  theme = ttheme_minimal(
    base_size = 12,
    base_family = "Arial",

    core = list(
      fg_params = list(col = "black"),
      bg_params = list(fill = "white", col = NA)
    ),

    colhead = list(
      fg_params = list(
        fontface = "bold",
        col = "black",
        parse = TRUE
      ),
      bg_params = list(fill = "#EAEAEA", col = NA)
    )
  )
)

grid.newpage()
grid.draw(tabla_wue_fisio)

# 10.3.3 Guardar en formato .png

ggsave(
  filename = "plot/11-tabla-wue-fisiologica.png",
  plot = tabla_wue_fisio,
  width = 12,
  height = 3,
  units = "in",
  dpi = 300,
  bg = "white"
)

# 10.3.4 Guardar en formato .pdf

ggsave(
  filename = "pdf/11-tabla-wue-fisiologica.pdf",
  plot = tabla_wue_fisio,
  width = 12,
  height = 3,
  units = "in",
  device = grDevices::cairo_pdf,
  family = "Arial",
  bg = "white"
)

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


# Conclusiones

# Se calculó la WUE instantánea (A/E) e intrínseca (A/gs)
# para los 64 registros correspondientes a los 28 DAT.

# El tratamiento 2 presentó mayores tasas de asimilación
# de CO2, transpiración y conductancia estomática en ambas
# temporadas, siendo estas diferencias mayores en verano.

# En invierno, el tratamiento 2 presentó incrementos de:
# - Asimilación de CO2: 31.4%
# - Transpiración: 30.5%
# - Conductancia estomática: 30.7%

# En verano, el tratamiento 2 presentó incrementos de:
# - Asimilación de CO2: 39.3%
# - Transpiración: 38.6%
# - Conductancia estomática: 39.1%

# A pesar de estos incrementos, las diferencias entre
# tratamientos para ambos indicadores de WUE fisiológica
# fueron inferiores al 1% en ambas temporadas.

# Esto se explica por los incrementos proporcionalmente
# similares de la asimilación de CO2, la transpiración
# y la conductancia estomática.

# Por lo tanto, a los 28 DAT, el tratamiento 2 presentó
# una mayor actividad fotosintética, pero sin una mejora
# considerable en la WUE a escala fisiológica.


