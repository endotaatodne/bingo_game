# install pacman if necessary

if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

# load pacman package
library(pacman)

# load packages required
p_load(here, shiny, shinyjs)

# define and start the app
shiny::runApp("Shiny")
