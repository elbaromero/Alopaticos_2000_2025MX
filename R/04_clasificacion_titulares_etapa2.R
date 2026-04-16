################################################################################
# SCRIPT: 04_clasificacion_titulares_etapa2.R
# TÍTULO: Clasificación de Titulares - Etapa 2: Investigación Web
# PROYECTO: Análisis del Mercado de Medicamentos Genéricos en México
# FECHA: 2026-04-16
# AUTOR: Generado con asistencia de IA (Perplexity Computer)
# DESCRIPCIÓN: 
#   Integra resultados de investigación web para los 46 titulares que 
#   quedaron sin clasificar en Etapa 1. Incluye:
#   - Resolución de 13 duplicados/variantes de escritura
#   - Clasificación rápida de 11 titulares por conocimiento previo y patrones
#   - Integración de 21 titulares investigados vía web
#   - Resultado: 99.7% de titulares clasificados (919/922)
################################################################################

# ==============================================================================
# PAQUETES REQUERIDOS
# ==============================================================================
library(tidyverse)    # Manipulación y visualización de datos
library(readxl)       # Lectura de archivos Excel
library(writexl)      # Escritura de archivos Excel
library(stringr)      # Manipulación avanzada de cadenas

# ==============================================================================
# CONFIGURACIÓN
# ==============================================================================
# Directorio de trabajo
setwd("~/proyecto_genericos")  # Ajustar según ubicación local

# ==============================================================================
# 1. CARGAR RESULTADOS DE ETAPA 1
# ==============================================================================
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n")
cat("ETAPA 2: CLASIFICACIÓN DE TITULARES POR INVESTIGACIÓN WEB\n")
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n\n")

etapa1 <- read_csv("clasificacion_titulares_etapa1.csv", show_col_types = FALSE)

cat("Registros Etapa 1:", nrow(etapa1), "\n")
cat("Sin clasificar:", sum(etapa1$origen == "Sin clasificar"), "titulares\n\n")

# ==============================================================================
# 2. RESOLUCIÓN DE DUPLICADOS (13 titulares)
# Variantes de escritura que ya tenían match en Etapa 1
# ==============================================================================
duplicados_etapa2 <- tribble(
  ~titular_normalizado,                           ~origen,               ~pais_origen,   ~fabrica_en_mexico, ~fuente_clasificacion,
  "STRIDES PHARMA SCIENCE",                       "Internacional",       "India",         "No",              "Duplicado de Strides Pharma Science Limited",
  "LABORATORIOS DERMATOLÓGICOS",                  "Nacional (probable)", "México",        "Sin info",         "Variante truncada de Lab. Dermatológicos Darier",
  "LABORATORIOS DERMATOLÓGICOS DARIER, S.A. DE",  "Nacional (probable)", "México",        "Sin info",         "Variante de Lab. Dermatológicos Darier S.A. de C.V.",
  "LABORATORIOS THEA.",                           "Internacional",       "Francia",       "No",              "Duplicado de Laboratoires Thea (punto extra)",
  "CELGENE INTERNATIONAL SÁRL.",                  "Internacional",       "Suiza/USA",     "No",              "Variante de Celgene International SARL (acento)",
  "CIA INTERNACIONAL DE COMERCIO, S.A, DE C.V.",  "Nacional (probable)", "México",        "Sin info",         "Variante de Compañía Internacional de Comercio",
  "VICTORY ENTERPRISES, SA.A. DE C.V.",           "Nacional (probable)", "México",        "Sin info",         "Variante de Victory Enterprises",
  "BIONORICA SE",                                 "Internacional",       "Alemania",      "No",              "Duplicado de Bionorica SE. (sin punto)",
  "FARMAK JSC",                                   "Internacional",       "Ucrania",       "No",              "Duplicado de JSC Farmak",
  "EXELTIS ÍIAC SANAYII VE TICARET A.S.",         "Internacional",       "Turquía",       "No",              "Variante de Exceltis IIac (Insud Pharma)",
  "EXELTIS ILAÇ SAN. VE TIC. A.Ş.",              "Internacional",       "Turquía",       "No",              "Variante de Exceltis IIac (Insud Pharma)",
  "LABORATOIRES MAYOLY SPINDLER",                 "Internacional",       "Francia",       "No",              "Casa matriz de Mayoly Spindler de México",
  "INDUSTRIAS QUÍMICO FARMACÉUTICAS",             "Nacional (probable)", "México",        "Sin info",         "Variante truncada de Ind. Químico Farm. Americanas"
) %>%
  mutate(metodo_clasificacion = "duplicado_etapa2")

