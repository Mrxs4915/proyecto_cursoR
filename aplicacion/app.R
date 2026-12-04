## Paquetes
library(shiny)
library(bslib)
library(tidyverse)
library(sf)
library(DT)
library(plotly)
library(leaflet)


# Datos##

lineas <- st_read(
  "datos/santa_teresita.gpkg",
  layer = "lineas",
  quiet = TRUE
)

# Trabajar con geometría en planta
lineas <- st_zm(lineas)

# Seleccionar únicamente las tuberías
tuberias <- lineas |>
  filter(
    Layer %in% c(
      "_Tub",
      "_Tub1",
      "_Tub1.5",
      "_Tub2",
      "_Tub2.5",
      "_Tub3"
    )
  )

# Calcular longitud horizontal en metros
tuberias$longitud_m <- as.numeric(
  st_length(tuberias)
)

# Crear la variable diámetro
tuberias <- tuberias |>
  mutate(
    diametro = case_when(
      Layer == "_Tub1"   ~ "1",
      Layer == "_Tub1.5" ~ "1,5",
      Layer == "_Tub2"   ~ "2",
      Layer == "_Tub2.5" ~ "2,5",
      Layer == "_Tub3"   ~ "3",
      Layer == "_Tub"    ~ "Sin especificar"
    )
  )

# Orden de las categorías
tuberias <- tuberias |>
  mutate(
    diametro = factor(
      diametro,
      levels = c(
        "1",
        "1,5",
        "2",
        "2,5",
        "3",
        "Sin especificar"
      )
    )
  )

# Transformar a WGS84 para Leaflet
tuberias_web <- st_transform(
  tuberias,
  4326
)

# Opciones de los controles
diametros <- levels(tuberias$diametro)

longitud_min <- floor(
  min(tuberias$longitud_m)
)

longitud_max <- ceiling(
  max(tuberias$longitud_m)
)

# Paleta del mapa
pal_diametro <- colorFactor(
  palette = "Set2",
  domain = tuberias_web$diametro
)


# Interfaz ----------------------------------------------------------------

ui <- page_sidebar(
  
  title = "Acueducto de Santa Teresita de Boruca",
  
  sidebar = sidebar(
    
    checkboxGroupInput(
      inputId = "diametro",
      label = "Diámetro de tubería (pulgadas)",
      choices = diametros,
      selected = diametros
    ),
    
    sliderInput(
      inputId = "longitud",
      label = "Longitud del tramo (m)",
      min = longitud_min,
      max = longitud_max,
      value = c(
        longitud_min,
        longitud_max
      )
    ),
    
    helpText(
      "Fuente: Hidrogeotecnia, levantamiento HGT-001-000643."
    )
  ),
  
  
  # Indicadores -----------------------------------------------------------
  
  layout_columns(
    
    value_box(
      title = "Longitud seleccionada",
      value = textOutput("longitud_total")
    ),
    
    value_box(
      title = "Tramos seleccionados",
      value = textOutput("cantidad_tramos")
    ),
    
    fill = FALSE
  ),
  
  
  # Mapa y gráfico --------------------------------------------------------
  
  layout_columns(
    
    card(
      card_header("Red de tuberías"),
      leafletOutput(
        "mapa",
        height = 500
      ),
      full_screen = TRUE
    ),
    
    card(
      card_header("Longitud por diámetro"),
      plotlyOutput(
        "grafico",
        height = 500
      ),
      full_screen = TRUE
    ),
    
    col_widths = c(7, 5)
  ),
  
  
  # Tabla -----------------------------------------------------------------
  
  card(
    card_header("Tramos de tubería"),
    DTOutput("tabla"),
    full_screen = TRUE
  ),
  
  fillable = FALSE
)


# Servidor ----------------------------------------------------------------

