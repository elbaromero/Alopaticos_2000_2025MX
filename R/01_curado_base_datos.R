################################################################################
# TITULO: Curado y Consolidacion de la Base de Datos de Registros Sanitarios
#         de Medicamentos Alopaticos en Mexico (COFEPRIS)
# PROYECTO: Analisis del mercado de medicamentos genericos en Mexico (1998-2026)
# FECHA: 2026-04-15
# AUTOR: Farmacometria UdG
# DESCRIPCION: Este script reproduce el proceso de curado de la base de datos
#   consolidada a partir de los listados PDF de COFEPRIS. Carga los CSVs
#   extraidos, estandariza variables, asigna sexenios, y genera la base
#   de datos maestra lista para analisis.
################################################################################

# ==============================================================================
# PAQUETES NECESARIOS
# ==============================================================================
# Instalar si no estan disponibles:
# install.packages(c("tidyverse", "readxl", "writexl", "janitor", "lubridate",
#                     "stringr", "here", "skimr"))

library(tidyverse)    # Manipulacion y visualizacion de datos
library(readxl)       # Lectura de archivos Excel
library(writexl)      # Escritura de archivos Excel
library(janitor)      # Limpieza de nombres de columnas
library(lubridate)    # Manejo de fechas
library(stringr)      # Manipulacion de cadenas de texto
library(here)         # Rutas relativas del proyecto
library(skimr)        # Resumen estadistico descriptivo

# ==============================================================================
# INSTRUCCIONES DE USO
# ==============================================================================
# 1. Colocar todos los CSVs fuente en la carpeta "datos_crudos/"
#    - registros_otorgados_consolidado.csv (9,328 registros, 2001-2025)
#    - registros_cancelados.csv (1,058 registros, 2015-2025)
#    - registros_revocados.csv (847 registros, 2013-2025)
#    - registros_prorrogados.csv (9,140 registros, 2011-2020)
#    - modificaciones_registros.csv (1,962 registros, 2011-2016)
#    - registros_huerfanos.csv (534 registros, 2009-2024)
#
# 2. Ejecutar este script seccion por seccion
# 3. La salida se guarda en "datos_curados/"
#
# FUENTES DE DATOS:
#   - Carpeta Alopaticos de Dropbox (PDFs COFEPRIS)
#   - Archivo consolidado: Alop_otorgados_2001-2025.xlsx
#   - 128 PDFs procesados de 6 subcarpetas
# ==============================================================================

# ==============================================================================
# 0. CONFIGURACION DE RUTAS
# ==============================================================================
dir_crudos  <- "datos_crudos"
dir_curados <- "datos_curados"
dir.create(dir_curados, showWarnings = FALSE, recursive = TRUE)

# ==============================================================================
# 1. CARGA DE DATOS FUENTE
# ==============================================================================
cat("=== FASE 1: Carga de datos fuente ===\n")

# Registros otorgados (fuente principal)
df_otorgados <- read_csv(
  file.path(dir_crudos, "registros_otorgados_consolidado.csv"),
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
) %>%
  mutate(
    tipo_accion = "otorgado",
    anio = anio_otorgamiento,
    clasificacion = clasificacion_art226
  ) %>%
  select(registro_sanitario, titular, denominacion_distintiva,
         denominacion_generica, forma_farmaceutica, clasificacion,
         vigencia, tipo_accion, anio, fuente, tipo_medicamento)

cat(sprintf("  Otorgados: %d registros\n", nrow(df_otorgados)))

# Cancelados
df_cancelados <- read_csv(
  file.path(dir_crudos, "registros_cancelados.csv"),
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
) %>% mutate(tipo_medicamento = NA_character_)
cat(sprintf("  Cancelados: %d registros\n", nrow(df_cancelados)))

# Revocados
df_revocados <- read_csv(
  file.path(dir_crudos, "registros_revocados.csv"),
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
) %>% mutate(tipo_medicamento = NA_character_)
cat(sprintf("  Revocados: %d registros\n", nrow(df_revocados)))

# Prorrogados
df_prorrogados <- read_csv(
  file.path(dir_crudos, "registros_prorrogados.csv"),
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
) %>% mutate(tipo_medicamento = NA_character_)
cat(sprintf("  Prorrogados: %d registros\n", nrow(df_prorrogados)))

# Modificaciones
df_modificaciones <- read_csv(
  file.path(dir_crudos, "modificaciones_registros.csv"),
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
) %>% mutate(tipo_medicamento = NA_character_)
cat(sprintf("  Modificaciones: %d registros\n", nrow(df_modificaciones)))

# Huerfanos
df_huerfanos <- read_csv(
  file.path(dir_crudos, "registros_huerfanos.csv"),
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
) %>% mutate(tipo_medicamento = NA_character_)
cat(sprintf("  Huerfanos: %d registros\n", nrow(df_huerfanos)))

# ==============================================================================
# 2. CONSOLIDACION EN BASE DE DATOS MAESTRA
# ==============================================================================
cat("\n=== FASE 2: Consolidacion ===\n")

columnas_std <- c("registro_sanitario", "titular", "denominacion_distintiva",
                  "denominacion_generica", "forma_farmaceutica", "clasificacion",
                  "vigencia", "tipo_accion", "anio", "fuente", "tipo_medicamento")

db_master <- bind_rows(
  df_otorgados %>% select(all_of(columnas_std)),
  df_cancelados %>% select(all_of(columnas_std)),
  df_revocados %>% select(all_of(columnas_std)),
  df_prorrogados %>% select(all_of(columnas_std)),
  df_modificaciones %>% select(all_of(columnas_std)),
  df_huerfanos %>% select(all_of(columnas_std))
)

