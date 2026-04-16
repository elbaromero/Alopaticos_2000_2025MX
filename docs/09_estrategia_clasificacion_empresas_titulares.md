# Estrategia para Clasificar Titulares de Registros Sanitarios: Origen Nacional/Internacional y Fabricación en México

**Proyecto:** Base de Datos de Medicamentos Genéricos en México  
**Fecha:** 15 de abril de 2026  
**Base de datos:** 22,869 registros | 1,159 titulares únicos (case-insensitive)

---

## I. Diagnóstico del Estado Actual de los Datos

### Columnas existentes a preservar y enriquecer

| Campo | Registros con dato | Cobertura | Observaciones |
|-------|-------------------|-----------|---------------|
| `clasificacion` (Art. 226 LGS) | 17,211 | 75.3% | Disponible desde 2006; cobertura variable (23.9%–100% según año). Contiene errores: ~90 registros con valores que son formas farmacéuticas ("Tableta", "Cápsula"), variantes tipográficas ("ÍV", "Iv", "lV", "I V") |
| `vigencia` | 5,824 | 25.5% | Disponible de manera consistente desde 2021 (~70-97%); irregular en años previos. Formato fecha (yyyy-mm-dd) |
| `tipo_medicamento` | 245 | 1.1% | Solo disponible desde 2021 (Genérico, Innovador, Biocomparable, Molécula Nueva) |
| `titular` | 20,928 | 91.5% | 1,346 valores originales → 1,159 únicos (case-insensitive). 174 titulares con variantes de escritura |

### Problemas de calidad a resolver en `clasificacion`

```
Valores correctos: I, II, III, IV, V, VI
Valores erróneos a corregir:
  "ÍV" (16) → "IV"           "Iv" (9) → "IV"
  "lV" (1) → "IV"            "I V" (1) → "IV"
  "ICV" (1) → "IV"           "iv" (1) → "IV"
  "Vi" (2) → "VI"            "vi" (1) → "VI"
  "´VI" (1) → "VI"           "ÍI" (1) → "II"
  "Tableta" (40) → NA        "Solución" (20) → NA
  "Cápsula" (12) → NA        "Suspensión" (11) → NA
  "Crema" (3) → NA           "Óvulo" (2) → NA
  "---" (13) → NA            "--" (1) → NA
  "Sin dato" (7) → NA        "0" (1) → NA
  Otras formas farm. → NA
```

### Titulares: dimensión del problema

- **1,159 titulares únicos** (normalizados por case)
- **174 titulares** con 2+ variantes de escritura (ej. "Pfizer, S.A. de C.V." / "PFIZER, S.A. DE C.V." / "PFIZER, S.A. de C.V.")
- **~665 titulares** con patrón "S.A. de C.V." (razón social mexicana típica)
- **~494 titulares** sin ese patrón: incluye "S.A." puras, "S. de R.L.", entidades extranjeras (Ltd., Inc., GmbH, AG, etc.)

---

## II. Estrategia de Clasificación de Titulares

### Fase 1: Normalización de Nombres (Prerequisito)

Antes de clasificar, armonizar los 1,346 nombres originales a ~1,159 nombres canónicos:

```r
# Reglas de normalización
titular_normalizado <- titular %>%
  str_trim() %>%
  str_to_title() %>%  # Capitalización estándar
  str_replace_all("\\s+", " ") %>%  # Espacios múltiples
  str_replace_all(",\\s*S\\.?\\s*A\\.?\\s*(de\\s*)?C\\.?\\s*V\\.?.*$", ", S.A. de C.V.") %>%
  str_replace_all(",\\s*S\\.?\\s*A\\.?\\s*$", ", S.A.") %>%
  str_replace_all(",\\s*S\\.?\\s*(de\\s*)?R\\.?\\s*L\\.?.*$", ", S. de R.L. de C.V.")
```

### Fase 2: Clasificación por Origen (Nacional / Internacional)

#### Criterios de clasificación

| Categoría | Definición operativa | Ejemplos |
|-----------|---------------------|----------|
| **Nacional** | Empresa fundada en México, con capital mayoritariamente mexicano y sede en México | Laboratorios Pisa, Rubio Pharma, Armstrong, Productos Maver, Ultra Laboratorios |
| **Internacional con operación en México** | Empresa multinacional que estableció filial mexicana (S.A. de C.V.) | Pfizer S.A. de C.V., Bayer de México S.A. de C.V., Novartis Farmacéutica S.A. de C.V. |
| **Internacional sin filial local** | Empresa extranjera que importa sin filial mexicana constituida | F. Hoffmann-La Roche Ltd., Hetero Labs Limited, Novo Nordisk A/S |

