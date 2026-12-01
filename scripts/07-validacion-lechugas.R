
#07-validacion-lechugas.R
# Validación de la base de datos de lechugas para los análisis de
# crecimiento y Eficiencia del Uso del Agua gravimétrica.
# Se usa en scripts:
#09-validacion-biomasa-agua.R
#11-tabla-wue-fisiologica.R

# 1. Cargar librerías

library(tidyverse)
library(readxl)
library(lubridate)

# 2. Importación de datos

# 2.1 Datos de lechugas

lechugas <- read_excel(
  "data/data-raw-lettuce.xlsx",
  sheet = "lettuce"
)

glimpse(lechugas)

#view(lechugas)

# 2.2 Cantidad de registros

nrow(lechugas)

# 3. Diccionarios, se consideran todas las variables

# 3.1 Lechugas

diccionario_lechugas <- tribble(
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

  "lettuce-number-id",
  "texto", "combinación de season-pool.datedat-treatment-rep", FALSE,

  "fresh-weight_root_g",
  "numérica", "> 0", FALSE,

  "dry-weight_root_g",
  "numérica", "> 0", FALSE,

  "fresh-weight_leaves_g",
  "numérica", "> 0", FALSE,

  "dry-weight_leaves_g",
  "numérica", "> 0", FALSE,

  "leaf-area_leaves_cm2",
  "numérica", "> 0", FALSE,

  "A_leaves_umol-m2-s1",
  "numérica", "> 0", FALSE,

  "E_leaves_umol-m2-s1",
  "numérica", "> 0", FALSE,

  "gs_leaves_umol-m2-s1",
  "numérica", "> 0", FALSE
)

diccionario_lechugas

#view(diccionario_lechugas)

# 4. Validación de los datos
# Validaremos las variables de identificación y biomasa que utilizaremos para
# los análisis de crecimiento y de Eficiencia del Uso del Agua gravimétrica.

# 4.1 Lechugas

validar_lechugas <- function(datos) {

  # Identificación de los registros

  pool_ok <- all(datos$pool %in% 1:8)

  season_ok <- all(datos$season %in% c("winter", "summer"))

  treatment_ok <- all(datos$treatment %in% 1:2)

  rep_ok <- all(datos$rep %in% 1:2)

  dat_ok <- all(datos$`date-dat` %in% 1:28)

  fechas_ok <- !anyNA(datos$`date-calendar`)

  # Validación de los pesos frescos y secos

  fw_root_ok <- all(datos$`fresh-weight_root_g` > 0)

  dw_root_ok <- all(datos$`dry-weight_root_g` > 0)

  fw_leaves_ok <- all(datos$`fresh-weight_leaves_g` > 0)

  dw_leaves_ok <- all(datos$`dry-weight_leaves_g` > 0)

  # Coherencia entre peso fresco y peso seco.
  # Corroboramos que el peso seco sea menos al peso fresco siempre

  peso_root_ok <- all(
    datos$`dry-weight_root_g` <= datos$`fresh-weight_root_g`
  )

  peso_leaves_ok <- all(
    datos$`dry-weight_leaves_g` <= datos$`fresh-weight_leaves_g`
  )

  # Resultados de la validación

  marca <- function(x) ifelse(isTRUE(x), "OK", "FALLA")

  cat("Pool 1-8:", marca(pool_ok), "\n")
  cat("Temporada:", marca(season_ok), "\n")
  cat("Tratamiento 1-2:", marca(treatment_ok), "\n")
  cat("Repetición 1-2:", marca(rep_ok), "\n")
  cat("DAT 1-28:", marca(dat_ok), "\n")
  cat("Fechas sin NA:", marca(fechas_ok), "\n")

  cat("Peso fresco raíz > 0:", marca(fw_root_ok), "\n")
  cat("Peso seco raíz > 0:", marca(dw_root_ok), "\n")
  cat("Peso fresco hojas > 0:", marca(fw_leaves_ok), "\n")
  cat("Peso seco hojas > 0:", marca(dw_leaves_ok), "\n")

  cat("Peso seco <= peso fresco raíz:", marca(peso_root_ok), "\n")
  cat("Peso seco <= peso fresco hojas:", marca(peso_leaves_ok), "\n")
}

validar_lechugas(lechugas)

# Se cumplen las nociones del diccionario, pero queremos corroborar valores razonables.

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

validar_registros(lechugas)

# 4.3 Revisión descriptiva de las variables de biomasa

lechugas %>%
  select(
    `fresh-weight_root_g`,
    `dry-weight_root_g`,
    `fresh-weight_leaves_g`,
    `dry-weight_leaves_g`
  ) %>%
  summary()

# Encontramos registros muy altos en fresh-weight_leaves_g y en dry-weight_leaves_g.
# Calcularemos el % de materia seca en raíces y hojas para detectar valores anómalos.

