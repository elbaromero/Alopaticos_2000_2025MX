# Alopaticos_2000_2025MX 🇲🇽💊

**Análisis del mercado de medicamentos genéricos alopáticos en México (2000–2025)**

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
[![DOI](https://img.shields.io/badge/DOI-pending-blue.svg)]()
[![R](https://img.shields.io/badge/R-≥4.0-276DC3.svg)](https://www.r-project.org/)
[![Shiny](https://img.shields.io/badge/Shiny-Interactive-FF6F61.svg)](https://shiny.posit.co/)

## Descripción

Este repositorio contiene la base de datos abierta y el análisis completo de **22,869 registros sanitarios** de medicamentos alopáticos otorgados por la Comisión Federal para la Protección contra Riesgos Sanitarios (COFEPRIS) en México entre 2000 y 2025. El proyecto incluye:

- **Base de datos consolidada** con clasificación ATC de la OMS, origen empresarial y clasificación farmacológica
- **Análisis de brechas** frente al listado de Medicamentos Genéricos Intercambiables (MGI/CNIS)
- **Scripts R reproducibles** para cada etapa del procesamiento y análisis
- **Aplicación Shiny interactiva** para exploración visual de los datos
- **11 visualizaciones** del estado del mercado farmacéutico

## Hallazgos clave

| Indicador | Valor |
|-----------|-------|
| Total de registros sanitarios | 22,869 |
| Cobertura ATC | 73.4% (16,788 registros) |
| Moléculas sin genérico intercambiable (GAP) | 840 (13.0% de registros con ATC) |
| Grupos ATC con mayor GAP | V (49.2%), H (36.9%), B (34.6%), L (33.6%) |
| Participación empresa nacional | 41.6% (declinó de ~90% en 2004 a ~57% en 2025) |
| Titulares clasificados | 99.7% (1,159 empresas) |

## Estructura del repositorio

```
Alopaticos_2000_2025MX/
├── README.md
├── LICENSE                         # CC BY 4.0
├── CITATION.cff                    # Cómo citar este proyecto
├── CONTRIBUTING.md                 # Guía para contribuciones
├── .gitignore
│
├── data/
│   ├── processed/                  # Datos procesados listos para análisis
│   │   ├── base_datos_maestra_alopaticos.csv
│   │   ├── gap_analysis_mgi_full.csv
│   │   ├── gap_molecules_sin_intercambiabilidad.csv
│   │   ├── gap_resumen_por_atc.csv
│   │   ├── mgi_consolidado_2017.csv
│   │   └── clasificacion_titulares_etapa2.csv
│   ├── dictionaries/               # Diccionarios de mapeo
│   │   ├── diccionario_atc_mono.csv
│   │   ├── diccionario_atc_combos.csv
│   │   ├── diccionario_atc_who.csv
│   │   └── diccionario_esp_inn.json
│   └── DATA_DICTIONARY.md          # Descripción de variables
│
├── R/                              # Scripts R reproducibles
│   ├── 01_curado_base_datos.R
│   ├── 02_analisis_mercado_genericos.R
│   ├── 03_analisis_avanzado_indicadores.R
│   ├── 04_clasificacion_titulares_etapa2.R
│   ├── 05_clasificacion_atc_limpieza.R
│   └── 06_gap_analysis_mgi.R
│
├── shiny/                          # Aplicación Shiny interactiva
│   ├── app.R
│   └── www/
│
├── figures/                        # Visualizaciones generadas
│   ├── analisis_01_evolucion_temporal.png
│   ├── analisis_02_grupos_terapeuticos_atc.png
│   ├── analisis_03_nacional_vs_internacional.png
│   ├── ...
│   └── analisis_11_gap_overview.png
│
├── docs/                           # Documentación del proyecto
│   ├── marco_regulatorio_DOF.md
│   ├── 07_propuestas_analisis_mercado.md
│   ├── 08_estrategia_clasificacion_farmacologica.md
│   └── 09_estrategia_clasificacion_empresas_titulares.md
│
└── manuscript/                     # Manuscrito académico
```

## Fuentes de datos

| Fuente | Descripción |
|--------|-------------|
| [COFEPRIS](https://www.gob.mx/cofepris) | Registros sanitarios de medicamentos alopáticos (otorgados, prorrogados, cancelados, revocados, modificados) |
| [Diario Oficial de la Federación](https://www.dof.gob.mx/) | Acuerdo del 19 de septiembre de 2017 — listado MGI |
| [OMS — ATC/DDD Index](https://www.whocc.no/atc_ddd_index/) | Clasificación Anatómica Terapéutica Química |
| [ANAFAM](https://www.anafam.org.mx/) | Asociación Nacional de Fabricantes de Medicamentos |
| [CANIFARMA](https://www.canifarma.org.mx/) | Cámara Nacional de la Industria Farmacéutica |
| [Listado de Medicamentos de Referencia 2025](https://www.gob.mx/cofepris) | LMR 2025/01 (367 fármacos de referencia) |

## Requisitos

### R (≥ 4.0)

```r
install.packages(c(
  "tidyverse", "readxl", "writexl", "janitor",
  "ggplot2", "scales", "viridis", "patchwork",
  "treemap", "ggrepel", "ComplexHeatmap",
  "shiny", "shinydashboard", "DT", "plotly"
))
```

## Reproducibilidad

Los scripts R se ejecutan en orden secuencial:

1. `01_curado_base_datos.R` — Extracción y consolidación de datos desde PDFs
2. `02_analisis_mercado_genericos.R` — Análisis básico del mercado
3. `03_analisis_avanzado_indicadores.R` — Indicadores avanzados (HHI, concentración)
4. `04_clasificacion_titulares_etapa2.R` — Clasificación de empresas titulares
5. `05_clasificacion_atc_limpieza.R` — Mapeo ATC y limpieza Art. 226
6. `06_gap_analysis_mgi.R` — Análisis de brechas MGI/CNIS

## Aplicación Shiny

Para ejecutar la aplicación interactiva:

```r
shiny::runApp("shiny/")
```

La aplicación permite:
- Explorar la evolución temporal de registros por sexenio
- Filtrar por grupo terapéutico ATC, tipo de empresa y clasificación
- Visualizar el mapa de brechas de intercambiabilidad
- Consultar la base de datos completa con filtros interactivos
- Descargar subconjuntos de datos en formato CSV

## Contexto regulatorio

La política de medicamentos genéricos en México se rige por la Ley General de Salud (Art. 221, 225, 226) y los reglamentos de COFEPRIS. Desde 1998, se establecieron los requisitos de intercambiabilidad para medicamentos genéricos. El *Acuerdo del DOF del 19 de septiembre de 2017* consolidó el listado de sustancias activas con pruebas de intercambiabilidad obligatorias.

Los cambios en las políticas de salud están estrechamente ligados a los períodos presidenciales de seis años (*sexenios*), lo que se refleja en la dinámica de otorgamiento de registros sanitarios.

## Referencia bibliográfica

> Zhong, H., Tran, P., & Gao, Z. (2018). Applicability of the FDA pilot program on summary basis of approval information for ANDAs. *Pharmaceutics*, 10(4), 263. https://doi.org/10.3390/pharmaceutics10040263

## Cómo citar

Consulta el archivo [`CITATION.cff`](CITATION.cff) para la citación completa.

## Licencia

Este proyecto se distribuye bajo la licencia [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).

## Contacto

**Elba Romero** — Universidad de Guadalajara  
📧 elba.romero@academicos.udg.mx