#### Pipeline de clasificación automatizada (3 capas)

**Capa 1 — Clasificación por patrón en razón social (~70% de cobertura)**

```r
clasificar_origen_patron <- function(titular) {
  case_when(
    # Entidades claramente extranjeras (sin S.A. de C.V.)
    str_detect(titular, "\\b(Ltd|Limited|Inc|GmbH|AG|A/S|S\\.p\\.A|plc|Corp|B\\.V|KG)\\b") ~ "Internacional",
    str_detect(titular, "\\b(Laboratories?|Pharma |Pharmaceutical)\\b") &
      !str_detect(titular, "S\\.?A\\.?\\s*(de\\s*)?C\\.?V") ~ "Internacional",
    # Filiales mexicanas de multinacionales conocidas (nombre + S.A. de C.V.)
    str_detect(titular, "(Pfizer|Bayer|Novartis|Sanofi|GSK|GlaxoSmithKline|Merck|Roche|AstraZeneca|Boehringer|Abbott|Janssen|Takeda|Amgen|Bristol.?Myers|Eli Lilly|Stendhal|Astellas|Ipsen|Ferring)") ~ "Internacional",
    # Laboratorios con nombre que indica origen mexicano
    str_detect(titular, "(Laboratorios |Lab\\. ).*(México|Mex\\b|Nacional)") ~ "Nacional",
    TRUE ~ NA_character_  # Requiere verificación
  )
}
```

**Capa 2 — Diccionario curado con fuentes oficiales**

Construir un diccionario maestro de titulares cruzando con:

| Fuente | Información que aporta | Acceso |
|--------|----------------------|--------|
| **ANAFAM** (Asoc. Nacional de Fabricantes de Medicamentos) | Lista de ~22 empresas socias, todas con planta en México, requisito de membresía. Todas son nacionales fabricantes. | anafam.org.mx |
| **CANIFARMA** (Cámara Nacional de la Industria Farmacéutica) | Directorio de ~180+ empresas afiliadas establecidas en México (nacionales e internacionales) | canifarma.org.mx/directorio |
| **DENUE/INEGI** (Directorio Estadístico Nacional de Unidades Económicas) | Registro de establecimientos farmacéuticos activos en México (SCIAN 3254: Fabricación de productos farmacéuticos), con ubicación, razón social, tamaño. API pública disponible. | inegi.org.mx/app/mapa/denue |
| **COFEPRIS — Licencias sanitarias** | Establecimientos con licencia de fabricación vigente | cofepris.gob.mx |
| **Registro Público de Comercio (SIGER)** | Actas constitutivas de empresas mexicanas; permite verificar fecha de constitución y socios | siger.gob.mx |

**Capa 3 — Investigación web por lotes para el residuo no clasificado**

Para los ~300-400 titulares que no se resuelvan en capas 1-2, realizar búsqueda web automatizada:

```
Búsqueda: "{nombre_titular} laboratorio farmacéutico México empresa"
Extraer: país de origen, año de fundación, planta en México sí/no
```

### Fase 3: Identificación de Fabricación en México (la más compleja)

Esta es la dimensión más relevante y la que requiere mayor esfuerzo de investigación.

#### Definición de categorías de fabricación

| Categoría | Código | Definición |
|-----------|--------|-----------|
| **Fabrica actualmente en México** | `FAB_MX_ACTIVO` | Tiene planta(s) de producción activa(s) en territorio mexicano a la fecha |
| **Fabricó pero cerró/trasladó planta** | `FAB_MX_CERRADO` | Tuvo planta en México pero la cerró o trasladó la producción al extranjero |
| **Nunca fabricó en México** | `NO_FAB_MX` | Solo importa producto terminado o a granel para acondicionamiento |
| **Maquila en México (tercero)** | `MAQUILA_MX` | No tiene planta propia pero contrata manufactura a terceros en México |
| **Sin información** | `SIN_INFO` | No fue posible determinar el estatus de fabricación |

#### Fuentes de datos para determinar fabricación

##### Fuente 1: DENUE/INEGI (API pública — más robusta)

El DENUE registra todas las unidades económicas activas en México. Permite buscar por:
- Clase de actividad SCIAN **3254** (Fabricación de productos farmacéuticos)
- Razón social o nombre del establecimiento

```
API DENUE: https://www.inegi.org.mx/app/api/denue/v1/consulta/
Parámetros: actividad=3254, nombre={titular}
Resultado: nombre, razón social, ubicación, estrato de personal, fecha de alta
```

