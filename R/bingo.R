# define function to generate bingo cards
generate_bingo_card <- function() {
  random_n <- numbers <- sample(1:99, 24, replace = FALSE) # 24 slots (excluding FREE)
  bingo <- tibble(
    B = random_n[1:5],
    I = random_n[6:10],
    N = c(random_n[11:12], "FREE", random_n[13:14]),
    G = random_n[15:19],
    O = random_n[20:24]
  )
}


# generate 70 bingo cards
bingo_cards <- replicate(75, generate_bingo_card(), simplify = FALSE)

formatted_cards <- map(
  bingo_cards,
  ~ .x %>%
    knitr::kable(align = "ccccc") %>%
    kable_styling(
      full_width = FALSE,
      font_size = 18
    ) %>%
    column_spec(3, bold = TRUE, background = "lightblue") %>% # Highlight "N" column
    add_header_above(c("Bingo Sheet" = 5)) %>% # Add a title spanning all columns
    row_spec(3, bold = TRUE, background = "lightgreen") # Highlight the row with "FREE"
)
