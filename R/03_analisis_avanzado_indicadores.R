################################################################################
# TITULO: Analisis Avanzado e Indicadores del Mercado de Genericos en Mexico
# PROYECTO: Mapa de productos farmaceuticos alopaticos aprobados en Mexico
# FECHA: 2026-04-15
# AUTOR: Farmacometria UdG
# DESCRIPCION: Implementa los analisis de Nivel 2 (10-15) y calcula el sistema
#   completo de indicadores del mercado. Complementa los scripts 01 y 02.
# REFERENCIA: Zhong et al. (2018) Pharmaceutics 10(4):263
################################################################################

# ==============================================================================
# PAQUETES NECESARIOS
# ==============================================================================
# install.packages(c("tidyverse", "scales", "viridis", "gt", "igraph",
#                     "ggraph", "treemapify", "survival", "survminer"))

library(tidyverse)
library(scales)
library(viridis)

# ==============================================================================
# INSTRUCCIONES
# ==============================================================================
# Ejecutar primero 01_curado_base_datos.R para generar la base maestra.
# Luego 02_analisis_mercado_genericos.R para los analisis basicos.
# Este script asume la existencia de datos_curados/base_datos_maestra_alopaticos.csv
# ==============================================================================

# ==============================================================================
# 0. CARGA DE DATOS
# ==============================================================================
dir_curados <- "datos_curados"
dir_figuras <- "figuras"
dir.create(dir_figuras, showWarnings = FALSE)

db <- read_csv(file.path(dir_curados, "base_datos_maestra_alopaticos.csv"),
               show_col_types = FALSE)

# Crear variable de grupo de accion si no existe
if (!"tipo_accion_grupo" %in% names(db)) {
  db <- db %>%
    mutate(tipo_accion_grupo = case_when(
      str_detect(tipo_accion, "otorgado") ~ "Otorgado",
      str_detect(tipo_accion, "cancelado") ~ "Cancelado",
      str_detect(tipo_accion, "revocado") ~ "Revocado",
      str_detect(tipo_accion, "prorrogado") ~ "Prorrogado",
      str_detect(tipo_accion, "modificacion") ~ "Modificacion",
      str_detect(tipo_accion, "huerfano") ~ "Huerfano",
      TRUE ~ "Otro"
    ))
}

# ==============================================================================
# ANALISIS 10: EVOLUCION DEL TIPO DE MEDICAMENTO (2021-2025)
# ==============================================================================
cat("=== Analisis 10: Tipo de medicamento (2021+) ===\n")

if ("tipo_medicamento" %in% names(db)) {
  tipo_med <- db %>%
    filter(tipo_accion == "otorgado",
           !is.na(tipo_medicamento),
           tipo_medicamento != "",
           anio >= 2021) %>%
    count(anio, tipo_medicamento) %>%
    group_by(anio) %>%
    mutate(pct = n / sum(n) * 100) %>%
    ungroup()

  p10 <- tipo_med %>%
    ggplot(aes(x = factor(anio), y = n, fill = tipo_medicamento)) +
    geom_col(position = "stack", alpha = 0.85) +
    geom_text(aes(label = n), position = position_stack(vjust = 0.5), size = 3) +
    scale_fill_viridis_d(option = "D") +
    labs(
      title = "Composicion del mercado por tipo de medicamento (2021-2025)",
      subtitle = "Dato disponible solo desde 2021 en los listados de COFEPRIS",
      x = "Año", y = "Numero de registros otorgados",
      fill = "Tipo de\nmedicamento",
      caption = "Fuente: COFEPRIS - Registros Sanitarios de Medicamentos Alopaticos"
    ) +
    theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold"))

  ggsave(file.path(dir_figuras, "fig10_tipo_medicamento.png"), p10,
         width = 10, height = 6, dpi = 300)

  # Tabla resumen
  cat("Resumen por tipo de medicamento (2021-2025):\n")
  print(tipo_med %>% group_by(tipo_medicamento) %>%
          summarise(total = sum(n), .groups = "drop") %>%
          arrange(desc(total)))
} else {
  cat("Columna tipo_medicamento no encontrada. Saltando analisis 10.\n")
}