Ventaja: Permite verificar establecimientos activos vs. dados de baja entre versiones del DENUE (se publica periódicamente).

##### Fuente 2: CANIFARMA / ANAFAM (directorios de afiliados)

- ANAFAM: 22 empresas fabricantes nacionales (con planta en México como requisito)
- CANIFARMA: 180+ empresas incluyendo nacionales e internacionales

##### Fuente 3: Artículos especializados y reportes sectoriales

El artículo de Sentido Común (2024) "Las 10 empresas farmacéuticas con mayores ventas en México" proporciona datos verificados:

| Empresa | Origen | Planta en México | Notas |
|---------|--------|-----------------|-------|
| Pisa Farmacéutica | Nacional | Sí (14 plantas) | Mayor fabricante nacional |
| Sanfer | Nacional | Sí (2 en México + 1 Colombia) | Maquila para terceros |
| Pfizer | EUA | Sí (Toluca, Edo. Mex.) | Desde hace 63+ años |
| Bayer | Alemania | Sí (2 plantas) | En México desde 1921 |
| Novartis | Suiza | No (cerró planta Tlalpan en 2010) | Importa todo |
| Schering Plough | EUA | Sí (Xochimilco, CDMX) | 120M+ unidades/año |
| Johnson & Johnson | EUA | Sí (Toluca, Edo. Mex.) | |
| Merck | Alemania | Sí (CDMX) | 3 divisiones |
| Boehringer Ingelheim | Alemania | Sí (Guadalajara) | |

##### Fuente 4: Búsqueda web específica por empresa

Para empresas no cubiertas por las fuentes anteriores:
```
Query: "{titular} planta fabricación México producción"
Query: "{titular} cierre planta México"
Query: "{titular} maquilador farmacéutico México"
```

#### Campos adicionales a capturar

```
fabrica_en_mexico       → "Sí" / "No" / "Cerró" / "Maquila" / "Sin info"
ubicacion_planta        → Estado(s) donde tiene planta (ej. "Jalisco, Edo. Mex.")
anio_inicio_fabricacion → Año aproximado de inicio de producción en México
anio_cierre_planta      → Año de cierre (si aplica, ej. Novartis → 2010)
planta_activa_2025      → TRUE/FALSE (planta operando al cierre de la base)
fuente_fabricacion      → "DENUE" / "ANAFAM" / "CANIFARMA" / "Artículo" / "Web" / "Manual"
```

---

## III. Pipeline de Implementación Sugerido

### Etapa 1: Automatizable (~60-70% de los titulares)

```
┌──────────────────────────────────────────────────┐
│          1,159 TITULARES ÚNICOS                   │
└───────────────────┬──────────────────────────────┘
                    │
          ┌─────────┴─────────┐
          │ Normalizar nombres │
          │ (armonizar case,   │
          │  S.A. de C.V., etc)│
          └─────────┬─────────┘
                    │
    ┌───────────────┼───────────────┐
    ▼               ▼               ▼
┌────────┐    ┌──────────┐    ┌──────────────┐
│Patrones│    │Diccionario│   │ DENUE/INEGI  │
│ razón  │    │ ANAFAM +  │   │ API SCIAN    │
│ social │    │ CANIFARMA │   │ 3254         │
│(Ltd,SA)│    │           │   │              │
└───┬────┘    └─────┬─────┘   └──────┬───────┘
    │               │                │
    └───────────────┼────────────────┘
                    ▼
          ┌─────────────────┐
          │ Clasificación    │
          │ preliminar:      │
          │ - Origen         │
          │ - Fabricación MX │
          └────────┬────────┘
                   │
         ┌─────────┴──────────┐
         │ ~30-40% sin        │
         │ clasificar         │
         └─────────┬──────────┘
                   ▼
```

### Etapa 2: Investigación web por lotes (~25-30%)

Para los ~350-450 titulares no resueltos en la Etapa 1, realizar investigación web automatizada en lotes, priorizando por número de registros (mayor impacto primero).

### Etapa 3: Verificación manual (~5-10%)

El residuo final (empresas pequeñas, nombres ambiguos, empresas desaparecidas) requiere verificación manual. Priorizar las que tengan ≥5 registros.

---

## IV. Indicadores Derivados de la Clasificación de Empresas

Una vez completada la clasificación, se pueden calcular:

### Indicadores de Estructura del Mercado por Origen

