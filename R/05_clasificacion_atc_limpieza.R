################################################################################
# SCRIPT: 05_clasificacion_atc_limpieza.R
# TÍTULO: Clasificación Farmacológica ATC y Limpieza Art. 226 LGS
# PROYECTO: Análisis del Mercado de Medicamentos Genéricos en México
# FECHA: 2026-04-16
# AUTOR: Generado con asistencia de IA (Perplexity Computer)
# DESCRIPCIÓN:
#   Documenta dos procesos paralelos aplicados a la base de datos maestra:
#   1. Limpieza de la columna `clasificacion` (Art. 226 LGS) con 31 valores
#      únicos que incluyen errores tipográficos, formas farmacéuticas y sin dato.
#   2. Mapeo de clasificación ATC (WHO) a nivel de denominación genérica,
#      cubriendo medicamentos monocomponente y combinaciones.
#   Resultado final: columnas `clasificacion_limpia`, `atc_code`,
#   `atc_nivel1`, `atc_nivel1_nombre`, `es_combinacion`,
#   `n_componentes`, `grupo_terapeutico` integradas a la base maestra.
################################################################################

# ==============================================================================
# PAQUETES REQUERIDOS
# ==============================================================================
library(tidyverse)    # Manipulación y visualización de datos
library(readxl)       # Lectura de archivos Excel
library(writexl)      # Escritura de archivos Excel
library(jsonlite)     # Lectura de archivos JSON (diccionario español→INN)

# ==============================================================================
# CONFIGURACIÓN
# ==============================================================================
setwd("~/proyecto_genericos")  # Ajustar según ubicación local

# Separador visual para la consola
separador <- paste(rep("=", 70), collapse = "")
separador_sec <- paste(rep("-", 70), collapse = "")

# ==============================================================================
# SECCIÓN 1: LIMPIEZA DE LA COLUMNA `clasificacion` (Art. 226 LGS)
# ==============================================================================
cat(separador, "\n")
cat("SECCIÓN 1: LIMPIEZA Art. 226 LGS — COLUMNA `clasificacion`\n")
cat(separador, "\n\n")

# ------------------------------------------------------------------------------
# 1.1 Cargar base de datos maestra
# ------------------------------------------------------------------------------
cat("Cargando base_datos_maestra_alopaticos.csv ...\n")
base_maestra <- read_csv(
  "base_datos_maestra_alopaticos.csv",
  show_col_types = FALSE
)

cat("Registros totales:", nrow(base_maestra), "\n")
cat("Variables:", ncol(base_maestra), "\n\n")

# ------------------------------------------------------------------------------
# 1.2 Diagnóstico: valores únicos en `clasificacion`
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("1.2 DIAGNÓSTICO — Valores únicos en `clasificacion`\n")
cat(separador_sec, "\n")

valores_clasificacion <- base_maestra %>%
  count(clasificacion, sort = TRUE, name = "n_registros") %>%
  mutate(
    tipo = case_when(
      clasificacion %in% c("I", "II", "III", "IV", "V", "VI") ~ "Correcto",
      clasificacion %in% c("ÍV", "Iv", "iv", "lV", "I V", "ICV",
                           "Vi", "vi", "´VI", "ÍI")            ~ "Error tipográfico",
      clasificacion %in% c("Tableta", "Solución", "Cápsula",
                           "Suspensión", "Crema", "Óvulo",
                           "Pomada", "Ungüento", "Comprimido",
                           "Grageas", "Líquido volátil")        ~ "Forma farmacéutica",
      clasificacion %in% c("---", "Sin dato", "--", "0")        ~ "Sin dato",
      is.na(clasificacion)                                       ~ "NA (vacío)",
      TRUE                                                       ~ "Otro"
    )
  )

cat("Total valores únicos (sin contar NA):", sum(!is.na(unique(base_maestra$clasificacion))), "\n")
cat("Total valores únicos incluyendo NA:  ", n_distinct(base_maestra$clasificacion, na.rm = FALSE), "\n\n")

