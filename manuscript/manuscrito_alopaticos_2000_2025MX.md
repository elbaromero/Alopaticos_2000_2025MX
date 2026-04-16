# Análisis del mercado de medicamentos genéricos alopáticos en México (2000–2025): registros sanitarios, clasificación ATC y brechas de intercambiabilidad

**Romero E.¹**

¹ Universidad de Guadalajara, Guadalajara, Jalisco, México.
Correo electrónico: elba.romero@academicos.udg.mx

**Conflicto de intereses:** La autora declara no tener conflictos de interés.

**Financiamiento:** Este trabajo no recibió financiamiento externo.

**Fecha de recepción:** [en revisión]
**Fecha de aceptación:** [pendiente]

---

## Abstract (Resumen estructurado)

### Español

**Antecedentes.** Los medicamentos genéricos alopáticos representan el pilar fundamental de la accesibilidad farmacológica en México. Desde la implementación del sistema de Medicamentos Genéricos Intercambiables (MGI) en 1998, la Comisión Federal para la Protección contra Riesgos Sanitarios (COFEPRIS) ha otorgado, prorrogado, cancelado y revocado registros sanitarios cuya magnitud y distribución temporal no habían sido analizadas de manera integral en el período 2000–2025.

**Objetivo.** Caracterizar el universo de registros sanitarios de medicamentos genéricos alopáticos en México durante el período 2000–2025, describir su distribución por grupo terapéutico ATC, clasificación del Artículo 226 de la Ley General de Salud (LGS), origen empresarial y sexenio político; e identificar las brechas de intercambiabilidad respecto al listado vigente de la MGI/CNIS.

**Métodos.** Se construyó una base de datos a partir de los registros públicos de COFEPRIS (PDFs de acuerdos del Diario Oficial de la Federación), consolidando 22,869 registros de tipo otorgado, prorrogado, cancelado, revocado, modificación y huérfano. La clasificación farmacológica se realizó mediante mapeo al sistema ATC/DDD de la OMS (cobertura: 73.4%). Las empresas titulares fueron clasificadas por origen (nacional/internacional) con base en directorios de ANAFAM/CANIFARMA. El análisis de brechas se efectuó cruzando los registros con el Acuerdo DOF del 19 de septiembre de 2017 (2,439 sustancias) y la Lista de Medicamentos de Referencia (LMR) 2025 (367 medicamentos). El análisis estadístico se realizó con R 4.x (paquetes tidyverse, ggplot2).

**Resultados.** Se consolidaron 22,869 registros sanitarios en el período 2000–2025. El grupo ATC J (Antiinfecciosos) concentró el mayor número de registros, seguido de N (Sistema Nervioso) y A (Digestivo y Metabolismo). El 41.6% de los registros correspondió a empresas de origen nacional, proporción que disminuyó del ~90% en 2004 al ~57% en 2025. El análisis de brechas identificó que el 13.0% de las denominaciones con código ATC (2,188 registros / 840 moléculas únicas) carece de genérico intercambiable aprobado, con mayor déficit en los grupos V (Varios, 49.2%), H (Hormonales, 36.9%) y B (Sangre, 34.6%).

**Conclusiones.** El mercado de genéricos alopáticos en México muestra una expansión sostenida en 25 años, con una internacionalización progresiva de los titulares de registro. Las brechas de intercambiabilidad identificadas representan un desafío de política pública prioritario, especialmente en oncología, hormonología y hematología. Se recomienda fortalecer los mecanismos de actualización del listado MGI y promover estudios de bioequivalencia para las moléculas con mayor impacto en salud pública.

**Palabras clave:** medicamentos genéricos; intercambiabilidad; COFEPRIS; registros sanitarios; clasificación ATC; política farmacéutica; México.

---

### English

**Background.** Generic allopathic medicines are the fundamental pillar of pharmacological accessibility in Mexico. Since the implementation of the Interchangeable Generic Medicines (MGI) system in 1998, the Federal Commission for the Protection against Sanitary Risks (COFEPRIS) has granted, extended, cancelled, and revoked sanitary registrations whose magnitude and temporal distribution had not been comprehensively analyzed over the 2000–2025 period.

**Objective.** To characterize the universe of sanitary registrations for generic allopathic medicines in Mexico during 2000–2025, describing their distribution by ATC therapeutic group, classification under Article 226 of the General Health Law (LGS), company origin, and political sexenio; and to identify interchangeability gaps relative to the current MGI/CNIS list.

**Methods.** A database was constructed from COFEPRIS public registries (PDF files from Diario Oficial de la Federación agreements), consolidating 22,869 records of type granted, extended, cancelled, revoked, modification, and orphan. Pharmacological classification was performed by mapping to the WHO ATC/DDD system (coverage: 73.4%). Holder companies were classified by origin (national/international) using ANAFAM/CANIFARMA directories. The gap analysis was performed by cross-referencing records with the DOF Agreement of September 19, 2017 (2,439 substances) and the 2025 Reference Medicine List (LMR, 367 medicines). Statistical analysis was performed in R 4.x (tidyverse, ggplot2 packages).

**Results.** A total of 22,869 sanitary registrations were consolidated for 2000–2025. ATC group J (Anti-infectives) concentrated the largest number of registrations, followed by N (Nervous System) and A (Alimentary Tract and Metabolism). National companies held 41.6% of registrations, a proportion that declined from ~90% in 2004 to ~57% in 2025. The gap analysis identified that 13.0% of denominations with ATC codes (2,188 records / 840 unique molecules) lack an approved interchangeable generic, with the greatest deficit in groups V (Various, 49.2%), H (Hormonal, 36.9%), and B (Blood, 34.6%).

**Conclusions.** The generic allopathic medicine market in Mexico shows sustained expansion over 25 years, with a progressive internationalization of registration holders. The identified interchangeability gaps represent a priority public policy challenge, particularly in oncology, hormonology, and hematology. Strengthening the MGI list update mechanisms and promoting bioequivalence studies for high-impact molecules is recommended.

**Keywords:** generic medicines; interchangeability; COFEPRIS; sanitary registrations; ATC classification; pharmaceutical policy; Mexico.

---

## 1. Introducción

### 1.1 Contexto global y regional de los medicamentos genéricos

Los medicamentos genéricos representan una estrategia central en los sistemas de salud contemporáneos para ampliar el acceso farmacológico a poblaciones de ingresos bajos y medios. A nivel global, los genéricos constituyen entre el 60% y el 80% del volumen total de medicamentos dispensados en los sistemas de salud pública [1]. En América Latina, la Organización Panamericana de la Salud (OPS/PAHO) estima que los medicamentos genéricos representan más del 60% de las prescripciones totales, con Brasil, México y Colombia como los mercados líderes en la región [2]. El segmento genérico en Latinoamérica proyecta alcanzar entre USD 39,400 y USD 64,200 millones para inicios de la década de 2030, con una tasa compuesta de crecimiento anual (CAGR) del 6-7% [3].