| Indicador | Descripción |
|-----------|-------------|
| Proporción nacional/internacional | % de registros otorgados por tipo de empresa |
| Tendencia de participación por sexenio | ¿Crece o decrece la participación nacional? |
| HHI por origen | Concentración separada para nacionales vs. internacionales |
| Moléculas exclusivas por origen | Principios activos donde solo hay titulares nacionales o solo internacionales |

### Indicadores de Fabricación Nacional

| Indicador | Descripción |
|-----------|-------------|
| % de registros con fabricación en México | Del total de registros, cuántos corresponden a empresas que fabrican en territorio nacional |
| Tendencia de fabricación local | ¿Se ha incrementado o reducido la fabricación en México a lo largo del tiempo? |
| Concentración geográfica de plantas | ¿Dónde se concentra la manufactura farmacéutica? (por estado) |
| Empresas que cerraron planta en México | Lista y año de cierre (indicador de desindustrialización del sector) |
| Dependencia de importación por grupo terapéutico | ¿Hay áreas terapéuticas con alta dependencia de importación? |

---

## V. Notas sobre las Columnas de Clasificación Art. 226 y Vigencia

### Clasificación Art. 226 LGS — Acciones recomendadas

1. **Limpiar valores erróneos** (~90 registros con formas farmacéuticas en vez de fracciones)
2. **Estandarizar variantes** ("ÍV"→"IV", "Iv"→"IV", etc.)
3. **Mantener NA** para registros pre-2006 sin el dato
4. **Documentar** que la cobertura es del 75.3% global, con disponibilidad desde 2006

### Vigencia — Acciones recomendadas

1. **Mantener como está** — el dato es valioso cuando existe
2. **Documentar** que la cobertura es irregular: ~100% en 2011 y 2021, pero <15% en varios años
3. **Calcular** `vigencia_estimada` = `anio + 5 años` para registros sin dato explícito (los registros sanitarios tienen vigencia de 5 años según la LGS Art. 376)
4. **Crear** campo `estatus_vigencia` derivado: "Vigente" / "Vencido" / "Cancelado" / "Revocado"

---

## VI. Consideraciones y Limitaciones

1. **Titular ≠ Fabricante:** El titular del registro sanitario puede ser diferente al fabricante real. Una empresa puede ser titular pero mandar fabricar a terceros (maquiladores). La base de COFEPRIS registra al titular, no necesariamente al fabricante.

2. **Cambios corporativos:** Fusiones, adquisiciones y cambios de razón social complican el rastreo histórico. Ejemplos: Aventis → Sanofi-Aventis → Sanofi; Schering-Plough → parte de MSD; Wyeth → parte de Pfizer.

3. **Temporalidad:** Una empresa que fabrica hoy en México pudo no fabricar en 2005, y viceversa. El campo `anio_inicio_fabricacion` y `anio_cierre_planta` intentan capturar esta dinámica.

4. **Maquiladores:** Empresas como Pisa y Sanfer fabrican para terceros. Esto significa que un titular "internacional" podría tener su producto fabricado en México por un maquilador nacional. La categoría "Maquila" intenta capturar este caso, pero es difícil de verificar sin información de expedientes de COFEPRIS.

5. **Escala del esfuerzo:** Con 1,159 titulares, la clasificación completa es un proyecto considerable. La estrategia por capas permite avanzar progresivamente cubriendo primero el ~80% del volumen de registros (concentrado en ~200 titulares principales).

---

## VII. Referencias

- ANAFAM — Asociación Nacional de Fabricantes de Medicamentos. https://www.anafam.org.mx
- CANIFARMA — Cámara Nacional de la Industria Farmacéutica. Directorio de afiliados. https://www.canifarma.org.mx/directorio
- INEGI — DENUE: Directorio Estadístico Nacional de Unidades Económicas. https://www.inegi.org.mx/app/mapa/denue
- INEGI (2016). "Estadísticas a propósito de la Industria Farmacéutica." https://www.inegi.org.mx/contenido/productos/prod_serv/contenidos/espanol/bvinegi/productos/nueva_estruc/702825088583.pdf
- "Las 10 empresas farmacéuticas con mayores ventas en México." Sentido Común (2024). https://bs.sentidocomun.com.mx/articulo.phtml?id=12595
- PiSA Farmacéutica. https://www.pisa.com.mx
- Ley General de Salud, Art. 226 (clasificación de medicamentos) y Art. 376 (vigencia de registros sanitarios)

---

*Documento generado como parte del Proyecto de Base de Datos de Medicamentos Genéricos en México.*  
*Farmacometría UdG — Abril 2026*