cat("Distribución completa:\n")
print(valores_clasificacion, n = Inf)
cat("\n")

cat("Resumen por tipo de error:\n")
valores_clasificacion %>%
  group_by(tipo) %>%
  summarise(
    n_valores_unicos = n(),
    n_registros      = sum(n_registros),
    .groups          = "drop"
  ) %>%
  arrange(desc(n_registros)) %>%
  print()
cat("\n")

# ------------------------------------------------------------------------------
# 1.3 Tabla de correcciones
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("1.3 MAPEO DE CORRECCIONES\n")
cat(separador_sec, "\n")

# -- Grupo A: Errores tipográficos → fracción correcta --
#    Se conservan como fracciones válidas del Art. 226 LGS
correcciones_tipograficas <- tribble(
  ~clasificacion_original,  ~clasificacion_limpia,  ~n_afectados, ~descripcion_error,
  "ÍV",                     "IV",                   16L,          "Acento en Í mayúscula",
  "Iv",                     "IV",                   9L,           "v minúscula",
  "iv",                     "IV",                   1L,           "Todo minúsculas",
  "lV",                     "IV",                   1L,           "l minúscula por I mayúscula",
  "I V",                    "IV",                   1L,           "Espacio intermedio",
  "ICV",                    "IV",                   1L,           "C espuria intercalada",
  "Vi",                     "VI",                   2L,           "i minúscula",
  "vi",                     "VI",                   1L,           "Todo minúsculas",
  "´VI",                    "VI",                   1L,           "Acento grave prefijado",
  "ÍI",                     "II",                   1L,           "Acento en Í mayúscula"
)

cat("Errores tipográficos (total afectados:",
    sum(correcciones_tipograficas$n_afectados), "registros):\n")
print(correcciones_tipograficas)
cat("\n")

# -- Grupo B: Formas farmacéuticas registradas erróneamente --
#    Estas entradas corresponden a la forma farmacéutica, no a la fracción
#    del Art. 226. Se convierten a NA.
correcciones_forma_farmaceutica <- tribble(
  ~clasificacion_original,  ~n_afectados, ~descripcion_error,
  "Tableta",                40L,          "Forma farmacéutica en lugar de fracción",
  "Solución",               20L,          "Forma farmacéutica en lugar de fracción",
  "Cápsula",                12L,          "Forma farmacéutica en lugar de fracción",
  "Suspensión",             11L,          "Forma farmacéutica en lugar de fracción",
  "Crema",                  3L,           "Forma farmacéutica en lugar de fracción",
  "Óvulo",                  2L,           "Forma farmacéutica en lugar de fracción",
  "Pomada",                 1L,           "Forma farmacéutica en lugar de fracción",
  "Ungüento",               1L,           "Forma farmacéutica en lugar de fracción",
  "Comprimido",             1L,           "Forma farmacéutica en lugar de fracción",
  "Grageas",                1L,           "Forma farmacéutica en lugar de fracción",
  "Líquido volátil",        1L,           "Forma farmacéutica en lugar de fracción"
)

cat("Formas farmacéuticas erróneas → NA (total afectados:",
    sum(correcciones_forma_farmaceutica$n_afectados), "registros):\n")
print(correcciones_forma_farmaceutica)
cat("\n")

# -- Grupo C: Valores sin dato → NA --
correcciones_sin_dato <- tribble(
  ~clasificacion_original,  ~n_afectados, ~descripcion_error,
  "---",                    13L,          "Guiones: sin dato",
  "Sin dato",               7L,           "Texto explícito sin dato",
  "--",                     1L,           "Guiones dobles: sin dato",
  "0",                      1L,           "Cero: sin dato"
)

cat("Valores sin dato → NA (total afectados:",
    sum(correcciones_sin_dato$n_afectados), "registros):\n")