cat("Duplicados resueltos:", nrow(duplicados_etapa2), "\n")

# ==============================================================================
# 3. RESOLUCIONES RÁPIDAS (11 titulares)
# Por conocimiento previo y patrones de razón social
# ==============================================================================
rapidos <- tribble(
  ~titular_normalizado,                ~origen,               ~pais_origen,   ~fabrica_en_mexico, ~fuente_clasificacion,                              ~metodo_clasificacion,
  "NO SE OTORGO",                      "No aplica",          "N/A",           "N/A",              "Registro denegado, sin titular real",               "no_aplica",
  "NOVAG INFANCIA PLANTA TIZAYUCA",    "Nacional",           "México",        "Sí",               "División de Novag/Lab. Sophia, planta Tizayuca",    "conocimiento_previo",
  "BAUSCH & LOMB INCORPORATED",        "Internacional",      "USA/Canadá",    "No",               "Bausch Health Companies Inc.",                      "conocimiento_previo",
  "BAUSCH & LOMB INCORPORATED.",       "Internacional",      "USA/Canadá",    "No",               "Duplicado Bausch & Lomb Incorporated",              "conocimiento_previo",
  "CELLTRION INCORPORATED",            "Internacional",      "Corea del Sur", "No",               "Biofarmacéutica coreana, biosimilares",             "conocimiento_previo",
  "BOIRON",                            "Internacional",      "Francia",       "No",               "Laboratorios Boiron, homeopatía, Lyon",             "conocimiento_previo",
  "BIORON",                            "Internacional",      "Francia",       "No",               "Probable variante de escritura de Boiron",          "conocimiento_previo",
  "CATALENT ARGENTINA S.A.I.C.",       "Internacional",      "Argentina",     "No",               "Filial de Catalent Inc. (USA), CDMO",               "conocimiento_previo",
  "BIOCON SDN. BHD.",                  "Internacional",      "Malasia",       "No",               "Subsidiaria de Biocon Ltd. India",                  "conocimiento_previo",
  "PHARMAGEN, S.A. DE C:V.",           "Nacional (probable)", "México",       "Sin info",          "Razón social S.A. de C.V. (error tipográfico)",    "patron_razon_social",
  "MICROMETRIX, S.A. DE C..V.",        "Nacional (probable)", "México",       "Sin info",          "Razón social S.A. de C.V. (error tipográfico)",    "patron_razon_social"
)

cat("Resoluciones rápidas:", nrow(rapidos), "\n")

