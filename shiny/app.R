# =============================================================================
# Medicamentos Alopáticos Genéricos en México (2000–2025)
# Aplicación Shiny interactiva para visualización de datos farmacéuticos
#
# Autor: Generado automáticamente
# Datos: COFEPRIS / BIRMEX / Fuentes oficiales
# Última actualización: 2025
#
# Dependencias:
#   shiny, shinydashboard, plotly, DT, dplyr, readr, forcats, scales,
#   treemapify, ggplot2, htmltools
# =============================================================================

library(shiny)
library(shinydashboard)
library(plotly)
library(DT)
library(dplyr)
library(readr)
library(forcats)
library(scales)
library(ggplot2)
library(htmltools)

# =============================================================================
# COLORES DE LA APLICACIÓN
# =============================================================================
COL_PRIMARY    <- "#20808D"   # teal
COL_SECONDARY  <- "#A84B2F"   # rust
COL_DARK       <- "#1B474D"   # dark teal
COL_LIGHT      <- "#BCE2E7"   # light cyan
COL_NEUTRAL    <- "#F5F5F5"
COL_TEXT       <- "#2C2C2C"

PALETTE_ATC <- c(
  "#20808D","#A84B2F","#2ECC71","#8E44AD","#F39C12",
  "#2980B9","#E74C3C","#1ABC9C","#D35400","#7F8C8D",
  "#27AE60","#C0392B","#3498DB","#16A085","#F1C40F"
)

# =============================================================================
# CARGA DE DATOS
# =============================================================================
data_path     <- "../data/processed/base_datos_maestra_alopaticos.csv"
gap_data_path <- "../data/processed/gap_analysis_mgi_full.csv"

# Función auxiliar de carga con manejo de errores
cargar_datos <- function(path, desc = "datos") {
  tryCatch(
    read_csv(path, show_col_types = FALSE, locale = locale(encoding = "UTF-8")),
    error = function(e) {
      showNotification(paste("Error al cargar", desc, ":", e$message), type = "error")
      NULL
    }
  )
}

df_main <- cargar_datos(data_path, "base maestra")
df_gap  <- cargar_datos(gap_data_path, "análisis de brechas")

# Limpieza y tipado
limpiar_df <- function(df) {
  if (is.null(df)) return(NULL)
  df %>%
    mutate(
      anio            = suppressWarnings(as.integer(as.numeric(anio))),
      anio_registro   = suppressWarnings(as.integer(as.numeric(anio_registro))),
      n_componentes   = suppressWarnings(as.numeric(n_componentes)),
      origen_empresa  = ifelse(is.na(origen_empresa) | origen_empresa == "",
                               "No especificado", origen_empresa),
      atc_nivel1_nombre = ifelse(is.na(atc_nivel1_nombre) | atc_nivel1_nombre == "",
                                 "Sin ATC", atc_nivel1_nombre),
      sexenio         = ifelse(is.na(sexenio) | sexenio == "",
                               "Desconocido", sexenio),
      tipo_accion     = ifelse(is.na(tipo_accion) | tipo_accion == "",
                               "No especificado", tipo_accion),
      grupo_terapeutico = ifelse(is.na(grupo_terapeutico) | grupo_terapeutico == "",
                                 "Sin clasificar", grupo_terapeutico)
    )
}

df_main <- limpiar_df(df_main)
df_gap  <- limpiar_df(df_gap)

# Valores únicos para filtros
SEXENIOS_ORDEN <- c("2000-2006 Fox", "2006-2012 Calderón",
                    "2012-2018 Peña Nieto", "2018-2024 AMLO",
                    "2024-2030 Sheinbaum", "Desconocido")

get_choices <- function(col_name, df = df_main, orden = NULL) {
  vals <- sort(unique(na.omit(df[[col_name]])))
  if (!is.null(orden)) vals <- c(orden[orden %in% vals], vals[!vals %in% orden])
  c("Todos" = "Todos", setNames(vals, vals))
}

# =============================================================================
# FUNCIONES AUXILIARES DE GRÁFICAS
# =============================================================================
plotly_theme <- function(p, title = NULL, xlab = NULL, ylab = NULL) {
  p %>%
    layout(
      title = if (!is.null(title)) list(text = title, font = list(size = 16, color = COL_DARK), x = 0) else NULL,
      xaxis = list(title = xlab, color = COL_TEXT, gridcolor = "#E5E5E5"),
      yaxis = list(title = ylab, color = COL_TEXT, gridcolor = "#E5E5E5"),
      paper_bgcolor = "white",
      plot_bgcolor  = "white",
      font = list(family = "system-ui, sans-serif", color = COL_TEXT),
      legend = list(bgcolor = "rgba(255,255,255,0.8)"),
      margin = list(t = 50, b = 60, l = 60, r = 20)
    ) %>%
    config(displayModeBar = TRUE, displaylogo = FALSE,
           modeBarButtonsToRemove = c("select2d", "lasso2d"))
}

