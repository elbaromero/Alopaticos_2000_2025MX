# Estrategias para Identificar el Grupo Farmacológico de los Medicamentos Registrados

**Proyecto:** Base de Datos de Medicamentos Genéricos en México  
**Fecha:** 15 de abril de 2026  
**Base de datos:** 22,869 registros COFEPRIS — campo clave: `denominacion_generica`

---

## Contexto del Problema

La base de datos actual contiene la **denominación genérica** (nombre del principio activo o DCI — Denominación Común Internacional) pero carece de una clasificación farmacológica/terapéutica. Necesitamos asignar a cada registro su grupo farmacológico para poder realizar análisis de mercado por área terapéutica.

Existen dos escenarios distintos:

- **Escenario A:** Medicamentos con un solo principio activo (monocomponente)
- **Escenario B:** Medicamentos con dos o más principios activos (combinaciones a dosis fija)

---

## ESTRATEGIA A: Medicamentos Monocomponente (un solo fármaco)

### Sistema de Clasificación Recomendado: ATC de la OMS

El sistema **ATC (Anatomical Therapeutic Chemical)** de la OMS es el estándar internacional para clasificar sustancias activas. Organiza los fármacos en 5 niveles jerárquicos:

| Nivel | Descripción | Ejemplo (Metformina) |
|-------|------------|----------------------|
| 1.° | Grupo anatómico principal | **A** — Tracto alimentario y metabolismo |
| 2.° | Subgrupo terapéutico | **A10** — Fármacos usados en diabetes |
| 3.° | Subgrupo farmacológico/terapéutico | **A10B** — Hipoglucemiantes orales |
| 4.° | Subgrupo químico/farmacológico/terapéutico | **A10BA** — Biguanidas |
| 5.° | Sustancia química | **A10BA02** — Metformina |

### Pipeline de Mapeo Automatizado

#### Paso 1: Estandarizar la denominación genérica

```
denominacion_generica → limpiar → mayúsculas → quitar sales/ésteres → DCI estándar
Ejemplo: "clorhidrato de metformina" → "METFORMINA"
```

- Eliminar prefijos de sal: "clorhidrato de", "succinato de", "mesilato de", etc.
- Convertir a nombre base (INN — International Nonproprietary Name)
- Armonizar variantes ortográficas español/inglés

#### Paso 2: Consultar fuentes de referencia (en orden de prioridad)

| Prioridad | Fuente | Tipo | Cobertura | Acceso |
|-----------|--------|------|-----------|--------|
| 1 | **ATC/DDD Index 2026 de la OMS** | Índice oficial | ~6,300 códigos ATC | Búsqueda gratuita en https://atcddd.fhi.no; archivo completo Excel/XML por €200 |
| 2 | **DrugBank** (archivo CSV abierto) | Base de datos farmacológica | >15,000 fármacos | Gratuito para academia; incluye ATC + categorías + MeSH |
| 3 | **RxNorm (NLM/NIH)** | Vocabulario normalizado | ~3,100 ingredientes mapeados a ATC | Gratuito; API REST disponible |
| 4 | **Cuadro Básico IMSS/CSG** | Clasificación mexicana | ~971 claves (23 grupos terapéuticos) | PDF público en imss.gob.mx |
| 5 | **CSV de GitHub (fabkury/atcd)** | Tabla plana del índice ATC completo | 6,331 códigos | Gratuito en GitHub |

#### Paso 3: Mapeo automatizado en R

```r
# Estrategia de mapeo escalonado:

# 1. Cargar tabla ATC (CSV de WHO o GitHub)
atc_index <- read_csv("atc_index_2026.csv")

# 2. Match exacto: denominacion_generica vs. nombre ATC (nivel 5)
match_exacto <- db %>%
  left_join(atc_index, by = c("dci_estandar" = "atc_name"))

# 3. Match difuso (fuzzy) para los que no coincidieron
library(fuzzyjoin)
sin_match <- match_exacto %>% filter(is.na(atc_code))
match_fuzzy <- sin_match %>%
  stringdist_left_join(atc_index, by = c("dci_estandar" = "atc_name"),
                        max_dist = 2, method = "jw")

# 4. Revisión manual del residuo no mapeado
```

