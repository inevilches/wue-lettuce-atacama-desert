
#03-validacion-ambiental.R
# Validación para los scripts 04, 05 y 06 de los datos ambientales
# interiores y exteriores del invernadero.
# Se usa en scripts:
#04-heatmap-dpv-comparativo
#05-regresion-dpv
#06-boxplot-dli-inside

#03-validacion-ambiental.R

# 1. Carga de librerías

library(tidyverse)
library(readxl)
library(lubridate)

# 2. Importación de datos

# 2.1 hobo-outside

hobo_outside <- read_excel(
  "data/data-raw-hobo-outside.xlsx",
  sheet = "envir-outside"
)

glimpse(hobo_outside)

# 2.2 hobo-inside

hobo_inside <- read_excel(
  "data/data-raw-hobo-inside.xlsx",
  sheet = "envir-inside"
)

glimpse(hobo_inside)

# 3. Diccionarios

# 3.1 hobo-outside

diccionario_outside <- tribble(
  ~variable, ~tipo, ~valores_admitidos, ~admite_na,

  "id",
  "entero", "1-43776, sin duplicados", FALSE,

  "date_hobo-out_iso",
  "fecha", "2026-05-01 a 2027-02-28", FALSE,

  "time_hobo-out_hhmmss",
  "hora", "00:00:00 a 23:59:59", FALSE,

  "radiation_hobo-out_umol-m2-s1",
  "numérica", "0-2200", FALSE,

  "temperature_hobo-out_c",
  "numérica", "0-50", FALSE,

  "hr_hobo-out_%",
  "numérica", "1-100", FALSE
)

diccionario_outside

#view(diccionario_outside)

# 3.2 hobo-inside

diccionario_inside <- tribble(
  ~variable, ~tipo, ~valores_admitidos, ~admite_na,

  "id",
  "entero", "1-43776, sin duplicados", FALSE,

  "date_hobo-in_iso",
  "fecha", "2026-05-01 a 2027-02-28", FALSE,

  "time_hobo-in_hhmmss",
  "hora", "00:00:00 a 23:59:59", FALSE,

  "radiation_hobo-in_umol-m2-s1",
  "numérica", "0-2200", FALSE,

  "temperature_hobo-in_c",
  "numérica", "0-50", FALSE,

  "hr_hobo-in_%",
  "numérica", "1-100", FALSE
)

diccionario_inside

#view(diccionario_inside)


# 4. Validación de los datos respecto al diccionario.

# 4.1 hobo-outside

validar_hobo_outside <- function(datos) {

  # ID: enteros entre 1 y 43776, sin NA ni duplicados
  id_ok <- !anyNA(datos$id) &
    all(datos$id >= 1 & datos$id <= 43776) &
    all(datos$id == floor(datos$id)) &
    !anyDuplicated(datos$id)

  # Fechas sin NA
  fechas_ok <- !anyNA(datos$`date_hobo-out_iso`)

  # Fechas dentro del período establecido
  periodo_ok <- all(
    as.Date(datos$`date_hobo-out_iso`) >= as.Date("2026-05-01") &
      as.Date(datos$`date_hobo-out_iso`) <= as.Date("2027-02-28")
  )

  # Horas sin NA
  time_ok <- !anyNA(datos$`time_hobo-out_hhmmss`)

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

  cat("ID válidos:", marca(id_ok), "\n")
  cat("Fechas sin NA:", marca(fechas_ok), "\n")
  cat("Período de registros:", marca(periodo_ok), "\n")
  cat("Horas sin NA:", marca(time_ok), "\n")
  cat("Radiación 0-2200:", marca(radiacion_ok), "\n")
  cat("Temperatura 0-50:", marca(temperatura_ok), "\n")
  cat("Humedad relativa 1-100:", marca(hr_ok), "\n")

}

validar_hobo_outside(hobo_outside)

# 4.2 hobo-inside

validar_hobo_inside <- function(datos) {

  # ID: enteros entre 1 y 43776, sin NA ni duplicados
  id_ok <- !anyNA(datos$id) &
    all(datos$id >= 1 & datos$id <= 43776) &
    all(datos$id == floor(datos$id)) &
    !anyDuplicated(datos$id)

  # Fechas sin NA
  fechas_ok <- !anyNA(datos$`date_hobo-in_iso`)

  # Fechas dentro del período establecido
  periodo_ok <- all(
    as.Date(datos$`date_hobo-in_iso`) >= as.Date("2026-05-01") &
      as.Date(datos$`date_hobo-in_iso`) <= as.Date("2027-02-28")
  )

  # Horas sin NA
  time_ok <- !anyNA(datos$`time_hobo-in_hhmmss`)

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

  cat("ID válidos:", marca(id_ok), "\n")
  cat("Fechas sin NA:", marca(fechas_ok), "\n")
  cat("Período de registros:", marca(periodo_ok), "\n")
  cat("Horas sin NA:", marca(time_ok), "\n")
  cat("Radiación 0-2200:", marca(radiacion_ok), "\n")
  cat("Temperatura 0-50:", marca(temperatura_ok), "\n")
  cat("Humedad relativa 1-100:", marca(hr_ok), "\n")

}

validar_hobo_inside(hobo_inside)

# Todos los datos de hobo-outside y hobo-inside cumplen con los criterios
# de validación evaluados de acuerdo a sus respectivos diccionarios.

# 5. Validación de cantidad de registros y duplicados

# 304 días x 24 horas/día x 6 registros/hora = 43.776 registros

# 5.1 Función de validación

validar_registros <- function(fecha, hora) {

  fecha_hora <- paste(
    as.Date(fecha),
    format(hora, "%H:%M:%S")
  )

  # Cantidad total de registros
  cantidad_ok <- length(fecha_hora) == 43776

  # Sin combinaciones duplicadas de fecha y hora
  duplicados_ok <- !anyDuplicated(fecha_hora)

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Cantidad de registros:", marca(cantidad_ok), "\n")
  cat("Sin duplicados:", marca(duplicados_ok), "\n")
}

# 5.2 Validación hobo-outside

validar_registros(
  hobo_outside$`date_hobo-out_iso`,
  hobo_outside$`time_hobo-out_hhmmss`
)

# 5.3 Validación hobo-inside

validar_registros(
  hobo_inside$`date_hobo-in_iso`,
  hobo_inside$`time_hobo-in_hhmmss`
)

# Ambas bases de datos presentan 43.776 registros,
# sin combinaciones duplicadas de fecha y hora.

# Los datos pueden ser utilizados para los posteriores
# análisis de DPV y DLI.

# 6. Creación de figuras intermedias vacías.
# Para mantener el orden numérico de la carpeta /plot y /pdf con el script,
# se crea un documento con la numeración del script anterior a este que no
# tiene figura en esas carpetas.

file.create("plot/03-sin-figura.txt")
file.create("pdf/03-sin-figura.txt")