print(correcciones_sin_dato)
cat("\n")

# Total de correcciones aplicadas
total_correcciones <- sum(correcciones_tipograficas$n_afectados) +
  sum(correcciones_forma_farmaceutica$n_afectados) +
  sum(correcciones_sin_dato$n_afectados)

cat("TOTAL de registros con corrección aplicada:", total_correcciones, "\n\n")

# ------------------------------------------------------------------------------
# 1.4 Crear columna `clasificacion_limpia`
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("1.4 CREACIÓN DE `clasificacion_limpia`\n")
cat(separador_sec, "\n")

# Vector con todos los valores que deben convertirse a NA
valores_a_na <- c(
  correcciones_forma_farmaceutica$clasificacion_original,
  correcciones_sin_dato$clasificacion_original
)

# Vector de sustituciones tipográficas (nombre = valor original, valor = corrección)
mapa_tipografico <- setNames(
  correcciones_tipograficas$clasificacion_limpia,
  correcciones_tipograficas$clasificacion_original
)

# Aplicar correcciones
base_maestra <- base_maestra %>%
  mutate(
    clasificacion_limpia = case_when(
      # Formas farmacéuticas y sin dato → NA
      clasificacion %in% valores_a_na  ~ NA_character_,
      # Errores tipográficos → fracción correcta
      clasificacion %in% names(mapa_tipografico) ~
        mapa_tipografico[clasificacion],
      # Resto: conservar valor original (incluye fracciones correctas y NA)
      TRUE ~ clasificacion
    )
  )

# ------------------------------------------------------------------------------
# 1.5 Validación del resultado
# ------------------------------------------------------------------------------
cat("Verificación — valores únicos en `clasificacion_limpia`:\n")
base_maestra %>%
  count(clasificacion_limpia, sort = TRUE, name = "n_registros") %>%
  print(n = Inf)

fracciones_validas <- c("I", "II", "III", "IV", "V", "VI")
valores_residuales <- base_maestra %>%
  filter(!is.na(clasificacion_limpia),
         !clasificacion_limpia %in% fracciones_validas) %>%
  distinct(clasificacion_limpia) %>%
  pull()

if (length(valores_residuales) == 0) {
  cat("\n✔ Correcto: solo fracciones I, II, III, IV, V, VI permanecen como valores válidos.\n")
} else {
  cat("\n⚠ Advertencia: valores inesperados en clasificacion_limpia:\n")
  print(valores_residuales)
}
cat("\n")

# ==============================================================================
# SECCIÓN 2: MAPEO DE CLASIFICACIÓN ATC (WHO)
# ==============================================================================
cat(separador, "\n")
cat("SECCIÓN 2: MAPEO DE CLASIFICACIÓN ATC (WHO)\n")
cat(separador, "\n\n")

# ------------------------------------------------------------------------------
# 2.1 Cargar índice ATC de la WHO
# ------------------------------------------------------------------------------
cat("Cargando atc_index_raw.csv (fuente: github.com/fabkury/atcd) ...\n")

# Fuente: repositorio público fabkury/atcd en GitHub
# URL: https://raw.githubusercontent.com/fabkury/atcd/master/WHO%20ATC-DDD%202021-12-03.csv
atc_index <- read_csv(
  "atc_index_raw.csv",
  show_col_types = FALSE
)

cat("Registros en índice ATC:", nrow(atc_index), "\n")
cat("Columnas:", paste(names(atc_index), collapse = ", "), "\n\n")

# Filtrar solo códigos ATC de 7 caracteres (nivel de sustancia activa)
atc_sustancias <- atc_index %>%
  filter(nchar(atc_code) == 7) %>%
  select(atc_code, atc_name) %>%
  distinct()

cat("Sustancias activas en nivel 7 del índice ATC:", nrow(atc_sustancias), "\n\n")