#### Paso 4: Validación cruzada

- Contrastar con el Cuadro Básico del IMSS (23 grupos terapéuticos mexicanos)
- Verificar coherencia: forma farmacéutica ↔ vía de administración ↔ código ATC
- Un mismo fármaco puede tener múltiples códigos ATC según uso terapéutico (ej. **ketoconazol**: D01AC08 como dermatológico, G01AF11 como ginecológico, J02AB02 como antifúngico sistémico). En estos casos, usar la **forma farmacéutica** del registro para desambiguar.

#### Paso 5: Enriquecimiento con clasificación mexicana

Complementar el ATC con la clasificación del IMSS (23 grupos por especialidad médica):

| Grupo IMSS | Ejemplo de especialidad |
|------------|------------------------|
| 1 | Analgesia |
| 3 | Cardiología |
| 5 | Endocrinología y metabolismo |
| 6 | Enfermedades infecciosas y parasitarias |
| 8 | Gastroenterología |
| 16 | Oncología |
| 19 | Psiquiatría |

---

## ESTRATEGIA B: Medicamentos con Dos o Más Fármacos (Combinaciones a Dosis Fija)

### El Problema Específico

En la base de datos, las combinaciones aparecen en `denominacion_generica` separadas por comas:

```
"OXIMETAZOLINA, AZELASTINA"
"AMOXICILINA, ÁCIDO CLAVULÁNICO"
"LOSARTÁN, HIDROCLOROTIAZIDA"
"PARACETAMOL, TRAMADOL"
```

El sistema ATC tiene códigos específicos para combinaciones (sufijos con 1-9 o 50+), pero también tiene categorías genéricas como "combinaciones" sin especificar componentes, lo que complica el mapeo automático.

### Pipeline para Combinaciones

#### Paso 1: Identificar y separar los componentes

```r
# Detectar combinaciones
db_combos <- db %>%
  filter(str_detect(denominacion_generica, ",")) %>%
  mutate(
    componentes = str_split(denominacion_generica, "\\s*,\\s*"),
    n_componentes = map_int(componentes, length)
  )

# Separar en componente principal y secundario(s)
db_combos <- db_combos %>%
  mutate(
    comp_principal = map_chr(componentes, 1),
    comp_secundarios = map_chr(componentes, ~ paste(.x[-1], collapse = " + "))
  )
```

#### Paso 2: Estrategia de clasificación jerárquica

**Regla 1 — Buscar código ATC de combinación definida:**

El ATC asigna códigos específicos a combinaciones conocidas. Ejemplos:

| Combinación | Código ATC | Nombre ATC |
|------------|-----------|-----------|
| Amoxicilina + Ác. clavulánico | J01CR02 | Amoxicillin and enzyme inhibitor |
| Losartán + Hidroclorotiazida | C09DA01 | Losartan and diuretics |
| Trimetoprim + Sulfametoxazol | J01EE01 | Sulfamethoxazole and trimethoprim |
| Paracetamol + Tramadol | N02AJ13 | Tramadol and paracetamol |

Construir un diccionario de combinaciones frecuentes mapeadas a ATC.

**Regla 2 — Cuando no existe código ATC de combinación:**

Aplicar la **regla de precedencia de la OMS**: clasificar según el componente principal, que es aquel que define la indicación terapéutica primaria.

La OMS establece jerarquías por grupo. Por ejemplo, para antihipertensivos combinados: **C09 > C07 > C08 > C03** (prioridad descendente). Entonces:

- Enalapril (C09) + Hidroclorotiazida (C03) → se clasifica como **C09BA02** (IECA + diurético)
- Metoprolol (C07) + Amlodipino (C08) → se clasifica como **C07FB** (betabloqueante + calcioantagonista)

**Regla 3 — Clasificación por componente principal con etiqueta de combinación:**

