library(shiny)
library(bslib)
library(tidyverse)
library(DT)

digimon <- read_delim("data/Digimon.csv", delim = ";", show_col_types = FALSE) |> 
  mutate(ATK_Growth = `ATK lvl 99` - `ATK lvl 1`)
# Define UI ----
ui <- page_sidebar(
  title = "Digimon Attack vs Stage",
  sidebar = sidebar(
    selectInput(
      "attack_level",
      "Select Attack Level:",
      choices = c(
        "Level 1 Attack" = "ATK lvl 1",
        "Level 50 Attack" = "ATK lvl 50",
        "Level 99 Attack" = "ATK lvl 99"
      ),
      selected = "ATK lvl 50"
    ),
    hr(),
    helpText(
      "How it works: Choose a training level.",
      "Use the scatterplot to stop stage trends, then sort and search the table",
      "below to identify exact targets to route in DigiPathFinder."
    )
  ),
  p("This app's goal is to help further demonstate certain patterns with digimon stages and their levels as well as 
    understanding how digivolution works whilst also creating a dashboard to help people digivolve their perfect digimon for the 
    best suited need."
    ),
  br(),
  strong("How do attack stats scale across stages overall?"),
  
  plotOutput("Scatterplot"),
  
  p("I created a data table to turn visual patterns from the earlier scatterplot into specific Digimon that can be picked to
    to view attack growth and other hidden stats like attribute/type and elements that may affect how users build digimon teams.
    The whole goal is for users to find the digimon that they want at any specific stage, since depending on how far you are into
    the game. The highest stage of digimon is improved."
    ),
  br(),
  strong("Which specific Digimon should I actually build?"),
  card(
    card_header("Digimon Target Finder (Sort and Search)"),
    DTOutput("digimon_table")
  )
)

# Define server logic ----
server <- function(input, output) {
  
  # Map each column value to its corresponding point color
  point_colors <- c(
    "ATK lvl 1" = "pink",
    "ATK lvl 50" = "darkblue",
    "ATK lvl 99" = "lightblue"
  )
  
  output$Scatterplot <- renderPlot({
    ggplot(digimon, aes(x = Stage, y = .data[[input$attack_level]])) +
      geom_point(color = point_colors[input$attack_level]) +
      labs(
        title = paste("Relationship between Stage and", input$attack_level),
        x = "Stage",
        y = "Attack",
        caption = "Source: Digimon Database by LianeBrisebois"
      ) +
      theme_minimal()
  })
  
  output$digimon_table <- renderDT({
    digimon |> 
      select(Digimon, Stage, Type, Attribute, all_of(input$attack_level), ATK_Growth) |> 
      arrange(desc(.data[[input$attack_level]])) |> 
      datatable(
        options = list(pageLength = 10, searchHighlight = TRUE),
        rownames = FALSE
      )
  })
}

# Run the app ----
shinyApp(ui = ui, server = server)