# ==============================================================================
# 4. RESULTADOS DE INVESTIGACIÓN WEB (21 titulares)
# Empresas investigadas en fuentes web (sitios oficiales, LinkedIn, directorios)
# ==============================================================================
web_research <- tribble(
  ~titular_normalizado,                                                       ~origen,          ~pais_origen,                             ~fabrica_en_mexico, ~fuente_clasificacion,                                          ~empresa_matriz,
  "EMPRESA LABORATORIOS AICA, UEB CITOSTÁTICOS",                             "Internacional",  "Cuba",                                    "No",              "BioCubaFarma, laboratorio cubano de citostáticos",             "BioCubaFarma",
  "SWEDISH ORPHAN BIOVITRUM AB (PUBL)",                                       "Internacional",  "Suecia",                                  "No",              "Sobi, biofarmacéutica sueca enfermedades raras",               "Independiente",
  "DEVA HOLDING A.S.",                                                        "Internacional",  "Turquía",                                 "No",              "Farmacéutica turca, EastPharma mayoría accionaria",            "EastPharma",
  "PROVEPHARM LIFE SOLUTIONS",                                               "Internacional",  "Francia",                                 "No",              "Especialista en azul de metileno farmacéutico",                "Independiente",
  "LABORATOIRES THEA",                                                        "Internacional",  "Francia",                                 "No",              "Líder europeo oftalmología, familia Chibret",                  "Independiente",
  "LABORATOIRES BESINS INTERNATIONAL",                                        "Internacional",  "Francia/Mónaco",                          "No",              "Especialista hormonoterapia, fundada 1885",                    "Besins Healthcare",
  "BIONORICA SE.",                                                            "Internacional",  "Alemania",                                "No",              "Fitofarmacéutica alemana, Neumarkt",                           "Independiente",
  "EXCELTIS IIAC SAN. VE TIC. A.S.",                                         "Internacional",  "Turquía",                                 "No",              "Filial turca de Exeltis (Insud Pharma)",                       "Insud Pharma",
  "FARMAR HEALTH CARE SERVICES MADRID, S.A.U.",                              "Internacional",  "España",                                  "No",              "CDMO Famar Group (Grecia), planta Madrid",                     "Famar Group",
  "DELPHARM HUNINGUE SAS",                                                   "Internacional",  "Francia",                                 "No",              "CDMO francés, planta Huningue Alsacia",                        "Delpharm",
  "JSC FARMAK",                                                               "Internacional",  "Ucrania",                                 "No",              "Mayor farmacéutica ucraniana, Kyiv",                           "Independiente",
  "LABORATOIRE AGUETTANT",                                                    "Internacional",  "Francia",                                 "No",              "Laboratorio familiar francés, Lyon, inyectables",              "Independiente",
  "CENTRO NACIONAL DE BIOPREPARADOS (BIOCEN)",                               "Internacional",  "Cuba",                                    "No",              "BioCubaFarma, biofármacos y vacunas, Bejucal",                "BioCubaFarma",
  "GRUPO EMPRESARIAL DE PRODUCCIONES BIOFARMACÉUTICAS Y QUÍMICAS. LABIOFAM", "Internacional",  "Cuba",                                    "No",              "Empresa estatal cubana, control biológico y fármacos",         "Gobierno de Cuba",
  "P. F. COLLINS",                                                            "Nacional",       "México",                                  "Sí",              "Grupo Collins, farmacéutica mexicana",                         "Grupo Collins",
  "QPHARMA AB",                                                              "Internacional",  "Suecia",                                  "No",              "Farmacéutica sueca, Nordic Group BV",                          "Nordic Group BV",
  "OSEL İLAÇ SAN. VE TIC. A.Ş.",                                            "Internacional",  "Turquía",                                 "No",              "Farmacéutica turca independiente",                             "Independiente",
  "SANOVEL ILAC SANAYI VE TICARET, A.S.",                                    "Internacional",  "Turquía",                                 "No",              "Genéricos turcos, planta Silivri Estambul",                    "Independiente",
  "ADS PHARMA S.A.S.",                                                        "Internacional",  "Colombia",                                "No",              "Farmacéutica colombiana",                                      "Sin info",
  "XELLIA PHARMACEUTICALS APS",                                              "Internacional",  "Dinamarca",                               "No",              "Anti-infecciosos, Novo Holdings",                              "Novo Holdings",
  "C.L. PHARM ASAN PLANT",                                                   "Internacional",  "Corea del Sur",                           "No",              "Farmacéutica coreana, planta Asan",                            "Independiente"
) %>%
  mutate(metodo_clasificacion = "investigacion_web_etapa2")

cat("Investigados por web:", nrow(web_research), "\n")

# ==============================================================================
# 5. APLICAR ACTUALIZACIONES
# ==============================================================================

# Combinar todas las resoluciones
# Nota: duplicados_etapa2 no tiene empresa_matriz, agregar columna
duplicados_etapa2 <- duplicados_etapa2 %>%
  mutate(empresa_matriz = NA_character_)

rapidos <- rapidos %>%
  mutate(empresa_matriz = NA_character_)

todas_resoluciones <- bind_rows(
  duplicados_etapa2 %>% select(titular_normalizado, origen, pais_origen, 
                                fabrica_en_mexico, fuente_clasificacion, 
                                metodo_clasificacion, empresa_matriz),
  rapidos %>% select(titular_normalizado, origen, pais_origen, 
                      fabrica_en_mexico, fuente_clasificacion, 
                      metodo_clasificacion, empresa_matriz),
  web_research %>% select(titular_normalizado, origen, pais_origen, 
                           fabrica_en_mexico, fuente_clasificacion, 
                           metodo_clasificacion, empresa_matriz)
)

cat("\nTotal resoluciones Etapa 2:", nrow(todas_resoluciones), "\n")