Si no hay código ATC combinado y no hay regla de precedencia, clasificar por el **primer componente** (componente principal) y agregar un campo `es_combinacion = TRUE`:

```r
db_combos <- db_combos %>%
  mutate(
    atc_code = atc_del_componente_principal,
    atc_nivel1 = substr(atc_code, 1, 1),   # Grupo anatómico
    atc_nivel2 = substr(atc_code, 1, 3),   # Grupo terapéutico
    atc_nivel3 = substr(atc_code, 1, 4),   # Subgrupo farmacológico
    es_combinacion = TRUE,
    n_componentes = n_componentes
  )
```

#### Paso 3: Clasificar el tipo de combinación

| Tipo | Descripción | Ejemplo |
|------|------------|---------|
| **Mismo grupo terapéutico** | Componentes del mismo nivel 2 ATC | Amoxicilina + Ác. clavulánico (ambos J01) |
| **Complementario** | Componentes de distinto grupo pero indicación común | Losartán (C09) + Hidroclorotiazida (C03) → antihipertensivos |
| **Adyuvante** | Un componente potencia al otro | Levodopa + Carbidopa (N04BA02) |
| **Analgesia combinada** | Combinación de mecanismos analgésicos | Paracetamol + Tramadol (N02AJ13) |
| **Antiinfeccioso combinado** | Sinergismo antibacteriano | Trimetoprim + Sulfametoxazol (J01EE01) |

```r
# Determinar si los componentes pertenecen al mismo grupo
db_combos <- db_combos %>%
  mutate(
    tipo_combinacion = case_when(
      atc_nivel2_comp1 == atc_nivel2_comp2 ~ "Mismo grupo terapeutico",
      # Reglas específicas para combinaciones conocidas...
      TRUE ~ "Combinacion mixta"
    )
  )
```

#### Paso 4: Diccionario de combinaciones frecuentes en México

Construir manualmente (o con apoyo del Cuadro Básico) un diccionario con las ~50 combinaciones más frecuentes de la base de datos, asignando:

- Código ATC de la combinación (si existe)
- Grupo terapéutico principal
- Tipo de combinación
- Indicación principal

Este diccionario se aplica primero; el pipeline automatizado cubre el resto.

---

## Implementación Práctica Sugerida

### Fuentes de datos a obtener

| Recurso | URL | Formato | Uso |
|---------|-----|---------|-----|
| ATC Index (CSV gratuito) | github.com/fabkury/atcd | CSV | Tabla de mapeo principal (6,331 códigos) |
| DrugBank Open Data | go.drugbank.com/releases/latest | XML/CSV | Validación cruzada + categorías adicionales |
| WHO ATC/DDD Index 2026 | atcddd.fhi.no | Web (búsqueda) | Referencia oficial para verificación |
| Cuadro Básico IMSS | imss.gob.mx/profesionales-salud/cuadros-basicos/medicamentos | PDF | Clasificación terapéutica mexicana |
| COMPIPREV / CSG | gob.mx/csg | Web/PDF | Listado institucional actualizado |

### Campos a agregar a la base de datos maestra

```
atc_code_5       → Código ATC nivel 5 (sustancia química)
atc_nivel_1      → Grupo anatómico (A, B, C, D, G, H, J, L, M, N, P, R, S, V)
atc_nivel_2      → Subgrupo terapéutico (ej. C09)
atc_nivel_3      → Subgrupo farmacológico (ej. C09A)
atc_nivel_4      → Subgrupo químico (ej. C09AA)
grupo_terapeutico_nombre → Nombre del grupo terapéutico (ej. "Agentes del sistema renina-angiotensina")
es_combinacion   → TRUE/FALSE
n_componentes    → Número de principios activos
tipo_combinacion → Mismo grupo / Complementario / Adyuvante / Mixto
grupo_imss       → Grupo del Cuadro Básico IMSS (1-23)
fuente_mapeo     → "ATC_exacto" / "ATC_fuzzy" / "ATC_combinacion" / "IMSS" / "Manual"
```

### Flujo de trabajo completo