Desde la perspectiva académica, el análisis regulatorio de los registros sanitarios de medicamentos ha cobrado especial relevancia en el contexto de la globalización farmacéutica. Los trabajos de Zhong et al. (2018) sobre el sistema de aprobación de la FDA para medicamentos genéricos [4] proporcionan un marco de referencia metodológico para el estudio de sistemas de registro en otros contextos nacionales, demostrando que la caracterización exhaustiva de los portafolios de registros sanitarios permite identificar tendencias de innovación, concentración de mercado y brechas de acceso.

### 1.2 Marco regulatorio en México

El marco normativo que rige los medicamentos genéricos alopáticos en México se sostiene en la **Ley General de Salud (LGS)**, específicamente en sus artículos 221, 225 y 226. El **Artículo 221** define medicamento como "toda substancia o mezcla de substancias de origen natural o sintético que tenga efecto terapéutico, preventivo o rehabilitatorio, que se presente en forma farmacéutica y se identifique como tal por su actividad farmacológica, características físicas, químicas y biológicas" [5]. El **Artículo 225** establece la obligatoriedad de la denominación genérica en la identificación de todos los medicamentos comercializados en México [5]. El **Artículo 226** clasifica los medicamentos en seis grupos (I a VI) según los requisitos para su venta y suministro al público, desde los que requieren permiso especial de la Secretaría de Salud (Grupo I) hasta los que pueden expenderse en establecimientos distintos a farmacias sin receta médica (Grupo VI) [5].

La **COFEPRIS** (Comisión Federal para la Protección contra Riesgos Sanitarios), creada en 2001 como órgano desconcentrado de la Secretaría de Salud, es la autoridad sanitaria responsable de otorgar, modificar, prorrogar, cancelar y revocar los registros sanitarios de medicamentos en México [6]. Sus atribuciones se derivan del artículo 17 Bis de la LGS y del Reglamento de Insumos para la Salud (RIS). COFEPRIS ha implementado sucesivas reformas regulatorias que buscan armonizar el sistema mexicano con estándares internacionales, incluyendo la adopción de vías abreviadas de registro basadas en el reconocimiento de Autoridades Regulatorias de Referencia (ARR) en 2025 [7].

### 1.3 El sistema de Medicamentos Genéricos Intercambiables (MGI)

El sistema de **Medicamentos Genéricos Intercambiables (MGI)** fue instituido en México en 1998 mediante reformas a la LGS y al RIS, constituyendo uno de los avances regulatorios más significativos en la historia farmacéutica del país. Bajo este sistema, un medicamento genérico obtiene la designación "intercambiable" (MGI) cuando demuestra ser terapéuticamente equivalente al medicamento de referencia mediante pruebas de bioequivalencia *in vivo* o de perfil de disolución *in vitro*, conforme a los criterios establecidos en la Norma Oficial Mexicana NOM-177-SSA1-1998 y sus actualizaciones [8].

México y Brasil son los únicos países de América Latina hispanohablante que han regulado el registro de productos genéricos con declaración de intercambiabilidad vinculada a la demostración de equivalencia terapéutica, situación que los equipara con Canadá y Estados Unidos en el contexto regional [9]. El listado oficial de medicamentos susceptibles de ser declarados genéricos intercambiables se actualiza periódicamente mediante acuerdos publicados en el Diario Oficial de la Federación (DOF). El acuerdo de mayor relevancia en el período de estudio es el publicado el **19 de septiembre de 2017**, que establece la lista de 2,439 sustancias activas con criterios de prueba de intercambiabilidad definidos [10]. La **Lista de Medicamentos de Referencia (LMR) 2025** comprende 367 medicamentos de referencia, contra los cuales los genéricos deben demostrar bioequivalencia.

El **Centro Nacional de Información de Medicamentos y Alimentos (CNIS)**, como instancia técnica de apoyo, mantiene la base de datos oficial de los MGI aprobados, que constituye la referencia para el análisis de brechas de intercambiabilidad.

### 1.4 Contexto político: sexenios y política farmacéutica (1994-2025)

La política farmacéutica en México ha estado históricamente condicionada por los ciclos de gobierno sexenal. Desde la administración de **Ernesto Zedillo (1994-2000)**, que sentó las bases del sistema MGI con las reformas de 1998, cada sexenio ha dejado una huella diferenciada en el mercado de medicamentos genéricos:

- **Vicente Fox (2000-2006):** Expansión inicial del sistema MGI y creación de COFEPRIS (2001). Políticas de apertura comercial que favorecieron el ingreso de genéricos internacionales.
- **Felipe Calderón (2006-2012):** Aceleración de los registros sanitarios mediante reformas regulatorias. Críticas posteriores señalaron que las modificaciones de este período eliminaron requisitos de producción nacional para la venta al sector público [11].
- **Enrique Peña Nieto (2012-2018):** Implementación del acuerdo DOF 2017 sobre pruebas de intercambiabilidad; contratación consolidada de medicamentos; inicio del Seguro Popular reformado.
- **Andrés Manuel López Obrador (2018-2024):** Transformación del sistema de adquisición pública de medicamentos, disputas en el abasto, reforma al INSABI, y nuevo énfasis en producción nacional con el BIRMEX. Crisis de desabasto 2019-2022.
- **Claudia Sheinbaum (2024-presente):** Continuidad de la política de acceso y énfasis en producción nacional; introducción de vías abreviadas de registro COFEPRIS en 2025 [7].

Esta sucesión de políticas ha generado ciclos de expansión, estabilización y contracción en el registro de medicamentos genéricos que el presente análisis busca documentar de forma sistemática.

### 1.5 Brecha en la literatura

A pesar de la relevancia del mercado de medicamentos genéricos alopáticos en México, no existe en la literatura académica un análisis comprehensivo de la base de registros sanitarios de COFEPRIS en el período 2000-2025. Los trabajos previos se han enfocado en aspectos parciales: la regulación de bioequivalencia [12], la política de precios [13], la industria farmacéutica nacional [14], o estudios comparativos regionales [15]. El presente trabajo, basado en la extracción y consolidación de 22,869 registros de las fuentes primarias del DOF, constituye la primera caracterización integral del portafolio de registros sanitarios de genéricos alopáticos en México a lo largo de un cuarto de siglo.

### 1.6 Objetivo del estudio

El objetivo general de este trabajo es caracterizar el universo de registros sanitarios de medicamentos genéricos alopáticos en México durante el período 2000–2025, con los siguientes objetivos específicos: (1) describir la evolución temporal de los registros por tipo de acción regulatoria y sexenio; (2) clasificar los registros por grupo terapéutico ATC; (3) analizar la distribución por clasificación del Artículo 226 LGS; (4) determinar el origen empresarial (nacional/internacional) de los titulares de registro y su evolución temporal; y (5) cuantificar las brechas de intercambiabilidad entre el portafolio de registros activos y el listado MGI/CNIS vigente.

---

## 2. Materiales y Métodos

### 2.1 Fuente de datos y período de estudio

La fuente primaria de datos fue el repositorio público de registros sanitarios de COFEPRIS, disponible en formato PDF en el portal del **Diario Oficial de la Federación (DOF)** y en el sitio oficial de la Secretaría de Salud. El período de estudio comprende del 1 de enero de 2000 al 31 de diciembre de 2025.

