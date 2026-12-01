
#08-validacion-piscinas.R
# Validación de la base de datos de lechugas para los análisis de
# crecimiento y Eficiencia del Uso del Agua gravimétrica.
# Se usa en scripts:
#09-validacion-biomasa-agua.R


# 1. Cargar librerías

library(tidyverse)
library(readxl)
library(lubridate)

# 2. Importación de datos

# 2.1 Datos de piscinas

piscinas <- read_excel(
  "data/data-raw-pool.xlsx",
  sheet = "water"
)

glimpse(piscinas)

#view(piscinas)

# 2.2 Cantidad de registros

nrow(piscinas)

# 3. Diccionarios, se consideran todas las variables

# 3.1 Piscinas

diccionario_piscinas <- tribble(
  ~variable, ~tipo, ~valores_admitidos, ~admite_na,

  "#",
  "entero", "1-1792, sin duplicados", FALSE,

  "id",
  "texto", "a-bpx, sin duplicados", FALSE,

  "pool",
  "entero", "1-8", FALSE,

  "season",
  "categórica", "winter, summer", FALSE,

  "treatment",
  "entero", "1-2", FALSE,

  "rep",
  "entero", "1-2", FALSE,

  "date-dat",
  "entero", "1-28", FALSE,

  "date-week",
  "entero", "1-4", FALSE,

  "date-calendar",
  "fecha", "2026-05-01 a 2027-02-28", FALSE,

  "total-plants_pool_n",
  "entero", "15-42", FALSE,

  "ns-volume_pool_l",
  "numérica", "0-180", FALSE,

  "ph_pool_no-unit",
  "numérica", "0-14", FALSE,

  "ce_pool_ds-m",
  "numérica", ">= 0", FALSE
)

diccionario_piscinas

#view(diccionario_piscinas)


# 4. Validación de los datos
# Validaremos las variables de identificación, número de plantas
# y volumen de solución nutritiva que utilizaremos para los
# análisis de consumo de agua y WUE gravimétrica.


# 4.1 Piscinas

validar_piscinas <- function(datos) {

# Identificación de los registros

  pool_ok <- all(datos$pool %in% 1:8)

  season_ok <- all(datos$season %in% c("winter", "summer"))

  treatment_ok <- all(datos$treatment %in% 1:2)

  rep_ok <- all(datos$rep %in% 1:2)

  dat_ok <- all(datos$`date-dat` %in% 1:28)

  fechas_ok <- !anyNA(datos$`date-calendar`)

# Validación del número de plantas

  plantas_ok <- all(datos$`total-plants_pool_n` %in% 15:42)

# Validación del volumen de solución nutritiva

  volumen_ok <- all(
    datos$`ns-volume_pool_l` >= 0 &
      datos$`ns-volume_pool_l` <= 180
  )

# Resultados de la validación

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Pool 1-8:", marca(pool_ok), "\n")
  cat("Temporada:", marca(season_ok), "\n")
  cat("Tratamiento 1-2:", marca(treatment_ok), "\n")
  cat("Repetición 1-2:", marca(rep_ok), "\n")
  cat("DAT 1-28:", marca(dat_ok), "\n")
  cat("Fechas sin NA:", marca(fechas_ok), "\n")

  cat("Número de plantas 15-42:", marca(plantas_ok), "\n")
  cat("Volumen de solución nutritiva 0-180 L:",
      marca(volumen_ok), "\n")
}

validar_piscinas(piscinas)

# Hay Falla en el volumen de la solución nutritiva.
# Como la piscina se llena solo al inicio de cada ciclo, sin reposiciones,
# esperamos volúmenes descendentes diarios.
# Revisaremos que los valores de volumen sigan esta lógica.

# 4.2 Validación de cantidad de registros,
# identificadores únicos y ausencia de duplicados

validar_registros <- function(datos) {

  cantidad_ok <- nrow(datos) == 1792

  id_ok <- !anyNA(datos$id) &&
    !anyDuplicated(datos$id)

  duplicados_ok <- !anyDuplicated(
    datos %>%
      select(season, treatment, rep, pool, `date-dat`)
  )

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Cantidad de registros:", marca(cantidad_ok), "\n")
  cat("Identificadores únicos:", marca(id_ok), "\n")
  cat("Sin duplicados:", marca(duplicados_ok), "\n")
}

validar_registros(piscinas)

#Todo Ok.

# 4.3 Revisión descriptiva de las variables

piscinas %>%
  select(
    `total-plants_pool_n`,
    `ns-volume_pool_l`
  ) %>%
  summary() %>%
  print()

# Vemos que el máximo de volumen en una piscina es 1.486,5.
# Relacionado a la Falla anterior.
# Solo arreglamos esto, pues es lo único anómalo.
# Revisamos que los volúmenes desciendan diariamente:

# 4.4 Validación de la evolución temporal del volumen

volumen_piscinas <- piscinas %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    volumen_anterior = lag(`ns-volume_pool_l`),
    diferencia_volumen = `ns-volume_pool_l` - volumen_anterior
  ) %>%
  ungroup()

# Identificación de aumentos anómalos de volumen

volumen_piscinas %>%
  filter(diferencia_volumen > 0) %>%
  select(
    id,
    season,
    treatment,
    rep,
    pool,
    `date-dat`,
    `ns-volume_pool_l`,
    volumen_anterior,
    diferencia_volumen
  ) %>%
  print()

# ID con volúmenes anómalos de solución nutritiva:

# akx - verano, T1R1, pool 4, DAT 6
# anr - verano, T1R1, pool 6, DAT 22
# bco - verano, T2R1, pool 4, DAT 17
# bdh - verano, T2R1, pool 5, DAT 8
# bhq - verano, T2R2, pool 1, DAT 9
# bjo - verano, T2R2, pool 3, DAT 3

# Comprobaremos si esos registros son los mismos donde el volumen de la piscina supera los 180 L.


piscinas %>%
  filter(`ns-volume_pool_l` > 180) %>%
  select(
    id, season, treatment, rep, pool,
    `date-dat`, `ns-volume_pool_l`
  ) %>%
  print()

# Son los mismos.


# Para el WUE gravimétrico, debemos calcular el consumo de agua por planta diario y sumarlos.
# Como necesitamos los valores faltantes, decidimos interpolarlos.
# Armamos tabla con valor anterior y posterior al valor erróneo para luego interpolar
# los 6 valores anómalos encontrados:

# 4.5 Revisión de los registros anómalos de volumen

id_anomalos_piscinas <- c(
  "akx", "anr", "bco", "bdh", "bhq", "bjo"
)

volumenes_anomalos <- volumen_piscinas %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  mutate(
    volumen_posterior = lead(`ns-volume_pool_l`)
  ) %>%
  ungroup() %>%
  filter(id %in% id_anomalos_piscinas) %>%
  select(
    id,
    `date-dat`,
    volumen_anterior,
    `ns-volume_pool_l`,
    volumen_posterior
  )

# 4.6 Interpolación de los volúmenes anómalos con un promedio

volumenes_anomalos <- volumenes_anomalos %>%
  mutate(
    volumen_estimado = (volumen_anterior + volumen_posterior) / 2
  )

print(volumenes_anomalos)

# 4.7 Reemplazo de los volúmenes erróneos por los estimados

piscinas_validadas <- piscinas %>%
  left_join(
    volumenes_anomalos %>%
      select(id, volumen_estimado),
    by = "id",
    relationship = "one-to-one"
  ) %>%
  mutate(
    volumen_interpolado = !is.na(volumen_estimado),

    `ns-volume_pool_l` = if_else(
      volumen_interpolado,
      volumen_estimado,
      `ns-volume_pool_l`
    )
  ) %>%
  select(-volumen_estimado)

# Comprobación del reemplazo de los valores

piscinas_validadas %>%
  filter(volumen_interpolado) %>%
  select(
    id,
    `date-dat`,
    `ns-volume_pool_l`,
    volumen_interpolado
  ) %>%
  print()

# 4.8 Validación posterior a la interpolación

# 4.8.1 Validación según el diccionario y cantidad de registros

validar_piscinas(piscinas_validadas)

validar_registros(piscinas_validadas)

# 4.8.2 Comprobación de los registros conservados e interpolados

# Cantidad de registros originales

print(nrow(piscinas))

# Cantidad de registros validados

print(nrow(piscinas_validadas))

# Cantidad de registros interpolados

print(sum(piscinas_validadas$volumen_interpolado))

# Conservación de todos los registros originales

print(nrow(piscinas_validadas) == nrow(piscinas))

# Validación de la cantidad de registros interpolados

print(sum(piscinas_validadas$volumen_interpolado) == 6)

# Ausencia de valores NA en el volumen

print(!anyNA(piscinas_validadas$`ns-volume_pool_l`))

# Todo dio OK

# Ahora comprobaremos cuatro condiciones dentro de cada piscina y ciclo de cultivo:
#   Existencia de los 28 DAT consecutivos.
#   Ausencia de aumentos en el volumen de solución nutritiva.
#   Disminución diaria de una (1) planta.
#   Número de plantas coherente con el DAT correspondiente.

# 4.8.3 Validación de la evolución temporal de las piscinas

validacion_temporal <- piscinas_validadas %>%
  group_by(season, treatment, rep, pool) %>%
  arrange(`date-dat`, .by_group = TRUE) %>%
  summarise(
    dat_ok = identical(as.numeric(`date-dat`), as.numeric(1:28)),

    volumen_ok = all(diff(`ns-volume_pool_l`) <= 0),

    disminucion_plantas_ok = all(diff(`total-plants_pool_n`) == -1),

    cantidad_plantas_ok = all(
      `total-plants_pool_n` == 43 - `date-dat`
    ),

    .groups = "drop"
  )

print(validacion_temporal)

# Para comprobar los resultados:

validacion_temporal %>%
  summarise(
    ciclos = n(),
    dat_ok = all(dat_ok),
    volumen_ok = all(volumen_ok),
    disminucion_plantas_ok = all(disminucion_plantas_ok),
    cantidad_plantas_ok = all(cantidad_plantas_ok)
  )%>%
  print()

# Todo dio True


# La base de datos original se mantiene sin modificaciones.
# Los registros validados se encuentran en el objeto
# piscinas_validadas, que será utilizado para los análisis
# de consumo de agua y WUE gravimétrica.
# Se encontraron 6 valores anómalos por el volumen de la piscina y se interpolan
# para su uso posterior.

# 5. Creación de figuras intermedias vacías.
# Para mantener el orden numérico de la carpeta /plot y /pdf con el script,
# se crea un documento con la numeración del script anterior a este que no
# tiene figura en esas carpetas.

file.create("plot/08-sin-figura.txt")
file.create("pdf/08-sin-figura.txt")
