# Propuestas de Análisis, Visualización e Indicadores del Mercado de Medicamentos Genéricos en México

**Proyecto:** Mapa de Productos Farmacéuticos Alopáticos Aprobados en México  
**Fecha:** 15 de abril de 2026  
**Referencia base:** Zhong et al. (2018) *Pharmaceutics* 10(4):263  
**Base de datos:** 22,869 registros COFEPRIS (2001–2025)  
**Equipo:** Farmacometría UdG / CECYPE

---

## I. Marco Conceptual del Análisis

El análisis propuesto se estructura en cuatro dimensiones, siguiendo la lógica del artículo de Zhong et al. (2018) adaptada al contexto regulatorio mexicano:

1. **Dimensión temporal** — Evolución de registros sanitarios a lo largo del tiempo y por sexenio
2. **Dimensión estructural** — Composición del mercado por formas farmacéuticas, vías de administración y clasificación regulatoria
3. **Dimensión competitiva** — Concentración de mercado, actores dominantes y diversidad de oferta
4. **Dimensión regulatoria** — Impacto de reformas y políticas públicas en el comportamiento del mercado

---

## II. Propuestas de Análisis

### Análisis 1: Cronología de Registros Sanitarios Otorgados (Timeline)

- **Objetivo:** Visualizar la dinámica de aprobación de medicamentos alopáticos entre 2001 y 2025.
- **Equivalencia Zhong et al.:** Figura 2a — "Number of NDA and ANDA approvals per year."
- **Método:** Gráfico de barras por año con línea de tendencia LOESS y líneas verticales indicando cambios de sexenio.
- **Hitos regulatorios a marcar:** Decreto de genéricos intercambiables (1998), Reglamento de Insumos para la Salud (2008), NOM-177-SSA1-2013, Decreto de biosimilares (2014), implementación del TMEC (2020).
- **Variables:** `anio`, `tipo_accion == "otorgado"`
- **Visualización:** `ggplot2::geom_col` + `geom_smooth` + `geom_vline` anotaciones

### Análisis 2: Balance Neto de Registros (Otorgados vs. Retirados)

- **Objetivo:** Evaluar la tasa de crecimiento neto del mercado comparando nuevos registros contra cancelaciones y revocaciones.
- **Equivalencia Zhong et al.:** Figura 2b,c — balance de aprobaciones vs retiros del mercado.
- **Método:** Gráfico de barras divergente (espejo): otorgados hacia arriba, cancelados/revocados hacia abajo.
- **Variables:** `tipo_accion_grupo` ∈ {Otorgado, Cancelado, Revocado}, `anio`
- **Indicador derivado:** Tasa de crecimiento neto anual = (Otorgados – Retirados) / Total acumulado

### Análisis 3: Distribución por Forma Farmacéutica

- **Objetivo:** Identificar las formas farmacéuticas predominantes en el mercado de genéricos mexicano.
- **Equivalencia Zhong et al.:** Figura 3 — "Distribution of FDA-approved products by dosage form."
- **Método:** Gráfico de barras horizontal con las top 15 formas farmacéuticas, incluyendo porcentaje.
- **Preprocesamiento:** Estandarización de variantes (Tableta/Tabletas, Cápsula/Cápsulas, etc.).
- **Variables:** `forma_farmaceutica`, con agrupamiento estandarizado
- **Insight esperado:** Predominio de formas sólidas orales (tabletas, cápsulas) vs. parenterales e inyectables.

### Análisis 4: Top Titulares de Registros Sanitarios

- **Objetivo:** Identificar los laboratorios/empresas con mayor número de registros sanitarios otorgados.
- **Método:** Gráfico de barras horizontal (top 20) con limpieza de nombres de titulares.
- **Variables:** `titular`, `tipo_accion == "otorgado"`
- **Análisis complementario:** Distinguir entre laboratorios nacionales vs. transnacionales (requiere catalogación manual posterior).

### Análisis 5: Concentración de Mercado — Índice Herfindahl-Hirschman (HHI) y CR4