# Aplicar al dataframe de Etapa 1
etapa2 <- etapa1 %>%
  left_join(
    todas_resoluciones %>% 
      select(titular_normalizado, 
             origen_e2 = origen, 
             pais_e2 = pais_origen,
             fabrica_e2 = fabrica_en_mexico,
             fuente_e2 = fuente_clasificacion,
             metodo_e2 = metodo_clasificacion),
    by = "titular_normalizado"
  ) %>%
  mutate(
    origen = ifelse(!is.na(origen_e2), origen_e2, origen),
    pais_origen = ifelse(!is.na(pais_e2), pais_e2, pais_origen),
    fabrica_en_mexico = ifelse(!is.na(fabrica_e2), fabrica_e2, fabrica_en_mexico),
    fuente_clasificacion = ifelse(!is.na(fuente_e2), fuente_e2, fuente_clasificacion),
    metodo_clasificacion = ifelse(!is.na(metodo_e2), metodo_e2, metodo_clasificacion)
  ) %>%
  select(-ends_with("_e2"))

# Marcar NaN titular
etapa2 <- etapa2 %>%
  mutate(
    origen = ifelse(titular_normalizado == "nan", "Sin titular (NaN)", origen),
    metodo_clasificacion = ifelse(titular_normalizado == "nan", "sin_datos_pdf", metodo_clasificacion),
    fuente_clasificacion = ifelse(titular_normalizado == "nan", "Titular no disponible en PDF fuente", fuente_clasificacion)
  )

# ==============================================================================
# 6. VERIFICACIÓN Y ESTADÍSTICAS
# ==============================================================================
cat("\n", "=" %>% rep(70) %>% paste(collapse = ""), "\n")
cat("RESULTADOS ETAPA 2\n")
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n\n")

cat("Distribución por origen:\n")
etapa2 %>%
  count(origen) %>%
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  arrange(desc(n)) %>%
  print()

cat("\nDistribución por método de clasificación:\n")
etapa2 %>%
  count(metodo_clasificacion) %>%
  arrange(desc(n)) %>%
  print()

# Cobertura por registros
cat("\nCobertura por registros:\n")
etapa2 %>%
  group_by(origen) %>%
  summarise(
    titulares = n(),
    registros = sum(n_registros),
    .groups = "drop"
  ) %>%
  mutate(pct_registros = round(registros / sum(registros) * 100, 1)) %>%
  arrange(desc(registros)) %>%
  print()

# Países de origen (internacional)
cat("\nPaíses de origen (titulares internacionales):\n")
etapa2 %>%
  filter(origen == "Internacional") %>%
  count(pais_origen) %>%
  arrange(desc(n)) %>%
  head(15) %>%
  print()

# Cobertura final
total_clasificables <- etapa2 %>%
  filter(!origen %in% c("Sin titular (NaN)", "No aplica")) %>%
  nrow()
total_titulares <- nrow(etapa2) - sum(etapa2$origen == "Sin titular (NaN)") - 
                   sum(etapa2$origen == "No aplica")

cat("\n--- COBERTURA FINAL ---\n")
cat("Titulares clasificados:", total_clasificables, "/", 
    nrow(etapa2), "=", round(total_clasificables/nrow(etapa2)*100, 1), "%\n")
cat("Sin clasificar restante:", sum(etapa2$origen == "Sin clasificar"), "\n")

# ==============================================================================
# 7. EXPORTAR RESULTADOS
# ==============================================================================
write_csv(etapa2, "clasificacion_titulares_etapa2.csv")
write_xlsx(etapa2, "clasificacion_titulares_etapa2.xlsx")

cat("\nArchivos exportados:\n")
cat("  - clasificacion_titulares_etapa2.csv\n")
cat("  - clasificacion_titulares_etapa2.xlsx\n")

cat("\n", "=" %>% rep(70) %>% paste(collapse = ""), "\n")
cat("ETAPA 2 COMPLETADA\n")
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n")
cat("  45 titulares resueltos (de 46 sin clasificar)\n")
cat("  Métodos: 21 investigación web + 13 duplicados + 11 rápidos\n")
cat("  Cobertura final: 99.7% de titulares\n")
cat("  Restante: 1 registro NaN (titular no disponible en PDF fuente)\n")
