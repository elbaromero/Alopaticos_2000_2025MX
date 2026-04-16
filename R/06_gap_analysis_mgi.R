# ============================================================================
# Script: 06_gap_analysis_mgi.R
# Proyecto: Análisis del Mercado de Medicamentos Genéricos en México
# Descripción: Gap Analysis - Registros ATC vs Listado MGI/CNIS
#              Identificación de moléculas con registro activo sin genérico
#              intercambiable aprobado
# Fecha: 16 de abril de 2026
# Autora: Elba Romero (elba.romero@academicos.udg.mx)
# ============================================================================

# --- Paquetes requeridos ---
library(tidyverse)   # dplyr, ggplot2, tidyr, readr, stringr
library(readxl)      # Lectura de Excel
library(writexl)     # Escritura de Excel
library(stringi)     # Normalización de texto y acentos
library(scales)      # Formateo de ejes
library(RColorBrewer) # Paletas de color
library(treemapify)  # Treemaps (opcional)

# ============================================================================
# 1. CARGA DE DATOS
# ============================================================================

# Base maestra de alopáticos (con códigos ATC)
base_maestra <- read_csv("base_datos_maestra_alopaticos.csv",
                          locale = locale(encoding = "UTF-8"))

# Listado MGI consolidado (Acuerdo DOF 19-sep-2017 + actualizaciones)
mgi_raw <- read_delim("mgi_2017_acuerdo_raw.txt", 
                       delim = "|",
                       col_names = c("denominacion_mgi", "forma_farmaceutica_mgi", 
                                     "prueba_intercambiabilidad"),
                       locale = locale(encoding = "UTF-8"))

# Listado de Medicamentos de Referencia 2025
lmr_2025 <- read_lines("lmr_2025_farmacos.txt") %>%
  str_trim() %>%
  .[. != ""] %>%
  toupper()

cat("Base maestra:", nrow(base_maestra), "registros\n")
cat("MGI 2017:", nrow(mgi_raw), "entradas,", 
    n_distinct(mgi_raw$denominacion_mgi), "denominaciones únicas\n")
cat("LMR 2025:", length(lmr_2025), "fármacos\n")

# ============================================================================
# 2. NORMALIZACIÓN DE NOMBRES
# ============================================================================

normalizar_nombre <- function(nombre) {
  nombre %>%
    toupper() %>%
    str_trim() %>%
    stri_trans_general("Latin-ASCII") %>%      # Remover acentos
    str_replace_all("\\s*\\([^)]*\\)", "") %>% # Remover paréntesis
    str_replace_all("\\s+(SODICO|SODICA|POTASICO|POTASICA|CALCICO|CALCICA)$", "") %>%
    str_replace_all("\\s+", " ") %>%
    str_trim()
}

# Normalizar MGI
mgi_denoms <- mgi_raw %>%
  mutate(denom_norm = normalizar_nombre(denominacion_mgi)) %>%
  pull(denom_norm) %>%
  unique()

# Normalizar LMR
lmr_denoms <- normalizar_nombre(lmr_2025) %>% unique()

cat("\nMGI denominaciones normalizadas:", length(mgi_denoms), "\n")
cat("LMR denominaciones normalizadas:", length(lmr_denoms), "\n")

# ============================================================================
# 3. FILTRAR REGISTROS CON ATC Y NORMALIZAR
# ============================================================================

df_atc <- base_maestra %>%
  filter(!is.na(atc_code) & atc_code != "") %>%
  mutate(denom_norm = normalizar_nombre(denominacion_generica))

cat("\nRegistros con ATC:", nrow(df_atc), "\n")
cat("Denominaciones únicas con ATC:", n_distinct(df_atc$denom_norm), "\n")

# ============================================================================
# 4. CRUCE: REGISTROS ATC vs MGI
# ============================================================================

# Función de matching
check_mgi_match <- function(denom, mgi_set) {
  # Match directo
  if (denom %in% mgi_set) return("match_directo")
  
  # Match parcial (componentes de combinaciones)
  if (str_detect(denom, "/| Y | CON ")) {
    componentes <- str_split(denom, "/|\\s+Y\\s+|\\s+CON\\s+")[[1]] %>%
      str_trim()
    for (comp in componentes) {
      if (comp %in% mgi_set) return("match_componente")
    }
    # Variantes con/sin espacios alrededor de /
    variantes <- c(
      str_replace_all(denom, " / ", "/"),
      str_replace_all(denom, "/", " / ")
    )
    for (v in variantes) {
      if (v %in% mgi_set) return("match_directo")
    }
  }
  
  # Match por prefijo
  palabras <- str_split(denom, " ")[[1]]
  for (i in seq_along(palabras)) {
    prefijo <- paste(palabras[1:i], collapse = " ")
    if (prefijo %in% mgi_set) return("match_parcial")
  }
  
  return("sin_match")
}

# Aplicar matching (vectorizado para eficiencia)
df_atc <- df_atc %>%
  rowwise() %>%
  mutate(mgi_status = check_mgi_match(denom_norm, mgi_denoms)) %>%
  ungroup()