- **Objetivo:** Medir el grado de concentración/competencia en el mercado de registros sanitarios a lo largo del tiempo.
- **Método:** Cálculo anual del HHI y del índice CR4 (participación de los 4 principales titulares).
- **Interpretación:**
  - HHI < 1,500 → Mercado competitivo
  - HHI 1,500–2,500 → Moderadamente concentrado
  - HHI > 2,500 → Altamente concentrado
- **Variables:** `titular`, `anio`, participación porcentual por titular
- **Visualización:** Panel dual: línea de HHI + línea de número de titulares únicos por año.

### Análisis 6: Ciclo de Vida de Registros por Sexenio

- **Objetivo:** Comparar la política regulatoria entre administraciones federales evaluando volumen de acciones por tipo.
- **Método:** Gráfico de barras agrupadas: Otorgados, Prorrogados, Cancelados y Revocados por sexenio.
- **Sexenios:** Fox (2000–2006), Calderón (2006–2012), Peña Nieto (2012–2018), AMLO (2018–2024), Sheinbaum (2024+).
- **Variables:** `sexenio`, `tipo_accion_grupo`
- **Insight esperado:** Identificar sexenios con mayor actividad de depuración del padrón (cancelaciones/revocaciones).

### Análisis 7: Clasificación según Art. 226 de la Ley General de Salud

- **Objetivo:** Describir la distribución de medicamentos registrados por fracción del Art. 226 (I a VI).
- **Método:** Gráfico de barras con porcentajes.
- **Contexto regulatorio:**
  - Fracción I: Narcóticos
  - Fracción II: Psicotrópicos
  - Fracción III: Requieren receta médica que se retiene
  - Fracción IV: Requieren receta médica (venta libre en farmacias)
  - Fracción V: Medicamentos sin receta, venta en farmacias
  - Fracción VI: Medicamentos de libre venta (OTC)
- **Variables:** `clasificacion`, `tipo_accion == "otorgado"`

### Análisis 8: Denominaciones Genéricas Más Registradas (Competencia por Molécula)

- **Objetivo:** Identificar los principios activos con mayor número de registros sanitarios, indicando mayor competencia genérica.
- **Equivalencia Zhong et al.:** Tabla de principios activos más frecuentes.
- **Método:** Ranking de top 25 denominaciones genéricas; análisis de diversidad de titulares por molécula.
- **Variables:** `denominacion_generica`, `titular`
- **Indicador derivado:** Índice de competencia por molécula = n_titulares / n_registros

### Análisis 9: Supervivencia de Registros Sanitarios

- **Objetivo:** Estimar la proporción de registros que sobreviven (no son cancelados ni revocados) y su tiempo promedio de vigencia.
- **Método:** Cruce entre registros otorgados y retirados por `registro_sanitario`; cálculo de años de vigencia.
- **Variables:** `registro_sanitario`, `anio` (otorgamiento vs. retiro)
- **Indicadores derivados:**
  - Tasa de retiro global
  - Tiempo promedio de vigencia (años)
  - Curva de supervivencia tipo Kaplan-Meier (si los datos lo permiten)

---

## III. Propuestas de Análisis Avanzado (Nivel 2)

### Análisis 10: Evolución del Tipo de Medicamento (2021–2025)

- **Objetivo:** Evaluar la composición del mercado por tipo de medicamento: Genérico, Innovador, Biocomparable, Molécula Nueva.
- **Limitación:** Dato disponible solo desde 2021 (211 Genérico, 16 Moléculas Nuevas, 9 Biocomparable, 9 Innovador).
- **Método:** Gráfico de barras apiladas o treemap por año.
- **Variables:** `tipo_medicamento`, `anio` (2021+)

### Análisis 11: Mapa de Calor — Forma Farmacéutica × Sexenio

- **Objetivo:** Identificar cambios en preferencias de formas farmacéuticas a lo largo de las administraciones.
- **Método:** Heatmap con `geom_tile`; intensidad por frecuencia normalizada.
- **Variables:** `forma_farmaceutica` (top 10), `sexenio`

### Análisis 12: Red de Co-ocurrencia de Principios Activos en Combinaciones