# =============================================================================
# UI
# =============================================================================
ui <- dashboardPage(
  skin = "black",

  # --- HEADER ---
  dashboardHeader(
    title = tags$span(
      style = paste0("color:", COL_LIGHT, "; font-weight:700; font-size:14px;"),
      "Medicamentos Alopáticos MX"
    ),
    titleWidth = 260
  ),

  # --- SIDEBAR ---
  dashboardSidebar(
    width = 260,
    tags$style(HTML(paste0(
      ".skin-black .main-sidebar { background-color:", COL_DARK, "; }",
      ".skin-black .sidebar-menu > li.active > a,",
      ".skin-black .sidebar-menu > li:hover > a { background-color:", COL_PRIMARY, " !important; border-left: 3px solid ", COL_LIGHT, "; }",
      ".skin-black .main-header .logo { background-color:", COL_DARK, " !important; }",
      ".skin-black .main-header .navbar { background-color:", COL_PRIMARY, " !important; }",
      ".info-box-icon { line-height: 60px !important; }",
      ".box { border-top-color: ", COL_PRIMARY, " !important; }",
      ".box.box-primary { border-top-color: ", COL_PRIMARY, " !important; }",
      ".btn-primary { background-color:", COL_PRIMARY, " !important; border-color:", COL_DARK, " !important; }",
      ".sidebar-menu .treeview-menu > li > a { padding-left: 30px; }"
    ))),

    sidebarMenu(
      id = "tabs",
      menuItem("Resumen General",       tabName = "resumen",    icon = icon("chart-pie")),
      menuItem("Evolución Temporal",    tabName = "temporal",   icon = icon("chart-line")),
      menuItem("Grupos Terapéuticos",   tabName = "atc",        icon = icon("pills")),
      menuItem("Análisis de Brechas",   tabName = "brechas",    icon = icon("exclamation-triangle")),
      menuItem("Empresas y Mercado",    tabName = "empresas",   icon = icon("building")),
      menuItem("Explorador de Datos",   tabName = "explorador", icon = icon("table"))
    ),

    tags$hr(style = paste0("border-color:", COL_PRIMARY, "44; margin: 8px 16px;")),
    tags$p(style = paste0("color:", COL_LIGHT, "; font-size:11px; padding:0 16px; margin:0;"),
           "Filtros Globales"),

    # Filtro: Sexenio
    selectInput(
      "filtro_sexenio", "Sexenio",
      choices  = get_choices("sexenio", orden = SEXENIOS_ORDEN),
      selected = "Todos",
      width    = "100%"
    ),

    # Filtro: Origen empresa
    selectInput(
      "filtro_origen", "Origen Empresa",
      choices  = get_choices("origen_empresa"),
      selected = "Todos",
      width    = "100%"
    ),

    # Filtro: Tipo acción
    selectInput(
      "filtro_accion", "Tipo de Acción",
      choices  = get_choices("tipo_accion"),
      selected = "Todos",
      width    = "100%"
    ),

    tags$div(
      style = "padding: 16px; margin-top: auto;",
      tags$p(style = paste0("color:", COL_LIGHT, "88; font-size:10px; margin:0;"),
             "Fuente: COFEPRIS / Registros 2000–2025"),
      tags$p(style = paste0("color:", COL_LIGHT, "88; font-size:10px; margin:4px 0 0;"),
             paste0("N = ", if (!is.null(df_main)) format(nrow(df_main), big.mark = ",") else "N/D", " registros"))
    )
  ),

  # --- BODY ---
  dashboardBody(

    tags$head(tags$style(HTML(paste0(
      "body, .content-wrapper, .right-side { background-color:", COL_NEUTRAL, " !important; }",
      ".content-wrapper { padding: 20px; }",
      ".small-box.bg-teal { background-color:", COL_PRIMARY, " !important; }",
      ".small-box.bg-rust { background-color:", COL_SECONDARY, " !important; }",
      ".small-box.bg-dark { background-color:", COL_DARK, " !important; }",
      ".small-box.bg-cyan { background-color: #0097A7 !important; }",
      ".small-box h3 { font-size: 32px; }",
      ".box-header .box-title { font-weight: 600; color:", COL_DARK, "; }",
      ".nav-tabs-custom > .nav-tabs > li.active { border-top-color:", COL_PRIMARY, "; }",
      "h4.kpi-label { font-size: 12px; color: #666; margin: 4px 0 0; text-transform: uppercase; letter-spacing: 0.5px; }"
    )))),

    tabItems(

      # =========================================================
      # TAB 1: RESUMEN GENERAL
      # =========================================================
      tabItem(
        tabName = "resumen",
        h2(style = paste0("color:", COL_DARK, "; font-weight:700; margin-bottom:20px;"),
           "Resumen General del Registro Farmacéutico"),

        # KPI Boxes
        fluidRow(
          valueBoxOutput("kpi_total",   width = 3),
          valueBoxOutput("kpi_atc",     width = 3),
          valueBoxOutput("kpi_gap",     width = 3),
          valueBoxOutput("kpi_nac",     width = 3)
        ),

        fluidRow(
          # Línea temporal
          box(
            title = "Registros por Año (2001–2025)",
            width = 8, solidHeader = TRUE, status = "primary",
            plotlyOutput("res_linea_anio", height = "320px")
          ),
          # Pastel origen
          box(
            title = "Distribución por Origen de Empresa",
            width = 4, solidHeader = TRUE, status = "primary",
            plotlyOutput("res_pie_origen", height = "320px")
          )
        ),

        fluidRow(
          # Barras sexenio
          box(
            title = "Registros por Sexenio",
            width = 6, solidHeader = TRUE, status = "primary",
            plotlyOutput("res_barras_sexenio", height = "300px")
          ),
          # Top ATC
          box(
            title = "Top 10 Grupos Terapéuticos (ATC Nivel 1)",
            width = 6, solidHeader = TRUE, status = "primary",
            plotlyOutput("res_top_atc", height = "300px")
          )
        )
      ),

      # =========================================================
      # TAB 2: EVOLUCIÓN TEMPORAL
      # =========================================================
      tabItem(
        tabName = "temporal",
        h2(style = paste0("color:", COL_DARK, "; font-weight:700; margin-bottom:20px;"),
           "Evolución Temporal de Registros Sanitarios"),

        fluidRow(
          box(
            width = 12, solidHeader = TRUE, status = "primary",
            title = "Registros por Año",
            plotlyOutput("temp_linea", height = "380px")
          )
        ),

        fluidRow(
          box(
            width = 12, solidHeader = TRUE, status = "primary",
            title = "Área Apilada por Grupo Terapéutico (ATC Nivel 1) — Top 8 grupos",
            plotlyOutput("temp_area_atc", height = "400px")
          )
        )
      ),

      # =========================================================
      # TAB 3: GRUPOS TERAPÉUTICOS ATC
      # =========================================================
      tabItem(
        tabName = "atc",
        h2(style = paste0("color:", COL_DARK, "; font-weight:700; margin-bottom:20px;"),
           "Grupos Terapéuticos ATC"),

        fluidRow(
          box(
            width = 12, solidHeader = TRUE, status = "primary",
            title = "Registros por Grupo Terapéutico (ATC Nivel 1)",
            plotlyOutput("atc_barras", height = "380px")
          )
        ),

        fluidRow(
          box(
            width = 7, solidHeader = TRUE, status = "primary",
            title = "Distribución Proporcional (Treemap)",
            plotlyOutput("atc_treemap", height = "420px")
          ),
          box(
            width = 5, solidHeader = TRUE, status = "primary",
            title = "Cobertura ATC por Sexenio",
            plotlyOutput("atc_cobertura_sexenio", height = "420px")
          )
        )
      ),

      # =========================================================
      # TAB 4: ANÁLISIS DE BRECHAS (GAP)
      # =========================================================
      tabItem(
        tabName = "brechas",
        h2(style = paste0("color:", COL_DARK, "; font-weight:700; margin-bottom:20px;"),
           "Análisis de Brechas de Intercambiabilidad (GAP)"),

        fluidRow(
          valueBoxOutput("gap_kpi_total",   width = 3),
          valueBoxOutput("gap_kpi_gap",     width = 3),
          valueBoxOutput("gap_kpi_molec",   width = 3),
          valueBoxOutput("gap_kpi_inter",   width = 3)
        ),

        fluidRow(
          box(
            width = 6, solidHeader = TRUE, status = "primary",
            title = "Estado de Intercambiabilidad",
            plotlyOutput("gap_pie_status", height = "320px")
          ),
          box(
            width = 6, solidHeader = TRUE, status = "primary",
            title = "GAP por Grupo Terapéutico (ATC Nivel 1)",
            selectInput("gap_filtro_atc", "Filtrar por grupo ATC:",
                        choices = c("Todos", sort(unique(na.omit(
                          df_gap$atc_nivel1_nombre[df_gap$atc_nivel1_nombre != "Sin ATC"]
                        )))),
                        selected = "Todos", width = "100%"),
            plotlyOutput("gap_barras_atc", height = "270px")
          )
        ),

        fluidRow(
          box(
            width = 12, solidHeader = TRUE, status = "primary",
            title = "Top 30 Moléculas con Brecha de Intercambiabilidad (GAP)",
            DTOutput("gap_tabla_moleculas")
          )
        )
      ),

      # =========================================================
      # TAB 5: EMPRESAS Y MERCADO
      # =========================================================
      tabItem(
        tabName = "empresas",
        h2(style = paste0("color:", COL_DARK, "; font-weight:700; margin-bottom:20px;"),
           "Empresas y Distribución de Mercado"),

        fluidRow(
          box(
            width = 8, solidHeader = TRUE, status = "primary",
            title = "Top 20 Titulares por Número de Registros",
            plotlyOutput("emp_top20", height = "480px")
          ),
          box(
            width = 4, solidHeader = TRUE, status = "primary",
            title = "Distribución por Origen de Empresa",
            plotlyOutput("emp_pie_origen", height = "280px"),
            tags$hr(),
            plotlyOutput("emp_bar_origen", height = "160px")
          )
        ),

        fluidRow(
          box(
            width = 12, solidHeader = TRUE, status = "primary",
            title = "Evolución de Registros por Origen de Empresa (2001–2025)",
            plotlyOutput("emp_linea_origen", height = "360px")
          )
        )
      ),

      # =========================================================
      # TAB 6: EXPLORADOR DE DATOS
      # =========================================================
      tabItem(
        tabName = "explorador",
        h2(style = paste0("color:", COL_DARK, "; font-weight:700; margin-bottom:20px;"),
           "Explorador de Datos"),

        fluidRow(
          box(
            width = 12,
            solidHeader = FALSE,
            tags$div(
              style = "display:flex; align-items:center; justify-content:space-between; margin-bottom:12px;",
              tags$p(
                style = "margin:0; color:#666; font-size:13px;",
                "Los filtros del panel lateral aplican sobre esta tabla. Use la búsqueda y los filtros de columna para explorar los registros."
              ),
              downloadButton("descargar_csv", "Descargar CSV filtrado",
                             style = paste0("background-color:", COL_PRIMARY,
                                            "; color:white; border:none; padding:8px 16px; border-radius:4px;"))
            ),
            DTOutput("explorador_tabla")
          )
        )
      )

    ) # fin tabItems
  ) # fin dashboardBody
) # fin dashboardPage