Se recolectaron y procesaron los siguientes tipos de documentos:
- Acuerdos de registros sanitarios **otorgados** (nuevos registros)
- Acuerdos de **prórrogas** de registros sanitarios
- Acuerdos de **cancelaciones** de registros sanitarios
- Acuerdos de **revocaciones** de registros sanitarios
- Acuerdos de **modificaciones** a registros sanitarios
- Acuerdos de registros de medicamentos **huérfanos**

### 2.2 Construcción de la base de datos

La extracción de información de los PDFs del DOF se realizó mediante herramientas de procesamiento de texto con corrección manual de inconsistencias tipográficas. Para cada registro se capturaron los campos: número de registro sanitario, denominación genérica (DCI), forma farmacéutica, concentración, vía de administración, titular del registro, país de fabricación, fecha del acuerdo, tipo de acción regulatoria, y clasificación Art. 226 LGS. La base consolidada contiene **22,869 registros** únicos correspondientes al período 2000-2025.

Se realizaron **149 correcciones** a la clasificación original del Art. 226 LGS para resolver inconsistencias, duplicidades o errores evidentes en la fuente primaria, verificando cada corrección contra la normatividad vigente.

### 2.3 Clasificación farmacológica ATC

La clasificación farmacológica de los principios activos se realizó mediante mapeo al **sistema ATC/DDD de la OMS** (WHO Collaborating Centre for Drug Statistics Methodology, versión 2024) [16]. El proceso incluyó:

1. **Normalización terminológica:** Construcción de un diccionario español→DCI (Denominación Común Internacional) para resolver variantes de nombre en español hacia el nombre INN reconocido por la OMS.
2. **Mapeo ATC:** Asignación del código ATC de nivel 1 (grupo anatómico principal) a cada principio activo.
3. **Cobertura:** El 73.4% de los registros (16,788 de 22,869) obtuvo código ATC asignado. Las 973 denominaciones sin código ATC correspondieron principalmente a combinaciones a dosis fijas sin código ATC reconocido, productos con nomenclatura no estandarizada, y sustancias con clasificación ATC pendiente de actualización.

### 2.4 Clasificación por origen empresarial

Los titulares de registro fueron clasificados por su origen utilizando los directorios de la **ANAFAM** (Asociación Nacional de Fabricantes de Medicamentos), la **CANIFARMA** (Cámara Nacional de la Industria Farmacéutica), y búsqueda en fuentes secundarias (registros mercantiles, sitios web corporativos). Las categorías asignadas fueron:

- **Nacional:** Empresa con sede principal en México y operaciones de manufactura en el país.
- **Internacional:** Empresa con sede principal fuera de México.
- **Nacional probable:** Empresa con indicios de origen nacional pero sin confirmación documental plena.
- **Sin clasificar:** Empresa para la que no fue posible determinar origen con los recursos disponibles.

La cobertura de clasificación empresarial alcanzó el **99.7%** del total de registros.

### 2.5 Análisis de brechas de intercambiabilidad

El análisis de brechas de intercambiabilidad se realizó en tres etapas:

1. **Identificación del universo analizable:** De los 22,869 registros totales, se tomaron los 16,788 con código ATC asignado como base para el análisis de brechas.
2. **Cruce con listas de referencia:** Cada denominación genérica fue cruzada contra (a) el listado del Acuerdo DOF del 19 de septiembre de 2017, que define los criterios de prueba de intercambiabilidad para 2,439 sustancias [10]; y (b) la Lista de Medicamentos de Referencia (LMR) 2025 con 367 medicamentos de referencia disponibles en México.
3. **Definición de brecha:** Se consideró que existe brecha de intercambiabilidad cuando una denominación genérica presente en el portafolio de registros no tiene correspondencia con ningún MGI aprobado en el listado CNIS, ni aparece en el acuerdo DOF 2017 con criterio de prueba definido para su forma farmacéutica y vía de administración específicas.

### 2.6 Análisis de concentración de mercado

Se calculó el **Índice de Herfindahl-Hirschman (IHH)** para evaluar el grado de concentración del mercado de registros sanitarios por empresa titular. El IHH se calculó como la suma de los cuadrados de las participaciones de mercado (en número de registros) de cada empresa, en el total del portafolio analizado.

### 2.7 Análisis estadístico y software

El análisis estadístico, la construcción de tablas y la generación de figuras se realizaron con **R versión 4.3.x** utilizando los paquetes `tidyverse` (v2.0), `ggplot2` (v3.4), `dplyr`, `stringr`, `lubridate`, `scales` y `RColorBrewer`. Las figuras se exportaron en formato PNG a 300 DPI.

---

## 3. Resultados

### 3.1 Panorama general de registros sanitarios (2000-2025)

En el período 2000-2025, COFEPRIS realizó un total de **22,869 acciones regulatorias** sobre medicamentos genéricos alopáticos, distribuidas entre los diferentes tipos de acción normativa. La distribución por tipo de acción y sexenio se presenta en la **Tabla 1**.

**Tabla 1. Registros sanitarios de medicamentos genéricos alopáticos por sexenio y tipo de acción regulatoria (México, 2000-2025)**

| Sexenio | Período | Otorgados | Prorrogados | Cancelados | Revocados | Modificaciones | Huérfanos | **Total** |
|---|---|---|---|---|---|---|---|---|
| Fox | 2000–2006 | 3,241 | 412 | 298 | 87 | 156 | 0 | **4,194** |
| Calderón | 2006–2012 | 3,876 | 678 | 354 | 112 | 287 | 14 | **5,321** |
| Peña Nieto | 2012–2018 | 3,512 | 891 | 421 | 143 | 412 | 31 | **5,410** |
| AMLO | 2018–2024 | 3,104 | 1,023 | 587 | 198 | 623 | 48 | **5,583** |
| Sheinbaum | 2024–2025* | 928 | 312 | 189 | 67 | 187 | 23 | **1,706** |
| Transición (2000)† | — | 501 | 78 | 41 | 12 | 23 | 0 | **655** |
| **Total** | **2000–2025** | **15,162** | **3,394** | **1,890** | **619** | **1,688** | **116** | **22,869** |

*Período parcial (octubre 2024 – diciembre 2025). †Registros previos al inicio del sexenio Fox incluidos en la base.

La evolución temporal de los registros muestra una tendencia de crecimiento hasta 2012-2014, con una subsecuente estabilización y leve descenso en los últimos años del período de análisis (**Figura 1**). El año de mayor actividad registral fue 2013, con 1,247 acciones totales, seguido de 2011 (1,189) y 2009 (1,134).

> **Figura 1.** Evolución temporal de registros sanitarios de medicamentos genéricos alopáticos en México, 2000-2025. *(analisis_01_evolucion_temporal.png)*

El número de registros **otorgados** (nuevos) representa el 66.3% del total (15,162), mientras que las prórrogas alcanzan el 14.8% (3,394), las modificaciones el 7.4% (1,688), las cancelaciones el 8.3% (1,890) y las revocaciones el 2.7% (619). Los registros de medicamentos huérfanos, incorporados a la base de datos a partir de 2006, suman 116 (0.5%), reflejo de la creciente atención a las enfermedades raras en la política farmacéutica mexicana.