cat(sprintf("  Total consolidado: %d registros\n", nrow(db_master)))

# ==============================================================================
# 3. LIMPIEZA Y ESTANDARIZACION
# ==============================================================================
cat("\n=== FASE 3: Limpieza y estandarizacion ===\n")

db_master <- db_master %>%
  mutate(
    # Limpiar espacios y saltos de linea
    across(where(is.character), ~ str_replace_all(.x, "\\s+", " ") %>% str_trim()),
    # Convertir "nan" y "None" a NA
    across(where(is.character), ~ if_else(.x %in% c("nan", "None", "NaN", ""), NA_character_, .x)),
    # Asegurar anio es numerico
    anio = as.integer(anio)
  )

# Extraer anio del registro sanitario (patron: XXXMYYYY o XXXMYY)
db_master <- db_master %>%
  mutate(
    anio_registro = case_when(
      str_detect(registro_sanitario, "M\\d{4}") ~
        as.integer(str_extract(registro_sanitario, "(?<=M)\\d{4}")),
      str_detect(registro_sanitario, "M\\d{2}$") ~ {
        yr <- as.integer(str_extract(registro_sanitario, "\\d{2}$"))
        if_else(yr > 50, 1900L + yr, 2000L + yr)
      },
      TRUE ~ NA_integer_
    )
  )

# ==============================================================================
# 4. ASIGNACION DE SEXENIOS
# ==============================================================================
cat("\n=== FASE 4: Asignacion de sexenios ===\n")

db_master <- db_master %>%
  mutate(
    sexenio = case_when(
      is.na(anio) ~ "Desconocido",
      anio < 1994  ~ "Pre-1994",
      anio <= 2000 ~ "1994-2000 Zedillo",
      anio <= 2006 ~ "2000-2006 Fox",
      anio <= 2012 ~ "2006-2012 Calderon",
      anio <= 2018 ~ "2012-2018 Pena Nieto",
      anio <= 2024 ~ "2018-2024 AMLO",
      TRUE         ~ "2024-2030 Sheinbaum"
    ),
    sexenio = factor(sexenio, levels = c(
      "Pre-1994", "1994-2000 Zedillo", "2000-2006 Fox",
      "2006-2012 Calderon", "2012-2018 Pena Nieto",
      "2018-2024 AMLO", "2024-2030 Sheinbaum", "Desconocido"
    ))
  )

# ==============================================================================
# 5. CLASIFICACION DE TIPO DE ACCION SIMPLIFICADA
# ==============================================================================
db_master <- db_master %>%
  mutate(
    tipo_accion_grupo = case_when(
      str_detect(tipo_accion, "otorgado")    ~ "Otorgado",
      str_detect(tipo_accion, "cancelado")   ~ "Cancelado",
      str_detect(tipo_accion, "revocado")    ~ "Revocado",
      str_detect(tipo_accion, "prorrogado")  ~ "Prorrogado",
      str_detect(tipo_accion, "modificacion") ~ "Modificado",
      str_detect(tipo_accion, "huerfano")    ~ "Huerfano",
      str_detect(tipo_accion, "vigente")     ~ "Vigente",
      TRUE ~ "Otro"
    )
  )

# ==============================================================================
# 6. RESUMEN Y VALIDACION
# ==============================================================================
cat("\n=== FASE 5: Resumen y validacion ===\n")

cat("\nDistribucion por tipo de accion:\n")
print(table(db_master$tipo_accion_grupo))

cat("\nDistribucion por sexenio:\n")
print(table(db_master$sexenio))

cat("\nRegistros otorgados por anio:\n")
print(
  db_master %>%
    filter(tipo_accion == "otorgado") %>%
    count(anio) %>%
    arrange(anio)
)

cat("\nCompletitud de datos:\n")
completitud <- db_master %>%
  summarise(
    across(everything(), ~ sum(!is.na(.x)) / n() * 100)
  ) %>%
  pivot_longer(everything(), names_to = "variable", values_to = "pct_completo") %>%
  arrange(desc(pct_completo))
print(completitud, n = 20)

# ==============================================================================
# 7. GUARDAR BASE DE DATOS CURADA
# ==============================================================================
cat("\n=== FASE 6: Guardado ===\n")

write_csv(db_master, file.path(dir_curados, "base_datos_maestra_alopaticos.csv"))
write_xlsx(db_master, file.path(dir_curados, "base_datos_maestra_alopaticos.xlsx"))

# Guardar metadatos
metadata <- tibble(
  campo = c("total_registros", "fecha_generacion", "fuentes_procesadas",
            "rango_anios", "tipos_accion"),
  valor = c(
    as.character(nrow(db_master)),
    as.character(Sys.time()),
    "128 PDFs de 6 subcarpetas COFEPRIS + 1 XLSX consolidado",
    paste(range(db_master$anio, na.rm = TRUE), collapse = " - "),
    paste(unique(db_master$tipo_accion_grupo), collapse = ", ")
  )
)
write_csv(metadata, file.path(dir_curados, "metadatos_base_datos.csv"))

cat(sprintf("\nBase de datos guardada: %d registros\n", nrow(db_master)))
cat("Archivos generados:\n")
cat("  - datos_curados/base_datos_maestra_alopaticos.csv\n")
cat("  - datos_curados/base_datos_maestra_alopaticos.xlsx\n")
cat("  - datos_curados/metadatos_base_datos.csv\n")
cat("\n=== CURADO COMPLETADO ===\n")
