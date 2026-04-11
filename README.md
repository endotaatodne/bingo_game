# Bingo Game

A complete bingo toolkit built with Python and R, consisting of three components: a drum roll sound effect generator, a printable bingo card generator, and an interactive bingo game via R Shiny.

---

## Repository Structure

```
bingo_game/
├── Python/
│   └── generate_mp3.py          # Drum roll sound effect generator
├── R/
│   └── bingo.R                  # Bingo card generation logic
├── RMD/
│   └── bingo.Rmd                # R Markdown template for card rendering
├── Shiny/
│   ├── app.R                    # R Shiny bingo game app
│   └── www/
│       └── drum_roll.mp3        # Pre-generated drum roll (output of generate_mp3.py)
├── bingo_card_steering.R        # Entry point: generate & render bingo cards
├── bingo_game_steering.R        # Entry point: launch the Shiny game
└── LICENSE
```

---

## Components

### 1. Drum Roll Generator (`Python/generate_drumroll.py`)

Synthesises a realistic drum roll and cymbal crash from scratch and exports it as an MP3 file.

**What it does:**
- Builds a snare drum roll with 50 accelerating hits using shaped noise and sine wave body tones
- Adds a cymbal crash with FFT-shaped noise, metallic resonances, and shimmer modulation
- Applies room echo, fade out, and soft-clipping for a polished result
- Exports the result directly to `Shiny/www/drum_roll.mp3` (ready for use by the Shiny app)

**Dependencies:**
- Python 3
- `numpy`
- `ffmpeg` (must be installed and available on your system `PATH`)

**Usage:**

```bash
# From the repo root
python Python/generate_mp3.py
```

> **Note:** The output file `Shiny/www/drum_roll.mp3` is already included in the repository, so this step is only needed if you want to regenerate it (e.g. after modifying the script).

---

### 2. Bingo Card Generator (`bingo_card_steering.R`)

Generates 75 unique bingo cards and renders them to a styled HTML document.

**What it does:**
- Optionally sets a random seed for reproducible card generation (seed is **on** by default — see `bingo_card_steering.R`)
- Calls `R/bingo.R` to generate 75 randomised 5×5 bingo cards (numbers 1–99, with a FREE square in the centre)
- Renders the cards to `RMD/bingo.html` via R Markdown with styled tables (bold FREE cell, highlighted N column)
- Opens the resulting HTML file in your default browser

**Dependencies (R packages):**
- `pacman` (auto-installs if missing)
- `here`, `tidyverse`, `knitr`, `kableExtra`, `janitor`, `rmarkdown`

**Usage:**

Open and run `bingo_card_steering.R` in RStudio, or from an R console:

```r
source("bingo_card_steering.R")
```

**Seed control:**

To generate reproducible cards, ensure this line in `bingo_card_steering.R` is active:

```r
set.seed(123)   # ON  — reproducible cards
```

To generate different cards each run, comment it out:

```r
# set.seed(123) # OFF — random cards each time
```

---

### 3. Bingo Game — R Shiny App (`bingo_game_steering.R`)

An interactive in-browser bingo number caller.

**What it does:**
- Presents a Shiny web UI with a "Pick a number!" button
- On each pick, plays the drum roll sound effect, then animates through random numbers before landing on the chosen one
- Tracks all called numbers, displays the current number (large on screen), and shows remaining numbers in a grid
- Supports full game reset

**Dependencies (R packages):**
- `pacman` (auto-installs if missing)
- `here`, `shiny`, `shinyjs`

**Usage:**

Open and run `bingo_game_steering.R` in RStudio, or from an R console:

```r
source("bingo_game_steering.R")
```

This will launch the Shiny app in your browser automatically.

---

## License

See [LICENSE](LICENSE).