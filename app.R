#
# SDS 313 Project 2: Fourth-Down Aggressiveness in the NFL
#

library(shiny)
library(bslib)
library(tidyverse)
library(lubridate)

fourth_down_plays = read_csv("fourth_down_plays.csv")
# data manipulation

# New variables: minutes left in the game, and the fourth-down decision
fourth_down_plays = mutate(fourth_down_plays, minutes_left = game_seconds_remaining/60, decision = case_when(play_type %in% c("run", "pass") ~ "Go for it", play_type == "punt" ~ "Punt", play_type == "field_goal" ~ "Field goal"))
# Turn decision and quarter into factors so R treats them as categories
fourth_down_plays = mutate(fourth_down_plays, decision = factor(decision, levels = c("Go for it", "Field goal", "Punt")), qtr = factor(qtr))

# Parse the game date and extract the month number, then label the months in NFL-season order (September to February) instead of January to December
fourth_down_plays = mutate(fourth_down_plays, game_date = ymd(game_date), month = month(game_date))
fourth_down_plays = mutate(fourth_down_plays, month = factor(month, levels = c(9, 10, 11, 12, 1, 2), labels = c("Sep", "Oct", "Nov", "Dec", "Jan", "Feb")))

# Keep only the variables the user can explore, and give them readable names
analysis_data = select(fourth_down_plays, decision, ydstogo, yardline_100, score_differential, minutes_left, season, month)
analysis_data = rename(analysis_data, "Fourth-Down Decision" = decision, "Yards to Go" = ydstogo, "Field Position" = yardline_100, "Score Differential" = score_differential, "Minutes Left" = minutes_left, "Season" = season, "Month" = month)


# Define user interface
ui <- fluidPage(
  
  # App theme (changes the fonts, colors, and sidebar style)
  theme = bs_theme(bootswatch = "flatly"),
  
  # App title
  titlePanel('Fourth-Down Aggressiveness in the NFL'),
  
  # Introduction and instructions
  p("This app lets you explore every fourth-down play in the NFL from the 2015 through 2025 seasons (43,372 plays). On fourth down, a team must choose to go for it, kick a field goal, or punt. Data sources:", a("nflfastR project", href = "https://www.nflfastr.com/"), "and", a("nflverse data repository", href = "https://github.com/nflverse/nflverse-data/releases/tag/pbp")),
  p(strong("How to use this app: "), "Choose a variable in the first dropdown to see its distribution. To compare that variable across groups, choose a category in the second dropdown. The graph and descriptive statistics in the main panel update automatically. You can also filter the data by season and field position, and change the graph color."),
  hr(),
  
  # Sidebar and main panels
  sidebarLayout(
    sidebarPanel(
      
      # Picture with citation
      tags$img(src = "https://commons.wikimedia.org/wiki/Special:FilePath/Lions_offense_huddle_%2850610372068%29.jpg?width=600", width = "100%"),
      p(em("The Detroit Lions offense in a huddle, November 15, 2020. Photo by All-Pro Reels. Source:"), a("Wikimedia Commons", href = "https://commons.wikimedia.org/wiki/File:Lions_offense_huddle_%2850610372068%29.jpg"), em("License:"), a("CC BY-SA 2.0", href = "https://creativecommons.org/licenses/by-sa/2.0")),
      hr(),
      
      # Variable 1 (numeric)
      selectInput("var1", label = h4("Choose a variable:"),
                  choices = c("Yards to Go", "Field Position", "Score Differential", "Minutes Left", "Season"),
                  selected = "Yards to Go"),
      helpText("Field Position is the distance in yards from the opponent's end zone. Score Differential is the offense's score minus the defense's score."),
      hr(),
      
      # Variable 2 (categorical)
      selectInput("var2", label = h4("Compare by:"),
                  choices = c("None", "Fourth-Down Decision", "Month"),
                  selected = "None"),
      helpText("Leave this as None to see one variable on its own (histogram). Choose a category to compare the first variable across groups (boxplots)."),
      hr(),
      
      # Season filter
      sliderInput("seasons", label = h4("Seasons to include:"), min = 2015, max = 2025, value = c(2015, 2025), step = 1, sep = ""),
      helpText("Drag the ends of the slider to only include plays from certain seasons. For example, compare 2015-2017 to 2023-2025."),
      hr(),
      
      # Checkbox filter
      checkboxInput("opp_half", label = "Only include plays in the opponent's half of the field", value = FALSE),
      helpText("Check this box to only include fourth downs within 50 yards of the opponent's end zone, where teams are most likely to go for it."),
      hr(),
      
      # Color choice
      radioButtons("color", label = h4("Graph color:"),
                   choices = list("Blue" = "steelblue", "Red" = "firebrick", "Green" = "seagreen", "Pink" = "palevioletred"),
                   selected = "steelblue"),
      helpText("Choose the main color of the graph.")
    ),
    
    #Main panel
    mainPanel(
      h3("Graph"),
      textOutput("graph_text"),
      br(),
      plotOutput("plot"),
      hr(),
      h3("Descriptive Statistics"),
      textOutput("stats_text"),
      br(),
      tableOutput("stats")
    )
    
  )
)

