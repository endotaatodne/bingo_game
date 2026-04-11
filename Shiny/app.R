max_num <- 75


# Define UI
ui <- fluidPage(
  useShinyjs(), # Initialize shinyjs
  titlePanel(
    tags$div(
      "BINGO!!",
      style = "text-align: center; font-size: 36px; font-weight: bold; color: #2a302e;"
    )
  ),
  tags$head(
    tags$style(HTML(
      "
      body {
        background-size: 500px 500px;;
        background-repeat: no-repeat;
        background-position: 100% 0%;
        background-color: #e8ede9;;
      }
      .footer{
            position: fixed;
      bottom: 50;
      left: 50;
      width: 100%;
    }
      #main_panel {
    background-color: white; /* Solid white background */
    padding: 20px;
    border: 2px solid #ccc; /* Light grey border */
    border-radius: 10px;
      }
      .logo {
        display: block;
        margin-left: auto;
        margin-right: auto;
        width: 50%;
      }
      h3 {
        color: #787d79;
      }
    "
    ))
  ),
  sidebarLayout(
    sidebarPanel(
      actionButton("generate", "Pick a number!"), # Button to generate number
      actionButton("reset", "Reset"), # Button to reset the game
      h3("Picked numbers:"),
      tableOutput("generated") # Display the list of generated numbers
    ),
    mainPanel(
      h3("Last Number:"),
      uiOutput("last_number"), # Use uiOutput for styling
      h3("Remaining numbers:"),
      tableOutput("remaining") # Display the remaining numbers
    )
  ),

  # Add the audio element (hidden by default)
  tags$audio(
    id = "rolling_sound",
    src = "drum_roll.mp3",
    type = "audio/mpeg",
    preload = "auto",
    controls = NA
  )
)

# Define server logic
server <- function(input, output, session) {
  # Initialize reactiveValues to track numbers
  numbers <- reactiveValues(
    pool = 1:max_num, # Remaining numbers to choose from
    generated = numeric(), # List of generated numbers
    current_display = NULL, # For animation and final display
    animating = FALSE, # Flag to indicate if animation is running
    delay_started = FALSE, # Flag for delay start
    delay_over = FALSE # Flag for delay completion
  )

  # Observe button clicks to start the animation and delay
  observeEvent(input$generate, {
    if (length(numbers$pool) > 0 && !numbers$animating) {
      # Play the rolling sound
      shinyjs::runjs(
        "var sound = document.getElementById('rolling_sound'); sound.currentTime = 0; sound.play();"
      )

      numbers$animating <- TRUE
      numbers$delay_started <- FALSE
      numbers$delay_over <- FALSE
      numbers$animation_start_time <- Sys.time()
    } else if (length(numbers$pool) == 0) {
      showNotification("No more numbers left!", type = "warning")
    }
  })

  # Reset the game
  observeEvent(input$reset, {
    numbers$pool <- 1:max_num
    numbers$generated <- numeric()
    numbers$current_display <- NULL
    numbers$animating <- FALSE
    numbers$delay_started <- FALSE
    numbers$delay_over <- FALSE
  })

  # Reactive timer for animation and delay
  animation_timer <- reactiveTimer(100) # Updates every 100 ms

  observe({
    req(numbers$animating)

    # Trigger the timer
    animation_timer()

    # Calculate elapsed time
    elapsed_time <- as.numeric(difftime(
      Sys.time(),
      numbers$animation_start_time,
      units = "secs"
    ))

    if (elapsed_time < 2) {
      # Animation duration (2 seconds)
      # Show random numbers during animation
      numbers$current_display <- sample(numbers$pool, 1)
    } else if (elapsed_time >= 2 && !numbers$delay_started) {
      # Start delay
      numbers$delay_start_time <- Sys.time()
      numbers$delay_started <- TRUE
    } else if (numbers$delay_started && !numbers$delay_over) {
      # Check if delay is over
      delay_elapsed <- as.numeric(difftime(
        Sys.time(),
        numbers$delay_start_time,
        units = "secs"
      ))
      if (delay_elapsed >= 1.23) {
        # Delay duration (5 seconds)
        numbers$delay_over <- TRUE
      }
    }

    if (numbers$delay_over && numbers$animating) {
      # Choose the final number and update state
      selected <- sample(numbers$pool, 1)
      numbers$current_display <- selected
      numbers$generated <- c(numbers$generated, selected)
      numbers$pool <- setdiff(numbers$pool, selected)
      numbers$animating <- FALSE # Stop the animation
    }
  })

  # Display the last animated or final number - change number size here
  output$last_number <- renderUI({
    if (is.null(numbers$current_display)) {
      "None"
    } else if (numbers$animating) {
      # During animation or delay, display normally
      tags$span(style = "font-size: 200px;", numbers$current_display)
    } else {
      # Animation is over, final number selected, make it bold
      tags$strong(style = "font-size: 400px;", numbers$current_display)
    }
  })

  # Display all generated numbers
  output$generated <- renderTable(
    {
      if (length(numbers$generated) == 0) {
        data.frame(Numbers = "None")
      } else {
        # Create a data frame to display numbers in rows
        data.frame(Numbers = format(numbers$generated, nsmall = 0))
      }
    },
    bordered = TRUE,
    align = "c", # Center align the numbers
    striped = TRUE # Add striped styling for alternate rows
  )

  # Display the remaining numbers in a table
  output$remaining <- renderTable(
    {
      if (length(numbers$pool) == 0) {
        data.frame("No numbers remaining")
      } else {
        num_cols <- 5 # Adjust the number of columns as desired
        nums <- sort(numbers$pool)
        num_rows <- ceiling(length(nums) / num_cols)
        pool_matrix <- matrix(NA, nrow = num_rows, ncol = num_cols)
        pool_matrix[1:length(nums)] <- nums
        pool_df <- as.data.frame(pool_matrix)
        pool_df <- pool_df[, colSums(is.na(pool_df)) < nrow(pool_df)]
        colnames(pool_df) <- NULL
        pool_df
      }
    },
    sanitize.text.function = function(x) x
  )
}

#start the app
shinyApp(ui = ui, server = server)