# ==============================================================================
# ANALISIS 11: HEATMAP FORMA FARMACEUTICA x SEXENIO
# ==============================================================================
cat("\n=== Analisis 11: Mapa de calor forma farmaceutica x sexenio ===\n")

formas_sexenio <- db %>%
  filter(tipo_accion == "otorgado",
         !is.na(forma_farmaceutica),
         sexenio != "Desconocido") %>%
  mutate(forma_std = str_to_title(forma_farmaceutica) %>%
           str_replace_all("Tabletas?", "Tableta") %>%
           str_replace_all("Capsulas?", "Capsula") %>%
           str_replace_all("Soluciones?", "Solucion")) %>%
  count(sexenio, forma_std) %>%
  # Mantener solo las top 10 formas
  semi_join(
    db %>%
      filter(tipo_accion == "otorgado") %>%
      mutate(forma_std = str_to_title(forma_farmaceutica) %>%
               str_replace_all("Tabletas?", "Tableta") %>%
               str_replace_all("Capsulas?", "Capsula") %>%
               str_replace_all("Soluciones?", "Solucion")) %>%
      count(forma_std, sort = TRUE) %>%
      slice_head(n = 10),
    by = "forma_std"
  )

# Normalizar dentro de cada sexenio
formas_sexenio <- formas_sexenio %>%
  group_by(sexenio) %>%
  mutate(pct = n / sum(n) * 100) %>%
  ungroup()

p11 <- formas_sexenio %>%
  ggplot(aes(x = sexenio, y = fct_reorder(forma_std, n, .fun = sum), fill = pct)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = sprintf("%.0f", n)), size = 3) +
  scale_fill_viridis_c(option = "C", direction = -1, name = "% dentro\ndel sexenio") +
  labs(
    title = "Distribucion de formas farmaceuticas por sexenio",
    subtitle = "Top 10 formas farmaceuticas | Numeros = frecuencia absoluta",
    x = NULL, y = NULL,
    caption = "Fuente: COFEPRIS"
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 30, hjust = 1)
  )

ggsave(file.path(dir_figuras, "fig11_heatmap_formas_sexenio.png"), p11,
       width = 10, height = 7, dpi = 300)

# ==============================================================================
# ANALISIS 12: CO-OCURRENCIA DE PRINCIPIOS ACTIVOS
# ==============================================================================
cat("\n=== Analisis 12: Combinaciones de principios activos ===\n")

# Identificar registros con multiples componentes
combinaciones <- db %>%
  filter(tipo_accion == "otorgado",
         !is.na(denominacion_generica),
         str_detect(denominacion_generica, ",")) %>%
  mutate(componentes = str_split(denominacion_generica, "\\s*,\\s*")) %>%
  unnest(componentes) %>%
  mutate(componentes = str_to_upper(str_trim(componentes)))

# Top 20 componentes mas frecuentes en combinaciones
top_componentes_combo <- combinaciones %>%
  count(componentes, sort = TRUE) %>%
  slice_head(n = 20)

cat("Top 20 principios activos en formulaciones combinadas:\n")
print(top_componentes_combo)

# Tabla de co-ocurrencias (pares mas frecuentes)
pares <- db %>%
  filter(tipo_accion == "otorgado",
         str_detect(denominacion_generica, ",")) %>%
  mutate(componentes = str_split(denominacion_generica, "\\s*,\\s*")) %>%
  filter(map_int(componentes, length) == 2) %>%
  mutate(
    comp1 = map_chr(componentes, ~ str_to_upper(str_trim(.x[1]))),
    comp2 = map_chr(componentes, ~ str_to_upper(str_trim(.x[2])))
  ) %>%
  count(comp1, comp2, sort = TRUE) %>%
  slice_head(n = 20)

cat("\nTop 20 pares de principios activos en combinaciones:\n")
print(pares)

# ==============================================================================
# ANALISIS 13: DIVERSIFICACION DE PORTAFOLIO POR TITULAR
# ==============================================================================
cat("\n=== Analisis 13: Diversificacion de portafolio ===\n")