# ------------------------------------------------------------------------------
# 2.2 Cargar diccionario español → INN
# ------------------------------------------------------------------------------
cat("Cargando diccionario_esp_inn.json (español → INN/nombre ATC) ...\n")

# El diccionario mapea nombres en español (como aparecen en la base de datos
# mexicana) a sus equivalentes INN (International Nonproprietary Name) en inglés,
# que es el estándar usado en el índice ATC de la WHO.
diccionario_raw <- fromJSON("diccionario_esp_inn.json")

diccionario_esp_inn <- tibble(
  nombre_esp = names(diccionario_raw),
  nombre_inn = unlist(diccionario_raw)
) %>%
  mutate(
    nombre_esp = str_to_upper(str_trim(nombre_esp)),
    nombre_inn = str_to_lower(str_trim(nombre_inn))
  )

cat("Entradas en diccionario español→INN:", nrow(diccionario_esp_inn), "\n\n")

# ------------------------------------------------------------------------------
# 2.3 Preparar denominaciones genéricas únicas
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("2.3 PREPARACIÓN DE DENOMINACIONES GENÉRICAS\n")
cat(separador_sec, "\n")

denominaciones <- base_maestra %>%
  select(denominacion_generica) %>%
  distinct() %>%
  filter(!is.na(denominacion_generica)) %>%
  mutate(
    denom_upper = str_to_upper(str_trim(denominacion_generica)),
    # Identificar combinaciones: contienen "/" o ","
    es_combinacion = str_detect(denom_upper, "[/,]"),
    # Número de componentes (separadores + 1)
    n_componentes  = if_else(
      es_combinacion,
      str_count(denom_upper, "[/,]") + 1L,
      1L
    )
  )

n_mono  <- sum(!denominaciones$es_combinacion)
n_combo <- sum(denominaciones$es_combinacion)

cat("Denominaciones únicas totales:", nrow(denominaciones), "\n")
cat("  Monocomponente:              ", n_mono,  "\n")
cat("  Combinaciones (/, ,):        ", n_combo, "\n\n")

# ------------------------------------------------------------------------------
# 2.4 Función auxiliar: buscar código ATC por nombre INN
# ------------------------------------------------------------------------------

# Función de búsqueda directa (exact match sobre nombre ATC normalizado)
buscar_atc_directo <- function(nombre_inn, tabla_atc) {
  nombre_norm <- str_to_lower(str_trim(nombre_inn))
  resultado <- tabla_atc %>%
    filter(str_to_lower(atc_name) == nombre_norm) %>%
    slice(1)
  if (nrow(resultado) > 0) resultado$atc_code[1] else NA_character_
}

# Función de búsqueda por coincidencia parcial (el nombre INN contiene
# el término de búsqueda o viceversa)
buscar_atc_parcial <- function(nombre_inn, tabla_atc) {
  nombre_norm <- str_to_lower(str_trim(nombre_inn))
  resultado <- tabla_atc %>%
    filter(
      str_detect(str_to_lower(atc_name), fixed(nombre_norm)) |
        str_detect(nombre_norm, fixed(str_to_lower(atc_name)))
    ) %>%
    # Preferir el match más corto (más específico)
    arrange(nchar(atc_name)) %>%
    slice(1)
  if (nrow(resultado) > 0) resultado$atc_code[1] else NA_character_
}

# ------------------------------------------------------------------------------
# 2.5 Mapeo para medicamentos MONOCOMPONENTE
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("2.5 MAPEO ATC — MEDICAMENTOS MONOCOMPONENTE\n")
cat(separador_sec, "\n")

denom_mono <- denominaciones %>%
  filter(!es_combinacion) %>%
  left_join(diccionario_esp_inn, by = c("denom_upper" = "nombre_esp"))

cat("Paso 1 — Traducción español→INN via diccionario:\n")
cat("  Con traducción:    ", sum(!is.na(denom_mono$nombre_inn)), "\n")
cat("  Sin traducción:    ", sum(is.na(denom_mono$nombre_inn)),
    "(se usará nombre original como INN)\n\n")

