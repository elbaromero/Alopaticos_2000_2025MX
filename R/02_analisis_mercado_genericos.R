################################################################################
# TITULO: Analisis del Mercado de Medicamentos Genericos en Mexico
# PROYECTO: Mapa de productos farmaceuticos aprobados en Mexico (estilo Zhong et al.)
# FECHA: 2026-04-15
# AUTOR: Farmacometria UdG
# DESCRIPCION: Analisis exploratorio, visualizaciones e indicadores del mercado
#   de medicamentos genericos en Mexico basado en registros COFEPRIS (2001-2025),
#   con contexto regulatorio por sexenio (1994-2026).
# REFERENCIA: Zhong et al. (2018) Pharmaceutics 10(4):263 - A Comprehensive Map
#   of FDA-Approved Pharmaceutical Products
################################################################################

# ==============================================================================
# PAQUETES NECESARIOS
# ==============================================================================
# install.packages(c("tidyverse", "readxl", "scales", "patchwork", "ggrepel",
#                     "viridis", "gt", "ggsankey", "treemapify"))

library(tidyverse)
library(scales)
library(patchwork)
library(ggrepel)
library(viridis)

# ==============================================================================
# INSTRUCCIONES
# ==============================================================================
# Ejecutar primero 01_curado_base_datos.R para generar la base maestra.
# Este script lee la base curada y genera analisis y graficas.
# Las figuras se guardan en la carpeta "figuras/"
# ==============================================================================

# ==============================================================================
# 0. CARGA DE DATOS
# ==============================================================================
dir_curados <- "datos_curados"
dir_figuras <- "figuras"
dir.create(dir_figuras, showWarnings = FALSE)

db <- read_csv(file.path(dir_curados, "base_datos_maestra_alopaticos.csv"),
               show_col_types = FALSE)

# Cargar marco regulatorio (para lineas de referencia en graficas)
# Se asume marco_regulatorio_DOF.md fue procesado externamente

# ==============================================================================
# ANALISIS 1: TIMELINE DE REGISTROS OTORGADOS POR AÑO
# (Equivalente a Fig. 2a de Zhong et al.)
# ==============================================================================
cat("=== Analisis 1: Timeline de registros ===\n")

p1 <- db %>%
  filter(tipo_accion == "otorgado") %>%
  count(anio) %>%
  ggplot(aes(x = anio, y = n)) +
  geom_col(fill = "#2c7bb6", alpha = 0.8) +
  geom_smooth(method = "loess", se = FALSE, color = "red", linewidth = 0.8) +
  # Lineas de cambio de sexenio
  geom_vline(xintercept = c(2000, 2006, 2012, 2018, 2024),
             linetype = "dashed", color = "gray50", alpha = 0.6) +
  # Anotaciones de hitos regulatorios clave
  annotate("text", x = 2001, y = max(690), label = "GI\n(1998)", size = 2.5, hjust = 0) +
  annotate("text", x = 2008, y = max(690), label = "RIS\n2008", size = 2.5, hjust = 0) +
  annotate("text", x = 2013, y = max(690), label = "NOM-177\n2013", size = 2.5, hjust = 0) +
  labs(
    title = "Registros sanitarios de medicamentos alopaticos otorgados en Mexico",
    subtitle = "Datos COFEPRIS 2001-2025 | Lineas verticales = cambio de sexenio",
    x = "Año",
    y = "Numero de registros otorgados",
    caption = "Fuente: COFEPRIS - Listados de Registros Sanitarios de Medicamentos"
  ) +
  scale_x_continuous(breaks = seq(2001, 2025, 2)) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(dir_figuras, "fig1_timeline_registros.png"), p1, 
       width = 12, height = 6, dpi = 300)

# ==============================================================================
# ANALISIS 2: REGISTROS VIGENTES vs CANCELADOS/REVOCADOS POR AÑO
# (Equivalente a Fig. 2b,c de Zhong et al.)
# ==============================================================================
cat("=== Analisis 2: Balance otorgados vs retirados ===\n")

balance <- db %>%
  filter(tipo_accion_grupo %in% c("Otorgado", "Cancelado", "Revocado")) %>%
  mutate(
    estado = if_else(tipo_accion_grupo == "Otorgado", "Otorgado", "Retirado"),
    n_sign = if_else(estado == "Retirado", -1L, 1L)
  ) %>%
  count(anio, estado) %>%
  mutate(n_plot = if_else(estado == "Retirado", -n, n))

p2 <- ggplot(balance, aes(x = anio, y = n_plot, fill = estado)) +
  geom_col(alpha = 0.8) +
  geom_hline(yintercept = 0, color = "black") +
  scale_fill_manual(values = c("Otorgado" = "#2c7bb6", "Retirado" = "#d7191c")) +
  labs(
    title = "Balance de registros sanitarios: otorgados vs retirados",
    subtitle = "Cancelados y revocados se muestran en negativo",
    x = "Año", y = "Numero de registros",
    fill = "Estado"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(dir_figuras, "fig2_balance_registros.png"), p2, 
       width = 12, height = 6, dpi = 300)