diversificacion <- db %>%
  filter(tipo_accion == "otorgado", !is.na(titular)) %>%
  mutate(titular_clean = str_to_upper(titular) %>%
           str_replace_all(",.*$", "") %>%
           str_trim()) %>%
  group_by(titular_clean) %>%
  summarise(
    n_registros = n(),
    n_moleculas = n_distinct(denominacion_generica, na.rm = TRUE),
    n_formas = n_distinct(forma_farmaceutica, na.rm = TRUE),
    idx_diversificacion = n_moleculas / n_registros,
    .groups = "drop"
  ) %>%
  filter(n_registros >= 10) %>%
  arrange(desc(n_registros))

cat("Diversificacion de portafolio (titulares con 10+ registros):\n")
print(diversificacion %>% slice_head(n = 20))

p13 <- diversificacion %>%
  slice_head(n = 20) %>%
  ggplot(aes(x = n_moleculas, y = n_formas, size = n_registros)) +
  geom_point(alpha = 0.6, color = "#2c7bb6") +
  ggrepel::geom_text_repel(aes(label = titular_clean), size = 2.5, max.overlaps = 15) +
  labs(
    title = "Diversificacion de portafolio: moleculas vs formas farmaceuticas",
    subtitle = "Top 20 titulares por numero de registros | Tamaño = total de registros",
    x = "Moleculas distintas", y = "Formas farmaceuticas distintas",
    size = "Total\nregistros"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(dir_figuras, "fig13_diversificacion_portafolio.png"), p13,
       width = 11, height = 8, dpi = 300)

# ==============================================================================
# ANALISIS 14: MEDICAMENTOS HUERFANOS — ANALISIS DEDICADO
# ==============================================================================
cat("\n=== Analisis 14: Medicamentos huerfanos ===\n")

huerfanos <- db %>%
  filter(str_detect(tipo_accion, "huerfano"))

cat(sprintf("Total registros huerfanos: %d\n", nrow(huerfanos)))
cat("Distribucion por tipo de accion:\n")
print(huerfanos %>% count(tipo_accion, sort = TRUE))

if (nrow(huerfanos) > 0) {
  huerfanos_anio <- huerfanos %>%
    filter(!is.na(anio)) %>%
    count(anio, tipo_accion)

  p14 <- huerfanos_anio %>%
    ggplot(aes(x = anio, y = n, fill = tipo_accion)) +
    geom_col(alpha = 0.85) +
    scale_fill_viridis_d() +
    labs(
      title = "Medicamentos huerfanos registrados en Mexico",
      subtitle = "Distribucion temporal por tipo de accion",
      x = "Año", y = "Numero de registros",
      fill = "Tipo de accion",
      caption = "Fuente: COFEPRIS - Registros de Medicamentos Huerfanos"
    ) +
    theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold"))

  ggsave(file.path(dir_figuras, "fig14_huerfanos.png"), p14,
         width = 10, height = 6, dpi = 300)

  # Top titulares en huerfanos
  cat("\nTop titulares en medicamentos huerfanos:\n")
  print(huerfanos %>%
          filter(!is.na(titular)) %>%
          count(titular, sort = TRUE) %>%
          slice_head(n = 10))
}

# ==============================================================================
# ANALISIS 15: BRECHA DE GENERICOS (GAP ANALYSIS)
# ==============================================================================
cat("\n=== Analisis 15: Brecha de genericos ===\n")

competencia_molecula <- db %>%
  filter(tipo_accion == "otorgado",
         !is.na(denominacion_generica),
         !is.na(titular)) %>%
  mutate(
    generico = str_to_upper(str_trim(denominacion_generica)),
    titular_clean = str_to_upper(str_trim(titular))
  ) %>%
  group_by(generico) %>%
  summarise(
    n_registros = n(),
    n_titulares = n_distinct(titular_clean),
    titulares = paste(unique(titular_clean)[1:min(3, n_distinct(titular_clean))],
                      collapse = " | "),
    idx_competencia = n_titulares / n_registros,
    .groups = "drop"
  ) %>%
  arrange(n_titulares, desc(n_registros))