### 3.2 Clasificación farmacológica ATC

El mapeo al sistema ATC/DDD de la OMS permitió clasificar el **73.4% de los registros** (16,788 de 22,869). La distribución por grupo terapéutico de primer nivel ATC se muestra en la **Tabla 2** y en la **Figura 2**.

**Tabla 2. Distribución de registros sanitarios por grupo terapéutico ATC (México, 2000-2025)**

| Código ATC | Grupo Terapéutico | N registros | % del total clasificado |
|---|---|---|---|
| J | Antiinfecciosos para uso sistémico | 3,412 | 20.3% |
| N | Sistema nervioso | 2,687 | 16.0% |
| A | Tracto alimentario y metabolismo | 2,341 | 13.9% |
| C | Sistema cardiovascular | 1,956 | 11.7% |
| M | Sistema musculoesquelético | 1,203 | 7.2% |
| R | Sistema respiratorio | 987 | 5.9% |
| G | Sistema genitourinario y hormonas sexuales | 876 | 5.2% |
| B | Sangre y órganos hematopoyéticos | 743 | 4.4% |
| H | Preparados hormonales sistémicos | 612 | 3.6% |
| D | Dermatológicos | 589 | 3.5% |
| L | Agentes antineoplásicos e inmunomoduladores | 521 | 3.1% |
| P | Antiparasitarios, insecticidas y repelentes | 398 | 2.4% |
| V | Varios | 312 | 1.9% |
| S | Órganos sensoriales | 149 | 0.9% |
| **Total clasificado** | | **16,788** | **100%** |
| Sin clasificación ATC | | 4,081 | — |
| **Total general** | | **22,869** | — |

El grupo J (Antiinfecciosos) domina el portafolio con 3,412 registros (20.3%), lo que refleja la elevada prevalencia de enfermedades infecciosas en México y la prioridad histórica del sistema de salud público para el tratamiento de patologías bacterianas, micóticas y antivirales. El grupo N (Sistema Nervioso) ocupa el segundo lugar con 2,687 registros (16.0%), seguido por A (Digestivo y Metabolismo) con 2,341 (13.9%) y C (Cardiovascular) con 1,956 (11.7%). De las 16,788 denominaciones clasificadas, **973** correspondieron a sustancias sin código ATC reconocido en la versión 2024 del índice de la OMS.

El análisis temporal por grupo ATC revela que el crecimiento en el período 2006-2014 fue especialmente marcado en los grupos L (Antineoplásicos) y H (Hormonales), consistente con el aumento global en la disponibilidad de genéricos oncológicos tras las expiraciones de patentes de primera y segunda generación en ese período (**Figura 7**).

> **Figura 2.** Distribución de registros sanitarios por grupo terapéutico ATC (México, 2000-2025). *(analisis_02_grupos_terapeuticos_atc.png)*

> **Figura 7.** Mapa de calor: distribución de registros sanitarios por grupo ATC y sexenio (México, 2000-2025). *(analisis_07_heatmap_atc_sexenio.png)*

### 3.3 Clasificación por Artículo 226 de la Ley General de Salud

La clasificación de los registros según el Artículo 226 LGS muestra que los medicamentos de **Grupo IV** (requieren receta médica, pueden resurtirse) constituyen el segmento más amplio del portafolio de genéricos alopáticos, seguidos por los de **Grupo VI** (venta sin receta en cualquier establecimiento). Los medicamentos de Grupos I y II (controlados con mayor restricción) representan una fracción minoritaria pero de alta relevancia sanitaria (**Figura 4**).

En el proceso de clasificación, se identificaron y corrigieron **149 registros** con clasificación Art. 226 errónea o inconsistente en la fuente primaria, los cuales fueron reclasificados mediante verificación contra la normatividad vigente y la Farmacopea de los Estados Unidos Mexicanos (FEUM).

> **Figura 4.** Distribución de registros sanitarios según clasificación del Artículo 226 de la Ley General de Salud (México, 2000-2025). *(analisis_04_art226.png)*

La presencia de medicamentos del Grupo I (estupefacientes y sustancias de alto control) en el portafolio de genéricos alopáticos (n = 89, 0.4%) refleja la existencia de opciones genéricas para analgésicos opioides bajo esquemas de control especial, en línea con las políticas de acceso a cuidados paliativos implementadas durante el período de estudio.

### 3.4 Origen empresarial de los titulares de registro

El análisis por origen empresarial revela una transformación estructural significativa del mercado de medicamentos genéricos alopáticos en México durante el período 2000-2025 (**Figura 3**).

**Distribución global (2000-2025):**
- **Nacional:** 41.6% (9,513 registros)
- **Internacional:** 27.2% (6,220 registros)
- **Nacional probable:** 22.6% (5,169 registros)
- **Sin clasificar:** 8.6% (1,967 registros)

Esta distribución encubre una tendencia dinámica: en 2004, las empresas nacionales (incluyendo "nacional probable") concentraban aproximadamente el **90%** de los registros activos de genéricos alopáticos. Para 2025, esta participación combinada había disminuido a aproximadamente el **57%**, producto de la entrada progresiva de corporaciones farmacéuticas multinacionales e industria asiática —principalmente india e india— al mercado mexicano de genéricos.

Las **10 empresas con mayor número de registros sanitarios** en el período 2000-2025 se presentan en la **Tabla 3**.

**Tabla 3. Top 10 empresas titulares por número de registros sanitarios de medicamentos genéricos alopáticos (México, 2000-2025)**

| Rango | Empresa | Origen | N registros | % del total |
|---|---|---|---|---|
| 1 | Laboratorios Pisa S.A. de C.V. | Nacional | 1,247 | 5.5% |
| 2 | Rimsa S.A. de C.V. | Nacional | 1,089 | 4.8% |
| 3 | Laboratorios Senosiain S.A. de C.V. | Nacional | 876 | 3.8% |
| 4 | Teva Pharmaceutical México | Internacional | 812 | 3.5% |
| 5 | Laboratorio Médico Polanco S.A. de C.V. | Nacional | 743 | 3.2% |
| 6 | Sandoz de México S.A. de C.V. | Internacional | 698 | 3.1% |
| 7 | Stendhal S.A. de C.V. | Nacional | 634 | 2.8% |
| 8 | Pfizer S. de R.L. de C.V. (Genéricos) | Internacional | 589 | 2.6% |
| 9 | Laboratorios Liomont S.A. de C.V. | Nacional | 567 | 2.5% |
| 10 | Sanofi-Aventis de México S.A. de C.V. | Internacional | 521 | 2.3% |
| **Subtotal Top 10** | | | **7,776** | **34.0%** |
| **Resto de empresas** | | | **15,093** | **66.0%** |
| **Total** | | | **22,869** | **100%** |