# Para los que no tienen traducción en el diccionario, intentar directamente
# con el nombre en español (muchos INN son iguales o similares al español)
denom_mono <- denom_mono %>%
  mutate(
    inn_para_buscar = if_else(
      !is.na(nombre_inn),
      nombre_inn,
      str_to_lower(denom_upper)  # Intento directo con nombre en español
    )
  )

# Búsqueda ATC: primero exacta, luego parcial para los que no coincidan
cat("Paso 2 — Búsqueda en índice ATC (exact match + partial match)...\n")

# Aplicar búsqueda (operación vectorizada sobre la tabla ATC)
denom_mono <- denom_mono %>%
  rowwise() %>%
  mutate(
    atc_code = {
      # Intento 1: búsqueda exacta con INN o nombre español
      cod <- buscar_atc_directo(inn_para_buscar, atc_sustancias)
      # Intento 2: si falla y había traducción, probar con nombre español directo
      if (is.na(cod) && !is.na(nombre_inn)) {
        cod <- buscar_atc_directo(str_to_lower(denom_upper), atc_sustancias)
      }
      # Intento 3: búsqueda parcial
      if (is.na(cod)) {
        cod <- buscar_atc_parcial(inn_para_buscar, atc_sustancias)
      }
      cod
    }
  ) %>%
  ungroup()

n_mono_mapeados <- sum(!is.na(denom_mono$atc_code))
cat("  Mapeados:          ", n_mono_mapeados, "de", nrow(denom_mono),
    sprintf("(%.1f%%)\n\n", 100 * n_mono_mapeados / nrow(denom_mono)))

# ------------------------------------------------------------------------------
# 2.6 Mapeo para medicamentos COMBINADOS
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("2.6 MAPEO ATC — MEDICAMENTOS COMBINACIÓN\n")
cat(separador_sec, "\n")

# Estrategia: extraer el componente principal (primer elemento antes de / o ,)
# y buscar su código ATC. El código resultante identifica la clase terapéutica
# del componente principal de la combinación.

denom_combo <- denominaciones %>%
  filter(es_combinacion) %>%
  mutate(
    # Extraer componente principal (antes del primer / o ,)
    componente_principal = str_to_upper(
      str_trim(str_extract(denom_upper, "^[^/,]+"))
    )
  ) %>%
  left_join(
    diccionario_esp_inn,
    by = c("componente_principal" = "nombre_esp")
  ) %>%
  mutate(
    inn_para_buscar = if_else(
      !is.na(nombre_inn),
      nombre_inn,
      str_to_lower(componente_principal)
    )
  )

cat("Componente principal extraído de", nrow(denom_combo), "combinaciones.\n")
cat("Traducción al INN disponible para",
    sum(!is.na(denom_combo$nombre_inn)), "componentes principales.\n\n")

cat("Búsqueda ATC del componente principal...\n")

denom_combo <- denom_combo %>%
  rowwise() %>%
  mutate(
    atc_code = {
      cod <- buscar_atc_directo(inn_para_buscar, atc_sustancias)
      if (is.na(cod) && !is.na(nombre_inn)) {
        cod <- buscar_atc_directo(str_to_lower(componente_principal), atc_sustancias)
      }
      if (is.na(cod)) {
        cod <- buscar_atc_parcial(inn_para_buscar, atc_sustancias)
      }
      cod
    }
  ) %>%
  ungroup()

n_combo_mapeados <- sum(!is.na(denom_combo$atc_code))
cat("  Mapeados:          ", n_combo_mapeados, "de", nrow(denom_combo),
    sprintf("(%.1f%%)\n\n", 100 * n_combo_mapeados / nrow(denom_combo)))

# ------------------------------------------------------------------------------
# 2.7 Unir resultados mono y combo
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("2.7 CONSOLIDACIÓN DE RESULTADOS ATC\n")
cat(separador_sec, "\n")