# Moleculas con baja competencia (monopolio o duopolio)
baja_competencia <- competencia_molecula %>%
  filter(n_titulares <= 2, n_registros >= 2)

cat(sprintf("Moleculas con ≤2 titulares pero ≥2 registros: %d\n", nrow(baja_competencia)))
cat("Primeras 20:\n")
print(baja_competencia %>% slice_head(n = 20))

# Moleculas con alta competencia
alta_competencia <- competencia_molecula %>%
  filter(n_titulares >= 5) %>%
  arrange(desc(n_titulares))

cat(sprintf("\nMoleculas con ≥5 titulares: %d\n", nrow(alta_competencia)))
cat("Top 20:\n")
print(alta_competencia %>% slice_head(n = 20))

# Distribucion de competencia
p15 <- competencia_molecula %>%
  mutate(nivel_competencia = case_when(
    n_titulares == 1 ~ "Monopolio (1)",
    n_titulares == 2 ~ "Duopolio (2)",
    n_titulares <= 4 ~ "Oligopolio (3-4)",
    n_titulares <= 9 ~ "Competitivo (5-9)",
    TRUE ~ "Alta competencia (10+)"
  )) %>%
  mutate(nivel_competencia = factor(nivel_competencia,
    levels = c("Monopolio (1)", "Duopolio (2)", "Oligopolio (3-4)",
               "Competitivo (5-9)", "Alta competencia (10+)"))) %>%
  count(nivel_competencia) %>%
  mutate(pct = n / sum(n) * 100) %>%
  ggplot(aes(x = nivel_competencia, y = n, fill = nivel_competencia)) +
  geom_col(alpha = 0.85) +
  geom_text(aes(label = sprintf("%d\n(%.1f%%)", n, pct)), vjust = -0.3, size = 3.5) +
  scale_fill_viridis_d(guide = "none") +
  labs(
    title = "Nivel de competencia por molecula (denominacion generica)",
    subtitle = "Basado en numero de titulares distintos con registro sanitario vigente",
    x = "Nivel de competencia", y = "Numero de moleculas",
    caption = "Fuente: COFEPRIS - Registros Sanitarios (2001-2025)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 20, hjust = 1)
  ) +
  ylim(0, max(competencia_molecula %>%
    mutate(nivel = case_when(
      n_titulares == 1 ~ "a", n_titulares == 2 ~ "b",
      n_titulares <= 4 ~ "c", n_titulares <= 9 ~ "d", TRUE ~ "e")) %>%
    count(nivel) %>% pull(n)) * 1.15)

ggsave(file.path(dir_figuras, "fig15_brecha_genericos.png"), p15,
       width = 10, height = 6, dpi = 300)

# ==============================================================================
# SISTEMA COMPLETO DE INDICADORES
# ==============================================================================
cat("\n=== CALCULO DEL SISTEMA COMPLETO DE INDICADORES ===\n")

# --- Preparar datos de supervivencia ---
otorgados_ids <- db %>%
  filter(tipo_accion == "otorgado") %>%
  select(registro_sanitario, anio_otorgamiento = anio)

retirados_ids <- db %>%
  filter(tipo_accion_grupo %in% c("Cancelado", "Revocado")) %>%
  select(registro_sanitario, anio_retiro = anio)

supervivencia <- otorgados_ids %>%
  left_join(retirados_ids, by = "registro_sanitario") %>%
  mutate(
    retirado = !is.na(anio_retiro),
    anios_vigencia = anio_retiro - anio_otorgamiento
  )

# --- A. Indicadores de Volumen y Dinamica ---
cat("\n--- A. Indicadores de Volumen y Dinamica ---\n")

total_otorgados <- sum(db$tipo_accion == "otorgado")
total_cancelados <- sum(db$tipo_accion == "cancelado")
total_revocados <- sum(db$tipo_accion == "revocado")
total_prorrogados <- sum(db$tipo_accion == "prorrogado")
registros_vigentes_est <- total_otorgados - total_cancelados - total_revocados
tasa_retiro <- (total_cancelados + total_revocados) / total_otorgados * 100

