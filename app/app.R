library(shiny)
library(bslib)
library(tidyverse)
library(DT)

stage_levels <- c(
  "Baby", "In-Training", "Rookie", "Champion", 
  "Armor", "Ultimate", "Mega", "Ultra"
)

digimon <- read_delim("data/Digimon.csv", delim = ";", show_col_types = FALSE) |> 
  mutate(ATK_Growth = `ATK lvl 99` - `ATK lvl 1`,
         Stage = factor(Stage, levels = stage_levels, ordered = TRUE))
# Define UI ----
ui <- page_sidebar(
  title = "Digimon Attack vs Stage",
  sidebar = sidebar(
    width = 240,
    open = "desktop",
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
    
    sliderInput(
      "min_stage",
      "Minimum Evolution Stage:",
      min = 1,
      max = length(stage_levels),
      value = 1,
      step = 1,
      ticks = TRUE
    ),
    # Displays the text name of the currently selected slider position
    textOutput("selected_stage_label"),
    
    hr(),
    
    sliderInput(
      "top_n",
      "Top Digimon in Dumbbell Chart:",
      min = 5,
      max = 30,
      value = 15,
      step = 5
    ),
    hr(),
    
    helpText(
      "How it works: Choose a training level.",
      "Use the scatterplot to stop stage trends, then sort and search the table",
      "below to identify exact targets to route in DigiPathFinder.",
      "Choose a training level and drag the stage slider up ",
      "(e.g., to 7 for Mega+ or 8 for Ultra) to isolate the highest evolutions. ",
      "Use the table below to find exact targets for DigiPathFinder.",
      "As you progress through the game's story, Stronger stage digimon will be available."
    )
  ),
  p("This app's goal is to help further demonstate certain patterns with digimon stages and their levels as well as 
    understanding how digivolution works whilst also creating a dashboard to help people digivolve their perfect digimon for the 
    best suited need."
    ),
  br(),
  strong("How do attack stats scale across stages overall?"),
  card(
    full_screen = TRUE,
    plotOutput("Scatterplot")
    ),
  
  br(),
  strong("Which top Digimon gain the most Attack from Level 1 to Level 99?"),
  card(
    full_screen = TRUE,
    card_header("Stat Growth Dumbbell Chart (Level 1 vs. Level 99 Attack)"),
    plotOutput("dumbbell_plot", height = "320px")
    ),
  
  p("I created a data table to turn visual patterns from the earlier scatterplot into specific Digimon that can be picked to
    to view attack growth and other hidden stats like attribute/type and elements that may affect how users build digimon teams.
    The whole goal is for users to find the digimon that they want at any specific stage, since depending on how far you are into
    the game. The highest stage of digimon is improved."
    ),
  br(),
  strong("Which specific Digimon should I actually build?"),
  card(
    full_screen = TRUE,
    card_header("Digimon Target Finder (Sort and Search)"),
    DTOutput("digimon_table")
  )
)

# Define server logic ----
server <- function(input, output) {
  point_colors <- c(
    "ATK lvl 1" = "pink",
    "ATK lvl 50" = "darkblue",
    "ATK lvl 99" = "lightblue"
  )
  
  output$selected_stage_label <- renderText({
    paste0("Showing: ", stage_levels[input$min_stage], " and above")
  })
  
  # Shared reactive dataset filtered by the stage slider
  filtered_digimon <- reactive({
    digimon |>
      filter(as.numeric(Stage) >= input$min_stage)
  })
  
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
  output$Scatterplot <- renderPlot({
    # Calculate the average attack for the currently filtered data
    avg_atk <- mean(filtered_digimon()[[input$attack_level]], na.rm = TRUE)
    
    ggplot(filtered_digimon(), aes(x = Stage, y = .data[[input$attack_level]])) +
      geom_point(color = point_colors[input$attack_level], alpha = 0.7, size = 2.5) +
      # Add the benchmark line
      geom_hline(
        yintercept = avg_atk, 
        linetype = "dashed", 
        color = "red", 
        linewidth = 0.8
      ) +
      # Label the line on the right side of the plot
      annotate(
        "text",
        x = Inf, y = avg_atk,
        label = paste("Avg:", round(avg_atk, 1)),
        hjust = 1.1, vjust = -0.5,
        color = "red",
        fontface = "bold"
      ) +
      labs(
        title = paste("Relationship between Stage and", input$attack_level),
        x = "Stage",
        y = "Attack",
        caption = "Source: Digimon Database by LianeBrisebois"
      ) +
      theme_minimal()
  })
  
  # New Dumbbell Chart output
  output$dumbbell_plot <- renderPlot({
    top_df <- filtered_digimon() |>
      slice_max(order_by = `ATK lvl 99`, n = input$top_n, with_ties = FALSE) |>
      # Reorder Digimon factor so the highest Level 99 ATK appears at the top
      mutate(Digimon = fct_reorder(Digimon, `ATK lvl 99`)) |>
      # Pivot longer so ggplot generates a clean legend for Level 1 vs Level 99
      pivot_longer(
        cols = c(`ATK lvl 1`, `ATK lvl 99`),
        names_to = "Level",
        values_to = "Attack"
      )
    
    # Create a wide version specifically for the horizontal connecting lines
    segment_df <- filtered_digimon() |>
      slice_max(order_by = `ATK lvl 99`, n = input$top_n, with_ties = FALSE) |>
      mutate(Digimon = fct_reorder(Digimon, `ATK lvl 99`))
    
    ggplot() +
      # Horizontal line connecting Level 1 ATK to Level 99 ATK
      geom_segment(
        data = segment_df,
        aes(
          x = `ATK lvl 1`,
          xend = `ATK lvl 99`,
          y = Digimon,
          yend = Digimon
        ),
        color = "gray",
        linewidth = 1.5
      ) +
      # Starting and ending dots
      geom_point(
        data = top_df,
        aes(x = Attack, y = Digimon, color = Level),
        size = 3.8
      ) +
      scale_color_manual(
        values = c("ATK lvl 1" = "orange", "ATK lvl 99" = "blue"),
        labels = c("ATK lvl 1" = "Level 1 Attack", "ATK lvl 99" = "Level 99 Attack")
      ) +
      labs(
        title = paste0("Top ", input$top_n, " Digimon Attack Growth (", stage_levels[input$min_stage], "+)"),
        subtitle = "Horizontal span represents total Attack gained from Level 1 to Level 99",
        x = "Attack Stat",
        y = NULL,
        color = "Training Level",
        caption = "Source: Digimon Database by LianeBrisebois"
      ) +
      theme_minimal(base_size = 13) +
      theme(
        legend.position = "top",
        panel.grid.major.y = element_line(color = "white"),
        panel.grid.minor = element_blank()
      )
  })
  
  output$digimon_table <- renderDT({
    filtered_digimon() |> 
      select(Digimon, Stage, Type, Attribute, all_of(input$attack_level), ATK_Growth) |> 
      arrange(desc(.data[[input$attack_level]])) |> 
      datatable(
        options = list(pageLength = 8, searchHighlight = TRUE),
        rownames = FALSE
      )
  })
}

# Run the app ----
shinyApp(ui = ui, server = server)