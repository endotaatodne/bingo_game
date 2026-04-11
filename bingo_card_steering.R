# install pacman if necessary

if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

# load pacman package
library(pacman)

# load packages required
p_load(here, tidyverse, knitr, kableExtra, janitor)

# set seed if needed
set.seed(123)

# generate the bingo cards
source(here("R", "bingo.R"))

# render the bingo cards
rmarkdown::render(here("RMD", "bingo.Rmd"))

# Open the PDF in the default web browser
browseURL(here("rmd", "bingo.html"))