# =============================================================================
# SERVER
# =============================================================================
server <- function(input, output, session) {

  # ---------------------------------------------------------------------------
  # DATOS REACTIVOS FILTRADOS
  # ---------------------------------------------------------------------------
  df_filtrado <- reactive({
    req(df_main)
    d <- df_main

    if (!is.null(input$filtro_sexenio) && input$filtro_sexenio != "Todos")
      d <- d %>% filter(sexenio == input$filtro_sexenio)

    if (!is.null(input$filtro_origen) && input$filtro_origen != "Todos")
      d <- d %>% filter(origen_empresa == input$filtro_origen)

    if (!is.null(input$filtro_accion) && input$filtro_accion != "Todos")
      d <- d %>% filter(tipo_accion == input$filtro_accion)

    d
  })

  df_gap_filtrado <- reactive({
    req(df_gap)
    d <- df_gap

    if (!is.null(input$filtro_sexenio) && input$filtro_sexenio != "Todos")
      d <- d %>% filter(sexenio == input$filtro_sexenio)

    if (!is.null(input$filtro_origen) && input$filtro_origen != "Todos")
      d <- d %>% filter(origen_empresa == input$filtro_origen)

    d
  })

  # ---------------------------------------------------------------------------
  # TAB 1: RESUMEN — KPIs
  # ---------------------------------------------------------------------------
  output$kpi_total <- renderValueBox({
    n <- nrow(df_filtrado())
    valueBox(
      format(n, big.mark = ","),
      "Total de Registros Sanitarios",
      icon  = icon("file-medical"),
      color = "teal"
    )
  })

  output$kpi_atc <- renderValueBox({
    d <- df_filtrado()
    n_total <- nrow(d)
    n_atc   <- sum(!is.na(d$atc_code) & d$atc_code != "", na.rm = TRUE)
    pct     <- if (n_total > 0) round(100 * n_atc / n_total, 1) else 0
    valueBox(
      paste0(pct, "%"),
      paste0("Cobertura ATC (", format(n_atc, big.mark = ","), " registros)"),
      icon  = icon("stethoscope"),
      color = "teal"
    )
  })

  output$kpi_gap <- renderValueBox({
    d <- df_gap_filtrado()
    n_total <- nrow(d)
    n_gap   <- sum(d$gap_status == "Sin genérico intercambiable (GAP)", na.rm = TRUE)
    pct     <- if (n_total > 0) round(100 * n_gap / n_total, 1) else 0
    valueBox(
      paste0(pct, "%"),
      paste0("Moléculas en GAP (", format(n_gap, big.mark = ","), " sin intercambiabilidad)"),
      icon  = icon("exclamation-triangle"),
      color = "red"
    )
  })

  output$kpi_nac <- renderValueBox({
    d <- df_filtrado()
    n_total <- nrow(d)
    n_nac   <- sum(d$origen_empresa %in% c("Nacional", "Nacional (probable)"), na.rm = TRUE)
    pct     <- if (n_total > 0) round(100 * n_nac / n_total, 1) else 0
    valueBox(
      paste0(pct, "%"),
      "Empresas con Origen Nacional",
      icon  = icon("flag"),
      color = "dark"
    )
  })

  # Línea anual (resumen)
  output$res_linea_anio <- renderPlotly({
    d <- df_filtrado() %>%
      filter(!is.na(anio)) %>%
      count(anio) %>%
      arrange(anio)

    plot_ly(d, x = ~anio, y = ~n, type = "scatter", mode = "lines+markers",
            line  = list(color = COL_PRIMARY, width = 2.5),
            marker = list(color = COL_PRIMARY, size = 6),
            hovertemplate = "<b>%{x}</b><br>Registros: %{y:,}<extra></extra>") %>%
      plotly_theme("Registros por Año", "Año", "Número de Registros")
  })

  # Pie origen (resumen)
  output$res_pie_origen <- renderPlotly({
    d <- df_filtrado() %>%
      count(origen_empresa) %>%
      arrange(desc(n))

    plot_ly(d, labels = ~origen_empresa, values = ~n, type = "pie",
            marker = list(colors = PALETTE_ATC),
            textinfo = "label+percent",
            hovertemplate = "<b>%{label}</b><br>Registros: %{value:,}<br>Porcentaje: %{percent}<extra></extra>") %>%
      plotly_theme()
  })

  # Barras sexenio (resumen)
  output$res_barras_sexenio <- renderPlotly({
    d <- df_filtrado() %>%
      count(sexenio) %>%
      mutate(sexenio = factor(sexenio, levels = rev(SEXENIOS_ORDEN))) %>%
      arrange(sexenio)

    plot_ly(d, x = ~n, y = ~sexenio, type = "bar", orientation = "h",
            marker = list(color = COL_PRIMARY),
            hovertemplate = "<b>%{y}</b><br>Registros: %{x:,}<extra></extra>") %>%
      plotly_theme(xlab = "Número de Registros", ylab = "")
  })

  # Top ATC (resumen)
  output$res_top_atc <- renderPlotly({
    d <- df_filtrado() %>%
      filter(atc_nivel1_nombre != "Sin ATC") %>%
      count(atc_nivel1_nombre) %>%
      arrange(desc(n)) %>%
      slice_head(n = 10) %>%
      mutate(atc_nivel1_nombre = fct_reorder(atc_nivel1_nombre, n))

    plot_ly(d, x = ~n, y = ~atc_nivel1_nombre, type = "bar", orientation = "h",
            marker = list(color = COL_SECONDARY),
            hovertemplate = "<b>%{y}</b><br>Registros: %{x:,}<extra></extra>") %>%
      plotly_theme(xlab = "Número de Registros", ylab = "")
  })

  # ---------------------------------------------------------------------------
  # TAB 2: EVOLUCIÓN TEMPORAL
  # ---------------------------------------------------------------------------
  output$temp_linea <- renderPlotly({
    d <- df_filtrado() %>%
      filter(!is.na(anio)) %>%
      count(anio, tipo_accion) %>%
      arrange(anio)

    # Colores por tipo de acción
    tipos <- unique(d$tipo_accion)
    pal   <- setNames(
      colorRampPalette(c(COL_PRIMARY, COL_SECONDARY, "#2ECC71", "#F39C12", "#8E44AD", "#3498DB"))(length(tipos)),
      tipos
    )

    p <- plot_ly()
    for (tipo in tipos) {
      dd <- d %>% filter(tipo_accion == tipo)
      p  <- add_trace(p, data = dd, x = ~anio, y = ~n,
                      type = "scatter", mode = "lines+markers",
                      name = tipo,
                      line   = list(color = pal[[tipo]], width = 2),
                      marker = list(color = pal[[tipo]], size = 5),
                      hovertemplate = paste0("<b>", tipo, "</b> — %{x}<br>Registros: %{y:,}<extra></extra>"))
    }

    p %>%
      plotly_theme("Registros por Año y Tipo de Acción", "Año", "Número de Registros") %>%
      layout(legend = list(orientation = "h", x = 0, y = -0.2))
  })

  output$temp_area_atc <- renderPlotly({
    # Top 8 grupos ATC por volumen total
    top8 <- df_filtrado() %>%
      filter(atc_nivel1_nombre != "Sin ATC") %>%
      count(atc_nivel1_nombre) %>%
      arrange(desc(n)) %>%
      slice_head(n = 8) %>%
      pull(atc_nivel1_nombre)

    d <- df_filtrado() %>%
      filter(!is.na(anio), atc_nivel1_nombre %in% top8) %>%
      count(anio, atc_nivel1_nombre) %>%
      arrange(anio)

    pal <- setNames(PALETTE_ATC[seq_along(top8)], top8)

    p <- plot_ly()
    for (grp in top8) {
      dd <- d %>% filter(atc_nivel1_nombre == grp)
      p  <- add_trace(p, data = dd, x = ~anio, y = ~n,
                      type  = "scatter",
                      mode  = "none",
                      fill  = "tozeroy",
                      name  = grp,
                      fillcolor = paste0(pal[[grp]], "88"),
                      line  = list(color = pal[[grp]]),
                      hovertemplate = paste0("<b>", grp, "</b> — %{x}<br>Registros: %{y:,}<extra></extra>"))
    }

    p %>%
      plotly_theme("Evolución por Grupo Terapéutico ATC", "Año", "Número de Registros") %>%
      layout(
        legend = list(orientation = "h", x = 0, y = -0.25, font = list(size = 10)),
        hovermode = "x unified"
      )
  })

  # ---------------------------------------------------------------------------
  # TAB 3: GRUPOS TERAPÉUTICOS ATC
  # ---------------------------------------------------------------------------
  output$atc_barras <- renderPlotly({
    d <- df_filtrado() %>%
      count(atc_nivel1_nombre) %>%
      arrange(desc(n)) %>%
      mutate(
        color = ifelse(atc_nivel1_nombre == "Sin ATC", "#BDBDBD", COL_PRIMARY),
        atc_nivel1_nombre = fct_reorder(atc_nivel1_nombre, n)
      )

    plot_ly(d, x = ~n, y = ~atc_nivel1_nombre, type = "bar", orientation = "h",
            marker = list(color = ~color),
            hovertemplate = "<b>%{y}</b><br>Registros: %{x:,}<extra></extra>") %>%
      plotly_theme(xlab = "Número de Registros", ylab = "Grupo Terapéutico (ATC Nivel 1)")
  })

  output$atc_treemap <- renderPlotly({
    d <- df_filtrado() %>%
      filter(atc_nivel1_nombre != "Sin ATC") %>%
      count(atc_nivel1_nombre) %>%
      mutate(pct = round(100 * n / sum(n), 1))

    plot_ly(
      type      = "treemap",
      labels    = d$atc_nivel1_nombre,
      parents   = rep("", nrow(d)),
      values    = d$n,
      textinfo  = "label+percent root",
      hovertemplate = "<b>%{label}</b><br>Registros: %{value:,}<br>%{percentRoot:.1%}<extra></extra>",
      marker    = list(
        colors = PALETTE_ATC[1:nrow(d)],
        line   = list(width = 1, color = "white")
      )
    ) %>%
      layout(
        paper_bgcolor = "white",
        margin = list(t = 10, b = 10, l = 10, r = 10)
      ) %>%
      config(displayModeBar = FALSE)
  })

  output$atc_cobertura_sexenio <- renderPlotly({
    d <- df_filtrado() %>%
      filter(sexenio %in% SEXENIOS_ORDEN[SEXENIOS_ORDEN != "Desconocido"]) %>%
      group_by(sexenio) %>%
      summarise(
        total   = n(),
        con_atc = sum(!is.na(atc_code) & atc_code != ""),
        pct_atc = round(100 * con_atc / total, 1),
        .groups = "drop"
      ) %>%
      mutate(sexenio = factor(sexenio, levels = SEXENIOS_ORDEN))

    plot_ly(d, x = ~sexenio, y = ~pct_atc, type = "bar",
            marker = list(color = COL_PRIMARY),
            text   = ~paste0(pct_atc, "%"),
            textposition = "outside",
            hovertemplate = "<b>%{x}</b><br>Cobertura ATC: %{y:.1f}%<extra></extra>") %>%
      plotly_theme(ylab = "% Cobertura ATC", xlab = "") %>%
      layout(yaxis = list(range = c(0, 105)))
  })

  # ---------------------------------------------------------------------------
  # TAB 4: ANÁLISIS DE BRECHAS (GAP)
  # ---------------------------------------------------------------------------
  output$gap_kpi_total <- renderValueBox({
    n <- nrow(df_gap_filtrado())
    valueBox(format(n, big.mark = ","), "Registros con Análisis ATC",
             icon = icon("database"), color = "teal")
  })

  output$gap_kpi_gap <- renderValueBox({
    d   <- df_gap_filtrado()
    n   <- sum(d$gap_status == "Sin genérico intercambiable (GAP)", na.rm = TRUE)
    pct <- if (nrow(d) > 0) round(100 * n / nrow(d), 1) else 0
    valueBox(paste0(pct, "%"), paste0("En GAP (", format(n, big.mark = ","), " registros)"),
             icon = icon("times-circle"), color = "red")
  })

  output$gap_kpi_molec <- renderValueBox({
    d <- df_gap_filtrado() %>%
      filter(gap_status == "Sin genérico intercambiable (GAP)")
    n_mol <- if ("denom_norm" %in% names(d)) length(unique(na.omit(d$denom_norm)))
             else length(unique(na.omit(d$denominacion_generica)))
    valueBox(format(n_mol, big.mark = ","), "Moléculas Únicas en GAP",
             icon = icon("capsules"), color = "red")
  })

  output$gap_kpi_inter <- renderValueBox({
    d <- df_gap_filtrado()
    n <- sum(d$gap_status == "Con intercambiabilidad definida", na.rm = TRUE)
    pct <- if (nrow(d) > 0) round(100 * n / nrow(d), 1) else 0
    valueBox(paste0(pct, "%"), "Con Intercambiabilidad Definida",
             icon = icon("check-circle"), color = "teal")
  })

  output$gap_pie_status <- renderPlotly({
    d <- df_gap_filtrado() %>%
      count(gap_status) %>%
      arrange(desc(n))

    colores_gap <- c(
      "Con intercambiabilidad definida"                       = "#20808D",
      "Sin genérico intercambiable (GAP)"                     = "#A84B2F",
      "Con referencia pero sin prueba de intercambiabilidad"  = "#F39C12",
      "Componente con intercambiabilidad"                     = "#2ECC71"
    )
    cols <- colores_gap[d$gap_status]
    cols[is.na(cols)] <- "#95A5A6"

    plot_ly(d, labels = ~gap_status, values = ~n, type = "pie",
            marker = list(colors = cols),
            textinfo = "label+percent",
            hovertemplate = "<b>%{label}</b><br>Registros: %{value:,}<br>%{percent}<extra></extra>") %>%
      plotly_theme()
  })

  output$gap_barras_atc <- renderPlotly({
    d <- df_gap_filtrado()

    if (!is.null(input$gap_filtro_atc) && input$gap_filtro_atc != "Todos")
      d <- d %>% filter(atc_nivel1_nombre == input$gap_filtro_atc)

    d_sum <- d %>%
      filter(!is.na(gap_status)) %>%
      group_by(atc_nivel1_nombre) %>%
      summarise(
        total = n(),
        gap   = sum(gap_status == "Sin genérico intercambiable (GAP)", na.rm = TRUE),
        pct_gap = round(100 * gap / total, 1),
        .groups = "drop"
      ) %>%
      filter(atc_nivel1_nombre != "Sin ATC", total >= 5) %>%
      arrange(desc(pct_gap)) %>%
      slice_head(n = 15) %>%
      mutate(atc_nivel1_nombre = fct_reorder(atc_nivel1_nombre, pct_gap))

    plot_ly(d_sum, x = ~pct_gap, y = ~atc_nivel1_nombre, type = "bar", orientation = "h",
            marker = list(color = COL_SECONDARY),
            text   = ~paste0(pct_gap, "%"),
            textposition = "outside",
            hovertemplate = "<b>%{y}</b><br>GAP: %{x:.1f}%<br>Registros GAP: %{customdata}<extra></extra>",
            customdata = ~gap) %>%
      plotly_theme(xlab = "% GAP", ylab = "")
  })

  output$gap_tabla_moleculas <- renderDT({
    d <- df_gap_filtrado() %>%
      filter(gap_status == "Sin genérico intercambiable (GAP)")

    mol_col <- if ("denom_norm" %in% names(d)) "denom_norm" else "denominacion_generica"

    tbl <- d %>%
      group_by(Molecula = .data[[mol_col]],
               `Grupo ATC` = atc_nivel1_nombre) %>%
      summarise(
        `Registros GAP`         = n(),
        `Formas Farmaceuticas`  = n_distinct(forma_farmaceutica),
        Titulares               = n_distinct(titular),
        .groups = "drop"
      ) %>%
      arrange(desc(`Registros GAP`)) %>%
      slice_head(n = 30)

    datatable(
      tbl,
      options = list(
        pageLength = 15,
        scrollX    = TRUE,
        dom        = "frtip",
        language   = list(
          search      = "Buscar:",
          lengthMenu  = "Mostrar _MENU_ registros",
          info        = "Mostrando _START_ a _END_ de _TOTAL_ registros",
          paginate    = list(first = "Primera", last = "Última",
                             `next` = "Siguiente", previous = "Anterior")
        )
      ),
      rownames = FALSE,
      style    = "bootstrap",
      class    = "table table-striped table-bordered"
    ) %>%
      formatStyle("Registros GAP",
                  background = styleColorBar(range(tbl$`Registros GAP`), COL_SECONDARY),
                  backgroundSize   = "100% 80%",
                  backgroundRepeat = "no-repeat",
                  backgroundPosition = "center")
  })

  # ---------------------------------------------------------------------------
  # TAB 5: EMPRESAS Y MERCADO
  # ---------------------------------------------------------------------------
  output$emp_top20 <- renderPlotly({
    d <- df_filtrado() %>%
      count(titular) %>%
      arrange(desc(n)) %>%
      slice_head(n = 20) %>%
      mutate(
        titular = stringr::str_trunc(titular, 45),
        titular = fct_reorder(titular, n)
      )

    plot_ly(d, x = ~n, y = ~titular, type = "bar", orientation = "h",
            marker = list(
              color = colorRampPalette(c(COL_PRIMARY, COL_LIGHT))(20)
            ),
            hovertemplate = "<b>%{y}</b><br>Registros: %{x:,}<extra></extra>") %>%
      plotly_theme(xlab = "Número de Registros", ylab = "") %>%
      layout(yaxis = list(tickfont = list(size = 10)))
  })

  output$emp_pie_origen <- renderPlotly({
    d <- df_filtrado() %>%
      count(origen_empresa) %>%
      filter(origen_empresa != "No aplica") %>%
      arrange(desc(n))

    cols <- c(
      "Nacional"             = COL_PRIMARY,
      "Internacional"        = COL_SECONDARY,
      "Nacional (probable)"  = "#2ECC71",
      "No especificado"      = "#95A5A6"
    )
    c_mapped <- cols[d$origen_empresa]
    c_mapped[is.na(c_mapped)] <- "#BDC3C7"

    plot_ly(d, labels = ~origen_empresa, values = ~n, type = "pie",
            marker = list(colors = c_mapped),
            textinfo = "percent",
            hovertemplate = "<b>%{label}</b><br>%{value:,} registros (%{percent})<extra></extra>") %>%
      layout(paper_bgcolor = "white", showlegend = FALSE,
             margin = list(t = 5, b = 5, l = 5, r = 5)) %>%
      config(displayModeBar = FALSE)
  })

  output$emp_bar_origen <- renderPlotly({
    d <- df_filtrado() %>%
      count(origen_empresa) %>%
      filter(origen_empresa != "No aplica") %>%
      arrange(desc(n))

    plot_ly(d, x = ~origen_empresa, y = ~n, type = "bar",
            marker = list(color = c(COL_PRIMARY, COL_SECONDARY, "#2ECC71", "#95A5A6")[seq_len(nrow(d))]),
            hovertemplate = "<b>%{x}</b><br>%{y:,} registros<extra></extra>") %>%
      layout(paper_bgcolor = "white", plot_bgcolor = "white",
             xaxis = list(title = "", tickfont = list(size = 9)),
             yaxis = list(title = "N", gridcolor = "#E5E5E5"),
             margin = list(t = 5, b = 40, l = 40, r = 10)) %>%
      config(displayModeBar = FALSE)
  })

  output$emp_linea_origen <- renderPlotly({
    d <- df_filtrado() %>%
      filter(!is.na(anio),
             origen_empresa %in% c("Nacional", "Internacional", "Nacional (probable)")) %>%
      count(anio, origen_empresa) %>%
      arrange(anio)

    cols <- c("Nacional" = COL_PRIMARY, "Internacional" = COL_SECONDARY,
              "Nacional (probable)" = "#2ECC71")

    p <- plot_ly()
    for (orig in names(cols)) {
      dd <- d %>% filter(origen_empresa == orig)
      if (nrow(dd) == 0) next
      p <- add_trace(p, data = dd, x = ~anio, y = ~n,
                     type = "scatter", mode = "lines+markers",
                     name = orig,
                     line   = list(color = cols[[orig]], width = 2),
                     marker = list(color = cols[[orig]], size = 5),
                     hovertemplate = paste0("<b>", orig, "</b> — %{x}<br>%{y:,} registros<extra></extra>"))
    }

    p %>%
      plotly_theme("Evolución por Origen de Empresa", "Año", "Número de Registros") %>%
      layout(
        legend = list(orientation = "h", x = 0, y = -0.2),
        hovermode = "x unified"
      )
  })

  # ---------------------------------------------------------------------------
  # TAB 6: EXPLORADOR DE DATOS
  # ---------------------------------------------------------------------------
  output$explorador_tabla <- renderDT({
    d <- df_filtrado()

    # Columnas a mostrar
    d_show <- d %>%
      select(
        `Registro Sanitario`  = registro_sanitario,
        Titular               = titular,
        `Nombre Distintivo`   = denominacion_distintiva,
        `Denominacion Generica` = denominacion_generica,
        `Forma Farmaceutica`  = forma_farmaceutica,
        Clasificacion         = clasificacion_limpia,
        `Tipo Accion`         = tipo_accion,
        Anio                  = anio,
        Sexenio               = sexenio,
        `Codigo ATC`          = atc_code,
        `Grupo ATC`           = atc_nivel1_nombre,
        `Origen Empresa`      = origen_empresa,
        `Fabrica en Mexico`   = fabrica_mexico,
        `Pais Origen`         = pais_origen_empresa,
        Combinacion           = es_combinacion,
        `Num Componentes`     = n_componentes
      )

    datatable(
      d_show,
      filter    = "top",
      rownames  = FALSE,
      style     = "bootstrap",
      class     = "table table-striped table-hover table-bordered",
      extensions = c("Buttons", "Scroller"),
      options   = list(
        dom          = "Bfrtip",
        buttons      = list("copy", "csv", "excel", "print"),
        scrollX      = TRUE,
        scrollY      = "500px",
        scroller     = TRUE,
        pageLength   = 25,
        columnDefs   = list(list(width = "120px", targets = "_all")),
        language     = list(
          search      = "Buscar en tabla:",
          lengthMenu  = "Mostrar _MENU_ registros",
          info        = "Mostrando _START_ a _END_ de _TOTAL_ registros",
          paginate    = list(first = "Primera", last = "Última",
                             `next` = "Siguiente", previous = "Anterior"),
          buttons     = list(copyTitle = "Copiar")
        )
      )
    )
  })

  # Botón de descarga
  output$descargar_csv <- downloadHandler(
    filename = function() {
      paste0("medicamentos_alopaticos_filtrado_", format(Sys.Date(), "%Y%m%d"), ".csv")
    },
    content = function(file) {
      write_csv(df_filtrado(), file)
    }
  )

} # fin server

# =============================================================================
# LANZAR APLICACIÓN
# =============================================================================
shinyApp(ui = ui, server = server)