# Define server function
server <- function(input, output) {
  
  # Filter the data based on the season slider and the checkbox
  filtered_data = reactive({
    data = filter(analysis_data, Season >= input$seasons[1], Season <= input$seasons[2])
    if (input$opp_half) {
      data = filter(data, `Field Position` <= 50)
    }
    data
  })
  
  # Data for the graph and table: x is the chosen variable, Category is the comparison variable
  plot_data = reactive({
    data = filtered_data()
    if (input$var2 == "None") {
      data.frame(x = data[[input$var1]])
    } else {
      data.frame(x = data[[input$var1]], Category = data[[input$var2]])
    }
  })
  
  # Description of the graph (format() adds a comma to the number of plays, like 43,372)
  output$graph_text = renderText({
    plays = format(nrow(plot_data()), big.mark = ",")
    if (input$var2 == "None") {
      paste0("This histogram shows the distribution of ", input$var1, " for ", plays, " fourth-down plays.")
    } else {
      paste0("These boxplots compare ", input$var1, " for each category of ", input$var2, " across ", plays, " fourth-down plays.")
    }
  })
  
  # Graph
  output$plot = renderPlot({
    data = plot_data()
    years = paste0("(", input$seasons[1], "-", input$seasons[2], " Seasons)")
    
    # Pick a sensible bar width for each variable's histogram
    if (input$var1 == "Yards to Go") {
      bw = 1
    } else if (input$var1 == "Season") {
      bw = 1
    } else if (input$var1 == "Score Differential") {
      bw = 3
    } else {
      bw = 5
    }
    
    if (input$var2 == "None") {
      ggplot(data) + geom_histogram(aes(x = x), binwidth = bw, fill = input$color, col = "white") + labs(title = paste("Distribution of", input$var1, years), x = input$var1, y = "Number of Plays")
    } else {
      ggplot(data) + geom_boxplot(aes(x = Category, y = x), fill = input$color, alpha = 0.8) + labs(title = paste(input$var1, "by", input$var2, years), x = input$var2, y = input$var1)
    }
  })
  
  # Description of the statistics
  output$stats_text = renderText({
    if (input$var2 == "None") {
      paste0("The center (mean and median), spread (standard deviation and IQR), and range (minimum and maximum) of ", input$var1, ".")
    } else {
      paste0("The mean, median, and standard deviation of ", input$var1, " for each category of ", input$var2, ", along with the number of plays in each category.")
    }
  })
  
  # Statistics table
  output$stats = renderTable({
    data = plot_data()
    if (input$var2 == "None") {
      data.frame(Statistic = c("Mean", "Median", "Standard Deviation", "IQR", "Minimum", "Maximum"),
                 Value = round(c(mean(data$x), median(data$x), sd(data$x), IQR(data$x), min(data$x), max(data$x)), 2))
    } else {
      stats = group_by(data, Category)
      summarize(stats, Mean = mean(x), Median = median(x), SD = sd(x), Plays = n())
    }
  })
  
}

# Run the app
shinyApp(ui = ui, server = server)