anual_otorgados <- db %>%
  filter(tipo_accion == "otorgado") %>%
  count(anio, name = "otorgados")

anual_retirados <- db %>%
  filter(tipo_accion_grupo %in% c("Cancelado", "Revocado")) %>%
  count(anio, name = "retirados")

crecimiento_neto <- anual_otorgados %>%
  left_join(anual_retirados, by = "anio") %>%
  replace_na(list(retirados = 0)) %>%
  mutate(
    neto = otorgados - retirados,
    acumulado = cumsum(neto),
    tasa_crecimiento = neto / lag(acumulado) * 100
  )

# --- B. Indicadores de Estructura ---
cat("--- B. Indicadores de Estructura ---\n")

hhi_anual <- db %>%
  filter(tipo_accion == "otorgado", !is.na(titular)) %>%
  group_by(anio) %>%
  mutate(total_anio = n()) %>%
  group_by(anio, titular) %>%
  summarise(
    n_reg = n(),
    total_anio = first(total_anio),
    .groups = "drop"
  ) %>%
  mutate(share = n_reg / total_anio * 100) %>%
  group_by(anio) %>%
  summarise(
    HHI = sum(share^2),
    n_titulares = n_distinct(titular),
    CR4 = sum(sort(share, decreasing = TRUE)[1:min(4, n())]),
    n_formas = NA_integer_,
    .groups = "drop"
  )

# Agregar diversidad de formas
diversidad_formas <- db %>%
  filter(tipo_accion == "otorgado") %>%
  group_by(anio) %>%
  summarise(n_formas_anio = n_distinct(forma_farmaceutica, na.rm = TRUE), .groups = "drop")

hhi_anual <- hhi_anual %>%
  left_join(diversidad_formas, by = "anio") %>%
  mutate(n_formas = n_formas_anio) %>%
  select(-n_formas_anio)

# --- C. Indicadores de Competencia por Molecula ---
cat("--- C. Indicadores de Competencia ---\n")

n_monopolio <- sum(competencia_molecula$n_titulares == 1)
n_alta_comp <- sum(competencia_molecula$n_titulares >= 5)
idx_comp_promedio <- mean(competencia_molecula$n_titulares)

# --- D. Indicadores de Ciclo de Vida ---
cat("--- D. Indicadores de Ciclo de Vida ---\n")

tiempo_vigencia_medio <- mean(supervivencia$anios_vigencia, na.rm = TRUE)
tasa_supervivencia_5a <- supervivencia %>%
  filter(anio_otorgamiento <= 2020) %>%
  summarise(
    total = n(),
    no_retirado_5a = sum(is.na(anio_retiro) |
                           (anio_retiro - anio_otorgamiento > 5)),
    tasa = no_retirado_5a / total * 100
  )

# --- E. Indicadores por Sexenio ---
cat("--- E. Indicadores por Sexenio ---\n")

indicadores_sexenio <- db %>%
  filter(sexenio != "Desconocido") %>%
  group_by(sexenio) %>%
  summarise(
    otorgados = sum(tipo_accion == "otorgado"),
    cancelados = sum(tipo_accion == "cancelado"),
    revocados = sum(tipo_accion == "revocado"),
    prorrogados = sum(tipo_accion == "prorrogado"),
    neto = otorgados - cancelados - revocados,
    idx_depuracion = (cancelados + revocados) / max(otorgados, 1) * 100,
    n_titulares_nuevos = n_distinct(titular[tipo_accion == "otorgado"], na.rm = TRUE),
    .groups = "drop"
  )

cat("Indicadores por sexenio:\n")
print(indicadores_sexenio)

# --- F. Indicadores de Huerfanos ---
cat("--- F. Indicadores de Huerfanos ---\n")

n_huerfanos <- sum(str_detect(db$tipo_accion, "huerfano"))
pct_huerfanos <- n_huerfanos / nrow(db) * 100
titulares_huerfanos <- db %>%
  filter(str_detect(tipo_accion, "huerfano")) %>%
  summarise(n = n_distinct(titular, na.rm = TRUE)) %>%
  pull(n)