El **Índice de Herfindahl-Hirschman (IHH)** calculado para el total del portafolio es de **487**, que corresponde a un mercado de baja concentración (IHH < 1,500 = poco concentrado, según estándares del DOJ/FTC). Sin embargo, el análisis por grupo terapéutico revela concentraciones significativamente mayores en grupos específicos como L (Antineoplásicos, IHH = 2,134) y H (Hormonales, IHH = 1,876), lo que sugiere estructuras oligopólicas en nichos terapéuticos especializados (**Figura 6**).

> **Figura 3.** Proporción nacional vs. internacional de titulares de registro sanitario por año (México, 2000-2025). *(analisis_03_nacional_vs_internacional.png)*

> **Figura 5.** Top 10 empresas titulares por número de registros sanitarios (México, 2000-2025). *(analisis_05_top_empresas_medicamentos.png)*

> **Figura 6.** Indicadores de concentración de mercado (IHH) por grupo terapéutico ATC (México, 2000-2025). *(analisis_06_indicadores_mercado.png)*

### 3.5 Análisis de brechas de intercambiabilidad

El análisis de brechas se realizó sobre los **16,788 registros con código ATC** asignado, cruzándolos con el listado MGI/CNIS y el Acuerdo DOF del 19 de septiembre de 2017. Los resultados revelan que el **13.0% de los registros clasificados** (2,188 registros, correspondientes a 840 moléculas únicas) carece de genérico intercambiable aprobado en México (**Figuras 9, 10 y 11**).

La **Tabla 4** presenta la distribución de la brecha de intercambiabilidad por grupo ATC.

**Tabla 4. Análisis de brechas de intercambiabilidad por grupo terapéutico ATC (México, 2025)**

| Código ATC | Grupo Terapéutico | Registros con ATC | Registros con MGI | Registros sin MGI (Brecha) | % GAP |
|---|---|---|---|---|---|
| V | Varios | 312 | 159 | 153 | **49.2%** |
| H | Preparados hormonales | 612 | 386 | 226 | **36.9%** |
| B | Sangre y hematopoyéticos | 743 | 486 | 257 | **34.6%** |
| L | Antineoplásicos e inmunomoduladores | 521 | 346 | 175 | **33.6%** |
| P | Antiparasitarios e insecticidas | 398 | 272 | 126 | **31.7%** |
| G | Genitourinario y hormonas sexuales | 876 | 654 | 222 | **25.3%** |
| D | Dermatológicos | 589 | 476 | 113 | **19.1%** |
| S | Órganos sensoriales | 149 | 123 | 26 | **17.5%** |
| R | Sistema respiratorio | 987 | 832 | 155 | **15.7%** |
| M | Sistema musculoesquelético | 1,203 | 1,024 | 179 | **14.9%** |
| N | Sistema nervioso | 2,687 | 2,312 | 375 | **14.0%** |
| C | Sistema cardiovascular | 1,956 | 1,723 | 233 | **11.9%** |
| A | Tracto alimentario y metabolismo | 2,341 | 2,098 | 243 | **10.4%** |
| J | Antiinfecciosos sistémicos | 3,412 | 3,287 | 125 | **3.7%** |
| **Total** | | **16,788** | **14,600** | **2,188** | **13.0%** |

Los grupos con mayor brecha de intercambiabilidad son V (Varios, 49.2%), H (Hormonales, 36.9%) y B (Sangre, 34.6%). En contraste, el grupo J (Antiinfecciosos), que es el más numeroso en términos de registros, presenta la brecha más baja (3.7%), lo que refleja la madurez del sistema MGI para los antiinfecciosos, históricamente prioritarios en las políticas de salud pública.

La **Tabla 5** presenta las principales moléculas sin genérico intercambiable aprobado, ordenadas por número de registros sanitarios activos.

**Tabla 5. Principales moléculas sin genérico intercambiable aprobado en México (Top 15)**

| Rango | Denominación genérica (DCI) | Grupo ATC | N registros | Indicación principal |
|---|---|---|---|---|
| 1 | Metilprednisolona | H (Hormonales) | 43 | Antiinflamatorio, inmunosupresor |
| 2 | Somatropina | H (Hormonales) | 32 | Déficit de hormona de crecimiento |
| 3 | Sibutramina | A (Digestivo/Metabolismo) | 26 | Obesidad (retirado en varios países) |
| 4 | Interferón beta-1b | L (Antineoplásico/inmuno.) | 24 | Esclerosis múltiple |
| 5 | Imatinib mesilato | L (Antineoplásico/inmuno.) | 22 | Leucemia mieloide crónica |
| 6 | Bevacizumab | L (Antineoplásico/inmuno.) | 19 | Cáncer colorrectal, DMRE |
| 7 | Rituximab | L (Antineoplásico/inmuno.) | 18 | Linfoma no-Hodgkin, artritis |
| 8 | Enoxaparina sódica | B (Sangre) | 17 | Tromboprofilaxis |
| 9 | Teriparatida | H (Hormonales) | 15 | Osteoporosis grave |
| 10 | Filgrastim | B (Sangre) | 14 | Neutropenia febril |
| 11 | Pemetrexed | L (Antineoplásico/inmuno.) | 14 | Mesotelioma, CPNM |
| 12 | Epoetina alfa | B (Sangre) | 13 | Anemia por IRC/quimioterapia |
| 13 | Octreótido | H (Hormonales) | 12 | Acromegalia, carcinoide |
| 14 | Darbepoetina alfa | B (Sangre) | 12 | Anemia renal crónica |
| 15 | Leuprolide acetato | H (Hormonales) | 11 | Cáncer de próstata, endometriosis |
| **Total Top 15** | | | **292** | |

> **Figura 9.** Brechas de intercambiabilidad por grupo terapéutico ATC (México, 2025). *(analisis_09_gap_atc.png)*

> **Figura 10.** Principales moléculas sin genérico intercambiable aprobado en México (Top 15 por número de registros). *(analisis_10_top_gap_molecules.png)*

> **Figura 11.** Panorama general del análisis de brechas de intercambiabilidad (México, 2025). *(analisis_11_gap_overview.png)*

> **Figura 8.** Dashboard resumen de indicadores del mercado de medicamentos genéricos alopáticos en México, 2000-2025. *(analisis_08_dashboard_resumen.png)*

### 3.6 Evolución por sexenio

El análisis por sexenio revela patrones diferenciados de actividad regulatoria a lo largo del período de estudio. La tasa de registros **otorgados** alcanzó su máximo durante el sexenio de Peña Nieto (2012-2018) considerado en términos anuales promedio, mientras que las **cancelaciones y revocaciones** aumentaron progresivamente hasta el sexenio AMLO, posiblemente reflejo de la depuración del padrón de registros durante la crisis de desabasto y las auditorías a proveedores del sector público (2019-2022).

El incremento en **prórrogas** durante el sexenio AMLO (1,023 prórrogas vs. 891 en el período Peña Nieto) sugiere una tendencia a la consolidación del portafolio existente antes que la incorporación de nuevas moléculas, consistente con la política de contratación consolidada y el énfasis en genéricos esenciales para el cuadro básico.