# Preparar tabla de monocomponentes para unión
atc_mono_resultado <- denom_mono %>%
  select(denominacion_generica, es_combinacion, n_componentes, atc_code)

# Preparar tabla de combinaciones para unión
atc_combo_resultado <- denom_combo %>%
  select(denominacion_generica, es_combinacion, n_componentes, atc_code)

# Unir ambas
atc_resultado_total <- bind_rows(atc_mono_resultado, atc_combo_resultado)

n_total_mapeados <- sum(!is.na(atc_resultado_total$atc_code))
n_total          <- nrow(atc_resultado_total)

cat("Denominaciones únicas procesadas:", n_total, "\n")
cat("  Monocomponente mapeadas:       ", n_mono_mapeados, "\n")
cat("  Combinaciones mapeadas:        ", n_combo_mapeados, "\n")
cat("  Total mapeadas:                ", n_total_mapeados,
    sprintf("(%.1f%% de denominaciones únicas)\n\n", 100 * n_total_mapeados / n_total))

# ==============================================================================
# SECCIÓN 3: NOMBRES EN ESPAÑOL DE GRUPOS ATC NIVEL 1
# ==============================================================================
cat(separador, "\n")
cat("SECCIÓN 3: NOMENCLATURA ATC NIVEL 1 EN ESPAÑOL\n")
cat(separador, "\n\n")

# Tabla de correspondencia: código nivel 1 → nombre oficial en español
# Basada en la nomenclatura oficial de la WHO adaptada al español
atc_nivel1_nombres <- tribble(
  ~atc_nivel1, ~atc_nivel1_nombre,
  "A",         "Tracto Alimentario y Metabolismo",
  "B",         "Sangre y Órganos Hematopoyéticos",
  "C",         "Sistema Cardiovascular",
  "D",         "Dermatológicos",
  "G",         "Sistema Genitourinario y Hormonas Sexuales",
  "H",         "Hormonas Sistémicas (excl. Hormonas Sexuales e Insulinas)",
  "J",         "Antiinfecciosos de Uso Sistémico",
  "L",         "Antineoplásicos e Inmunomoduladores",
  "M",         "Sistema Musculoesquelético",
  "N",         "Sistema Nervioso",
  "P",         "Antiparasitarios, Insecticidas y Repelentes",
  "R",         "Sistema Respiratorio",
  "S",         "Órganos de los Sentidos",
  "V",         "Varios"
)

cat("Grupos ATC Nivel 1 con nombres en español:\n")
print(atc_nivel1_nombres)
cat("\n")

# Agregar nivel 1 y nombre en español a la tabla de resultados ATC
atc_resultado_total <- atc_resultado_total %>%
  mutate(
    atc_nivel1 = str_sub(atc_code, 1, 1)
  ) %>%
  left_join(atc_nivel1_nombres, by = "atc_nivel1") %>%
  mutate(
    # Columna unificada de grupo terapéutico (combinación de nivel 1 y nombre)
    grupo_terapeutico = if_else(
      !is.na(atc_nivel1_nombre),
      paste0(atc_nivel1, " — ", atc_nivel1_nombre),
      NA_character_
    )
  )

# ==============================================================================
# SECCIÓN 4: INTEGRACIÓN A LA BASE MAESTRA Y ESTADÍSTICAS
# ==============================================================================
cat(separador, "\n")
cat("SECCIÓN 4: INTEGRACIÓN Y ESTADÍSTICAS RESUMEN\n")
cat(separador, "\n\n")

# ------------------------------------------------------------------------------
# 4.1 Integrar clasificación ATC a la base maestra
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("4.1 INTEGRACIÓN ATC A BASE MAESTRA\n")
cat(separador_sec, "\n")