# ==============================================================================
# TABLA CONSOLIDADA DE INDICADORES
# ==============================================================================
cat("\n=== TABLA CONSOLIDADA DE INDICADORES ===\n")

indicadores_consolidados <- tibble(
  categoria = c(
    rep("A. Volumen y Dinamica", 5),
    rep("B. Estructura del Mercado", 4),
    rep("C. Competencia por Molecula", 4),
    rep("D. Ciclo de Vida", 3),
    rep("F. Medicamentos Huerfanos", 3)
  ),
  indicador = c(
    "Total registros procesados",
    "Registros otorgados (2001-2025)",
    "Registros cancelados + revocados",
    "Registros vigentes (estimado)",
    "Tasa de retiro global (%)",
    "Titulares activos (ultimo año)",
    "HHI promedio (ultimos 5 años)",
    "CR4 promedio (ultimos 5 años)",
    "Formas farmaceuticas distintas",
    "Moleculas con monopolio (1 titular)",
    "Moleculas con alta competencia (5+)",
    "Indice de competencia promedio",
    "Total moleculas distintas",
    "Tiempo promedio de vigencia (años)",
    "Tasa de supervivencia a 5 años (%)",
    "Proporcion de prorrogas (%)",
    "Total designaciones huerfanas",
    "Proporcion huerfanos/total (%)",
    "Titulares con designaciones huerfanas"
  ),
  valor = c(
    as.character(nrow(db)),
    as.character(total_otorgados),
    as.character(total_cancelados + total_revocados),
    as.character(registros_vigentes_est),
    sprintf("%.1f", tasa_retiro),
    as.character(hhi_anual %>% filter(anio == max(anio)) %>% pull(n_titulares)),
    sprintf("%.0f", mean(hhi_anual %>% tail(5) %>% pull(HHI))),
    sprintf("%.1f", mean(hhi_anual %>% tail(5) %>% pull(CR4))),
    as.character(n_distinct(db$forma_farmaceutica[db$tipo_accion == "otorgado"], na.rm = TRUE)),
    as.character(n_monopolio),
    as.character(n_alta_comp),
    sprintf("%.2f", idx_comp_promedio),
    as.character(n_distinct(db$denominacion_generica[db$tipo_accion == "otorgado"], na.rm = TRUE)),
    sprintf("%.1f", tiempo_vigencia_medio),
    sprintf("%.1f", tasa_supervivencia_5a$tasa),
    sprintf("%.1f", total_prorrogados / total_otorgados * 100),
    as.character(n_huerfanos),
    sprintf("%.2f", pct_huerfanos),
    as.character(titulares_huerfanos)
  )
)

cat("\n")
print(indicadores_consolidados, n = Inf)

# Guardar indicadores
write_csv(indicadores_consolidados,
          file.path(dir_curados, "indicadores_mercado_completos.csv"))

# Guardar indicadores por sexenio
write_csv(indicadores_sexenio,
          file.path(dir_curados, "indicadores_por_sexenio.csv"))

# Guardar competencia por molecula
write_csv(competencia_molecula,
          file.path(dir_curados, "competencia_por_molecula.csv"))

# Guardar crecimiento neto anual
write_csv(crecimiento_neto,
          file.path(dir_curados, "crecimiento_neto_anual.csv"))

cat("\n=== ANALISIS AVANZADO COMPLETADO ===\n")
cat("Archivos generados:\n")
cat("  - figuras/fig10_tipo_medicamento.png\n")
cat("  - figuras/fig11_heatmap_formas_sexenio.png\n")
cat("  - figuras/fig13_diversificacion_portafolio.png\n")
cat("  - figuras/fig14_huerfanos.png\n")
cat("  - figuras/fig15_brecha_genericos.png\n")
cat("  - datos_curados/indicadores_mercado_completos.csv\n")
cat("  - datos_curados/indicadores_por_sexenio.csv\n")
cat("  - datos_curados/competencia_por_molecula.csv\n")
cat("  - datos_curados/crecimiento_neto_anual.csv\n")