server <- function(input, output, session) {
  
  
  # Expresión reactiva ----------------------------------------------------
  
  tuberias_filtradas <- reactive({
    
    tuberias_web |>
      filter(
        diametro %in% input$diametro,
        longitud_m >= input$longitud[1],
        longitud_m <= input$longitud[2]
      )
    
  })
  
  
  # Longitud total --------------------------------------------------------
  
  output$longitud_total <- renderText({
    
    datos <- tuberias_filtradas()
    
    if (nrow(datos) == 0) {
      return("0 m")
    }
    
    total <- sum(datos$longitud_m)
    
    paste0(
      round(total, 1),
      " m"
    )
    
  })
  
  
  # Cantidad de tramos ----------------------------------------------------
  
  output$cantidad_tramos <- renderText({
    
    nrow(
      tuberias_filtradas()
    )
    
  })
  
  
  # Mapa -----------------------------------------------------------------
  
  output$mapa <- renderLeaflet({
    
    datos <- tuberias_filtradas()
    
    validate(
      need(
        nrow(datos) > 0,
        "No hay tuberías para esta combinación de filtros."
      )
    )
    
    leaflet(datos) |>
      
      addTiles() |>
      
      addPolylines(
        color = ~pal_diametro(diametro),
        weight = 5,
        opacity = 0.9,
        
        label = ~paste0(
          "Diámetro: ",
          diametro,
          " pulg | ",
          round(longitud_m, 1),
          " m"
        ),
        
        popup = ~paste0(
          "<b>Diámetro:</b> ",
          diametro,
          " pulgadas",
          "<br><b>Longitud:</b> ",
          round(longitud_m, 2),
          " m",
          "<br><b>Capa CAD:</b> ",
          Layer
        )
      ) |>
      
      addLegend(
        position = "bottomright",
        pal = pal_diametro,
        values = datos$diametro,
        title = "Diámetro (pulg)"
      ) |>
      
      addScaleBar(
        position = "bottomleft",
        options = scaleBarOptions(
          metric = TRUE,
          imperial = FALSE
        )
      )
    
  })
  
  
  # Gráfico ---------------------------------------------------------------
  
  output$grafico <- renderPlotly({
    
    datos <- tuberias_filtradas()
    
    validate(
      need(
        nrow(datos) > 0,
        "No hay tuberías para esta combinación de filtros."
      )
    )
    
    resumen <- datos |>
      st_drop_geometry() |>
      group_by(diametro) |>
      summarize(
        longitud_m = sum(longitud_m),
        .groups = "drop"
      ) |>
      mutate(
        texto = paste0(
          "Diámetro: ",
          diametro,
          " pulgadas",
          "<br>Longitud: ",
          round(longitud_m, 1),
          " m"
        )
      )
    
    grafico <- ggplot(
      resumen,
      aes(
        x = diametro,
        y = longitud_m,
        text = texto
      )
    ) +
      geom_col(
        fill = "#245878"
      ) +
      labs(
        x = "Diámetro nominal (pulgadas)",
        y = "Longitud (m)"
      ) +
      theme_minimal()
    
    ggplotly(
      grafico,
      tooltip = "text"
    )
    
  })
  
  
  # Tabla -----------------------------------------------------------------
  
  output$tabla <- renderDT({
    
    datos <- tuberias_filtradas()
    
    validate(
      need(
        nrow(datos) > 0,
        "No hay tuberías para esta combinación de filtros."
      )
    )
    
    tabla <- datos |>
      st_drop_geometry() |>
      transmute(
        `Entidad CAD` = EntityHand,
        `Capa CAD` = Layer,
        `Diámetro (pulgadas)` = diametro,
        `Longitud (m)` = round(
          longitud_m,
          2
        )
      )
    
    datatable(
      tabla,
      rownames = FALSE,
      options = list(
        pageLength = 10,
        language = list(
          search = "Buscar:",
          info = "Mostrando _START_ a _END_ de _TOTAL_ tramos",
          infoEmpty = "No hay registros",
          zeroRecords = "No se encontraron registros",
          paginate = list(
            previous = "Anterior",
            `next` = "Siguiente"
          )
        )
      )
    )
    
  })
  
}


# Aplicación ---------------------------------------------------------------

shinyApp(
  ui = ui,
  server = server
)