cat("\nResultados del cruce MGI:\n")
df_atc %>% count(mgi_status) %>% 
  mutate(pct = n / sum(n) * 100) %>%
  print()

# ============================================================================
# 5. CRUCE: REGISTROS vs LMR (Medicamentos de Referencia)
# ============================================================================

check_lmr <- function(denom, lmr_set) {
  if (denom %in% lmr_set) return(TRUE)
  any(str_detect(lmr_set, fixed(denom)) | str_detect(denom, fixed(lmr_set)))
}

df_atc <- df_atc %>%
  mutate(tiene_referencia_lmr = map_lgl(denom_norm, ~check_lmr(.x, lmr_denoms)))

cat("\nRegistros con medicamento de referencia (LMR):", 
    sum(df_atc$tiene_referencia_lmr), "\n")

# ============================================================================
# 6. CLASIFICACIÓN DE BRECHAS (GAP)
# ============================================================================

df_atc <- df_atc %>%
  mutate(gap_status = case_when(
    mgi_status %in% c("match_directo", "match_parcial") ~ 
      "Con intercambiabilidad definida",
    mgi_status == "match_componente" ~ 
      "Componente con intercambiabilidad",
    tiene_referencia_lmr ~ 
      "Con referencia pero sin prueba de intercambiabilidad",
    TRUE ~ "Sin genérico intercambiable (GAP)"
  ))

cat("\n=== RESULTADOS DEL GAP ANALYSIS ===\n")
df_atc %>% 
  count(gap_status) %>% 
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  arrange(desc(n)) %>%
  print()

# ============================================================================
# 7. ANÁLISIS POR GRUPO TERAPÉUTICO ATC
# ============================================================================

gap_por_atc <- df_atc %>%
  group_by(atc_nivel1, atc_nivel1_nombre) %>%
  summarise(
    total = n(),
    con_intercambiabilidad = sum(gap_status == "Con intercambiabilidad definida"),
    componente_ic = sum(gap_status == "Componente con intercambiabilidad"),
    con_referencia = sum(gap_status == "Con referencia pero sin prueba de intercambiabilidad"),
    gap = sum(gap_status == "Sin genérico intercambiable (GAP)"),
    .groups = "drop"
  ) %>%
  mutate(pct_gap = round(gap / total * 100, 1)) %>%
  arrange(desc(pct_gap))

cat("\n=== GAP POR GRUPO ATC ===\n")
print(gap_por_atc, n = Inf)

# ============================================================================
# 8. MOLÉCULAS GAP: Denominaciones sin intercambiabilidad
# ============================================================================

moleculas_gap <- df_atc %>%
  filter(gap_status == "Sin genérico intercambiable (GAP)") %>%
  group_by(denom_norm, atc_nivel1, grupo_terapeutico) %>%
  summarise(
    n_registros = n(),
    n_titulares = n_distinct(titular),
    ejemplo_titular = first(titular),
    .groups = "drop"
  ) %>%
  arrange(desc(n_registros))

cat("\n=== TOP 20 MOLÉCULAS GAP ===\n")
moleculas_gap %>% 
  head(20) %>% 
  select(denom_norm, atc_nivel1, n_registros, n_titulares) %>%
  print()

# ============================================================================
# 9. VISUALIZACIONES
# ============================================================================

# Paleta de colores
colores <- c(
  "Con intercambiabilidad definida" = "#20808D",
  "Componente con intercambiabilidad" = "#BCE2E7",
  "Con referencia pero sin prueba de intercambiabilidad" = "#FFC553",
  "Sin genérico intercambiable (GAP)" = "#A84B2F"
)

# --- Gráfico 1: Gap por grupo ATC ---
gap_por_atc_long <- df_atc %>%
  count(atc_nivel1, atc_nivel1_nombre, gap_status) %>%
  group_by(atc_nivel1) %>%
  mutate(total = sum(n)) %>%
  ungroup()

p1 <- ggplot(gap_por_atc_long, 
             aes(x = reorder(paste0(atc_nivel1, " - ", 
                                     str_trunc(atc_nivel1_nombre, 30)), total),
                 y = n, fill = gap_status)) +
  geom_bar(stat = "identity") +
  coord_flip() +
  scale_fill_manual(values = colores) +
  labs(
    title = "Gap Analysis: Registros con ATC vs Intercambiabilidad",
    subtitle = "Por grupo terapéutico ATC Nivel 1",
    x = NULL, y = "Número de registros sanitarios",
    fill = "Estatus"
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    legend.title = element_text(face = "bold"),
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(color = "grey50")
  )

ggsave("analisis_09_gap_atc_R.png", p1, width = 14, height = 8, dpi = 150)