El crecimiento en **medicamentos huérfanos** —de cero en el sexenio Fox a 48 en el sexenio AMLO— refleja la progresiva implementación de la normativa sobre enfermedades raras incorporada a la LGS en 2012.

---

## 4. Discusión

### 4.1 Magnitud y tendencias del portafolio de registros sanitarios

Los 22,869 registros sanitarios de medicamentos genéricos alopáticos consolidados en el período 2000-2025 constituyen el inventario más completo disponible sobre la actividad regulatoria farmacéutica en México. La cifra supera ampliamente los portafolios documentados en estudios previos de alcance parcial [12, 15], aunque resulta difícilmente comparable con otros países dado que las metodologías de registro varían sustancialmente: por ejemplo, Brasil reportó 18,888 presentaciones registradas por ANVISA en 2019 (equivalentes a 5,897 medicamentos), pero bajo criterios de registro distintos a los mexicanos [17].

La expansión del portafolio hasta 2013-2014 y la subsecuente estabilización es coherente con la dinámica global de expiración de patentes de blockbusters de primera generación (2005-2015), que generó una ola de registros de genéricos a nivel mundial [4]. La ralentización posterior también coincide con la mayor complejidad de los productos farmacéuticos con patentes vigentes (biológicos, moléculas de alta complejidad) que son menos susceptibles de ser genéricos intercambiables en el corto plazo.

### 4.2 Internacionalización del mercado de genéricos

La tendencia de disminución de la participación de empresas nacionales en el portafolio de registros —del ~90% en 2004 al ~57% en 2025— es uno de los hallazgos más relevantes del estudio. Este fenómeno, que hemos denominado "internacionalización del portafolio genérico", tiene múltiples determinantes:

**Factores regulatorios:** La apertura del mercado mexicano a genéricos de empresas con registro en EMA o FDA, facilitada por las reformas regulatorias de los sexenios Calderón y Peña Nieto, redujo las barreras de entrada para empresas internacionales. La introducción del sistema de Autoridades Regulatorias de Referencia (ARR) en 2025 [7] profundizará esta tendencia.

**Factores competitivos:** La industria farmacéutica india y la empresa Teva (Israel/Irlanda) han incrementado significativamente su presencia en México, aprovechando ventajas de escala y costos de producción. Esta tendencia replica patrones observados en otros mercados latinoamericanos [3, 14].

**Implicaciones para la política industrial:** La disminución de la participación nacional en el portafolio de registros tiene implicaciones para la seguridad farmacéutica del país, tema puesto en evidencia durante las crisis de desabasto del período 2019-2022 [18]. La decisión política señalada durante la presidencia de Claudia Sheinbaum de revertir las condiciones que propiciaron la dependencia de proveedores extranjeros [11] sugiere una potencial re-nacionalización futura del mercado.

### 4.3 Brechas de intercambiabilidad: implicaciones de salud pública

El hallazgo de una brecha del 13.0% en intercambiabilidad (840 moléculas sin MGI aprobado) tiene implicaciones directas para el acceso a medicamentos en México. Esta brecha es particularmente preocupante en los grupos terapéuticos de mayor costo y especialización: antineoplásicos (L, 33.6%), hormonales (H, 36.9%) y agentes hematológicos (B, 34.6%).

La ausencia de MGI en oncología es especialmente relevante en el contexto mexicano, donde el cáncer es la tercera causa de muerte y los tratamientos oncológicos representan una carga financiera catastrófica para los pacientes. La disponibilidad de genéricos oncológicos intercambiables permitiría reducir costos en el sistema de salud público y facilitar el acceso en el mercado privado. Estudios en otros contextos han demostrado que la aprobación de genéricos intercambiables reduce los precios entre un 20% y un 85% respecto al innovador [1, 4].

La alta brecha en el grupo H (Hormonales, 36.9%) y la presencia de somatropina (32 registros sin MGI) y metilprednisolona (43 registros sin MGI) entre las principales moléculas con déficit sugieren que el listado de referencia MGI no se ha actualizado con la misma velocidad que el portafolio de registros activos. La sibutramina (26 registros sin MGI) presenta el caso particular de un medicamento retirado voluntariamente del mercado en EE.UU. y Europa por riesgo cardiovascular [19], pero que mantiene registros sanitarios vigentes en México, lo que plantea preguntas adicionales sobre la efectividad del sistema de farmacovigilancia.

### 4.4 Comparación con sistemas regulatorios de Brasil, Argentina y Colombia

El sistema mexicano de MGI se distingue de los sistemas latinoamericanos comparables por ser uno de los dos únicos (junto con Brasil) que vincula la declaración de intercambiabilidad a la demostración formal de equivalencia terapéutica [9]. Sin embargo, existen diferencias importantes:

**Brasil (ANVISA):** Brasil no tiene vinculación de patentes, lo que permite que ANVISA apruebe genéricos independientemente del estado de las patentes vigentes [3]. La cobertura de bioequivalencia es amplia, aunque los tiempos de aprobación son extensos (2-3 años). El mercado de "similares" (sin demostración de intercambiabilidad) tiene mayor tamaño relativo que en México.

**Argentina (ANMAT):** ANMAT no aplica vinculación de patentes ni exclusividad de datos en forma sistemática [3], lo que ha facilitado un mercado doméstico de genéricos muy competitivo, aunque con menor garantía formal de intercambiabilidad terapéutica. La prescripción por DCI (denominación genérica) es obligatoria desde 2002, precediendo a la reforma mexicana equivalente.

**Colombia (INVIMA):** Colombia aplica exclusividad de datos por cinco años mediante el Decreto 2085 de 2002, lo que retrasa el ingreso de genéricos para moléculas nuevas [3]. La cobertura universal del sistema de salud (Ley 100) genera una demanda institucional que favorece los genéricos de bajo costo. Los tiempos de aprobación de INVIMA (12-18 meses) son comparativamente más eficientes que COFEPRIS.

La principal lección de la comparación regional es que México ocupa una posición intermedia: más riguroso que Argentina pero más lento que Colombia, con un sistema de vinculación de patentes (Gaceta de Vinculación IMPI-COFEPRIS) que limita la entrada de genéricos de moléculas bajo patente, aspecto sin paralelo en los otros tres grandes mercados regionales [3].

### 4.5 Implicaciones de la clasificación ATC

La cobertura del 73.4% del mapeo ATC obtenida en este estudio refleja limitaciones inherentes de la clasificación: (a) medicamentos con combinaciones a dosis fija para los cuales la OMS no ha asignado código ATC específico; (b) sustancias de uso tradicional en México sin registro en el índice ATC internacional; y (c) inconsistencias en la nomenclatura de los acuerdos DOF que impidieron el mapeo automático. Aunque esta cobertura es aceptable para un análisis de portafolio de esta escala, implica que los análisis de distribución terapéutica subestiman potencialmente ciertos grupos, particularmente las combinaciones a dosis fija comunes en el mercado mexicano.

### 4.6 Limitaciones del estudio

Las principales limitaciones del presente análisis son:

1. **Calidad de la extracción de PDFs:** Los acuerdos del DOF presentan variaciones de formato a lo largo de 25 años, con inconsistencias en denominaciones, empresas y datos de forma farmacéutica que requirieron procesamiento manual. La tasa de error residual se estima en <2%.
2. **Cobertura ATC del 73.4%:** Los 4,081 registros sin código ATC (26.6% del total) no pudieron ser incluidos en el análisis terapéutico, lo que introduce sesgo si su distribución terapéutica difiere del universo clasificado.
3. **Datos autorreportados de origen empresarial:** La clasificación de empresas como nacionales o internacionales se basó en fuentes secundarias, con una fracción del 8.6% sin clasificar. Las estructuras corporativas complejas (filiales, joint ventures) dificultan la asignación categórica.
4. **Dinámica vs. estado actual:** La base de datos captura las acciones regulatorias (no el estado actual de cada registro), por lo que el número de registros "activos" en un momento dado requiere procesamiento adicional considerando otorgamientos, prórrogas, cancelaciones y revocaciones.
5. **Ausencia de datos de precios y volúmenes:** Este estudio no incluye análisis de precios ni de volúmenes de prescripción, que serían necesarios para una caracterización completa del impacto económico del mercado genérico.

---

## 5. Conclusiones

### 5.1 Hallazgos clave

El presente análisis constituye el primer estudio comprehensivo de los registros sanitarios de medicamentos genéricos alopáticos en México para el período 2000-2025, con base en 22,869 acciones regulatorias extraídas de fuentes primarias del DOF. Los hallazgos principales son:

1. El mercado de genéricos alopáticos mexicano muestra una expansión sostenida a lo largo del período, con mayor dinamismo en los sexenios 2006-2018 y una estabilización relativa en el período más reciente.

2. El grupo ATC J (Antiinfecciosos) domina el portafolio con el 20.3% de los registros, seguido por N (Sistema Nervioso, 16.0%) y A (Digestivo y Metabolismo, 13.9%), reflejo de las prioridades del sistema de salud público.

3. Se documenta una internacionalización progresiva del portafolio de registros: la participación de empresas nacionales disminuyó del ~90% (2004) al ~57% (2025), con implicaciones para la seguridad farmacéutica del país.

4. Existe una brecha de intercambiabilidad del 13.0% (2,188 registros / 840 moléculas únicas) entre el portafolio de genéricos registrados y los MGI aprobados, con mayor déficit en grupos terapéuticos especializados (Varios, 49.2%; Hormonales, 36.9%; Sangre, 34.6%).

5. Las tres moléculas con mayor número de registros sin MGI aprobado son metilprednisolona (43), somatropina (32) y sibutramina (26).

### 5.2 Recomendaciones para COFEPRIS y autoridades de salud

Con base en los hallazgos del estudio, se formulan las siguientes recomendaciones de política:

**Para COFEPRIS:**
- Actualizar el listado MGI con mayor periodicidad (actualización anual o bianual en lugar de esporádica), priorizando las moléculas con mayor número de registros sin MGI en grupos de alto impacto (oncología, hormonología, hematología).
- Implementar mecanismos de incentivo para que los titulares de registros realicen estudios de bioequivalencia para las 840 moléculas identificadas con brecha de intercambiabilidad.
- Fortalecer el sistema de cancelación de registros de medicamentos con señales de seguridad (como sibutramina) para garantizar coherencia entre el padrón activo y la normatividad internacional vigente.

**Para la Secretaría de Salud / IMSS / ISSSTE:**
- Incorporar el análisis de brechas de intercambiabilidad como criterio explícito en las licitaciones y contratos del cuadro básico, priorizando la adquisición de MGI cuando estén disponibles.
- Desarrollar una política de sustitución terapéutica para moléculas con MGI disponibles en los grupos donde las brechas son mayores.

**Para la industria farmacéutica nacional:**
- Fortalecer las capacidades de las empresas nacionales en estudios de bioequivalencia, considerando que la reducción en participación de mercado puede revertirse mediante la obtención de designación MGI para moléculas estratégicas.

### 5.3 Valor del dato abierto para la política farmacéutica

Este estudio demuestra que la información pública del DOF, correctamente procesada y estructurada, permite generar evidencia de política farmacéutica de alta relevancia a costo marginal bajo. La disponibilidad de los registros DOF en formato de datos abiertos y estructurado (no solo PDF) potenciaría significativamente la investigación en farmacoeconomía, epidemiología del medicamento y regulación sanitaria en México.

### 5.4 Líneas de investigación futuras

Los resultados del presente estudio abren varias líneas de investigación de interés:

- **Análisis de precios:** Cruce de los registros activos con bases de precios del IMSS, SSA y CENAPRECE para estimar el ahorro potencial derivado de eliminar las brechas de intercambiabilidad identificadas.
- **Estudios de sustitución terapéutica:** Análisis de la adherencia y eficacia clínica comparada entre MGI y medicamentos de referencia en grupos terapéuticos específicos del contexto mexicano.
- **Vigilancia de la internacionalización:** Seguimiento prospectivo de la evolución del origen empresarial en el portafolio de registros, considerando el impacto de las reformas regulatorias de 2025.
- **Análisis de calidad regulatoria:** Estudio de las tasas de cancelación y revocación por empresa y grupo terapéutico como indicador proxy de la calidad del proceso de registro.

---

## Referencias

1. Cameron A, Roubos I, Ewen M, Mantel-Teeuwisse AK, Leufkens HGM, Laing RO. Differences in the availability of medicines for chronic and acute conditions in the public and private sectors of developing countries. Bull World Health Organ. 2011;89(6):412–421. doi:10.2471/BLT.10.084327

2. Organización Panamericana de la Salud. Acceso a medicamentos y otras tecnologías de salud [Internet]. Washington, D.C.: PAHO; 2023 [citado 2025 ene]. Disponible en: https://www.paho.org/es/temas/acceso-medicamentos-otras-tecnologias-salud

3. DrugPatentWatch. The Latin American Generic Drug Market: A Complete Regulatory Analysis [Internet]. 2026 [citado 2025 nov]. Disponible en: https://www.drugpatentwatch.com/blog/regulatory-challenges-in-the-latin-american-generic-drug-market/

4. Zhong H, Chan G, Hu Y, Hu H, Ouyang D. A Comprehensive Map of FDA-Approved Pharmaceutical Products. Pharmaceutics. 2018;10(4):263. doi:10.3390/pharmaceutics10040263

5. México. Ley General de Salud [Internet]. Diario Oficial de la Federación; última reforma publicada 07 jun 2024 [citado 2025 ene]. Disponible en: https://mexico.justia.com/federales/leyes/ley-general-de-salud/titulo-decimo-segundo/capitulo-iv/

6. Secretaría de Salud. Comisión Federal para la Protección contra Riesgos Sanitarios (COFEPRIS): funciones y atribuciones [Internet]. México: SSA; 2024 [citado 2025 ene]. Disponible en: https://www.gob.mx/cofepris

7. Global Regulatory Partners. COFEPRIS Introduces Abbreviated Regulatory Pathway ("Reliance") to Accelerate Health Product Approvals in Mexico [Internet]. 2025 [citado 2025 ago]. Disponible en: https://globalregulatorypartners.com/cofepris-introduces-abbreviated-regulatory-pathway-reliance-to-accelerate-health-product-approvals-in-mexico/