# ==============================================================================
# ANALISIS 3: DISTRIBUCION POR FORMA FARMACEUTICA
# (Equivalente a Fig. 3 de Zhong et al.)
# ==============================================================================
cat("=== Analisis 3: Formas farmaceuticas ===\n")

formas_top <- db %>%
  filter(tipo_accion == "otorgado", !is.na(forma_farmaceutica)) %>%
  mutate(forma_std = str_to_title(forma_farmaceutica) %>%
           str_replace_all("Tabletas?", "Tableta") %>%
           str_replace_all("Capsulas?", "Capsula") %>%
           str_replace_all("Soluciones?", "Solucion") %>%
           str_replace_all("Comprimidos?", "Comprimido")) %>%
  count(forma_std, sort = TRUE) %>%
  slice_head(n = 15) %>%
  mutate(pct = n / sum(n) * 100)

p3 <- formas_top %>%
  mutate(forma_std = fct_reorder(forma_std, n)) %>%
  ggplot(aes(x = n, y = forma_std, fill = n)) +
  geom_col(alpha = 0.85) +
  geom_text(aes(label = sprintf("%d (%.1f%%)", n, pct)), hjust = -0.1, size = 3) +
  scale_fill_viridis_c(guide = "none") +
  labs(
    title = "Top 15 formas farmaceuticas - Registros otorgados (2001-2025)",
    x = "Numero de registros", y = NULL,
    caption = "Fuente: COFEPRIS"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold")) +
  xlim(0, max(formas_top$n) * 1.2)

ggsave(file.path(dir_figuras, "fig3_formas_farmaceuticas.png"), p3, 
       width = 10, height = 7, dpi = 300)

# ==============================================================================
# ANALISIS 4: TOP TITULARES (LABORATORIOS) POR REGISTROS
# ==============================================================================
cat("=== Analisis 4: Principales titulares ===\n")

top_titulares <- db %>%
  filter(tipo_accion == "otorgado", !is.na(titular)) %>%
  mutate(titular_clean = str_to_upper(titular) %>%
           str_replace_all(",.*$", "") %>%
           str_trim()) %>%
  count(titular_clean, sort = TRUE) %>%
  slice_head(n = 20)

p4 <- top_titulares %>%
  mutate(titular_clean = fct_reorder(titular_clean, n)) %>%
  ggplot(aes(x = n, y = titular_clean)) +
  geom_col(fill = "#2c7bb6", alpha = 0.8) +
  geom_text(aes(label = n), hjust = -0.2, size = 3) +
  labs(
    title = "Top 20 titulares de registros sanitarios (2001-2025)",
    x = "Numero de registros otorgados", y = NULL,
    caption = "Fuente: COFEPRIS"
  ) +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(dir_figuras, "fig4_top_titulares.png"), p4, 
       width = 11, height = 8, dpi = 300)

# ==============================================================================
# ANALISIS 5: CONCENTRACION DE MERCADO (HHI) POR AÑO
# ==============================================================================
cat("=== Analisis 5: Indice de concentracion HHI ===\n")

hhi_por_anio <- db %>%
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
    .groups = "drop"
  )

p5 <- hhi_por_anio %>%
  pivot_longer(c(HHI, n_titulares), names_to = "metrica") %>%
  ggplot(aes(x = anio, y = value)) +
  geom_line(color = "#2c7bb6", linewidth = 1) +
  geom_point(color = "#2c7bb6") +
  facet_wrap(~ metrica, scales = "free_y", 
             labeller = labeller(metrica = c(
               "HHI" = "Indice Herfindahl-Hirschman (HHI)",
               "n_titulares" = "Numero de titulares distintos"
             ))) +
  geom_vline(xintercept = c(2006, 2012, 2018, 2024), 
             linetype = "dashed", alpha = 0.4) +
  labs(
    title = "Concentracion del mercado de registros sanitarios",
    x = "Año", y = NULL,
    caption = "HHI < 1500 = mercado competitivo | 1500-2500 = moderado | > 2500 = concentrado"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(dir_figuras, "fig5_concentracion_mercado.png"), p5, 
       width = 12, height = 5, dpi = 300)

# ==============================================================================
# ANALISIS 6: PRORROGAS vs CANCELACIONES/REVOCACIONES POR SEXENIO
# ==============================================================================
cat("=== Analisis 6: Ciclo de vida por sexenio ===\n")

ciclo_vida <- db %>%
  filter(tipo_accion_grupo %in% c("Otorgado", "Cancelado", "Revocado", "Prorrogado")) %>%
  count(sexenio, tipo_accion_grupo) %>%
  filter(sexenio != "Desconocido")