- **Objetivo:** Identificar las combinaciones de principios activos más frecuentes en formulaciones.
- **Método:** Separar `denominacion_generica` por comas; construir red de co-ocurrencia con paquete `igraph`.
- **Variables:** `denominacion_generica` (registros con múltiples componentes)

### Análisis 13: Diversificación de Portafolio por Titular

- **Objetivo:** Evaluar si los principales laboratorios se especializan o diversifican en formas farmacéuticas y áreas terapéuticas.
- **Método:** Gráfico de Sankey (titular → forma farmacéutica) o gráfico de burbujas.
- **Variables:** `titular`, `forma_farmaceutica`, `denominacion_generica`

### Análisis 14: Medicamentos Huérfanos — Análisis Dedicado

- **Objetivo:** Caracterizar el panorama de medicamentos huérfanos en México: volumen, titulares, tipos de acción.
- **Método:** Análisis descriptivo dedicado (534 registros).
- **Variables:** Todos los registros con `tipo_accion` que contenga "huerfano"
- **Contexto:** México implementó su política de medicamentos huérfanos alineándose con estándares internacionales.

### Análisis 15: Análisis de Brecha de Genéricos (Gap Analysis)

- **Objetivo:** Identificar principios activos donde existe poca o nula competencia genérica (1 solo titular).
- **Método:** Filtrar denominaciones genéricas con n_titulares_distintos ≤ 2; listar como oportunidades de mercado.
- **Utilidad:** Política pública (acceso a medicamentos) y estrategia industrial (oportunidades comerciales).

---

## IV. Sistema de Indicadores para Evaluación del Mercado

### A. Indicadores de Volumen y Dinámica

| No. | Indicador | Fórmula / Descripción | Periodicidad |
|-----|-----------|----------------------|--------------|
| 1 | Total de registros sanitarios vigentes | Σ otorgados − Σ cancelados − Σ revocados | Acumulado |
| 2 | Registros otorgados por año | count(tipo_accion == "otorgado") por año | Anual |
| 3 | Tasa de crecimiento neto anual | (Otorgados − Retirados) / Total acumulado × 100 | Anual |
| 4 | Registros prorrogados por año | count(tipo_accion == "prorrogado") por año | Anual |
| 5 | Tasa de retiro (cancelación + revocación) | (Cancelados + Revocados) / Total otorgados × 100 | Acumulado |

### B. Indicadores de Estructura del Mercado

| No. | Indicador | Fórmula / Descripción | Periodicidad |
|-----|-----------|----------------------|--------------|
| 6 | Número de titulares activos | n_distinct(titular) con registros vigentes | Anual |
| 7 | Índice Herfindahl-Hirschman (HHI) | Σ(participación²) de cada titular | Anual |
| 8 | Índice CR4 | Participación acumulada de los 4 principales titulares (%) | Anual |
| 9 | Índice de diversidad de formas farmacéuticas | n_distinct(forma_farmaceutica) / total registros | Anual |
| 10 | Razón genérico/innovador | n_genéricos / n_innovadores (disponible 2021+) | Anual |

### C. Indicadores de Competencia por Molécula

| No. | Indicador | Fórmula / Descripción | Periodicidad |
|-----|-----------|----------------------|--------------|
| 11 | Competidores por molécula | n_distinct(titular) por denominación genérica | Transversal |
| 12 | Moléculas con competencia monopolística | count(denominaciones con 1 solo titular) | Transversal |
| 13 | Moléculas con alta competencia | count(denominaciones con ≥ 5 titulares) | Transversal |
| 14 | Índice de competencia molecular | Promedio de titulares por molécula | Anual |

### D. Indicadores de Ciclo de Vida

| No. | Indicador | Fórmula / Descripción | Periodicidad |
|-----|-----------|----------------------|--------------|
| 15 | Tiempo promedio de vigencia | Media de (año_retiro − año_otorgamiento) | Acumulado |
| 16 | Tasa de supervivencia a 5 años | % registros no retirados después de 5 años | Por cohorte |
| 17 | Proporción de prórrogas | Prorrogados / Total otorgados × 100 | Anual |