# 4.4 Detección de valores anómalos mediante el % de materia seca

materia_seca <- lechugas %>%
  mutate(
    ms_root = (`dry-weight_root_g` / `fresh-weight_root_g`) * 100,
    ms_leaves = (`dry-weight_leaves_g` / `fresh-weight_leaves_g`) * 100
  )

materia_seca %>%
  select(ms_root, ms_leaves) %>%
  summary() %>%
  print()

# Revisión de los 10 mayores porcentajes de materia seca

# En hojas

materia_seca %>%
  arrange(desc(ms_leaves)) %>%
  head(10) %>%
  print()

# En raíces

materia_seca %>%
  arrange(desc(ms_root)) %>%
  head(10) %>%
  print()


# los id anómalos en % de materia seca de hojas (muy altos) son:

#1    it  - inv-2.2-T1R2
#2    acg - inv-4.5-T2R2
#3    axx - ver-8.8-T1R2
#4    bcn - ver-4.16-T2R1
#5    bmj - ver-5.20-T2R2

# los id anómalos n % de materia seca de raíces (muy altos) son:

#6    azh - ver-1.16-T2R1
#7    amh - ver-5.14-T1R1
#8    mi  - inv-5.11-T1R2
#9    ze  - inv-1.9-T2R2

# Revisión de los 10 menores porcentajes de materia seca

# En hojas

materia_seca %>%
  arrange(ms_leaves) %>%
  head(10) %>%
  print()

# En raíces

materia_seca %>%
  arrange(ms_root) %>%
  head(10) %>%
  print()

# los id anómalos n % de materia seca de hojas (muy bajos) son:

#10   bck - ver-4.13-T2R1
#11   abx - inv-3.24-T2R2

# los id anómalos n % de materia seca de raíces (muy bajos) son:

#12   lj	 - inv-4.14-T1R2
#13   wd	 - inv-6.14-T2R1
#14   bku  - ver-4.7-T2R2

# Se identificaron 14 registros con valores anómalos de biomasa.
# Ninguno corresponde al DAT 28, por lo que su exclusión no afecta el análisis
# de WUE gravimétrica a cosecha.
# Para los análisis de crecimiento y evolución de la WUE,se calcularán los
# promedios utilizando las observaciones válidas disponibles para cada DAT.

# 4.5 Exclusión de registros anómalos de biomasa

id_anomalos_hojas <- c(
  "it", "acg", "axx", "bcn", "bmj", "bck", "abx"
)

id_anomalos_raices <- c(
  "azh", "amh", "mi", "ze", "lj", "wd", "bku"
)

id_anomalos <- c(
  id_anomalos_hojas,
  id_anomalos_raices
)

lechugas_validadas <- lechugas %>%
  filter(!id %in% id_anomalos)

# Obtenemos que 14 registros fueron excluidos.
# Ahora, queremos saber si seguimos teniendo el total de registros a los 28 DAT:

lechugas_validadas %>%
  filter(`date-dat` == 28) %>%
  nrow()

# Tenemos 64, provenientes de:
# 8 piscinas x 2 temporadas x 2 tratamientos x 2 repeticiones = 64

# 4.6 Validación posterior a la exclusión

# Cantidad de registros originales

print(nrow(lechugas))

# Cantidad de registros validados

print(nrow(lechugas_validadas))

# Cantidad de registros excluidos

print(nrow(lechugas) - nrow(lechugas_validadas))

# Validación de la cantidad de registros restantes

print(nrow(lechugas_validadas) == 1778)

# Ausencia de los identificadores anómalos

print(!any(lechugas_validadas$id %in% id_anomalos))

# Cantidad de registros a los 28 DAT

lechugas_validadas %>%
  filter(`date-dat` == 28) %>%
  nrow() %>%
  print()

# Validación de la cantidad de registros a los 28 DAT

lechugas_validadas %>%
  filter(`date-dat` == 28) %>%
  nrow() %>%
  `==`(64) %>%
  print()

# Mediante la revisión del porcentaje de materia seca, se identificaron y
# excluyeron 14 registros anómalos:
# 7 asociados a hojas y 7 asociados a raíces.
# Ninguno de los registros excluidos corresponde al DAT 28,
# por lo que se conservan las 64 observaciones a cosecha
# para el análisis de WUE gravimétrica.
# Los registros validados se encuentran en el objeto
# lechugas_validadas, que será utilizado en los análisis
# posteriores de biomasa y WUE gravimétrica.

# 5. Creación de figuras intermedias vacías.
# Para mantener el orden numérico de la carpeta /plot y /pdf con el script,
# se crea un documento con la numeración del script anterior a este que no
# tiene figura en esas carpetas.

file.create("plot/07-sin-figura.txt")
file.create("pdf/07-sin-figura.txt")