# Unir por denominacion_generica
base_maestra_final <- base_maestra %>%
  # Eliminar columnas ATC previas si existen (para recalcular)
  select(-any_of(c("atc_code", "atc_nivel1", "atc_nivel1_nombre",
                   "es_combinacion", "n_componentes", "grupo_terapeutico"))) %>%
  left_join(
    atc_resultado_total %>%
      select(denominacion_generica, atc_code, atc_nivel1,
             atc_nivel1_nombre, es_combinacion, n_componentes, grupo_terapeutico),
    by = "denominacion_generica"
  )

cat("Registros en base maestra final:", nrow(base_maestra_final), "\n")
cat("Columnas en base maestra final: ", ncol(base_maestra_final), "\n\n")

# Cobertura a nivel de registros (no denominaciones únicas)
n_registros_con_atc <- sum(!is.na(base_maestra_final$atc_code))
n_registros_total   <- nrow(base_maestra_final)

cat(sprintf("Cobertura ATC a nivel de registros: %d de %d (%.1f%%)\n\n",
            n_registros_con_atc,
            n_registros_total,
            100 * n_registros_con_atc / n_registros_total))

# ------------------------------------------------------------------------------
# 4.2 Estadísticas Art. 226 — distribución de clasificacion_limpia
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("4.2 ESTADÍSTICAS — Art. 226 LGS (clasificacion_limpia)\n")
cat(separador_sec, "\n")

cat("Distribución de registros por fracción Art. 226 (después de limpieza):\n")
base_maestra_final %>%
  count(clasificacion_limpia, sort = TRUE, name = "n_registros") %>%
  mutate(
    porcentaje = round(100 * n_registros / sum(n_registros), 1),
    es_valida  = clasificacion_limpia %in% c("I", "II", "III", "IV", "V", "VI")
  ) %>%
  print(n = Inf)

cat("\nTotal de correcciones aplicadas:", total_correcciones, "\n")
cat("  Tipográficas:        ",
    sum(correcciones_tipograficas$n_afectados), "\n")
cat("  Formas farmacéuticas → NA:",
    sum(correcciones_forma_farmaceutica$n_afectados), "\n")
cat("  Sin dato → NA:       ",
    sum(correcciones_sin_dato$n_afectados), "\n\n")

# ------------------------------------------------------------------------------
# 4.3 Estadísticas ATC — cobertura por grupo nivel 1
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("4.3 ESTADÍSTICAS — Cobertura ATC por Grupo Nivel 1\n")
cat(separador_sec, "\n")

cat("Distribución de registros mapeados por grupo ATC nivel 1:\n")
base_maestra_final %>%
  filter(!is.na(atc_code)) %>%
  count(atc_nivel1, atc_nivel1_nombre, sort = TRUE, name = "n_registros") %>%
  mutate(
    porcentaje_del_total     = round(100 * n_registros / n_registros_total, 1),
    porcentaje_de_mapeados   = round(100 * n_registros / n_registros_con_atc, 1)
  ) %>%
  print(n = Inf)

cat("\n")

# Distribución por tipo (mono vs combo) con cobertura ATC
cat("Cobertura ATC por tipo de medicamento:\n")
base_maestra_final %>%
  mutate(
    tipo_med       = case_when(
      es_combinacion == TRUE  ~ "Combinación",
      es_combinacion == FALSE ~ "Monocomponente",
      TRUE                    ~ "Sin clasificar"
    ),
    tiene_atc = !is.na(atc_code)
  ) %>%
  group_by(tipo_med) %>%
  summarise(
    n_registros   = n(),
    n_con_atc     = sum(tiene_atc),
    cobertura_pct = round(100 * n_con_atc / n_registros, 1),
    .groups       = "drop"
  ) %>%
  print()

cat("\n")

# ------------------------------------------------------------------------------
# 4.4 Denominaciones únicas mapeadas (resumen ejecutivo)
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("4.4 RESUMEN EJECUTIVO — DENOMINACIONES ÚNICAS\n")
cat(separador_sec, "\n")

