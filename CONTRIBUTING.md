# Contribuciones / Contributing

¡Gracias por tu interés en contribuir a este proyecto! / Thank you for your interest in contributing!

## Cómo contribuir

1. **Reportar errores o inconsistencias en los datos**: Abre un *issue* describiendo el problema, incluyendo el `registro_sanitario` y la columna afectada.

2. **Proponer mejoras al mapeo ATC**: Si identificas denominaciones genéricas sin código ATC asignado (ver `data/processed/sin_mapeo_atc_final.csv`), puedes proponer el mapeo en un *pull request* editando `data/dictionaries/diccionario_atc_mono.csv` o `diccionario_atc_combos.csv`.

3. **Actualizar clasificación de titulares**: Si conoces el origen (nacional/internacional) de alguna empresa sin clasificar, envía los datos con fuentes verificables.

4. **Extender el análisis**: Se aceptan *pull requests* con nuevos scripts R, análisis o visualizaciones. Sigue las convenciones de nombre: `XX_nombre_analisis.R`.

5. **Actualizar datos**: Cuando COFEPRIS publique nuevos registros, los datos pueden actualizarse ejecutando los scripts de curado en orden (`01_` a `06_`).

## Lineamientos

- Los datos fuente provienen exclusivamente de fuentes oficiales (COFEPRIS, DOF, OMS).
- Documenta las fuentes de cualquier dato adicional.
- Los scripts R deben incluir encabezado con título, fecha, paquetes y descripción.
- Cita este repositorio usando el archivo `CITATION.cff`.

## Código de conducta

Este proyecto sigue las normas básicas de respeto y colaboración académica. Se espera un trato cortés y constructivo en todas las interacciones.

---

# How to Contribute (English)

1. **Report data errors**: Open an issue with the `registro_sanitario` and affected column.
2. **Propose ATC mappings**: Submit a PR updating the dictionaries in `data/dictionaries/`.
3. **Extend analysis**: New R scripts and visualizations are welcome.
4. **Update data**: When COFEPRIS releases new registries, run scripts `01_` through `06_` in order.

All contributions must cite official sources (COFEPRIS, DOF, WHO).