p6 <- ciclo_vida %>%
  ggplot(aes(x = sexenio, y = n, fill = tipo_accion_grupo)) +
  geom_col(position = "dodge", alpha = 0.85) +
  scale_fill_manual(values = c(
    "Otorgado" = "#2c7bb6", "Prorrogado" = "#abd9e9",
    "Cancelado" = "#fdae61", "Revocado" = "#d7191c"
  )) +
  labs(
    title = "Ciclo de vida de registros sanitarios por sexenio",
    x = NULL, y = "Numero de registros",
    fill = "Accion"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 30, hjust = 1)
  )

ggsave(file.path(dir_figuras, "fig6_ciclo_vida_sexenio.png"), p6, 
       width = 11, height = 6, dpi = 300)

# ==============================================================================
# ANALISIS 7: CLASIFICACION ART. 226 LGS
# ==============================================================================
cat("=== Analisis 7: Clasificacion Art. 226 ===\n")

clasif <- db %>%
  filter(tipo_accion == "otorgado", !is.na(clasificacion)) %>%
  count(clasificacion, sort = TRUE) %>%
  mutate(pct = n / sum(n) * 100)

p7 <- clasif %>%
  ggplot(aes(x = fct_reorder(clasificacion, n), y = n, fill = clasificacion)) +
  geom_col(alpha = 0.8) +
  geom_text(aes(label = sprintf("%.1f%%", pct)), hjust = -0.2) +
  coord_flip() +
  labs(
    title = "Distribucion por clasificacion Art. 226 LGS",
    x = "Fraccion", y = "Numero de registros"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"), legend.position = "none")

ggsave(file.path(dir_figuras, "fig7_clasificacion_226.png"), p7, 
       width = 9, height = 5, dpi = 300)

# ==============================================================================
# ANALISIS 8: DENOMINACIONES GENERICAS MAS FRECUENTES
# ==============================================================================
cat("=== Analisis 8: Genericos mas registrados ===\n")

genericos_top <- db %>%
  filter(tipo_accion == "otorgado", !is.na(denominacion_generica)) %>%
  mutate(generico = str_to_upper(denominacion_generica) %>% str_trim()) %>%
  count(generico, sort = TRUE) %>%
  slice_head(n = 25)

# Este analisis es clave: los principios activos con mas registros
# indican mayor competencia generica
cat("Top 25 denominaciones genericas con mas registros:\n")
print(genericos_top)

# ==============================================================================
# ANALISIS 9: TASA DE SUPERVIVENCIA DE REGISTROS
# ==============================================================================
cat("=== Analisis 9: Supervivencia de registros ===\n")

# Identificar registros que fueron otorgados y luego cancelados/revocados
otorgados_ids <- db %>%
  filter(tipo_accion == "otorgado") %>%
  select(registro_sanitario, anio_otorgamiento = anio)

retirados_ids <- db %>%
  filter(tipo_accion_grupo %in% c("Cancelado", "Revocado")) %>%
  select(registro_sanitario, anio_retiro = anio, motivo = tipo_accion_grupo)

supervivencia <- otorgados_ids %>%
  left_join(retirados_ids, by = "registro_sanitario") %>%
  mutate(
    retirado = !is.na(anio_retiro),
    anios_vigencia = anio_retiro - anio_otorgamiento
  )

cat(sprintf("\nRegistros otorgados: %d\n", nrow(supervivencia)))
cat(sprintf("Registros retirados (cancelados/revocados): %d (%.1f%%)\n",
            sum(supervivencia$retirado), 
            mean(supervivencia$retirado) * 100))

# ==============================================================================
# INDICADORES CLAVE DEL MERCADO
# ==============================================================================
cat("\n=== INDICADORES CLAVE ===\n")

indicadores <- tibble(
  indicador = c(
    "Total registros procesados",
    "Registros otorgados (2001-2025)",
    "Registros cancelados (2015-2025)",
    "Registros revocados (2013-2025)",
    "Registros prorrogados (2011-2020)",
    "Tasa de retiro (%)",
    "Principios activos unicos",
    "Titulares unicos",
    "Formas farmaceuticas unicas",
    "Promedio registros/año",
    "Registros huerfanos"
  ),
  valor = c(
    nrow(db),
    sum(db$tipo_accion == "otorgado"),
    sum(db$tipo_accion == "cancelado"),
    sum(db$tipo_accion == "revocado"),
    sum(db$tipo_accion == "prorrogado"),
    round(mean(supervivencia$retirado) * 100, 1),
    n_distinct(db$denominacion_generica[db$tipo_accion == "otorgado"], na.rm = TRUE),
    n_distinct(db$titular[db$tipo_accion == "otorgado"], na.rm = TRUE),
    n_distinct(db$forma_farmaceutica[db$tipo_accion == "otorgado"], na.rm = TRUE),
    round(mean(table(db$anio[db$tipo_accion == "otorgado"]))),
    sum(str_detect(db$tipo_accion, "huerfano"))
  )
)

print(indicadores)
write_csv(indicadores, file.path(dir_curados, "indicadores_mercado.csv"))

cat("\n=== ANALISIS COMPLETADO ===\n")
cat("Figuras guardadas en: figuras/\n")
cat("Indicadores guardados en: datos_curados/indicadores_mercado.csv\n")
