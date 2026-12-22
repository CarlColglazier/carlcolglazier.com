---
title: Predicting the 2025 NCAA Division I Women's Basketball Tournament with a Multilevel Model
description: Using offensive and defensive ratings to simulate the odds of cutting down the nets
date: 2025-03-20
bibliography: bibliography.bib
tags: [sports, brms]
format:
  html:
    code-fold: true
    html-table-processing: none
execute:
  warning: false
  error: false
  echo: false
---

::: {.cell}

:::



Efficiency models have had great success in predicting the outcomes of basketball games. The idea is simple: break everything down to possessions. Good teams score points on their possessions, while limiting opponents from scoring on their possessions. This basic principle underpins offensive and defensive ratings.

Just the raw numbers do not tell the whole story. The [top scoring offense](https://stats.ncaa.org/rankings/national_ranking?academic_year=2025.0&division=1.0&ranking_period=151.0&sport_code=WBB&stat_seq=111.0) in 2025 was Murray State, the MVC champions ranked [185th in strength of schedule](https://www.warrennolan.com/basketballw/2025/sos-rpi) and whom the selection committee placed as an 11 seed; the [top scoring defense](https://stats.ncaa.org/rankings/national_ranking?academic_year=2025.0&division=1.0&ranking_period=151.0&sport_code=WBB&stat_seq=112.0) in 2025 was 16 seed UNCG, ranked 244th in strength of schedule. It's not just the totals: it's also who you play against. A predictive model will need to be able to account for this.

## Offensive and Defensive Rating Models

Everything goes back to possessions. For simplicity, I use a possession loss model, which @kubatko2007starting define as[^oliver]

[^oliver]: @oliver2004basketball and his work popularized a number of statistical approaches to analyzing basketball

$$
\begin{align}
    POSS_t &= FGA_t \\
    &\quad + 0.475 \times FTA_t \\
    &\quad - OREB_t \\
    &\quad + TO_t
\end{align}
$$

where for team $t$

- $FGA_t$ is field goal attempts
- $FTA_t$ is free throw attempts
- $OREB_t$ is offensive rebounds
- $TO_t$ is turnovers

We can assume that each team gets roughly the same number of possessions per game.

I model the rating for each team as a combination of their offensive strength and their opponent's defensive strength:

$$Eff_{i,j} = \beta_0 + \beta_{\text{home\_off}} \times \text{home} + \text{team}_{i} + \text{opponent}_{j} + \epsilon_{i,j}$$

where $\text{team}_{i}$ and $\text{opponent}_{j}$ are random effects for each team and opponent, respectively.

For the data, I will use the excellent [`{wehoop}`](https://wehoop.sportsdataverse.org/) package [@hutchinson_gilani_2021_wehoop].



::: {.cell}

:::

::: {.cell}

:::

::: {.cell}

```{.r .cell-code}
eff_form <- bf(
  efficiency | weights(weight) ~ 1 + home_off + (1|team_id) + (1|opponent_team_id),
  center = TRUE
)

prior <- c(
  prior(normal(1.0, 0.15), class = "Intercept"),
  prior(normal(0.1, 0.05), class = "b", coef = "home_off"),
  prior(cauchy(0, 2), class = "sd", group = "team_id"),
  prior(cauchy(0, 2), class = "sd", group = "opponent_team_id"),
  prior(cauchy(0, 1.5), class = "sigma")
)

bmodel <- brm(
  formula = eff_form,
  data = (team_game_data |> mutate(home_off = ifelse(home == 1, 1, 0))),
  chains = 5,
  iter = 4000,
  warmup = 2000,
  cores = 5,
  file =  here::here("notes/2025-wbb/data/eff_model2"),
  prior = prior
)
```
:::



## Results



::: {.cell}
::: {.cell-output-display}
![Offensive and defensive ratings for top teams in the NCAA women's basketball tournament. Teams near the top right of the graph have the best overall ratings.](index_files/figure-html/fig-ratings-1.png){#fig-ratings width=576}
:::
:::




The raw offense and defense scores can be thought of as answering the question: on a given possession, how many more points does this team score on offense and limit on defense against an average team?



::: {.cell}

:::



Because this is a Bayesian model, the posterior represents thousands of probable ways the relative strengths of the teams can explain the observed outcomes (scores from the games).



::: {#tbl-offense-draws .cell .column-margin tbl-cap='Small sample of draws from the posterior for two teams.'}

:::

::: {.cell .caption-top .fig-cap-location-top}
::: {.cell-output-display}
![Histogram of draws from the posterior for two teams' relative offensive ratings.](index_files/figure-html/fig-relative-offense-1.png){#fig-relative-offense width=384}
:::
:::



There are a few ways we could consider what team is the "best" from this model:

- What is the team's average (mean and median) rank across the posterior draws?

- What percentage of games would we expect each team to win against an average team?




::: {#tbl-rankings .cell tbl-caption='Top teams in the country for the 2024--2025 season based on their expected number of wins against an average team.'}
::: {.cell-output-display}

```{=html}
<div id="hlfauwvbzl" style="padding-left:0px;padding-right:0px;padding-top:10px;padding-bottom:10px;overflow-x:auto;overflow-y:auto;width:auto;height:auto;">
<style>#hlfauwvbzl table {
  font-family: Lato, system-ui, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji';
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

#hlfauwvbzl thead, #hlfauwvbzl tbody, #hlfauwvbzl tfoot, #hlfauwvbzl tr, #hlfauwvbzl td, #hlfauwvbzl th {
  border-style: none;
}

#hlfauwvbzl p {
  margin: 0;
  padding: 0;
}

#hlfauwvbzl .gt_table {
  display: table;
  border-collapse: collapse;
  line-height: normal;
  margin-left: auto;
  margin-right: auto;
  color: #333333;
  font-size: 16px;
  font-weight: normal;
  font-style: normal;
  background-color: #FFFFFF;
  width: auto;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #A8A8A8;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #A8A8A8;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
}

#hlfauwvbzl .gt_caption {
  padding-top: 4px;
  padding-bottom: 4px;
}

#hlfauwvbzl .gt_title {
  color: #333333;
  font-size: 125%;
  font-weight: initial;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-color: #FFFFFF;
  border-bottom-width: 0;
}

#hlfauwvbzl .gt_subtitle {
  color: #333333;
  font-size: 85%;
  font-weight: initial;
  padding-top: 3px;
  padding-bottom: 5px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-color: #FFFFFF;
  border-top-width: 0;
}

#hlfauwvbzl .gt_heading {
  background-color: #FFFFFF;
  text-align: center;
  border-bottom-color: #FFFFFF;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#hlfauwvbzl .gt_bottom_border {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#hlfauwvbzl .gt_col_headings {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#hlfauwvbzl .gt_col_heading {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 6px;
  padding-left: 5px;
  padding-right: 5px;
  overflow-x: hidden;
}

#hlfauwvbzl .gt_column_spanner_outer {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  padding-top: 0;
  padding-bottom: 0;
  padding-left: 4px;
  padding-right: 4px;
}

#hlfauwvbzl .gt_column_spanner_outer:first-child {
  padding-left: 0;
}

#hlfauwvbzl .gt_column_spanner_outer:last-child {
  padding-right: 0;
}

#hlfauwvbzl .gt_column_spanner {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 5px;
  overflow-x: hidden;
  display: inline-block;
  width: 100%;
}

#hlfauwvbzl .gt_spanner_row {
  border-bottom-style: hidden;
}

#hlfauwvbzl .gt_group_heading {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  text-align: left;
}

#hlfauwvbzl .gt_empty_group_heading {
  padding: 0.5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: middle;
}

#hlfauwvbzl .gt_from_md > :first-child {
  margin-top: 0;
}

#hlfauwvbzl .gt_from_md > :last-child {
  margin-bottom: 0;
}

#hlfauwvbzl .gt_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  margin: 10px;
  border-top-style: solid;
  border-top-width: 1px;
  border-top-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  overflow-x: hidden;
}

#hlfauwvbzl .gt_stub {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
}

#hlfauwvbzl .gt_stub_row_group {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
  vertical-align: top;
}

#hlfauwvbzl .gt_row_group_first td {
  border-top-width: 2px;
}

#hlfauwvbzl .gt_row_group_first th {
  border-top-width: 2px;
}

#hlfauwvbzl .gt_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#hlfauwvbzl .gt_first_summary_row {
  border-top-style: solid;
  border-top-color: #D3D3D3;
}

#hlfauwvbzl .gt_first_summary_row.thick {
  border-top-width: 2px;
}

#hlfauwvbzl .gt_last_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#hlfauwvbzl .gt_grand_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#hlfauwvbzl .gt_first_grand_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-style: double;
  border-top-width: 6px;
  border-top-color: #D3D3D3;
}

#hlfauwvbzl .gt_last_grand_summary_row_top {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: double;
  border-bottom-width: 6px;
  border-bottom-color: #D3D3D3;
}

#hlfauwvbzl .gt_striped {
  background-color: rgba(128, 128, 128, 0.05);
}

#hlfauwvbzl .gt_table_body {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#hlfauwvbzl .gt_footnotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#hlfauwvbzl .gt_footnote {
  margin: 0px;
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#hlfauwvbzl .gt_sourcenotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#hlfauwvbzl .gt_sourcenote {
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#hlfauwvbzl .gt_left {
  text-align: left;
}

#hlfauwvbzl .gt_center {
  text-align: center;
}

#hlfauwvbzl .gt_right {
  text-align: right;
  font-variant-numeric: tabular-nums;
}

#hlfauwvbzl .gt_font_normal {
  font-weight: normal;
}

#hlfauwvbzl .gt_font_bold {
  font-weight: bold;
}

#hlfauwvbzl .gt_font_italic {
  font-style: italic;
}

#hlfauwvbzl .gt_super {
  font-size: 65%;
}

#hlfauwvbzl .gt_footnote_marks {
  font-size: 75%;
  vertical-align: 0.4em;
  position: initial;
}

#hlfauwvbzl .gt_asterisk {
  font-size: 100%;
  vertical-align: 0;
}

#hlfauwvbzl .gt_indent_1 {
  text-indent: 5px;
}

#hlfauwvbzl .gt_indent_2 {
  text-indent: 10px;
}

#hlfauwvbzl .gt_indent_3 {
  text-indent: 15px;
}

#hlfauwvbzl .gt_indent_4 {
  text-indent: 20px;
}

#hlfauwvbzl .gt_indent_5 {
  text-indent: 25px;
}

#hlfauwvbzl .katex-display {
  display: inline-flex !important;
  margin-bottom: 0.75em !important;
}

#hlfauwvbzl div.Reactable > div.rt-table > div.rt-thead > div.rt-tr.rt-tr-group-header > div.rt-th-group:after {
  height: 0px !important;
}
</style>
<table class="gt_table" data-quarto-disable-processing="false" data-quarto-bootstrap="false">
  <thead>
    <tr class="gt_col_headings">
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id=""></th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Rank">Rank</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_left" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Team">Team</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Mean Rank">Mean Rank</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Median Rank">Median Rank</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Top Offense">Top Offense</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Top Defense">Top Defense</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Wins">Wins</th>
    </tr>
  </thead>
  <tbody class="gt_table_body">
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0C2340;"> </td>
<td headers="rank" class="gt_row gt_right">1</td>
<td headers="display_name" class="gt_row gt_left">UConn Huskies</td>
<td headers="mean_rank" class="gt_row gt_right">1.3</td>
<td headers="median_rank" class="gt_row gt_right">1</td>
<td headers="top_offense" class="gt_row gt_right">76.61%</td>
<td headers="top_defense" class="gt_row gt_right">25.10%</td>
<td headers="wins" class="gt_row gt_right">99.83%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #73000A;"> </td>
<td headers="rank" class="gt_row gt_right">2</td>
<td headers="display_name" class="gt_row gt_left">South Carolina Gamecocks</td>
<td headers="mean_rank" class="gt_row gt_right">2.2</td>
<td headers="median_rank" class="gt_row gt_right">2</td>
<td headers="top_offense" class="gt_row gt_right">15.07%</td>
<td headers="top_defense" class="gt_row gt_right">21.52%</td>
<td headers="wins" class="gt_row gt_right">99.52%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #C15D26;"> </td>
<td headers="rank" class="gt_row gt_right">3</td>
<td headers="display_name" class="gt_row gt_left">Texas Longhorns</td>
<td headers="mean_rank" class="gt_row gt_right">3.8</td>
<td headers="median_rank" class="gt_row gt_right">3</td>
<td headers="top_offense" class="gt_row gt_right">0.48%</td>
<td headers="top_defense" class="gt_row gt_right">22.28%</td>
<td headers="wins" class="gt_row gt_right">99.13%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0C2340;"> </td>
<td headers="rank" class="gt_row gt_right">4</td>
<td headers="display_name" class="gt_row gt_left">Notre Dame Fighting Irish</td>
<td headers="mean_rank" class="gt_row gt_right">5.2</td>
<td headers="median_rank" class="gt_row gt_right">5</td>
<td headers="top_offense" class="gt_row gt_right">0.28%</td>
<td headers="top_defense" class="gt_row gt_right">8.44%</td>
<td headers="wins" class="gt_row gt_right">98.70%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #2774AE;"> </td>
<td headers="rank" class="gt_row gt_right">5</td>
<td headers="display_name" class="gt_row gt_left">UCLA Bruins</td>
<td headers="mean_rank" class="gt_row gt_right">5.6</td>
<td headers="median_rank" class="gt_row gt_right">5</td>
<td headers="top_offense" class="gt_row gt_right">1.08%</td>
<td headers="top_defense" class="gt_row gt_right">1.61%</td>
<td headers="wins" class="gt_row gt_right">98.72%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #9E2237;"> </td>
<td headers="rank" class="gt_row gt_right">6</td>
<td headers="display_name" class="gt_row gt_left">USC Trojans</td>
<td headers="mean_rank" class="gt_row gt_right">7.3</td>
<td headers="median_rank" class="gt_row gt_right">7</td>
<td headers="top_offense" class="gt_row gt_right">0.10%</td>
<td headers="top_defense" class="gt_row gt_right">5.68%</td>
<td headers="wins" class="gt_row gt_right">98.02%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #013088;"> </td>
<td headers="rank" class="gt_row gt_right">7</td>
<td headers="display_name" class="gt_row gt_left">Duke Blue Devils</td>
<td headers="mean_rank" class="gt_row gt_right">7.9</td>
<td headers="median_rank" class="gt_row gt_right">7</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">11.92%</td>
<td headers="wins" class="gt_row gt_right">98.07%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #4D1979;"> </td>
<td headers="rank" class="gt_row gt_right">8</td>
<td headers="display_name" class="gt_row gt_left">TCU Horned Frogs</td>
<td headers="mean_rank" class="gt_row gt_right">9.1</td>
<td headers="median_rank" class="gt_row gt_right">8</td>
<td headers="top_offense" class="gt_row gt_right">5.67%</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">97.57%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #002855;"> </td>
<td headers="rank" class="gt_row gt_right">9</td>
<td headers="display_name" class="gt_row gt_left">West Virginia Mountaineers</td>
<td headers="mean_rank" class="gt_row gt_right">11.9</td>
<td headers="median_rank" class="gt_row gt_right">11</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">2.47%</td>
<td headers="wins" class="gt_row gt_right">96.77%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #3C0969;"> </td>
<td headers="rank" class="gt_row gt_right">10</td>
<td headers="display_name" class="gt_row gt_left">Kansas State Wildcats</td>
<td headers="mean_rank" class="gt_row gt_right">12.4</td>
<td headers="median_rank" class="gt_row gt_right">11</td>
<td headers="top_offense" class="gt_row gt_right">0.16%</td>
<td headers="top_defense" class="gt_row gt_right">0.01%</td>
<td headers="wins" class="gt_row gt_right">96.57%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #13294B;"> </td>
<td headers="rank" class="gt_row gt_right">11</td>
<td headers="display_name" class="gt_row gt_left">Ole Miss Rebels</td>
<td headers="mean_rank" class="gt_row gt_right">13.3</td>
<td headers="median_rank" class="gt_row gt_right">12</td>
<td headers="top_offense" class="gt_row gt_right">0.01%</td>
<td headers="top_defense" class="gt_row gt_right">0.12%</td>
<td headers="wins" class="gt_row gt_right">96.57%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #461D7C;"> </td>
<td headers="rank" class="gt_row gt_right">12</td>
<td headers="display_name" class="gt_row gt_left">LSU Tigers</td>
<td headers="mean_rank" class="gt_row gt_right">14.1</td>
<td headers="median_rank" class="gt_row gt_right">13</td>
<td headers="top_offense" class="gt_row gt_right">0.07%</td>
<td headers="top_defense" class="gt_row gt_right">0.01%</td>
<td headers="wins" class="gt_row gt_right">96.00%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #154734;"> </td>
<td headers="rank" class="gt_row gt_right">13</td>
<td headers="display_name" class="gt_row gt_left">Baylor Bears</td>
<td headers="mean_rank" class="gt_row gt_right">15.8</td>
<td headers="median_rank" class="gt_row gt_right">15</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">0.03%</td>
<td headers="wins" class="gt_row gt_right">95.87%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #FF8200;"> </td>
<td headers="rank" class="gt_row gt_right">14</td>
<td headers="display_name" class="gt_row gt_left">Tennessee Lady Volunteers</td>
<td headers="mean_rank" class="gt_row gt_right">16.1</td>
<td headers="median_rank" class="gt_row gt_right">15</td>
<td headers="top_offense" class="gt_row gt_right">0.07%</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">95.86%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #A32036;"> </td>
<td headers="rank" class="gt_row gt_right">15</td>
<td headers="display_name" class="gt_row gt_left">Oklahoma Sooners</td>
<td headers="mean_rank" class="gt_row gt_right">17.6</td>
<td headers="median_rank" class="gt_row gt_right">16</td>
<td headers="top_offense" class="gt_row gt_right">0.01%</td>
<td headers="top_defense" class="gt_row gt_right">0.02%</td>
<td headers="wins" class="gt_row gt_right">94.95%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #9E1632;"> </td>
<td headers="rank" class="gt_row gt_right">16</td>
<td headers="display_name" class="gt_row gt_left">Alabama Crimson Tide</td>
<td headers="mean_rank" class="gt_row gt_right">18.1</td>
<td headers="median_rank" class="gt_row gt_right">17</td>
<td headers="top_offense" class="gt_row gt_right">0.01%</td>
<td headers="top_defense" class="gt_row gt_right">0.01%</td>
<td headers="wins" class="gt_row gt_right">95.08%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #CC0000;"> </td>
<td headers="rank" class="gt_row gt_right">17</td>
<td headers="display_name" class="gt_row gt_left">NC State Wolfpack</td>
<td headers="mean_rank" class="gt_row gt_right">19.2</td>
<td headers="median_rank" class="gt_row gt_right">18</td>
<td headers="top_offense" class="gt_row gt_right">0.01%</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">94.78%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0033A0;"> </td>
<td headers="rank" class="gt_row gt_right">18</td>
<td headers="display_name" class="gt_row gt_left">Kentucky Wildcats</td>
<td headers="mean_rank" class="gt_row gt_right">20.6</td>
<td headers="median_rank" class="gt_row gt_right">19</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">0.02%</td>
<td headers="wins" class="gt_row gt_right">94.51%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #CE1141;"> </td>
<td headers="rank" class="gt_row gt_right">19</td>
<td headers="display_name" class="gt_row gt_left">Ohio State Buckeyes</td>
<td headers="mean_rank" class="gt_row gt_right">22.7</td>
<td headers="median_rank" class="gt_row gt_right">22</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">0.03%</td>
<td headers="wins" class="gt_row gt_right">93.78%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="rank" class="gt_row gt_right">20</td>
<td headers="display_name" class="gt_row gt_left">Iowa Hawkeyes</td>
<td headers="mean_rank" class="gt_row gt_right">23.0</td>
<td headers="median_rank" class="gt_row gt_right">22</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">0.01%</td>
<td headers="wins" class="gt_row gt_right">93.78%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="rank" class="gt_row gt_right">21</td>
<td headers="display_name" class="gt_row gt_left">Vanderbilt Commodores</td>
<td headers="mean_rank" class="gt_row gt_right">23.5</td>
<td headers="median_rank" class="gt_row gt_right">22</td>
<td headers="top_offense" class="gt_row gt_right">0.17%</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">93.76%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #7BAFD4;"> </td>
<td headers="rank" class="gt_row gt_right">22</td>
<td headers="display_name" class="gt_row gt_left">North Carolina Tar Heels</td>
<td headers="mean_rank" class="gt_row gt_right">24.4</td>
<td headers="median_rank" class="gt_row gt_right">23</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">0.12%</td>
<td headers="wins" class="gt_row gt_right">93.44%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #18453B;"> </td>
<td headers="rank" class="gt_row gt_right">23</td>
<td headers="display_name" class="gt_row gt_left">Michigan State Spartans</td>
<td headers="mean_rank" class="gt_row gt_right">24.4</td>
<td headers="median_rank" class="gt_row gt_right">23</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">92.73%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #00274C;"> </td>
<td headers="rank" class="gt_row gt_right">24</td>
<td headers="display_name" class="gt_row gt_left">Michigan Wolverines</td>
<td headers="mean_rank" class="gt_row gt_right">27.1</td>
<td headers="median_rank" class="gt_row gt_right">26</td>
<td headers="top_offense" class="gt_row gt_right">0.01%</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">92.51%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="rank" class="gt_row gt_right">25</td>
<td headers="display_name" class="gt_row gt_left">Oklahoma State Cowgirls</td>
<td headers="mean_rank" class="gt_row gt_right">27.8</td>
<td headers="median_rank" class="gt_row gt_right">27</td>
<td headers="top_offense" class="gt_row gt_right">—</td>
<td headers="top_defense" class="gt_row gt_right">—</td>
<td headers="wins" class="gt_row gt_right">91.88%</td></tr>
  </tbody>
  
  
</table>
</div>
```

:::
:::



## Simulating the Tournament



::: {.cell}

:::

::: {.cell}

:::

::: {.cell}

:::

::: {.cell}

:::

::: {.cell}

:::



::: {.panel-tabset .column-page-right}

### Regional 1



::: {.cell}
::: {.cell-output-display}

```{=html}
<div id="kycvcnubon" style="padding-left:0px;padding-right:0px;padding-top:10px;padding-bottom:10px;overflow-x:auto;overflow-y:auto;width:auto;height:auto;">
<style>#kycvcnubon table {
  font-family: Lato, system-ui, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji';
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

#kycvcnubon thead, #kycvcnubon tbody, #kycvcnubon tfoot, #kycvcnubon tr, #kycvcnubon td, #kycvcnubon th {
  border-style: none;
}

#kycvcnubon p {
  margin: 0;
  padding: 0;
}

#kycvcnubon .gt_table {
  display: table;
  border-collapse: collapse;
  line-height: normal;
  margin-left: auto;
  margin-right: auto;
  color: #333333;
  font-size: 16px;
  font-weight: normal;
  font-style: normal;
  background-color: #FFFFFF;
  width: auto;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #A8A8A8;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #A8A8A8;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
}

#kycvcnubon .gt_caption {
  padding-top: 4px;
  padding-bottom: 4px;
}

#kycvcnubon .gt_title {
  color: #333333;
  font-size: 125%;
  font-weight: initial;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-color: #FFFFFF;
  border-bottom-width: 0;
}

#kycvcnubon .gt_subtitle {
  color: #333333;
  font-size: 85%;
  font-weight: initial;
  padding-top: 3px;
  padding-bottom: 5px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-color: #FFFFFF;
  border-top-width: 0;
}

#kycvcnubon .gt_heading {
  background-color: #FFFFFF;
  text-align: center;
  border-bottom-color: #FFFFFF;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#kycvcnubon .gt_bottom_border {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#kycvcnubon .gt_col_headings {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#kycvcnubon .gt_col_heading {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 6px;
  padding-left: 5px;
  padding-right: 5px;
  overflow-x: hidden;
}

#kycvcnubon .gt_column_spanner_outer {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  padding-top: 0;
  padding-bottom: 0;
  padding-left: 4px;
  padding-right: 4px;
}

#kycvcnubon .gt_column_spanner_outer:first-child {
  padding-left: 0;
}

#kycvcnubon .gt_column_spanner_outer:last-child {
  padding-right: 0;
}

#kycvcnubon .gt_column_spanner {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 5px;
  overflow-x: hidden;
  display: inline-block;
  width: 100%;
}

#kycvcnubon .gt_spanner_row {
  border-bottom-style: hidden;
}

#kycvcnubon .gt_group_heading {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  text-align: left;
}

#kycvcnubon .gt_empty_group_heading {
  padding: 0.5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: middle;
}

#kycvcnubon .gt_from_md > :first-child {
  margin-top: 0;
}

#kycvcnubon .gt_from_md > :last-child {
  margin-bottom: 0;
}

#kycvcnubon .gt_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  margin: 10px;
  border-top-style: solid;
  border-top-width: 1px;
  border-top-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  overflow-x: hidden;
}

#kycvcnubon .gt_stub {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
}

#kycvcnubon .gt_stub_row_group {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
  vertical-align: top;
}

#kycvcnubon .gt_row_group_first td {
  border-top-width: 2px;
}

#kycvcnubon .gt_row_group_first th {
  border-top-width: 2px;
}

#kycvcnubon .gt_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#kycvcnubon .gt_first_summary_row {
  border-top-style: solid;
  border-top-color: #D3D3D3;
}

#kycvcnubon .gt_first_summary_row.thick {
  border-top-width: 2px;
}

#kycvcnubon .gt_last_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#kycvcnubon .gt_grand_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#kycvcnubon .gt_first_grand_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-style: double;
  border-top-width: 6px;
  border-top-color: #D3D3D3;
}

#kycvcnubon .gt_last_grand_summary_row_top {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: double;
  border-bottom-width: 6px;
  border-bottom-color: #D3D3D3;
}

#kycvcnubon .gt_striped {
  background-color: rgba(128, 128, 128, 0.05);
}

#kycvcnubon .gt_table_body {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#kycvcnubon .gt_footnotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#kycvcnubon .gt_footnote {
  margin: 0px;
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#kycvcnubon .gt_sourcenotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#kycvcnubon .gt_sourcenote {
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#kycvcnubon .gt_left {
  text-align: left;
}

#kycvcnubon .gt_center {
  text-align: center;
}

#kycvcnubon .gt_right {
  text-align: right;
  font-variant-numeric: tabular-nums;
}

#kycvcnubon .gt_font_normal {
  font-weight: normal;
}

#kycvcnubon .gt_font_bold {
  font-weight: bold;
}

#kycvcnubon .gt_font_italic {
  font-style: italic;
}

#kycvcnubon .gt_super {
  font-size: 65%;
}

#kycvcnubon .gt_footnote_marks {
  font-size: 75%;
  vertical-align: 0.4em;
  position: initial;
}

#kycvcnubon .gt_asterisk {
  font-size: 100%;
  vertical-align: 0;
}

#kycvcnubon .gt_indent_1 {
  text-indent: 5px;
}

#kycvcnubon .gt_indent_2 {
  text-indent: 10px;
}

#kycvcnubon .gt_indent_3 {
  text-indent: 15px;
}

#kycvcnubon .gt_indent_4 {
  text-indent: 20px;
}

#kycvcnubon .gt_indent_5 {
  text-indent: 25px;
}

#kycvcnubon .katex-display {
  display: inline-flex !important;
  margin-bottom: 0.75em !important;
}

#kycvcnubon div.Reactable > div.rt-table > div.rt-thead > div.rt-tr.rt-tr-group-header > div.rt-th-group:after {
  height: 0px !important;
}
</style>
<table class="gt_table" data-quarto-disable-processing="false" data-quarto-bootstrap="false">
  <thead>
    <tr class="gt_col_headings">
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id=""></th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Seed">Seed</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_left" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Team">Team</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="R32">R32</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="S16">S16</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="E8">E8</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="F4">F4</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Final">Final</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Champs">Champs</th>
    </tr>
  </thead>
  <tbody class="gt_table_body">
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #2774AE;"> </td>
<td headers="seed" class="gt_row gt_right">1</td>
<td headers="display_name" class="gt_row gt_left">UCLA Bruins</td>
<td headers="round_1" class="gt_row gt_right">99.45%</td>
<td headers="round_2" class="gt_row gt_right">84.83%</td>
<td headers="round_3" class="gt_row gt_right">57.80%</td>
<td headers="round_4" class="gt_row gt_right">40.92%</td>
<td headers="round_5" class="gt_row gt_right">15.43%</td>
<td headers="round_6" class="gt_row gt_right">7.15%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #004B97;"> </td>
<td headers="seed" class="gt_row gt_right">16</td>
<td headers="display_name" class="gt_row gt_left">Southern Jaguars</td>
<td headers="round_1" class="gt_row gt_right">0.55%</td>
<td headers="round_2" class="gt_row gt_right">0.06%</td>
<td headers="round_3" class="gt_row gt_right">—</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #9E0712;"> </td>
<td headers="seed" class="gt_row gt_right">8</td>
<td headers="display_name" class="gt_row gt_left">Richmond Spiders</td>
<td headers="round_1" class="gt_row gt_right">52.90%</td>
<td headers="round_2" class="gt_row gt_right">8.21%</td>
<td headers="round_3" class="gt_row gt_right">3.28%</td>
<td headers="round_4" class="gt_row gt_right">1.41%</td>
<td headers="round_5" class="gt_row gt_right">0.31%</td>
<td headers="round_6" class="gt_row gt_right">0.08%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #003057;"> </td>
<td headers="seed" class="gt_row gt_right">9</td>
<td headers="display_name" class="gt_row gt_left">Georgia Tech Yellow Jackets</td>
<td headers="round_1" class="gt_row gt_right">47.10%</td>
<td headers="round_2" class="gt_row gt_right">6.90%</td>
<td headers="round_3" class="gt_row gt_right">2.55%</td>
<td headers="round_4" class="gt_row gt_right">0.97%</td>
<td headers="round_5" class="gt_row gt_right">0.14%</td>
<td headers="round_6" class="gt_row gt_right">0.04%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #13294B;"> </td>
<td headers="seed" class="gt_row gt_right">5</td>
<td headers="display_name" class="gt_row gt_left">Ole Miss Rebels</td>
<td headers="round_1" class="gt_row gt_right">86.86%</td>
<td headers="round_2" class="gt_row gt_right">43.46%</td>
<td headers="round_3" class="gt_row gt_right">17.28%</td>
<td headers="round_4" class="gt_row gt_right">9.92%</td>
<td headers="round_5" class="gt_row gt_right">2.88%</td>
<td headers="round_6" class="gt_row gt_right">0.88%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #DA0000;"> </td>
<td headers="seed" class="gt_row gt_right">12</td>
<td headers="display_name" class="gt_row gt_left">Ball State Cardinals</td>
<td headers="round_1" class="gt_row gt_right">13.14%</td>
<td headers="round_2" class="gt_row gt_right">1.99%</td>
<td headers="round_3" class="gt_row gt_right">0.22%</td>
<td headers="round_4" class="gt_row gt_right">0.04%</td>
<td headers="round_5" class="gt_row gt_right">0.01%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #154734;"> </td>
<td headers="seed" class="gt_row gt_right">4</td>
<td headers="display_name" class="gt_row gt_left">Baylor Bears</td>
<td headers="round_1" class="gt_row gt_right">85.48%</td>
<td headers="round_2" class="gt_row gt_right">51.09%</td>
<td headers="round_3" class="gt_row gt_right">18.52%</td>
<td headers="round_4" class="gt_row gt_right">10.08%</td>
<td headers="round_5" class="gt_row gt_right">2.53%</td>
<td headers="round_6" class="gt_row gt_right">0.81%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #522398;"> </td>
<td headers="seed" class="gt_row gt_right">13</td>
<td headers="display_name" class="gt_row gt_left">Grand Canyon Lopes</td>
<td headers="round_1" class="gt_row gt_right">14.52%</td>
<td headers="round_2" class="gt_row gt_right">3.46%</td>
<td headers="round_3" class="gt_row gt_right">0.35%</td>
<td headers="round_4" class="gt_row gt_right">0.14%</td>
<td headers="round_5" class="gt_row gt_right">0.02%</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #782F40;"> </td>
<td headers="seed" class="gt_row gt_right">6</td>
<td headers="display_name" class="gt_row gt_left">Florida State Seminoles</td>
<td headers="round_1" class="gt_row gt_right">56.53%</td>
<td headers="round_2" class="gt_row gt_right">16.86%</td>
<td headers="round_3" class="gt_row gt_right">7.52%</td>
<td headers="round_4" class="gt_row gt_right">2.02%</td>
<td headers="round_5" class="gt_row gt_right">0.32%</td>
<td headers="round_6" class="gt_row gt_right">0.07%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #016600;"> </td>
<td headers="seed" class="gt_row gt_right">11</td>
<td headers="display_name" class="gt_row gt_left">George Mason Patriots</td>
<td headers="round_1" class="gt_row gt_right">43.47%</td>
<td headers="round_2" class="gt_row gt_right">11.31%</td>
<td headers="round_3" class="gt_row gt_right">4.28%</td>
<td headers="round_4" class="gt_row gt_right">1.23%</td>
<td headers="round_5" class="gt_row gt_right">0.18%</td>
<td headers="round_6" class="gt_row gt_right">0.04%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #461D7C;"> </td>
<td headers="seed" class="gt_row gt_right">3</td>
<td headers="display_name" class="gt_row gt_left">LSU Tigers</td>
<td headers="round_1" class="gt_row gt_right">93.90%</td>
<td headers="round_2" class="gt_row gt_right">70.37%</td>
<td headers="round_3" class="gt_row gt_right">41.12%</td>
<td headers="round_4" class="gt_row gt_right">16.97%</td>
<td headers="round_5" class="gt_row gt_right">4.04%</td>
<td headers="round_6" class="gt_row gt_right">1.26%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #C41230;"> </td>
<td headers="seed" class="gt_row gt_right">14</td>
<td headers="display_name" class="gt_row gt_left">San Diego State Aztecs</td>
<td headers="round_1" class="gt_row gt_right">6.10%</td>
<td headers="round_2" class="gt_row gt_right">1.46%</td>
<td headers="round_3" class="gt_row gt_right">0.24%</td>
<td headers="round_4" class="gt_row gt_right">0.01%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #18453B;"> </td>
<td headers="seed" class="gt_row gt_right">7</td>
<td headers="display_name" class="gt_row gt_left">Michigan State Spartans</td>
<td headers="round_1" class="gt_row gt_right">54.90%</td>
<td headers="round_2" class="gt_row gt_right">22.35%</td>
<td headers="round_3" class="gt_row gt_right">10.52%</td>
<td headers="round_4" class="gt_row gt_right">3.73%</td>
<td headers="round_5" class="gt_row gt_right">0.59%</td>
<td headers="round_6" class="gt_row gt_right">0.18%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #990000;"> </td>
<td headers="seed" class="gt_row gt_right">10</td>
<td headers="display_name" class="gt_row gt_left">Harvard Crimson</td>
<td headers="round_1" class="gt_row gt_right">45.10%</td>
<td headers="round_2" class="gt_row gt_right">16.85%</td>
<td headers="round_3" class="gt_row gt_right">7.12%</td>
<td headers="round_4" class="gt_row gt_right">2.17%</td>
<td headers="round_5" class="gt_row gt_right">0.30%</td>
<td headers="round_6" class="gt_row gt_right">0.06%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #CC0000;"> </td>
<td headers="seed" class="gt_row gt_right">2</td>
<td headers="display_name" class="gt_row gt_left">NC State Wolfpack</td>
<td headers="round_1" class="gt_row gt_right">88.20%</td>
<td headers="round_2" class="gt_row gt_right">58.06%</td>
<td headers="round_3" class="gt_row gt_right">28.74%</td>
<td headers="round_4" class="gt_row gt_right">10.36%</td>
<td headers="round_5" class="gt_row gt_right">2.02%</td>
<td headers="round_6" class="gt_row gt_right">0.55%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #154734;"> </td>
<td headers="seed" class="gt_row gt_right">15</td>
<td headers="display_name" class="gt_row gt_left">Vermont Catamounts</td>
<td headers="round_1" class="gt_row gt_right">11.80%</td>
<td headers="round_2" class="gt_row gt_right">2.74%</td>
<td headers="round_3" class="gt_row gt_right">0.46%</td>
<td headers="round_4" class="gt_row gt_right">0.03%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
  </tbody>
  
  
</table>
</div>
```

:::
:::



### Regional 2



::: {.cell}
::: {.cell-output-display}

```{=html}
<div id="dpyvlejgow" style="padding-left:0px;padding-right:0px;padding-top:10px;padding-bottom:10px;overflow-x:auto;overflow-y:auto;width:auto;height:auto;">
<style>#dpyvlejgow table {
  font-family: Lato, system-ui, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji';
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

#dpyvlejgow thead, #dpyvlejgow tbody, #dpyvlejgow tfoot, #dpyvlejgow tr, #dpyvlejgow td, #dpyvlejgow th {
  border-style: none;
}

#dpyvlejgow p {
  margin: 0;
  padding: 0;
}

#dpyvlejgow .gt_table {
  display: table;
  border-collapse: collapse;
  line-height: normal;
  margin-left: auto;
  margin-right: auto;
  color: #333333;
  font-size: 16px;
  font-weight: normal;
  font-style: normal;
  background-color: #FFFFFF;
  width: auto;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #A8A8A8;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #A8A8A8;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
}

#dpyvlejgow .gt_caption {
  padding-top: 4px;
  padding-bottom: 4px;
}

#dpyvlejgow .gt_title {
  color: #333333;
  font-size: 125%;
  font-weight: initial;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-color: #FFFFFF;
  border-bottom-width: 0;
}

#dpyvlejgow .gt_subtitle {
  color: #333333;
  font-size: 85%;
  font-weight: initial;
  padding-top: 3px;
  padding-bottom: 5px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-color: #FFFFFF;
  border-top-width: 0;
}

#dpyvlejgow .gt_heading {
  background-color: #FFFFFF;
  text-align: center;
  border-bottom-color: #FFFFFF;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#dpyvlejgow .gt_bottom_border {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#dpyvlejgow .gt_col_headings {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#dpyvlejgow .gt_col_heading {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 6px;
  padding-left: 5px;
  padding-right: 5px;
  overflow-x: hidden;
}

#dpyvlejgow .gt_column_spanner_outer {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  padding-top: 0;
  padding-bottom: 0;
  padding-left: 4px;
  padding-right: 4px;
}

#dpyvlejgow .gt_column_spanner_outer:first-child {
  padding-left: 0;
}

#dpyvlejgow .gt_column_spanner_outer:last-child {
  padding-right: 0;
}

#dpyvlejgow .gt_column_spanner {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 5px;
  overflow-x: hidden;
  display: inline-block;
  width: 100%;
}

#dpyvlejgow .gt_spanner_row {
  border-bottom-style: hidden;
}

#dpyvlejgow .gt_group_heading {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  text-align: left;
}

#dpyvlejgow .gt_empty_group_heading {
  padding: 0.5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: middle;
}

#dpyvlejgow .gt_from_md > :first-child {
  margin-top: 0;
}

#dpyvlejgow .gt_from_md > :last-child {
  margin-bottom: 0;
}

#dpyvlejgow .gt_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  margin: 10px;
  border-top-style: solid;
  border-top-width: 1px;
  border-top-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  overflow-x: hidden;
}

#dpyvlejgow .gt_stub {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
}

#dpyvlejgow .gt_stub_row_group {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
  vertical-align: top;
}

#dpyvlejgow .gt_row_group_first td {
  border-top-width: 2px;
}

#dpyvlejgow .gt_row_group_first th {
  border-top-width: 2px;
}

#dpyvlejgow .gt_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#dpyvlejgow .gt_first_summary_row {
  border-top-style: solid;
  border-top-color: #D3D3D3;
}

#dpyvlejgow .gt_first_summary_row.thick {
  border-top-width: 2px;
}

#dpyvlejgow .gt_last_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#dpyvlejgow .gt_grand_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#dpyvlejgow .gt_first_grand_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-style: double;
  border-top-width: 6px;
  border-top-color: #D3D3D3;
}

#dpyvlejgow .gt_last_grand_summary_row_top {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: double;
  border-bottom-width: 6px;
  border-bottom-color: #D3D3D3;
}

#dpyvlejgow .gt_striped {
  background-color: rgba(128, 128, 128, 0.05);
}

#dpyvlejgow .gt_table_body {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#dpyvlejgow .gt_footnotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#dpyvlejgow .gt_footnote {
  margin: 0px;
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#dpyvlejgow .gt_sourcenotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#dpyvlejgow .gt_sourcenote {
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#dpyvlejgow .gt_left {
  text-align: left;
}

#dpyvlejgow .gt_center {
  text-align: center;
}

#dpyvlejgow .gt_right {
  text-align: right;
  font-variant-numeric: tabular-nums;
}

#dpyvlejgow .gt_font_normal {
  font-weight: normal;
}

#dpyvlejgow .gt_font_bold {
  font-weight: bold;
}

#dpyvlejgow .gt_font_italic {
  font-style: italic;
}

#dpyvlejgow .gt_super {
  font-size: 65%;
}

#dpyvlejgow .gt_footnote_marks {
  font-size: 75%;
  vertical-align: 0.4em;
  position: initial;
}

#dpyvlejgow .gt_asterisk {
  font-size: 100%;
  vertical-align: 0;
}

#dpyvlejgow .gt_indent_1 {
  text-indent: 5px;
}

#dpyvlejgow .gt_indent_2 {
  text-indent: 10px;
}

#dpyvlejgow .gt_indent_3 {
  text-indent: 15px;
}

#dpyvlejgow .gt_indent_4 {
  text-indent: 20px;
}

#dpyvlejgow .gt_indent_5 {
  text-indent: 25px;
}

#dpyvlejgow .katex-display {
  display: inline-flex !important;
  margin-bottom: 0.75em !important;
}

#dpyvlejgow div.Reactable > div.rt-table > div.rt-thead > div.rt-tr.rt-tr-group-header > div.rt-th-group:after {
  height: 0px !important;
}
</style>
<table class="gt_table" data-quarto-disable-processing="false" data-quarto-bootstrap="false">
  <thead>
    <tr class="gt_col_headings">
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id=""></th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Seed">Seed</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_left" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Team">Team</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="R32">R32</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="S16">S16</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="E8">E8</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="F4">F4</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Final">Final</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Champs">Champs</th>
    </tr>
  </thead>
  <tbody class="gt_table_body">
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #73000A;"> </td>
<td headers="seed" class="gt_row gt_right">1</td>
<td headers="display_name" class="gt_row gt_left">South Carolina Gamecocks</td>
<td headers="round_1" class="gt_row gt_right">99.27%</td>
<td headers="round_2" class="gt_row gt_right">92.07%</td>
<td headers="round_3" class="gt_row gt_right">79.79%</td>
<td headers="round_4" class="gt_row gt_right">60.09%</td>
<td headers="round_5" class="gt_row gt_right">38.10%</td>
<td headers="round_6" class="gt_row gt_right">21.25%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #5A4099;"> </td>
<td headers="seed" class="gt_row gt_right">16</td>
<td headers="display_name" class="gt_row gt_left">Tennessee Tech Golden Eagles</td>
<td headers="round_1" class="gt_row gt_right">0.73%</td>
<td headers="round_2" class="gt_row gt_right">0.12%</td>
<td headers="round_3" class="gt_row gt_right">0.04%</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #EA002A;"> </td>
<td headers="seed" class="gt_row gt_right">8</td>
<td headers="display_name" class="gt_row gt_left">Utah Utes</td>
<td headers="round_1" class="gt_row gt_right">57.74%</td>
<td headers="round_2" class="gt_row gt_right">5.21%</td>
<td headers="round_3" class="gt_row gt_right">2.76%</td>
<td headers="round_4" class="gt_row gt_right">1.01%</td>
<td headers="round_5" class="gt_row gt_right">0.25%</td>
<td headers="round_6" class="gt_row gt_right">0.04%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #990000;"> </td>
<td headers="seed" class="gt_row gt_right">9</td>
<td headers="display_name" class="gt_row gt_left">Indiana Hoosiers</td>
<td headers="round_1" class="gt_row gt_right">42.26%</td>
<td headers="round_2" class="gt_row gt_right">2.60%</td>
<td headers="round_3" class="gt_row gt_right">1.14%</td>
<td headers="round_4" class="gt_row gt_right">0.37%</td>
<td headers="round_5" class="gt_row gt_right">0.10%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #9E1632;"> </td>
<td headers="seed" class="gt_row gt_right">5</td>
<td headers="display_name" class="gt_row gt_left">Alabama Crimson Tide</td>
<td headers="round_1" class="gt_row gt_right">79.21%</td>
<td headers="round_2" class="gt_row gt_right">46.92%</td>
<td headers="round_3" class="gt_row gt_right">9.99%</td>
<td headers="round_4" class="gt_row gt_right">4.28%</td>
<td headers="round_5" class="gt_row gt_right">1.41%</td>
<td headers="round_6" class="gt_row gt_right">0.32%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #006633;"> </td>
<td headers="seed" class="gt_row gt_right">12</td>
<td headers="display_name" class="gt_row gt_left">Green Bay Phoenix</td>
<td headers="round_1" class="gt_row gt_right">20.79%</td>
<td headers="round_2" class="gt_row gt_right">6.54%</td>
<td headers="round_3" class="gt_row gt_right">0.43%</td>
<td headers="round_4" class="gt_row gt_right">0.07%</td>
<td headers="round_5" class="gt_row gt_right">0.01%</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #D5002B;"> </td>
<td headers="seed" class="gt_row gt_right">4</td>
<td headers="display_name" class="gt_row gt_left">Maryland Terrapins</td>
<td headers="round_1" class="gt_row gt_right">80.35%</td>
<td headers="round_2" class="gt_row gt_right">41.75%</td>
<td headers="round_3" class="gt_row gt_right">5.53%</td>
<td headers="round_4" class="gt_row gt_right">1.73%</td>
<td headers="round_5" class="gt_row gt_right">0.35%</td>
<td headers="round_6" class="gt_row gt_right">0.07%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0C8968;"> </td>
<td headers="seed" class="gt_row gt_right">13</td>
<td headers="display_name" class="gt_row gt_left">Norfolk State Spartans</td>
<td headers="round_1" class="gt_row gt_right">19.65%</td>
<td headers="round_2" class="gt_row gt_right">4.79%</td>
<td headers="round_3" class="gt_row gt_right">0.32%</td>
<td headers="round_4" class="gt_row gt_right">0.07%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #002855;"> </td>
<td headers="seed" class="gt_row gt_right">6</td>
<td headers="display_name" class="gt_row gt_left">West Virginia Mountaineers</td>
<td headers="round_1" class="gt_row gt_right">76.04%</td>
<td headers="round_2" class="gt_row gt_right">44.63%</td>
<td headers="round_3" class="gt_row gt_right">21.89%</td>
<td headers="round_4" class="gt_row gt_right">7.22%</td>
<td headers="round_5" class="gt_row gt_right">2.76%</td>
<td headers="round_6" class="gt_row gt_right">0.78%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #174785;"> </td>
<td headers="seed" class="gt_row gt_right">11</td>
<td headers="display_name" class="gt_row gt_left">Columbia Lions</td>
<td headers="round_1" class="gt_row gt_right">23.96%</td>
<td headers="round_2" class="gt_row gt_right">7.85%</td>
<td headers="round_3" class="gt_row gt_right">2.00%</td>
<td headers="round_4" class="gt_row gt_right">0.32%</td>
<td headers="round_5" class="gt_row gt_right">0.07%</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #7BAFD4;"> </td>
<td headers="seed" class="gt_row gt_right">3</td>
<td headers="display_name" class="gt_row gt_left">North Carolina Tar Heels</td>
<td headers="round_1" class="gt_row gt_right">91.65%</td>
<td headers="round_2" class="gt_row gt_right">46.70%</td>
<td headers="round_3" class="gt_row gt_right">16.15%</td>
<td headers="round_4" class="gt_row gt_right">3.63%</td>
<td headers="round_5" class="gt_row gt_right">0.98%</td>
<td headers="round_6" class="gt_row gt_right">0.23%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #231F20;"> </td>
<td headers="seed" class="gt_row gt_right">14</td>
<td headers="display_name" class="gt_row gt_left">Oregon State Beavers</td>
<td headers="round_1" class="gt_row gt_right">8.35%</td>
<td headers="round_2" class="gt_row gt_right">0.82%</td>
<td headers="round_3" class="gt_row gt_right">0.05%</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="seed" class="gt_row gt_right">7</td>
<td headers="display_name" class="gt_row gt_left">Vanderbilt Commodores</td>
<td headers="round_1" class="gt_row gt_right">68.81%</td>
<td headers="round_2" class="gt_row gt_right">17.04%</td>
<td headers="round_3" class="gt_row gt_right">7.96%</td>
<td headers="round_4" class="gt_row gt_right">1.87%</td>
<td headers="round_5" class="gt_row gt_right">0.47%</td>
<td headers="round_6" class="gt_row gt_right">0.12%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #007030;"> </td>
<td headers="seed" class="gt_row gt_right">10</td>
<td headers="display_name" class="gt_row gt_left">Oregon Ducks</td>
<td headers="round_1" class="gt_row gt_right">31.19%</td>
<td headers="round_2" class="gt_row gt_right">3.76%</td>
<td headers="round_3" class="gt_row gt_right">1.03%</td>
<td headers="round_4" class="gt_row gt_right">0.16%</td>
<td headers="round_5" class="gt_row gt_right">0.01%</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #013088;"> </td>
<td headers="seed" class="gt_row gt_right">2</td>
<td headers="display_name" class="gt_row gt_left">Duke Blue Devils</td>
<td headers="round_1" class="gt_row gt_right">96.49%</td>
<td headers="round_2" class="gt_row gt_right">78.49%</td>
<td headers="round_3" class="gt_row gt_right">50.77%</td>
<td headers="round_4" class="gt_row gt_right">19.17%</td>
<td headers="round_5" class="gt_row gt_right">8.25%</td>
<td headers="round_6" class="gt_row gt_right">2.79%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #6C2B2A;"> </td>
<td headers="seed" class="gt_row gt_right">15</td>
<td headers="display_name" class="gt_row gt_left">Lehigh Mountain Hawks</td>
<td headers="round_1" class="gt_row gt_right">3.51%</td>
<td headers="round_2" class="gt_row gt_right">0.71%</td>
<td headers="round_3" class="gt_row gt_right">0.15%</td>
<td headers="round_4" class="gt_row gt_right">0.01%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
  </tbody>
  
  
</table>
</div>
```

:::
:::



### Regional 3



::: {.cell}
::: {.cell-output-display}

```{=html}
<div id="uoavhovbiz" style="padding-left:0px;padding-right:0px;padding-top:10px;padding-bottom:10px;overflow-x:auto;overflow-y:auto;width:auto;height:auto;">
<style>#uoavhovbiz table {
  font-family: Lato, system-ui, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji';
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

#uoavhovbiz thead, #uoavhovbiz tbody, #uoavhovbiz tfoot, #uoavhovbiz tr, #uoavhovbiz td, #uoavhovbiz th {
  border-style: none;
}

#uoavhovbiz p {
  margin: 0;
  padding: 0;
}

#uoavhovbiz .gt_table {
  display: table;
  border-collapse: collapse;
  line-height: normal;
  margin-left: auto;
  margin-right: auto;
  color: #333333;
  font-size: 16px;
  font-weight: normal;
  font-style: normal;
  background-color: #FFFFFF;
  width: auto;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #A8A8A8;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #A8A8A8;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
}

#uoavhovbiz .gt_caption {
  padding-top: 4px;
  padding-bottom: 4px;
}

#uoavhovbiz .gt_title {
  color: #333333;
  font-size: 125%;
  font-weight: initial;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-color: #FFFFFF;
  border-bottom-width: 0;
}

#uoavhovbiz .gt_subtitle {
  color: #333333;
  font-size: 85%;
  font-weight: initial;
  padding-top: 3px;
  padding-bottom: 5px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-color: #FFFFFF;
  border-top-width: 0;
}

#uoavhovbiz .gt_heading {
  background-color: #FFFFFF;
  text-align: center;
  border-bottom-color: #FFFFFF;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#uoavhovbiz .gt_bottom_border {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#uoavhovbiz .gt_col_headings {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#uoavhovbiz .gt_col_heading {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 6px;
  padding-left: 5px;
  padding-right: 5px;
  overflow-x: hidden;
}

#uoavhovbiz .gt_column_spanner_outer {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  padding-top: 0;
  padding-bottom: 0;
  padding-left: 4px;
  padding-right: 4px;
}

#uoavhovbiz .gt_column_spanner_outer:first-child {
  padding-left: 0;
}

#uoavhovbiz .gt_column_spanner_outer:last-child {
  padding-right: 0;
}

#uoavhovbiz .gt_column_spanner {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 5px;
  overflow-x: hidden;
  display: inline-block;
  width: 100%;
}

#uoavhovbiz .gt_spanner_row {
  border-bottom-style: hidden;
}

#uoavhovbiz .gt_group_heading {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  text-align: left;
}

#uoavhovbiz .gt_empty_group_heading {
  padding: 0.5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: middle;
}

#uoavhovbiz .gt_from_md > :first-child {
  margin-top: 0;
}

#uoavhovbiz .gt_from_md > :last-child {
  margin-bottom: 0;
}

#uoavhovbiz .gt_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  margin: 10px;
  border-top-style: solid;
  border-top-width: 1px;
  border-top-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  overflow-x: hidden;
}

#uoavhovbiz .gt_stub {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
}

#uoavhovbiz .gt_stub_row_group {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
  vertical-align: top;
}

#uoavhovbiz .gt_row_group_first td {
  border-top-width: 2px;
}

#uoavhovbiz .gt_row_group_first th {
  border-top-width: 2px;
}

#uoavhovbiz .gt_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#uoavhovbiz .gt_first_summary_row {
  border-top-style: solid;
  border-top-color: #D3D3D3;
}

#uoavhovbiz .gt_first_summary_row.thick {
  border-top-width: 2px;
}

#uoavhovbiz .gt_last_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#uoavhovbiz .gt_grand_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#uoavhovbiz .gt_first_grand_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-style: double;
  border-top-width: 6px;
  border-top-color: #D3D3D3;
}

#uoavhovbiz .gt_last_grand_summary_row_top {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: double;
  border-bottom-width: 6px;
  border-bottom-color: #D3D3D3;
}

#uoavhovbiz .gt_striped {
  background-color: rgba(128, 128, 128, 0.05);
}

#uoavhovbiz .gt_table_body {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#uoavhovbiz .gt_footnotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#uoavhovbiz .gt_footnote {
  margin: 0px;
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#uoavhovbiz .gt_sourcenotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#uoavhovbiz .gt_sourcenote {
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#uoavhovbiz .gt_left {
  text-align: left;
}

#uoavhovbiz .gt_center {
  text-align: center;
}

#uoavhovbiz .gt_right {
  text-align: right;
  font-variant-numeric: tabular-nums;
}

#uoavhovbiz .gt_font_normal {
  font-weight: normal;
}

#uoavhovbiz .gt_font_bold {
  font-weight: bold;
}

#uoavhovbiz .gt_font_italic {
  font-style: italic;
}

#uoavhovbiz .gt_super {
  font-size: 65%;
}

#uoavhovbiz .gt_footnote_marks {
  font-size: 75%;
  vertical-align: 0.4em;
  position: initial;
}

#uoavhovbiz .gt_asterisk {
  font-size: 100%;
  vertical-align: 0;
}

#uoavhovbiz .gt_indent_1 {
  text-indent: 5px;
}

#uoavhovbiz .gt_indent_2 {
  text-indent: 10px;
}

#uoavhovbiz .gt_indent_3 {
  text-indent: 15px;
}

#uoavhovbiz .gt_indent_4 {
  text-indent: 20px;
}

#uoavhovbiz .gt_indent_5 {
  text-indent: 25px;
}

#uoavhovbiz .katex-display {
  display: inline-flex !important;
  margin-bottom: 0.75em !important;
}

#uoavhovbiz div.Reactable > div.rt-table > div.rt-thead > div.rt-tr.rt-tr-group-header > div.rt-th-group:after {
  height: 0px !important;
}
</style>
<table class="gt_table" data-quarto-disable-processing="false" data-quarto-bootstrap="false">
  <thead>
    <tr class="gt_col_headings">
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id=""></th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Seed">Seed</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_left" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Team">Team</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="R32">R32</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="S16">S16</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="E8">E8</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="F4">F4</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Final">Final</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Champs">Champs</th>
    </tr>
  </thead>
  <tbody class="gt_table_body">
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #C15D26;"> </td>
<td headers="seed" class="gt_row gt_right">1</td>
<td headers="display_name" class="gt_row gt_left">Texas Longhorns</td>
<td headers="round_1" class="gt_row gt_right">99.91%</td>
<td headers="round_2" class="gt_row gt_right">89.18%</td>
<td headers="round_3" class="gt_row gt_right">69.38%</td>
<td headers="round_4" class="gt_row gt_right">42.09%</td>
<td headers="round_5" class="gt_row gt_right">22.32%</td>
<td headers="round_6" class="gt_row gt_right">10.83%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #103217;"> </td>
<td headers="seed" class="gt_row gt_right">16</td>
<td headers="display_name" class="gt_row gt_left">William &amp; Mary Tribe</td>
<td headers="round_1" class="gt_row gt_right">0.09%</td>
<td headers="round_2" class="gt_row gt_right">—</td>
<td headers="round_3" class="gt_row gt_right">—</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #FF5F05;"> </td>
<td headers="seed" class="gt_row gt_right">8</td>
<td headers="display_name" class="gt_row gt_left">Illinois Fighting Illini</td>
<td headers="round_1" class="gt_row gt_right">48.83%</td>
<td headers="round_2" class="gt_row gt_right">5.26%</td>
<td headers="round_3" class="gt_row gt_right">2.12%</td>
<td headers="round_4" class="gt_row gt_right">0.58%</td>
<td headers="round_5" class="gt_row gt_right">0.09%</td>
<td headers="round_6" class="gt_row gt_right">0.03%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #005CA9;"> </td>
<td headers="seed" class="gt_row gt_right">9</td>
<td headers="display_name" class="gt_row gt_left">Creighton Bluejays</td>
<td headers="round_1" class="gt_row gt_right">51.17%</td>
<td headers="round_2" class="gt_row gt_right">5.56%</td>
<td headers="round_3" class="gt_row gt_right">2.36%</td>
<td headers="round_4" class="gt_row gt_right">0.57%</td>
<td headers="round_5" class="gt_row gt_right">0.14%</td>
<td headers="round_6" class="gt_row gt_right">0.04%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #FF8200;"> </td>
<td headers="seed" class="gt_row gt_right">5</td>
<td headers="display_name" class="gt_row gt_left">Tennessee Lady Volunteers</td>
<td headers="round_1" class="gt_row gt_right">86.34%</td>
<td headers="round_2" class="gt_row gt_right">46.12%</td>
<td headers="round_3" class="gt_row gt_right">13.95%</td>
<td headers="round_4" class="gt_row gt_right">5.33%</td>
<td headers="round_5" class="gt_row gt_right">1.88%</td>
<td headers="round_6" class="gt_row gt_right">0.51%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #004A36;"> </td>
<td headers="seed" class="gt_row gt_right">12</td>
<td headers="display_name" class="gt_row gt_left">South Florida Bulls</td>
<td headers="round_1" class="gt_row gt_right">13.66%</td>
<td headers="round_2" class="gt_row gt_right">2.52%</td>
<td headers="round_3" class="gt_row gt_right">0.17%</td>
<td headers="round_4" class="gt_row gt_right">0.02%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #CE1141;"> </td>
<td headers="seed" class="gt_row gt_right">4</td>
<td headers="display_name" class="gt_row gt_left">Ohio State Buckeyes</td>
<td headers="round_1" class="gt_row gt_right">79.23%</td>
<td headers="round_2" class="gt_row gt_right">45.21%</td>
<td headers="round_3" class="gt_row gt_right">11.19%</td>
<td headers="round_4" class="gt_row gt_right">3.56%</td>
<td headers="round_5" class="gt_row gt_right">1.07%</td>
<td headers="round_6" class="gt_row gt_right">0.33%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #00205C;"> </td>
<td headers="seed" class="gt_row gt_right">13</td>
<td headers="display_name" class="gt_row gt_left">Montana State Bobcats</td>
<td headers="round_1" class="gt_row gt_right">20.77%</td>
<td headers="round_2" class="gt_row gt_right">6.15%</td>
<td headers="round_3" class="gt_row gt_right">0.83%</td>
<td headers="round_4" class="gt_row gt_right">0.18%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #00274C;"> </td>
<td headers="seed" class="gt_row gt_right">6</td>
<td headers="display_name" class="gt_row gt_left">Michigan Wolverines</td>
<td headers="round_1" class="gt_row gt_right">57.04%</td>
<td headers="round_2" class="gt_row gt_right">9.80%</td>
<td headers="round_3" class="gt_row gt_right">3.61%</td>
<td headers="round_4" class="gt_row gt_right">0.90%</td>
<td headers="round_5" class="gt_row gt_right">0.30%</td>
<td headers="round_6" class="gt_row gt_right">0.05%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #822433;"> </td>
<td headers="seed" class="gt_row gt_right">11</td>
<td headers="display_name" class="gt_row gt_left">Iowa State Cyclones</td>
<td headers="round_1" class="gt_row gt_right">42.96%</td>
<td headers="round_2" class="gt_row gt_right">5.82%</td>
<td headers="round_3" class="gt_row gt_right">1.88%</td>
<td headers="round_4" class="gt_row gt_right">0.51%</td>
<td headers="round_5" class="gt_row gt_right">0.09%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0C2340;"> </td>
<td headers="seed" class="gt_row gt_right">3</td>
<td headers="display_name" class="gt_row gt_left">Notre Dame Fighting Irish</td>
<td headers="round_1" class="gt_row gt_right">96.99%</td>
<td headers="round_2" class="gt_row gt_right">83.73%</td>
<td headers="round_3" class="gt_row gt_right">53.44%</td>
<td headers="round_4" class="gt_row gt_right">28.61%</td>
<td headers="round_5" class="gt_row gt_right">14.42%</td>
<td headers="round_6" class="gt_row gt_right">6.41%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #393996;"> </td>
<td headers="seed" class="gt_row gt_right">14</td>
<td headers="display_name" class="gt_row gt_left">Stephen F. Austin Ladyjacks</td>
<td headers="round_1" class="gt_row gt_right">3.01%</td>
<td headers="round_2" class="gt_row gt_right">0.65%</td>
<td headers="round_3" class="gt_row gt_right">0.11%</td>
<td headers="round_4" class="gt_row gt_right">0.03%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #C9001F;"> </td>
<td headers="seed" class="gt_row gt_right">7</td>
<td headers="display_name" class="gt_row gt_left">Louisville Cardinals</td>
<td headers="round_1" class="gt_row gt_right">51.88%</td>
<td headers="round_2" class="gt_row gt_right">8.98%</td>
<td headers="round_3" class="gt_row gt_right">1.91%</td>
<td headers="round_4" class="gt_row gt_right">0.36%</td>
<td headers="round_5" class="gt_row gt_right">0.05%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #D00000;"> </td>
<td headers="seed" class="gt_row gt_right">10</td>
<td headers="display_name" class="gt_row gt_left">Nebraska Cornhuskers</td>
<td headers="round_1" class="gt_row gt_right">48.12%</td>
<td headers="round_2" class="gt_row gt_right">7.96%</td>
<td headers="round_3" class="gt_row gt_right">1.63%</td>
<td headers="round_4" class="gt_row gt_right">0.34%</td>
<td headers="round_5" class="gt_row gt_right">0.06%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #4D1979;"> </td>
<td headers="seed" class="gt_row gt_right">2</td>
<td headers="display_name" class="gt_row gt_left">TCU Horned Frogs</td>
<td headers="round_1" class="gt_row gt_right">98.61%</td>
<td headers="round_2" class="gt_row gt_right">82.80%</td>
<td headers="round_3" class="gt_row gt_right">37.42%</td>
<td headers="round_4" class="gt_row gt_right">16.92%</td>
<td headers="round_5" class="gt_row gt_right">6.82%</td>
<td headers="round_6" class="gt_row gt_right">2.24%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #72293C;"> </td>
<td headers="seed" class="gt_row gt_right">15</td>
<td headers="display_name" class="gt_row gt_left">Fairleigh Dickinson Knights</td>
<td headers="round_1" class="gt_row gt_right">1.39%</td>
<td headers="round_2" class="gt_row gt_right">0.26%</td>
<td headers="round_3" class="gt_row gt_right">—</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
  </tbody>
  
  
</table>
</div>
```

:::
:::



### Regional 4



::: {.cell}
::: {.cell-output-display}

```{=html}
<div id="uapamvntzh" style="padding-left:0px;padding-right:0px;padding-top:10px;padding-bottom:10px;overflow-x:auto;overflow-y:auto;width:auto;height:auto;">
<style>#uapamvntzh table {
  font-family: Lato, system-ui, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji';
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

#uapamvntzh thead, #uapamvntzh tbody, #uapamvntzh tfoot, #uapamvntzh tr, #uapamvntzh td, #uapamvntzh th {
  border-style: none;
}

#uapamvntzh p {
  margin: 0;
  padding: 0;
}

#uapamvntzh .gt_table {
  display: table;
  border-collapse: collapse;
  line-height: normal;
  margin-left: auto;
  margin-right: auto;
  color: #333333;
  font-size: 16px;
  font-weight: normal;
  font-style: normal;
  background-color: #FFFFFF;
  width: auto;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #A8A8A8;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #A8A8A8;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
}

#uapamvntzh .gt_caption {
  padding-top: 4px;
  padding-bottom: 4px;
}

#uapamvntzh .gt_title {
  color: #333333;
  font-size: 125%;
  font-weight: initial;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-color: #FFFFFF;
  border-bottom-width: 0;
}

#uapamvntzh .gt_subtitle {
  color: #333333;
  font-size: 85%;
  font-weight: initial;
  padding-top: 3px;
  padding-bottom: 5px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-color: #FFFFFF;
  border-top-width: 0;
}

#uapamvntzh .gt_heading {
  background-color: #FFFFFF;
  text-align: center;
  border-bottom-color: #FFFFFF;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#uapamvntzh .gt_bottom_border {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#uapamvntzh .gt_col_headings {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
}

#uapamvntzh .gt_col_heading {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 6px;
  padding-left: 5px;
  padding-right: 5px;
  overflow-x: hidden;
}

#uapamvntzh .gt_column_spanner_outer {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: normal;
  text-transform: inherit;
  padding-top: 0;
  padding-bottom: 0;
  padding-left: 4px;
  padding-right: 4px;
}

#uapamvntzh .gt_column_spanner_outer:first-child {
  padding-left: 0;
}

#uapamvntzh .gt_column_spanner_outer:last-child {
  padding-right: 0;
}

#uapamvntzh .gt_column_spanner {
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: bottom;
  padding-top: 5px;
  padding-bottom: 5px;
  overflow-x: hidden;
  display: inline-block;
  width: 100%;
}

#uapamvntzh .gt_spanner_row {
  border-bottom-style: hidden;
}

#uapamvntzh .gt_group_heading {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  text-align: left;
}

#uapamvntzh .gt_empty_group_heading {
  padding: 0.5px;
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  vertical-align: middle;
}

#uapamvntzh .gt_from_md > :first-child {
  margin-top: 0;
}

#uapamvntzh .gt_from_md > :last-child {
  margin-bottom: 0;
}

#uapamvntzh .gt_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  margin: 10px;
  border-top-style: solid;
  border-top-width: 1px;
  border-top-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 1px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 1px;
  border-right-color: #D3D3D3;
  vertical-align: middle;
  overflow-x: hidden;
}

#uapamvntzh .gt_stub {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
}

#uapamvntzh .gt_stub_row_group {
  color: #333333;
  background-color: #FFFFFF;
  font-size: 100%;
  font-weight: initial;
  text-transform: inherit;
  border-right-style: solid;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
  padding-left: 5px;
  padding-right: 5px;
  vertical-align: top;
}

#uapamvntzh .gt_row_group_first td {
  border-top-width: 2px;
}

#uapamvntzh .gt_row_group_first th {
  border-top-width: 2px;
}

#uapamvntzh .gt_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#uapamvntzh .gt_first_summary_row {
  border-top-style: solid;
  border-top-color: #D3D3D3;
}

#uapamvntzh .gt_first_summary_row.thick {
  border-top-width: 2px;
}

#uapamvntzh .gt_last_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#uapamvntzh .gt_grand_summary_row {
  color: #333333;
  background-color: #FFFFFF;
  text-transform: inherit;
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
}

#uapamvntzh .gt_first_grand_summary_row {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-top-style: double;
  border-top-width: 6px;
  border-top-color: #D3D3D3;
}

#uapamvntzh .gt_last_grand_summary_row_top {
  padding-top: 8px;
  padding-bottom: 8px;
  padding-left: 5px;
  padding-right: 5px;
  border-bottom-style: double;
  border-bottom-width: 6px;
  border-bottom-color: #D3D3D3;
}

#uapamvntzh .gt_striped {
  background-color: rgba(128, 128, 128, 0.05);
}

#uapamvntzh .gt_table_body {
  border-top-style: solid;
  border-top-width: 2px;
  border-top-color: #D3D3D3;
  border-bottom-style: solid;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
}

#uapamvntzh .gt_footnotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#uapamvntzh .gt_footnote {
  margin: 0px;
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#uapamvntzh .gt_sourcenotes {
  color: #333333;
  background-color: #FFFFFF;
  border-bottom-style: none;
  border-bottom-width: 2px;
  border-bottom-color: #D3D3D3;
  border-left-style: none;
  border-left-width: 2px;
  border-left-color: #D3D3D3;
  border-right-style: none;
  border-right-width: 2px;
  border-right-color: #D3D3D3;
}

#uapamvntzh .gt_sourcenote {
  font-size: 90%;
  padding-top: 4px;
  padding-bottom: 4px;
  padding-left: 5px;
  padding-right: 5px;
}

#uapamvntzh .gt_left {
  text-align: left;
}

#uapamvntzh .gt_center {
  text-align: center;
}

#uapamvntzh .gt_right {
  text-align: right;
  font-variant-numeric: tabular-nums;
}

#uapamvntzh .gt_font_normal {
  font-weight: normal;
}

#uapamvntzh .gt_font_bold {
  font-weight: bold;
}

#uapamvntzh .gt_font_italic {
  font-style: italic;
}

#uapamvntzh .gt_super {
  font-size: 65%;
}

#uapamvntzh .gt_footnote_marks {
  font-size: 75%;
  vertical-align: 0.4em;
  position: initial;
}

#uapamvntzh .gt_asterisk {
  font-size: 100%;
  vertical-align: 0;
}

#uapamvntzh .gt_indent_1 {
  text-indent: 5px;
}

#uapamvntzh .gt_indent_2 {
  text-indent: 10px;
}

#uapamvntzh .gt_indent_3 {
  text-indent: 15px;
}

#uapamvntzh .gt_indent_4 {
  text-indent: 20px;
}

#uapamvntzh .gt_indent_5 {
  text-indent: 25px;
}

#uapamvntzh .katex-display {
  display: inline-flex !important;
  margin-bottom: 0.75em !important;
}

#uapamvntzh div.Reactable > div.rt-table > div.rt-thead > div.rt-tr.rt-tr-group-header > div.rt-th-group:after {
  height: 0px !important;
}
</style>
<table class="gt_table" data-quarto-disable-processing="false" data-quarto-bootstrap="false">
  <thead>
    <tr class="gt_col_headings">
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id=""></th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Seed">Seed</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_left" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Team">Team</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="R32">R32</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="S16">S16</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="E8">E8</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="F4">F4</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Final">Final</th>
      <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" style="font-weight: bold;" scope="col" id="Champs">Champs</th>
    </tr>
  </thead>
  <tbody class="gt_table_body">
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #9E2237;"> </td>
<td headers="seed" class="gt_row gt_right">1</td>
<td headers="display_name" class="gt_row gt_left">USC Trojans</td>
<td headers="round_1" class="gt_row gt_right">97.80%</td>
<td headers="round_2" class="gt_row gt_right">83.82%</td>
<td headers="round_3" class="gt_row gt_right">54.94%</td>
<td headers="round_4" class="gt_row gt_right">16.85%</td>
<td headers="round_5" class="gt_row gt_right">9.74%</td>
<td headers="round_6" class="gt_row gt_right">4.18%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #003559;"> </td>
<td headers="seed" class="gt_row gt_right">16</td>
<td headers="display_name" class="gt_row gt_left">UNC Greensboro Spartans</td>
<td headers="round_1" class="gt_row gt_right">2.20%</td>
<td headers="round_2" class="gt_row gt_right">0.36%</td>
<td headers="round_3" class="gt_row gt_right">0.06%</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #031522;"> </td>
<td headers="seed" class="gt_row gt_right">8</td>
<td headers="display_name" class="gt_row gt_left">California Golden Bears</td>
<td headers="round_1" class="gt_row gt_right">45.61%</td>
<td headers="round_2" class="gt_row gt_right">6.65%</td>
<td headers="round_3" class="gt_row gt_right">2.20%</td>
<td headers="round_4" class="gt_row gt_right">0.28%</td>
<td headers="round_5" class="gt_row gt_right">0.07%</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #5D1725;"> </td>
<td headers="seed" class="gt_row gt_right">9</td>
<td headers="display_name" class="gt_row gt_left">Mississippi State Bulldogs</td>
<td headers="round_1" class="gt_row gt_right">54.39%</td>
<td headers="round_2" class="gt_row gt_right">9.17%</td>
<td headers="round_3" class="gt_row gt_right">3.48%</td>
<td headers="round_4" class="gt_row gt_right">0.45%</td>
<td headers="round_5" class="gt_row gt_right">0.11%</td>
<td headers="round_6" class="gt_row gt_right">0.02%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #3C0969;"> </td>
<td headers="seed" class="gt_row gt_right">5</td>
<td headers="display_name" class="gt_row gt_left">Kansas State Wildcats</td>
<td headers="round_1" class="gt_row gt_right">79.14%</td>
<td headers="round_2" class="gt_row gt_right">42.89%</td>
<td headers="round_3" class="gt_row gt_right">19.49%</td>
<td headers="round_4" class="gt_row gt_right">4.74%</td>
<td headers="round_5" class="gt_row gt_right">2.38%</td>
<td headers="round_6" class="gt_row gt_right">0.86%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="seed" class="gt_row gt_right">12</td>
<td headers="display_name" class="gt_row gt_left">Fairfield Stags</td>
<td headers="round_1" class="gt_row gt_right">20.86%</td>
<td headers="round_2" class="gt_row gt_right">5.64%</td>
<td headers="round_3" class="gt_row gt_right">1.16%</td>
<td headers="round_4" class="gt_row gt_right">0.14%</td>
<td headers="round_5" class="gt_row gt_right">0.06%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0033A0;"> </td>
<td headers="seed" class="gt_row gt_right">4</td>
<td headers="display_name" class="gt_row gt_left">Kentucky Wildcats</td>
<td headers="round_1" class="gt_row gt_right">88.94%</td>
<td headers="round_2" class="gt_row gt_right">49.62%</td>
<td headers="round_3" class="gt_row gt_right">18.41%</td>
<td headers="round_4" class="gt_row gt_right">3.42%</td>
<td headers="round_5" class="gt_row gt_right">1.39%</td>
<td headers="round_6" class="gt_row gt_right">0.39%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #071740;"> </td>
<td headers="seed" class="gt_row gt_right">13</td>
<td headers="display_name" class="gt_row gt_left">Liberty Flames</td>
<td headers="round_1" class="gt_row gt_right">11.06%</td>
<td headers="round_2" class="gt_row gt_right">1.85%</td>
<td headers="round_3" class="gt_row gt_right">0.26%</td>
<td headers="round_4" class="gt_row gt_right">0.01%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="seed" class="gt_row gt_right">6</td>
<td headers="display_name" class="gt_row gt_left">Iowa Hawkeyes</td>
<td headers="round_1" class="gt_row gt_right">69.27%</td>
<td headers="round_2" class="gt_row gt_right">28.95%</td>
<td headers="round_3" class="gt_row gt_right">4.07%</td>
<td headers="round_4" class="gt_row gt_right">1.51%</td>
<td headers="round_5" class="gt_row gt_right">0.68%</td>
<td headers="round_6" class="gt_row gt_right">0.20%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #002148;"> </td>
<td headers="seed" class="gt_row gt_right">11</td>
<td headers="display_name" class="gt_row gt_left">Murray State Racers</td>
<td headers="round_1" class="gt_row gt_right">30.73%</td>
<td headers="round_2" class="gt_row gt_right">7.52%</td>
<td headers="round_3" class="gt_row gt_right">0.38%</td>
<td headers="round_4" class="gt_row gt_right">0.12%</td>
<td headers="round_5" class="gt_row gt_right">0.04%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #A32036;"> </td>
<td headers="seed" class="gt_row gt_right">3</td>
<td headers="display_name" class="gt_row gt_left">Oklahoma Sooners</td>
<td headers="round_1" class="gt_row gt_right">83.02%</td>
<td headers="round_2" class="gt_row gt_right">57.31%</td>
<td headers="round_3" class="gt_row gt_right">8.57%</td>
<td headers="round_4" class="gt_row gt_right">3.66%</td>
<td headers="round_5" class="gt_row gt_right">1.71%</td>
<td headers="round_6" class="gt_row gt_right">0.48%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #00885A;"> </td>
<td headers="seed" class="gt_row gt_right">14</td>
<td headers="display_name" class="gt_row gt_left">Florida Gulf Coast Eagles</td>
<td headers="round_1" class="gt_row gt_right">16.98%</td>
<td headers="round_2" class="gt_row gt_right">6.22%</td>
<td headers="round_3" class="gt_row gt_right">0.39%</td>
<td headers="round_4" class="gt_row gt_right">0.08%</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #000000;"> </td>
<td headers="seed" class="gt_row gt_right">7</td>
<td headers="display_name" class="gt_row gt_left">Oklahoma State Cowgirls</td>
<td headers="round_1" class="gt_row gt_right">60.72%</td>
<td headers="round_2" class="gt_row gt_right">3.16%</td>
<td headers="round_3" class="gt_row gt_right">1.63%</td>
<td headers="round_4" class="gt_row gt_right">0.60%</td>
<td headers="round_5" class="gt_row gt_right">0.29%</td>
<td headers="round_6" class="gt_row gt_right">0.10%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0033A0;"> </td>
<td headers="seed" class="gt_row gt_right">10</td>
<td headers="display_name" class="gt_row gt_left">South Dakota State Jackrabbits</td>
<td headers="round_1" class="gt_row gt_right">39.28%</td>
<td headers="round_2" class="gt_row gt_right">1.26%</td>
<td headers="round_3" class="gt_row gt_right">0.56%</td>
<td headers="round_4" class="gt_row gt_right">0.13%</td>
<td headers="round_5" class="gt_row gt_right">0.03%</td>
<td headers="round_6" class="gt_row gt_right">0.01%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #0C2340;"> </td>
<td headers="seed" class="gt_row gt_right">2</td>
<td headers="display_name" class="gt_row gt_left">UConn Huskies</td>
<td headers="round_1" class="gt_row gt_right">99.79%</td>
<td headers="round_2" class="gt_row gt_right">95.52%</td>
<td headers="round_3" class="gt_row gt_right">84.39%</td>
<td headers="round_4" class="gt_row gt_right">68.01%</td>
<td headers="round_5" class="gt_row gt_right">54.73%</td>
<td headers="round_6" class="gt_row gt_right">36.53%</td></tr>
    <tr><td headers="c" class="gt_row gt_right" style="background-color: #E81018;"> </td>
<td headers="seed" class="gt_row gt_right">15</td>
<td headers="display_name" class="gt_row gt_left">Arkansas State Red Wolves</td>
<td headers="round_1" class="gt_row gt_right">0.21%</td>
<td headers="round_2" class="gt_row gt_right">0.06%</td>
<td headers="round_3" class="gt_row gt_right">0.01%</td>
<td headers="round_4" class="gt_row gt_right">—</td>
<td headers="round_5" class="gt_row gt_right">—</td>
<td headers="round_6" class="gt_row gt_right">—</td></tr>
  </tbody>
  
  
</table>
</div>
```

:::
:::



:::

## Putting the Model into Practice

I used this model to help me create my bracket, ranking in the top 0.01% out of millions of submissions on ESPN. My bracket correctly predicted the national champion, the finals matchup, all four teams in the Final Four, 7/8 teams in the Elite Eight, and 15/16 teams in the Sweet Sixteen.

![My final point total and rank on ESPN's Tournament Challenge](./images/bracket_results.png)