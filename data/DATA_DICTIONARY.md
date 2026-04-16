# Diccionario de Datos / Data Dictionary

## `base_datos_maestra_alopaticos.csv`

Base de datos consolidada de 22,869 registros sanitarios de medicamentos alopáticos otorgados por COFEPRIS (2000–2025).

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `registro_sanitario` | string | Número de registro sanitario asignado por COFEPRIS |
| `titular` | string | Nombre de la empresa titular del registro |
| `denominacion_distintiva` | string | Nombre comercial del medicamento |
| `denominacion_generica` | string | Denominación genérica (principio activo) |
| `forma_farmaceutica` | string | Forma farmacéutica (tabletas, cápsulas, solución, etc.) |
| `clasificacion` | string | Clasificación original según Art. 226 LGS (I–VI) |
| `vigencia` | string | Fecha de vigencia del registro |
| `tipo_accion` | string | Tipo de acción registrada (otorgado, prorrogado, cancelado, revocado, modificado) |
| `anio` | numeric | Año de la acción registrada |
| `fuente` | string | Archivo PDF de origen |
| `tipo_medicamento` | string | Tipo de medicamento (alopático) |
| `sexenio` | string | Período presidencial (sexenio) correspondiente |
| `anio_registro` | numeric | Año de otorgamiento del registro sanitario |
| `clasificacion_limpia` | string | Clasificación Art. 226 LGS normalizada y corregida |
| `atc_code` | string | Código ATC (Anatomical Therapeutic Chemical) de la OMS |
| `atc_nivel1` | string | Primer nivel del código ATC (letra) |
| `atc_nivel1_nombre` | string | Nombre del grupo anatómico ATC |
| `es_combinacion` | boolean | Indica si es una combinación de principios activos |
| `n_componentes` | numeric | Número de principios activos en la formulación |
| `grupo_terapeutico` | string | Grupo terapéutico en español |
| `origen_empresa` | string | Clasificación de origen: Nacional, Internacional, Nacional (probable) |
| `fabrica_mexico` | string | Indica si la empresa fabrica en México |
| `pais_origen_empresa` | string | País de origen de la empresa titular |

## `gap_analysis_mgi_full.csv`

Resultado del cruce de 16,788 registros con ATC asignado contra el listado de Medicamentos Genéricos Intercambiables (MGI/CNIS).

Columnas adicionales a `base_datos_maestra_alopaticos.csv`:

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `gap_status` | string | Estado de intercambiabilidad: "MGI" (con genérico intercambiable) o "GAP" (sin genérico intercambiable aprobado) |

## `gap_molecules_sin_intercambiabilidad.csv`

Lista de 840 denominaciones genéricas únicas con registro activo pero sin prueba de intercambiabilidad aprobada.

## `gap_resumen_por_atc.csv`

Resumen del análisis de brechas por grupo terapéutico ATC (14 grupos).

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `atc_nivel1` | string | Letra del grupo ATC |
| `atc_nivel1_nombre` | string | Nombre del grupo anatómico |
| `total` | numeric | Total de registros en el grupo |
| `mgi` | numeric | Registros con genérico intercambiable |
| `gap` | numeric | Registros sin genérico intercambiable |
| `pct_gap` | numeric | Porcentaje de GAP |

## `mgi_consolidado_2017.csv`

Listado oficial de 2,439 sustancias activas del acuerdo DOF del 19 de septiembre de 2017 que establece los medicamentos genéricos intercambiables.

## `clasificacion_titulares_etapa2.csv`

Clasificación de las 1,159 empresas titulares de registro sanitario por origen (Nacional/Internacional), con cobertura del 99.7%.

## Diccionarios (carpeta `dictionaries/`)

- `diccionario_atc_mono.csv`: Mapeo de denominaciones genéricas monocomponente a códigos ATC (1,467 entradas)
- `diccionario_atc_combos.csv`: Mapeo de combinaciones de principios activos a códigos ATC (2,058 entradas)
- `diccionario_atc_who.csv`: Índice ATC/DDD de la OMS (6,971 entradas)
- `diccionario_esp_inn.json`: Diccionario español→INN para denominaciones genéricas (230+ entradas)

## Sexenios presidenciales

| Código | Período | Presidente |
|--------|---------|------------|
| 1994-2000 Zedillo | 1994–2000 | Ernesto Zedillo |
| 2000-2006 Fox | 2000–2006 | Vicente Fox |
| 2006-2012 Calderón | 2006–2012 | Felipe Calderón |
| 2012-2018 Peña Nieto | 2012–2018 | Enrique Peña Nieto |
| 2018-2024 AMLO | 2018–2024 | Andrés Manuel López Obrador |
| 2024-2030 Sheinbaum | 2024–2030 | Claudia Sheinbaum |

## Grupos terapéuticos ATC (Nivel 1)

| Código | Grupo |
|--------|-------|
| A | Aparato Digestivo y Metabolismo |
| B | Sangre y Órganos Hematopoyéticos |
| C | Sistema Cardiovascular |
| D | Dermatológicos |
| G | Sistema Genitourinario y Hormonas Sexuales |
| H | Preparados Hormonales Sistémicos |
| J | Antiinfecciosos de Uso Sistémico |
| L | Agentes Antineoplásicos e Inmunomoduladores |
| M | Sistema Musculoesquelético |
| N | Sistema Nervioso |
| P | Antiparasitarios, Insecticidas y Repelentes |
| R | Sistema Respiratorio |
| S | Órganos de los Sentidos |
| V | Varios |