### E. Indicadores de Política Regulatoria (por Sexenio)

| No. | Indicador | Fórmula / Descripción | Periodicidad |
|-----|-----------|----------------------|--------------|
| 18 | Productividad regulatoria | Registros otorgados / 6 años del sexenio | Por sexenio |
| 19 | Índice de depuración | (Cancelados + Revocados) / Otorgados × 100 | Por sexenio |
| 20 | Velocidad de entrada al mercado | Tendencia del número de registros nuevos | Por sexenio |
| 21 | Diversidad de nuevos entrantes | n_distinct(titular) de nuevos registros / total nuevos | Por sexenio |

### F. Indicadores de Medicamentos Huérfanos

| No. | Indicador | Fórmula / Descripción | Periodicidad |
|-----|-----------|----------------------|--------------|
| 22 | Total de designaciones huérfanas | count(tipo_accion contiene "huerfano") | Acumulado |
| 23 | Proporción de huérfanos sobre total | Huérfanos / Total registros × 100 | Anual |
| 24 | Titulares con designaciones huérfanas | n_distinct(titular) en huérfanos | Acumulado |

---

## V. Propuestas de Visualización Complementarias

### Dashboard Integrado (Sugerencia de implementación en R Shiny o Quarto Dashboard)

1. **Panel resumen** — Tarjetas con los 5 indicadores principales (total registros, tasa de retiro, HHI, n_titulares, n_moléculas).
2. **Panel temporal** — Timeline interactivo con filtros por sexenio, tipo de acción y forma farmacéutica.
3. **Panel de competencia** — Buscador por molécula que muestre todos los titulares y registros asociados.
4. **Panel regulatorio** — Línea de tiempo del marco regulatorio del DOF superpuesta sobre las tendencias de registros.
5. **Panel de huérfanos** — Análisis dedicado del segmento de medicamentos huérfanos.

### Tablas de Resumen Propuestas

- **Tabla 1:** Resumen estadístico por sexenio (otorgados, cancelados, revocados, prorrogados, neto)
- **Tabla 2:** Top 30 denominaciones genéricas con indicadores de competencia
- **Tabla 3:** Top 20 titulares con diversificación de portafolio
- **Tabla 4:** Evolución del HHI y CR4 por año

---

## VI. Limitaciones y Consideraciones Metodológicas

1. **Cobertura temporal asimétrica:** Los registros otorgados cubren 2001–2025, mientras que cancelados, revocados y prorrogados cubren periodos distintos. Las comparaciones intertemporales deben considerar esto.
2. **Tipo de medicamento disponible solo desde 2021:** La distinción genérico/innovador/biocomparable es limitada a los últimos 4 años de la base.
3. **Estandarización de nombres:** Titulares y denominaciones genéricas pueden tener variantes ortográficas que requieren armonización (contemplado en el script `01_curado_base_datos.R`).
4. **Datos faltantes de clasificación:** Registros anteriores a cierta fecha no contienen la fracción del Art. 226.
5. **Sesgo de disponibilidad:** Los PDFs publicados por COFEPRIS pueden no representar la totalidad del universo de registros, especialmente en años anteriores a 2010.

---

## VII. Referencia Metodológica

El diseño de estos análisis sigue la estructura propuesta por:

> Zhong, H.; Tran, V.; Bhatt, S.; et al. (2018). "A Comprehensive Map of FDA-Approved Pharmaceutical Products." *Pharmaceutics*, 10(4), 263. [https://doi.org/10.3390/pharmaceutics10040263](https://doi.org/10.3390/pharmaceutics10040263)

Adaptaciones al contexto mexicano incluyen:
- Uso de sexenios como unidad de análisis político-regulatorio
- Incorporación del marco regulatorio del DOF como variable contextual
- Inclusión de medicamentos huérfanos como categoría de análisis
- Uso del HHI y CR4 como indicadores de concentración del mercado regulado (no comercial)

---

*Documento generado como parte del Proyecto de Base de Datos de Medicamentos Genéricos en México.*  
*Farmacometría UdG — Abril 2026*
