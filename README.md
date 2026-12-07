# Fourth-Down Aggressiveness in the NFL

**Live app:** https://ashwinsubramaniam30.shinyapps.io/fourthdown/


<img width="1470" height="714" alt="Screenshot 2026-12-06 at 7 30 07 PM" src="https://github.com/user-attachments/assets/1e417e02-6c8a-47ad-84f6-0753602b5d67" />


An interactive R Shiny app for exploring every NFL fourth-down play from the 2015 through 2025 seasons (43,372 plays). On fourth down, a team has three choices: go for it, kick a field goal, or punt. This app lets you see how those situations and decisions have changed over time and across game situations.

## Key findings

From the accompanying report, which analyzes the same data:

- **Teams are far more aggressive than they used to be.** The go-for-it rate stayed near 12.5% from 2015 to 2017, rose sharply from 2018 to 2021, and reached 23.3% in 2025, nearly twice the 2015 rate.
- **Distance matters most.** Teams went for it on about 61% of fourth-and-1 plays, but only about 14% of fourth-and-5 plays.
- **Field position has two peaks.** Teams went for it on about 85% of fourth downs at the opponent's 1-yard line and about 34% in "no man's land" (the opponent's 33- to 45-yard lines), where a field goal is long and a punt gains little.
- **Trailing teams take risks late.** In the final five minutes of regulation, trailing teams went for it about 72% of the time, compared with about 13% for leading teams.

Overall, teams punted on about 58% of fourth downs, kicked field goals on about 25%, and went for it on about 17%.

## Features

- **Explore one variable:** choose a variable (such as yards to go, field position, or score differential) to see its distribution as a histogram, with descriptive statistics.
- **Compare across groups:** choose a category to compare that variable across groups with side-by-side boxplots.
- **Filter by season:** use the slider to include only certain seasons, for example to compare 2015–2017 with 2023–2025.
- **Focus on scoring range:** limit the data to plays in the opponent's half of the field, where teams are most likely to go for it.
- **Customize the graph color.**

## Variable definitions

| Variable | Meaning |
|---|---|
| Yards to Go | Yards needed for a first down |
| Field Position | Distance in yards from the opponent's end zone |
| Score Differential | Offense's score minus the defense's score |

## Data

Play-by-play data comes from the [nflfastR project](https://www.nflfastr.com/) and the [nflverse data repository](https://github.com/nflverse/nflverse-data/releases/tag/pbp), downloaded with `nflreadr::load_pbp()`. The data was filtered to fourth-down plays from the 2015–2025 seasons, removing quarterback kneel-downs and plays wiped out by penalties, since neither reflects a real decision. Runs and passes count as "Go for it." The filtered data is saved as `fourth_down_plays.csv`, so the app and report give the same results even if nflverse later updates its data.

## Repository contents

| File | Description |
|---|---|
| `app.R` | The Shiny app |
| `fourth_down_plays.csv` | Filtered fourth-down play data used by the app and report |
| `Project1.Rmd` | Full written report with univariate and multivariate analyses |

## Built with

- R
- Shiny
- tidyverse (dplyr, ggplot2, readr)
- lubridate
- nflreadr (data download)

## Credits

- Data: nflfastR and nflverse
- Photo: The Detroit Lions offense in a huddle, November 15, 2020, by All-Pro Reels, via [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Lions_offense_huddle_%2850610372068%29.jpg), licensed under [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0)

## Author

Ashwin Subramaniam, Data Science and Statistics, University of Texas at Austin