```
┌─────────────────────────────────────────┐
│         denominacion_generica            │
└──────────────┬──────────────────────────┘
               │
       ┌───────┴────────┐
       │  ¿Contiene ","? │
       └───┬─────────┬──┘
          NO         SÍ
           │          │
           ▼          ▼
   ┌──────────┐  ┌──────────────────┐
   │ ESCENARIO│  │ ESCENARIO B      │
   │    A     │  │ (Combinación)    │
   └────┬─────┘  └───────┬──────────┘
        │                │
        ▼                ▼
  Estandarizar     Separar componentes
  nombre (DCI)     Estandarizar cada uno
        │                │
        ▼                ▼
  Match ATC        ¿Código ATC de
  exacto           combinación existe?
        │           │           │
        │          SÍ          NO
        │           │           │
        │           ▼           ▼
        │      Asignar     Aplicar regla
        │      código      de precedencia
        │      ATC combo   OMS → clasificar
        │           │      por comp. principal
        ▼           ▼           │
  Match fuzzy  ─────────────────┤
  (residuo)                     │
        │                       ▼
        ▼                 Etiquetar:
  Revisión manual         es_combinacion = TRUE
  + Cuadro Básico         tipo_combinacion
        │                       │
        └───────────┬───────────┘
                    ▼
          Base de datos enriquecida
          con clasificación farmacológica
```

---

## Limitaciones y Consideraciones

1. **Ambigüedad ATC:** Un mismo fármaco puede tener múltiples códigos ATC según indicación/vía de administración (ej. ácido acetilsalicílico: B01AC06 como antitrombótico vs. N02BA01 como analgésico). La forma farmacéutica y la dosis ayudan a desambiguar.

2. **Nombres en español vs. INN en inglés:** La denominación genérica en COFEPRIS usa nombres en español; el ATC usa INN en inglés/latín. Se requiere un diccionario de traducción (ej. "HIDROCLOROTIAZIDA" → "hydrochlorothiazide").

3. **Combinaciones no definidas en ATC:** Las combinaciones poco comunes o específicas del mercado mexicano podrían no tener código ATC. En estos casos, la clasificación por componente principal con etiqueta de combinación es la alternativa más robusta.

4. **Cobertura estimada:** Basándose en la literatura, se espera un mapeo exitoso del **80-90%** de los registros monocomponente y **60-75%** de las combinaciones mediante el pipeline automatizado. El resto requiere curación manual.

5. **Artículo de referencia:** Zhong et al. (2018) utilizaron una estrategia similar con la FDA, mapeando nombres de fármacos a categorías NME (New Molecular Entities). Para el contexto mexicano, el ATC es más adecuado dado su uso internacional y la disponibilidad de herramientas.

---

## Referencias

- WHO Collaborating Centre for Drug Statistics Methodology. ATC/DDD Index 2026. Oslo, 2026. https://atcddd.fhi.no/atc_ddd_index/
- Bodenreider, O. et al. (2014). "Analyzing U.S. prescription lists with RxNorm and the ATC/DDD Index." AMIA Annu Symp Proc. https://pmc.ncbi.nlm.nih.gov/articles/PMC4419961/
- Guo, J.J. et al. (2025). "AI-Powered Drug Classification and Indication Mapping." JMIR AI. https://pmc.ncbi.nlm.nih.gov/articles/PMC12203024/
- fabkury/atcd. GitHub. CSV del ATC Index completo. https://github.com/fabkury/atcd
- IMSS. Cuadro Básico de Medicamentos. https://www.imss.gob.mx/profesionales-salud/cuadros-basicos/medicamentos
- Zhong, H. et al. (2018). Pharmaceutics 10(4):263. https://doi.org/10.3390/pharmaceutics10040263
- OHDSI. "Combining the ATC Drug Classification System with the RxNorm vocabulary." https://www.ohdsi.org/wp-content/uploads/2019/09/ATC_poster_V2-copy.pdf

---

*Documento generado como parte del Proyecto de Base de Datos de Medicamentos Genéricos en México.*  
*Farmacometría UdG — Abril 2026*
