
#09-validacion-biomasa-agua.R
# Validación de la correspondencia entre las bases de datos de lechugas y piscinas,
# cálculo del consumo diario y acumulado de agua por planta e
# integración de los datos de biomasa y consumo de agua para los análisis de WUE gravimétrica.
# Usa lo realizado en scripts:
#07-validacion-lechugas.R
#08-validacion-piscinas.R
# Se usa en scripts:
#10-grafico-wue-gravimetrica.R
#12-.R

# 1. Cargar librerías

library(tidyverse)

# 2. Ejecución de los scripts de validación

# 2.1 Validación de los datos de lechugas

source("scripts/07-validacion-lechugas.R")

# 2.2 Validación de los datos de piscinas

source("scripts/08-validacion-piscinas.R")

# 2.3 Comprobación de las bases de datos disponibles:

#Son 1792
print(nrow(lechugas))

#Son 1778
print(nrow(lechugas_validadas))

#Son 1792
print(nrow(piscinas))

#Son 1792
print(nrow(piscinas_validadas))

#Recordar que anteriormente hicimos esto con los scripts:

# 07-validacion-lechugas.R: Excluimos 14 valores anómalos.
# 08-validacion-piscinas.R: Interpolamos 6 valores anómalos.

# 3. Validación de correspondencia entre tablas

# 3.1 Definición de las variables comunes

variables_comunes <- c(
  "season", "treatment", "rep", "pool",
  "date-dat", "date-calendar"
)

# 3.2 Correspondencia entre las tablas originales

# Registros de lechugas sin registro de piscina

lechugas %>%
  anti_join(piscinas, by = variables_comunes) %>%
  nrow() %>%
  print()

# Registros de piscinas sin registro de lechuga

piscinas %>%
  anti_join(lechugas, by = variables_comunes) %>%
  nrow() %>%
  print()

# Ambas comprobaciones dieron 0. Tenemos correspondencia 1 a 1.

# 3.3 Correspondencia entre las tablas validadas

# Registros de lechugas validadas sin registro de piscina

lechugas_validadas %>%
  anti_join(piscinas_validadas, by = variables_comunes) %>%
  nrow() %>%
  print()

# Registros de piscinas validadas sin registro de lechuga

piscinas_validadas %>%
  anti_join(lechugas_validadas, by = variables_comunes) %>%
  nrow() %>%
  print()

# De los registros validados, como excluimos 14 registros de biomasa,
# tenemos 14 "lechugas validadas" menos que "piscinas validadas".

# 3.4 Correspondencia a los 28 DAT

lechugas_validadas %>%
  filter(`date-dat` == 28) %>%
  anti_join(piscinas_validadas, by = variables_comunes) %>%
  nrow() %>%
  print()

piscinas_validadas %>%
  filter(`date-dat` == 28) %>%
  anti_join(lechugas_validadas, by = variables_comunes) %>%
  nrow() %>%
  print()

# Todos los registros de biomasa a cosecha (a los 28 DAT) tienen dato de piscina
# y viceversa

# 4. Cálculo del consumo diario de agua por piscina (L/piscina/día)

# 4.1 Cálculo del consumo diario
# Solo con las piscinas validadas (incluyendo valores interpolados)

consumo_agua <- piscinas_validadas %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    consumo_diario_piscina = lag(`ns-volume_pool_l`) -
      `ns-volume_pool_l`
  ) %>%
  ungroup()

# 4.2 Revisión del consumo diario de agua (L/piscina/día)

# Resumen descriptivo del consumo diario por piscina

consumo_agua %>%
  select(consumo_diario_piscina) %>%
  summary() %>%
  print()

# Cantidad de registros

print(nrow(consumo_agua))

# Cantidad de valores NA (porque todos los registros DAT 1 darán NA)

print(sum(is.na(consumo_agua$consumo_diario_piscina)))

# Cantidad de valores negativos

print(sum(consumo_agua$consumo_diario_piscina < 0,
          na.rm = TRUE))

# Comprobación de que los NA corresponden exclusivamente al DAT 1

print(all(
  is.na(consumo_agua$consumo_diario_piscina) ==
    (consumo_agua$`date-dat` == 1)
))

# 5. Cálculo del consumo diario y acumulado de agua por planta

# 5.1 Cálculo del consumo diario de agua por planta (L/planta/día)
# Se cosecha una planta cada día

consumo_agua <- consumo_agua %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    plantas_dia_anterior = lag(`total-plants_pool_n`),

    consumo_diario_planta = consumo_diario_piscina /
      plantas_dia_anterior
  ) %>%
  ungroup()

# 5.2 Cálculo del consumo acumulado de agua por planta (L/planta) para cada DAT.