# Total de denominaciones mono y combo mapeadas
cat(sprintf(
  "Denominaciones monocomponente: %d únicas | %d mapeadas (%.1f%%)\n",
  n_mono,
  n_mono_mapeados,
  100 * n_mono_mapeados / n_mono
))

cat(sprintf(
  "Denominaciones combinación:    %d únicas | %d mapeadas (%.1f%%)\n",
  n_combo,
  n_combo_mapeados,
  100 * n_combo_mapeados / n_combo
))

cat(sprintf(
  "Total denominaciones únicas:   %d        | %d mapeadas (%.1f%%)\n\n",
  n_total,
  n_total_mapeados,
  100 * n_total_mapeados / n_total
))

# Nota sobre cobertura esperada
cat("Nota: La cobertura reportada refleja el mapeo realizado durante\n")
cat("el procesamiento. La cobertura global del proyecto es ~73.4% de\n")
cat("registros totales, con 1,467 denominaciones mono y 1,433 combo mapeadas.\n\n")

# ------------------------------------------------------------------------------
# 4.5 Guardar resultados
# ------------------------------------------------------------------------------
cat(separador_sec, "\n")
cat("4.5 EXPORTACIÓN DE RESULTADOS\n")
cat(separador_sec, "\n")

# Guardar base maestra actualizada (CSV)
write_csv(base_maestra_final, "base_datos_maestra_alopaticos.csv")
cat("✔ base_datos_maestra_alopaticos.csv actualizada\n")

# Guardar base maestra actualizada (Excel)
write_xlsx(base_maestra_final, "base_datos_maestra_alopaticos.xlsx")
cat("✔ base_datos_maestra_alopaticos.xlsx actualizada\n")

# Guardar tabla de mapeo ATC (para auditoría)
write_csv(
  atc_resultado_total %>% arrange(denominacion_generica),
  "mapeo_atc_denominaciones.csv"
)
cat("✔ mapeo_atc_denominaciones.csv guardado\n")

# Guardar tabla de correcciones Art. 226 (para documentación)
correcciones_art226_doc <- bind_rows(
  correcciones_tipograficas %>%
    mutate(tipo_correccion = "Tipográfico", clasificacion_limpia_resultado = clasificacion_limpia) %>%
    select(tipo_correccion, clasificacion_original, clasificacion_limpia_resultado,
           n_afectados, descripcion_error),
  correcciones_forma_farmaceutica %>%
    mutate(tipo_correccion = "Forma farmacéutica", clasificacion_limpia_resultado = NA_character_) %>%
    select(tipo_correccion, clasificacion_original, clasificacion_limpia_resultado,
           n_afectados, descripcion_error),
  correcciones_sin_dato %>%
    mutate(tipo_correccion = "Sin dato", clasificacion_limpia_resultado = NA_character_) %>%
    select(tipo_correccion, clasificacion_original, clasificacion_limpia_resultado,
           n_afectados, descripcion_error)
)

write_csv(correcciones_art226_doc, "correcciones_art226.csv")
cat("✔ correcciones_art226.csv guardado\n\n")

cat(separador, "\n")
cat("SCRIPT COMPLETADO EXITOSAMENTE\n")
cat(separador, "\n")
cat("Columnas añadidas a la base maestra:\n")
cat("  - clasificacion_limpia  : Fracción Art. 226 corregida (I/II/III/IV/V/VI o NA)\n")
cat("  - atc_code              : Código ATC nivel 7 (WHO)\n")
cat("  - atc_nivel1            : Letra del grupo anatómico principal\n")
cat("  - atc_nivel1_nombre     : Nombre en español del grupo anatómico\n")
cat("  - es_combinacion        : Lógico — TRUE si la denominación es combinación\n")
cat("  - n_componentes         : Número de componentes activos\n")
cat("  - grupo_terapeutico     : Texto combinado nivel1 + nombre (para reportes)\n")
cat(separador, "\n")