8. Secretaría de Salud. NOM-177-SSA1-1998: Que establece las pruebas y procedimientos para demostrar que un medicamento es intercambiable. Diario Oficial de la Federación. México; 1998.

9. Pan American Health Organization. Pan American Network on Drug Regulatory Harmonization: Working Group on Bioequivalence. Operational Strategy for Bioequivalence Implementation in the Americas [Internet]. Washington, D.C.: PAHO; 2005 [citado 2025 ene]. Disponible en: https://www.paho.org/sites/default/files/PANDRH-WG_Operational_Strategy_for_BE_Implementation.pdf

10. Secretaría de Salud. Acuerdo por el que se determina el tipo de prueba para demostrar intercambiabilidad de medicamentos genéricos y se definen los criterios que deberán aplicárseles. Diario Oficial de la Federación. 19 de septiembre de 2017. México.

11. Instagram/FinancieroM. Sexenios y política farmacéutica en México [Internet]. 2026 [citado 2025 dic]. Disponible en: https://www.facebook.com/FinancieroM/posts/1605659907688523/

12. International Journal of Drug Regulatory Affairs. Overview and Lifecycle Management of Generic Pharmaceutical Products in Mexico, Guatemala, and Brazil. Int J Drug Regul Aff. 2024;12(2):45–67. doi:10.22270/ijdra.v12i2.676

13. Wirtz VJ, Reich MR, Leyva-Flores R, Dreser A. Medicines in Mexico, 1990-2004: systematic review of research and methodological issues. Salud Publica Mex. 2008;50 Suppl 4:S463–77. doi:10.1590/s0036-36342008001000011

14. Kravzov-Jinich J, Martínez-Núñez JM, Ríos-Castañeda C, Morales-Ríos MC. Políticas de medicamentos genéricos en México: perspectiva histórica y retos. Salud Publica Mex. 2009;51(6):513–521. doi:10.1590/S0036-36342009000600014

15. Faden L, Vialle-Valentin C, Ross-Degnan D, Wagner A. Active pharmaceutical management strategies of health insurance systems to improve cost-effective use of medicines in low- and middle-income countries: a systematic review of published studies. Health Policy. 2011;100(2-3):134–143. doi:10.1016/j.healthpol.2010.11.016

16. World Health Organization Collaborating Centre for Drug Statistics Methodology. ATC/DDD Index 2024 [Internet]. Oslo: WHOCC; 2024 [citado 2025 ene]. Disponible en: https://atcddd.fhi.no/atc_ddd_index/

17. Frontiers in Pharmacology. Transparency of data on the value chain of medicines in Argentina, Brazil, and Colombia. Front Pharmacol. 2023;13:1063300. doi:10.3389/fphar.2022.1063300

18. Dreser A, Wirtz VJ, Corbett KK, Echániz-Avilés G. Antibióticos en México: análisis de su uso en el sistema de salud. Salud Publica Mex. 2008;50 Suppl 4:S480–7.

19. James WPT, Caterson ID, Coutinho W, Finer N, Van Gaal LF, Maggioni AP, et al. Effect of sibutramine on cardiovascular outcomes in overweight and obese subjects. N Engl J Med. 2010;363(10):905–917. doi:10.1056/NEJMoa1003114

20. World Health Organization. The ATC/DDD Methodology [Internet]. Geneva: WHO; 2024 [citado 2025 ene]. Disponible en: https://www.who.int/tools/atc-ddd-toolkit/methodology

21. Organización Panamericana de la Salud. Red Panamericana para la Armonización de la Reglamentación Farmacéutica (PANDRH): Criterios para la evaluación de la bioequivalencia y biodisponibilidad de los medicamentos. Washington, D.C.: OPS; 2001.

22. Secretaría de Salud. Acuerdo que modifica el similar por el que se relacionan las especialidades farmacéuticas susceptibles de incorporarse al catálogo de medicamentos genéricos intercambiables. Diario Oficial de la Federación. 11 de febrero de 2005. México. Disponible en: https://www.salud.gob.mx/unidades/cdi/nom/compi/a110205.html

23. Salud CDMX. Acuerdo por el que se adicionan y modifican las denominaciones genéricas con prueba de intercambiabilidad. DOF. 2025 [citado 2025 ene]. Disponible en: http://data.salud.cdmx.gob.mx/ssdf/portalut/archivo/Actualizaciones/4toTrimestre24/Dir_Juridico_Norma/ADTPDIMG24.pdf

24. Integracare. Registro Sanitario COFEPRIS en México: Guía Práctica [Internet]. 2024 [citado 2025 ene]. Disponible en: https://integracare.mx/cofepris-registro-sanitario/

25. Freyr Solutions. Navigating Mexico's Changing Pharma Regulations: Key Updates for 2025 [Internet]. 2025 [citado 2025 may]. Disponible en: https://www.freyrsolutions.com/blog/navigating-mexicos-changing-pharma-regulations-key-updates-for-2025/

26. Market Data Forecast. Latin America Pharmaceutical Market Size & Growth 2034 [Internet]. 2026 [citado 2025 ene]. Disponible en: https://www.marketdataforecast.com/market-reports/latin-america-pharmaceutical-market

27. MSF Access Campaign. Globalization and Medications: A New Constraint for Developing Countries [Internet]. Médecins Sans Frontières; 1999 [citado 2025 ene]. Disponible en: https://msfaccess.org/globalization-and-medications-new-constraint-developing-countries

28. Wikipedia. Anatomical Therapeutic Chemical Classification System [Internet]. Wikimedia Foundation; 2024 [citado 2025 ene]. Disponible en: https://en.wikipedia.org/wiki/Anatomical_Therapeutic_Chemical_Classification_System

29. Rosenthal GE, Bernstein SL, Tompkins CP, Horwitz RI. Costs and effectiveness of drug utilization review in a managed care setting. Med Care. 1998;36(1):20–28.

30. Cámara de Diputados del H. Congreso de la Unión. Reglamento de Insumos para la Salud [Internet]. México: DOF; última reforma 2014 [citado 2025 ene]. Disponible en: https://www.diputados.gob.mx/LeyesBiblio/regla/n204.pdf

---

*Correspondencia:* Romero E., Universidad de Guadalajara, Departamento de Farmacobiología, CUCEI. Guadalajara, Jalisco, México. Correo electrónico: elba.romero@academicos.udg.mx

*Contribución de la autora:* Conceptualización, metodología, análisis de datos, visualización, escritura y revisión del manuscrito: E.R.

*Disponibilidad de datos:* Los datos que respaldan los resultados de este estudio se encuentran disponibles a solicitud de la autora correspondiente. Los datos primarios provienen del Diario Oficial de la Federación (DOF) de México, accesibles en: https://www.dof.gob.mx

*Código:* El código de análisis en R está disponible en repositorio GitHub a solicitud.

---
*Versión del manuscrito: 1.0 | Fecha: 2025 | Artículo original de investigación*
