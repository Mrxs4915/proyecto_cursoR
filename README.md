## Acueducto de Santa Teresita de Boruca ##

**Autor:** Marcos Chaves Ulate  
**Curso:** PF-0953 Programación en R  
**Universidad de Costa Rica**

## Descripción ##

El proyecto utiliza información obtenida durante un levantamiento realizado por el autor en el acueducto de Santa Teresita de Boruca.
A partir de los datos espaciales se analizó la distribución de la red de tuberías, sus longitudes y diámetros nominales, la variación de elevación a lo largo del sistema y algunas relaciones espaciales entre sus componentes.
El proyecto incluye una aplicación Shiny para explorar los datos de manera interactiva y un documento computacional desarrollado en Quarto que presenta el procesamiento, los métodos y los principales resultados.

## Aplicación Shiny ##

La aplicación se encuentra publicada en shinyapps.io:
https://mrxs23.shinyapps.io/proyecto_final_R/

La aplicación permite filtrar la red según:
- diámetro nominal de la tubería;
- rango de longitud de los tramos.

A partir de estos filtros se actualizan:
- la longitud total de los tramos seleccionados;
- la cantidad de tramos;
- el mapa interactivo;
- el gráfico de longitud por diámetro;
- la tabla de resultados.

## Documento computacional ##

El documento computacional del proyecto se encuentra en los archivos:
- `index.qmd`: documento fuente desarrollado en Quarto;
- `index.html`: documento generado para su publicación mediante GitHub Pages.

El documento estará disponible en:
https://mrxs4915.github.io/proyecto_cursoR/

## Datos ##
Los datos utilizados corresponden al levantamiento del acueducto de Santa Teresita de Boruca realizado por el autor.

El archivo principal se encuentra en:
`aplicacion/datos/santa_teresita.gpkg`

El GeoPackage contiene información de puntos y líneas del levantamiento, incluyendo la red de tuberías y los principales elementos del sistema.
Para el análisis espacial también se utiliza la capa de límites cantonales del Instituto Geográfico Nacional disponible en el repositorio del curso PF-0953.

## Procesamiento ##
El procesamiento de los datos incluye:
- lectura y preparación de capas geoespaciales;
- transformación de sistemas de referencia;
- selección de las líneas correspondientes a tuberías;
- asignación del diámetro nominal a partir de las capas CAD;
- cálculo de longitudes;
- organización de la red en conducción y distribución;
- relaciones espaciales con otras capas;
- elaboración de tablas, gráficos y mapas;
- transformación a WGS84 para los mapas web.

## Herramientas utilizadas ##
El proyecto fue desarrollado en R y utiliza principalmente:
- `shiny` y `bslib` para la aplicación web;
- `dplyr` para la preparación y transformación de los datos;
- `sf` para el manejo de información espacial;
- `ggplot2` y `plotly` para los gráficos;
- `DT` para las tablas interactivas;
- `leaflet` para los mapas web;
- Quarto para el documento computacional.

## Estructura del repositorio ##
```text
proyecto_cursoR/
├── README.md
├── index.qmd
├── index.html
└── aplicacion/
    ├── app.R
    └── datos/
        └── santa_teresita.gpkg
```

## Uso de asistentes de inteligencia artificial ##
Se utilizaron ChatGPT (OpenAI) y Claude (Anthropic) como herramientas de apoyo durante el desarrollo y revisión del proyecto.
Los asistentes se utilizaron principalmente para revisar y depurar código en R, explicar errores, apoyar la organización del documento y de la aplicación Shiny, y revisar la coherencia entre el código y los resultados.
La mayor parte del código se basa en contenidos, paquetes y funciones trabajados durante el curso. El apoyo de los asistentes fue mayor en algunas partes donde fue necesario combinar varias operaciones.
Los datos utilizados, las decisiones técnicas, la interpretación del sistema y los resultados fueron revisados durante el desarrollo del proyecto.