# --- Gráfico 2: Top moléculas GAP ---
p2 <- moleculas_gap %>%
  head(25) %>%
  ggplot(aes(x = reorder(str_trunc(denom_norm, 40), n_registros), 
             y = n_registros, fill = atc_nivel1)) +
  geom_bar(stat = "identity") +
  coord_flip() +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Top 25 Moléculas con Mayor Brecha de Intercambiabilidad",
    subtitle = "Registros activos sin genérico intercambiable aprobado",
    x = NULL, y = "Número de registros",
    fill = "Grupo ATC"
  ) +
  theme_minimal() +
  theme(
    legend.position = "right",
    plot.title = element_text(face = "bold", size = 13)
  )

ggsave("analisis_10_top_gap_R.png", p2, width = 14, height = 8, dpi = 150)

# --- Gráfico 3: Donut chart distribución general ---
dist_general <- df_atc %>%
  count(gap_status) %>%
  mutate(
    pct = n / sum(n) * 100,
    label = paste0(gap_status, "\n", comma(n), " (", round(pct, 1), "%)")
  )

p3 <- ggplot(dist_general, aes(x = 2, y = n, fill = gap_status)) +
  geom_bar(stat = "identity", width = 1) +
  coord_polar(theta = "y") +
  xlim(0.5, 2.5) +
  scale_fill_manual(values = colores) +
  labs(
    title = "Distribución del Gap Analysis",
    subtitle = paste0(comma(nrow(df_atc)), " registros con código ATC asignado"),
    fill = "Estatus"
  ) +
  theme_void() +
  theme(
    plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
    plot.subtitle = element_text(color = "grey50", hjust = 0.5),
    legend.position = "bottom"
  )

ggsave("analisis_11_gap_overview_R.png", p3, width = 10, height = 8, dpi = 150)

# ============================================================================
# 10. EXPORTAR RESULTADOS
# ============================================================================

# Dataset completo con estatus de gap
write_csv(df_atc, "gap_analysis_mgi_full.csv")

# Moléculas GAP
write_csv(moleculas_gap, "gap_molecules_sin_intercambiabilidad.csv")

# MGI consolidado
write_csv(mgi_raw, "mgi_consolidado_2017.csv")

# Resumen por grupo ATC
write_csv(gap_por_atc, "gap_resumen_por_atc.csv")

# Archivo Excel con múltiples hojas
write_xlsx(list(
  "Resumen_Gap_ATC" = gap_por_atc,
  "Moleculas_Gap" = moleculas_gap,
  "MGI_2017_Consolidado" = mgi_raw
), "gap_analysis_resultados.xlsx")

cat("\n=== ARCHIVOS EXPORTADOS ===\n")
cat("- gap_analysis_mgi_full.csv (dataset completo)\n")
cat("- gap_molecules_sin_intercambiabilidad.csv (moléculas GAP)\n")
cat("- mgi_consolidado_2017.csv (MGI consolidado)\n")
cat("- gap_resumen_por_atc.csv (resumen por ATC)\n")
cat("- gap_analysis_resultados.xlsx (Excel con múltiples hojas)\n")
cat("- analisis_09_gap_atc_R.png\n")
cat("- analisis_10_top_gap_R.png\n")
cat("- analisis_11_gap_overview_R.png\n")

# ============================================================================
# RESUMEN EJECUTIVO
# ============================================================================
cat("\n", paste(rep("=", 70), collapse = ""), "\n")
cat("RESUMEN EJECUTIVO - GAP ANALYSIS\n")
cat(paste(rep("=", 70), collapse = ""), "\n\n")
cat("Fuentes utilizadas:\n")
cat("  - Acuerdo DOF 19-sep-2017 (master list): 2,439 entradas\n")
cat("  - Actualizaciones DOF 2018-2024 (inclusiones y supresiones)\n")
cat("  - LMR 2025/01 (Listado de Medicamentos de Referencia): 367 fármacos\n")
cat("  - Base maestra alopáticos: 22,869 registros (16,788 con ATC)\n\n")

total <- nrow(df_atc)
con_ic <- sum(df_atc$gap_status == "Con intercambiabilidad definida")
comp_ic <- sum(df_atc$gap_status == "Componente con intercambiabilidad")
ref_sin <- sum(df_atc$gap_status == "Con referencia pero sin prueba de intercambiabilidad")
gap <- sum(df_atc$gap_status == "Sin genérico intercambiable (GAP)")

cat(sprintf("De %s registros con código ATC:\n", comma(total)))
cat(sprintf("  %s (%.1f%%) Con intercambiabilidad definida\n", comma(con_ic), con_ic/total*100))
cat(sprintf("  %s (%.1f%%) Componente con intercambiabilidad\n", comma(comp_ic), comp_ic/total*100))
cat(sprintf("  %s (%.1f%%) Con referencia sin prueba definida\n", comma(ref_sin), ref_sin/total*100))
cat(sprintf("  %s (%.1f%%) SIN genérico intercambiable (GAP)\n\n", comma(gap), gap/total*100))
cat(sprintf("Denominaciones genéricas únicas en GAP: %d\n", nrow(moleculas_gap)))
cat(sprintf("Grupo con mayor brecha: %s (%s, %.1f%% gap)\n",
            gap_por_atc$atc_nivel1[1], gap_por_atc$atc_nivel1_nombre[1], gap_por_atc$pct_gap[1]))