consumo_agua <- consumo_agua %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    consumo_acumulado_planta = cumsum(
      if_else(
        `date-dat` == 1,
        0,
        consumo_diario_planta
      )
    )
  ) %>%
  ungroup()

# 5.3 Revisión de los cálculos obtenidos
# Revisión de los primeros cinco DAT de una piscina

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
    plantas_dia_anterior,
    consumo_diario_piscina,
    consumo_diario_planta,
    consumo_acumulado_planta
  ) %>%
  head(5) %>%
  print(width = Inf)

# Resumen descriptivo del consumo diario y acumulado por planta

consumo_agua %>%
  select(
    consumo_diario_planta,
    consumo_acumulado_planta
  ) %>%
  summary() %>%
  print()

# Todo se ve en orden. Lo que obtuvimos fue:
#consumo_diario_piscina (Consumo diario de agua por piscina): L/piscina/día.
#consumo_diario_planta (Consumo diario de agua por planta): L/planta/día.
#consumo_acumulado_planta (Consumo acumulado de agua por planta para cada DAT): L/planta


# 6. Integración de los datos de biomasa y consumo de agua

# 6.1 Unión de las bases de datos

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

# 6.2 Revisión de la base de datos integrada

glimpse(lechugas_agua)

print(nrow(lechugas_agua))

print(ncol(lechugas_agua))

#view(lechugas_agua)

# Se conservaron los 1778 registros validados de lechugas.
# Se incorporaron dos nuevas variables correspondientes al
# consumo diario y acumulado de agua por planta.
# La base de datos integrada contiene 1778 registros y 20 columnas.

# 6.3 Revisión de los datos de biomasa y consumo de agua
# de los primeros 5 registros:

lechugas_agua %>%
  filter(
    season == "winter",
    treatment == 1,
    rep == 1,
    pool == 1
  ) %>%
  select(
    `date-dat`,
    `fresh-weight_root_g`,
    `dry-weight_root_g`,
    `fresh-weight_leaves_g`,
    `dry-weight_leaves_g`,
    consumo_diario_planta,
    consumo_acumulado_planta
  ) %>%
  head(5) %>%
  print(width = Inf)

# Obtenemos tabla con datos de:
# biomasa de lechugas (peso fresco y seco de hojas y raíces) y
# consumo de agua diario y acumulado a cada DAT.

# 6.4 Validación de la base de datos integrada

# Conservación de los registros validados de lechugas

print(nrow(lechugas_agua) == nrow(lechugas_validadas))

# Ausencia de valores NA en el consumo acumulado (DAT 1 debe ser 0)

print(!anyNA(lechugas_agua$consumo_acumulado_planta))

# Valores NA del consumo diario exclusivamente en el DAT 1

print(all(
  is.na(lechugas_agua$consumo_diario_planta) ==
    (lechugas_agua$`date-dat` == 1)
))

# Consumo acumulado igual a cero en el DAT 1

lechugas_agua %>%
  filter(`date-dat` == 1) %>%
  summarise(
    consumo_ok = all(consumo_acumulado_planta == 0)
  ) %>%
  print()

# Consumo acumulado positivo a partir del DAT 2

lechugas_agua %>%
  filter(`date-dat` > 1) %>%
  summarise(
    consumo_ok = all(consumo_acumulado_planta > 0)
  ) %>%
  print()

# Conservación de los 64 registros a cosecha

lechugas_agua %>%
  filter(`date-dat` == 28) %>%
  nrow() %>%
  print()

# 7. Resumen de la base de datos integrada

lechugas_agua %>%
  group_by(season, treatment, rep) %>%
  summarise(
    n_registros = n(),
    n_piscinas = n_distinct(pool),
    n_dat = n_distinct(`date-dat`),
    n_cosecha = sum(`date-dat` == 28),
    .groups = "drop"
  ) %>%
  print()

# Se obtiene la base de datos integrada "lechugas_agua",
# con 1778 registros y 20 columnas.

# Esta base contiene los datos de biomasa y el consumo
# diario y acumulado de agua por planta para cada DAT.

# Se conservaron los 64 registros correspondientes al DAT 28.

# La base de datos será utilizada para los siguientes análisis:
# - Consumo de agua por planta.
# - Curvas de crecimiento de las lechugas.
# - WUE gravimétrica a cosecha.
# - Evolución de la WUE gravimétrica durante el ciclo de cultivo.

# La WUE gravimétrica no podrá calcularse para el DAT 1,
# debido a que el consumo acumulado de agua es igual a cero.

# 8. Creación de figuras intermedias vacías.
# Para mantener el orden numérico de la carpeta /plot y /pdf con el script,
# se crea un documento con la numeración del script anterior a este que no
# tiene figura en esas carpetas.

file.create("plot/09-sin-figura.txt")
file.create("pdf/09-sin-figura.txt")
