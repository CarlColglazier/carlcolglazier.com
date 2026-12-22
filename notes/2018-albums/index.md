---
title: "Exploring My 2018 in Music with R"
description: "Querying the MusicBrainz API to create a graphic of my music listening in 2018."
date: 2018-12-21T09:18:00-05:00
draft: false
categories:
  - R
resources:
  - images/
format:
  html:
    df-print: kable
    code-overflow: wrap
execute:
  echo: true
  cache: true
  warning: false
  error: false
  message: false
---


If your social media feed is anything like mine, you probably
see a lot of posts like this toward the end of the year.


![Spotify promomotional image for "Spotify Wrapped 2018"](images/spotify_unwrapped_2018_promo.jpg)

It can be fun to see what kind of music other people like and to share
your own music tastes. It's also a great advertisement campaign for
Spotify (see their nice logo in the top left of these graphics).

The only problem for me is that I'm not a Spotify user, so when I try
to open my #2018Wrapped data, I am greeted with a very nicely packaged
empty box. Fortunately, as I wrote about in my [last post](/notes/2017-albums-in-2018/), I log all
of my music streaming using a free, open-source service called
ListenBrainz. I am going to use that data to create my own end-of-year
music graphic similar to the ones posted by my friends who use Spotify.


## The Data {#the-data}

I'm doing this project in R for a couple of reasons. First of all, I
kind of like R. Honestly this wasn't the case a few years ago. It has
tons of great stats tools, but a lot of things are very much designed
for statisticians.


::: {.cell hash='index_cache/html/unnamed-chunk-1_a81f602780f0852bf7c058b481863b5b'}

```{.r .cell-code}
library("jsonlite")
library("tidyverse")
library("xml2")
library("RCurl")
library("scales")
library("purrrlyr")
plays <- fromJSON("data/music-data-2018.json")
```
:::


I'm only interested in my activity from 2018, so I will filter
my dataset down to only the entries with a timecode in 2018.


::: {.cell hash='index_cache/html/unnamed-chunk-2_6ae5b33cc0aea214393dc25be01a22c4'}

```{.r .cell-code}
stamp <- as.numeric(as.POSIXct("2018-01-01", format = "%Y-%m-%d"))
recentPlays <- plays[plays$timestamp >= stamp, ]
recentPlays <- as_tibble(recentPlays[
    c("artist_name", "track_name", "release_name", "timestamp")
])
nrow(recentPlays)
```

::: {.cell-output .cell-output-stdout}

```
[1] 13226
```


:::
:::


That's a lot of music! How was that listening distributed over time?


::: {.cell hash='index_cache/html/unnamed-chunk-3_bafdce40d7d05358e1c09a02aab208da'}

```{.r .cell-code}
recentPlays$date <- as.POSIXct(recentPlays$timestamp, origin = "1970-01-01") %>%
    as.Date()
recentPlays %>%
    ggplot(., aes(format(date, "%Y-%U"))) +
    geom_bar(stat = "count") +
    labs(x = "Week", title = "Tracks streamed per week.") +
    theme(
        axis.text.x = element_text(angle = -90, hjust = 0),
        panel.border = element_blank(),
        legend.key = element_blank(),
        panel.background = element_blank(),
        plot.background = element_rect(fill = "transparent", colour = NA)
    )
```

::: {.cell-output-display}
![Tracks streamed per week](index_files/figure-html/unnamed-chunk-3-1.png){width=576}
:::
:::


### Top Artists {#top-artists}

We can use this data to answer some pretty easy questions. For
example, who were my top artists in 2018?


::: {.cell hash='index_cache/html/unnamed-chunk-4_67de8308bc14c40e135e46db9e4cdcf3'}

```{.r .cell-code}
top_artists <- recentPlays %>%
    count(artist_name, sort = T)
top_artists %>% head()
```

::: {.cell-output-display}
::: {.kable-table}

|artist_name             |   n|
|:-----------------------|---:|
|Charli XCX              | 870|
|Carly Rae Jepsen        | 427|
|Ariana Grande           | 311|
|Kacey Musgraves         | 277|
|Marina And The Diamonds | 223|
|Lady Gaga               | 215|

:::
:::
:::


[Critically](https://pitchfork.com/reviews/albums/charli-xcx-pop-2/) [acclaimed](https://music.avclub.com/carly-rae-jepsen-lands-her-romantic-80s-pop-daydream-1798184677) [pop](https://www.thelineofbestfit.com/reviews/albums/ariana-grande-sweetener-album-review) [perfection](https://consequenceofsound.net/2018/03/album-review-kacey-musgraves-absolutely-shines-on-golden-hour/) [yes](https://www.tinymixtapes.com/music-review/sophie-oil-every-pearls-un-insides)!


### Top Songs {#top-songs}

I can also do something similar to find my top tracks for the year.


::: {.cell hash='index_cache/html/unnamed-chunk-5_00c30c98a80bc55a18fb1948c6a299ff'}

```{.r .cell-code}
recentPlays %>%
    count(artist_name, track_name, sort = T) %>%
    head(5)
```

::: {.cell-output-display}
::: {.kable-table}

|artist_name |track_name                                                |  n|
|:-----------|:---------------------------------------------------------|--:|
|SOPHIE      |Immaterial                                                | 41|
|Charli XCX  |No Angel                                                  | 40|
|Charli XCX  |I Got It (feat. Brooke Candy, CupcakKe and Pabllo Vittar) | 36|
|Charli XCX  |Focus                                                     | 34|
|Charli XCX  |Lucky                                                     | 33|

:::
:::
:::


I listen to a _lot_ of Charli XCX, so this list doesn't really have a
lot of variety (though Charli is absolutely one of the most versatile
artists in pop today). Let's filter the results to only show one song
per artist.


::: {.cell hash='index_cache/html/unnamed-chunk-6_8cb6d1b9765062e2a66766737471d528'}

```{.r .cell-code}
top_songs <- recentPlays %>%
    group_by(artist_name, track_name) %>%
    count(sort = T) %>%
    ungroup() %>%
    distinct(artist_name, .keep_all = T) %>%
    head(5)
top_songs
```

::: {.cell-output-display}
::: {.kable-table}

|artist_name      |track_name    |  n|
|:----------------|:-------------|--:|
|SOPHIE           |Immaterial    | 41|
|Charli XCX       |No Angel      | 40|
|Troye Sivan      |My My My!     | 32|
|Kacey Musgraves  |High Horse    | 31|
|Carly Rae Jepsen |Party For One | 26|

:::
:::
:::


### Top Albums {#top-albums}

ListenBrainz also logs the release name, so it's pretty easy
to compile a list of my top albums.


::: {.cell tbl-cap='My most-streamed albums of 2018.' hash='index_cache/html/unnamed-chunk-7_a89fd1d9e1345dfcbff62a1286cc77fe'}

```{.r .cell-code}
topAlbums <- recentPlays %>%
    group_by(artist_name, release_name) %>%
    count(sort = T)
topAlbums %>% head()
```

::: {.cell-output-display}
::: {.kable-table}

|artist_name             |release_name     |   n|
|:-----------------------|:----------------|---:|
|Charli XCX              |Pop 2            | 296|
|Kacey Musgraves         |Golden Hour      | 247|
|Carly Rae Jepsen        |Emotion (Deluxe) | 191|
|Marina And The Diamonds |Electra Heart    | 179|
|Charli XCX              |Number 1 Angel   | 153|
|Ariana Grande           |Dangerous Woman  | 144|

:::
:::
:::


Let's say I just want to know which albums from the last year
I streamed.


::: {.cell hash='index_cache/html/get-album-function_8d435baf9ff5054c8d2363e4bc5c13d6'}

```{.r .cell-code}
getAlbum <- function(row) {
    mburl <- sprintf(
        'https://beta.musicbrainz.org/ws/2/release/?query=artist:%s+release:%s+AND+status:official+AND+format:"Digital%%20Media"&inc=release-group&limit=1',
        curlEscape(row$artist_name),
        curlEscape(row$release_name)
    )
    Sys.sleep(0.25)
    groupData <- read_xml(mburl)
    xml_ns_strip(groupData)
    release <- xml_find_first(groupData, "//release[@ns2:score=100]")
    xml_ns_strip(release)
    # If it is empty
    if (class(release) == "xml_missing") {
        release <- xml_new_document() %>% xml_add_child("")
    }
    # Go with the earliest release date given.
    date <- xml_text(xml_find_first(release, "//date"))
    artistId <- xml_text(xml_find_first(release, "//artist/@id"))
    df <- data.frame(date, artistId, stringsAsFactors = FALSE)
    colnames(df) <- c("date", "artistId")
    return(df)
}
```
:::

::: {.cell hash='index_cache/html/recent-albums_c2a97fcc43efbf1153a6096711569f16'}

```{.r .cell-code}
recentAlbums <- topAlbums %>%
    filter(n > 100) %>%
    by_row(..f = getAlbum, .to = ".out") %>%
    unnest(cols = c(.out))

recentAlbums %>%
    filter(str_detect(date, "2018")) %>%
    dplyr::select(artist_name, release_name, n, date) %>%
    filter(n > 75)
```

::: {.cell-output-display}
::: {.kable-table}

|artist_name      |release_name                    |   n|date       |
|:----------------|:-------------------------------|---:|:----------|
|Kacey Musgraves  |Golden Hour                     | 247|2018-03-30 |
|Clarence Clarity |THINK: PEACE                    | 119|2018-10-04 |
|SOPHIE           |OIL OF EVERY PEARL'S UN-INSIDES | 119|2018-06-15 |
|Amnesia Scanner  |Another Life                    | 118|2018-09-07 |
|Troye Sivan      |Bloom                           | 118|2018-08-31 |
|IDLES            |Joy as an Act of Resistance.    | 103|2018-08-31 |

:::
:::
:::


### Minutes streamed {#minutes-streamed}

Initially I considered a brute-force approach to this problem;
however, it does not seem a good use of resources to get the
length for every single song. Instead I'll write a function
to grab lengths for songs...


::: {.cell hash='index_cache/html/get-length-function_e000919ebae5af70137938265fd4f029'}

```{.r .cell-code}
getLengths <- function(row) {
    song_stripped <- trimws(sub("\\(.*\\)", "", row$track_name))
    mburl <- sprintf(
        "https://beta.musicbrainz.org/ws/2/recording/?query=artist:%s+AND+recording:%s&limit=2",
        curlEscape(row$artist_name),
        curlEscape(song_stripped)
    )
    # To comply with the rate limit.
    Sys.sleep(0.5)
    albumData <- read_xml(mburl)
    xml_ns_strip(albumData)
    length <- xml_integer(xml_find_first(albumData, "//length"))
    return(length)
}
```
:::


...and sample 100 of my streams.


::: {.cell hash='index_cache/html/len-sample_2f1988a937555b2c31e5d0c65a248b57'}

```{.r .cell-code}
set.seed(425368203)
len_sample <- recentPlays %>%
    sample_n(100) %>%
    by_row(..f = getLengths, .to = "length") %>%
    unnest(cols = c(length))
```
:::


This gives me a reasonable mean length.


::: {.cell hash='index_cache/html/mean-len_8a69a2bd31f388a3da708232644c0efa'}

```{.r .cell-code}
mean_len <- len_sample %>%
    dplyr::summarize(Mean = mean(length, na.rm = T))
mean_len
```

::: {.cell-output-display}
::: {.kable-table}

|     Mean|
|--------:|
| 229878.5|

:::
:::
:::


Which I can use to estimate the total for the population.


::: {.cell hash='index_cache/html/mins_4fe83b2dc4cf63a8c687a5fe3e218eb0'}

```{.r .cell-code}
mins <- nrow(recentPlays) * mean(as.numeric(mean_len)) / 60000
mins
```

::: {.cell-output .cell-output-stdout}

```
[1] 50858.81
```


:::
:::


#### Top Genre {#top-genre}

Observation: the top quartile of artists make up the vast
majority of my streams this year.


::: {.cell hash='index_cache/html/unnamed-chunk-14_b5f6437e6f305b88ed1823fd9d9daa7a'}

```{.r .cell-code}
top_artist_ids <- recentAlbums %>%
    group_by(artistId) %>%
    filter(!is.na(artistId)) %>%
    summarize(Sum = sum(n)) %>%
    arrange(desc(Sum))
top_artist_ids %>%
    summarize(sum(Sum))
```

::: {.cell-output-display}
::: {.kable-table}

| sum(Sum)|
|--------:|
|     2294|

:::
:::
:::


Conclusion: This is a good time to use a sample again.


::: {.cell hash='index_cache/html/unnamed-chunk-15_b7628468945fb60e87c4198bdda72729'}

```{.r .cell-code}
fetchGenres <- function(row) {
    mburl <- sprintf(
        "https://beta.musicbrainz.org/ws/2/artist/%s?inc=genres",
        row$artistId
    )
    Sys.sleep(0.25)
    groupData <- read_xml(mburl)
    xml_ns_strip(groupData)
    genres <- xml_text(xml_find_all(groupData, "//genre/name"))
    return(genres)
}
```
:::

::: {.cell hash='index_cache/html/top-genre_77002818e4f69bae8d95a4a2be37c148'}

```{.r .cell-code}
top_genre_ids <- top_artist_ids %>%
    by_row(..f = fetchGenres, .to = "Genres") %>%
    unnest()
topGenres <- top_genre_ids %>%
    group_by(Genres) %>%
    summarize(Sum = sum(Sum)) %>%
    arrange(desc(Sum))
topGenres %>% head()
```

::: {.cell-output-display}
::: {.kable-table}

|Genres     |  Sum|
|:----------|----:|
|pop        | 1458|
|dance-pop  | 1196|
|electropop | 1195|
|synth-pop  | 1081|
|pop rock   |  819|
|electronic |  568|

:::
:::
:::


## Creating the graphic {#creating-the-graphic}


::: {.cell .preview-image hash='index_cache/html/unnamed-chunk-17_d191e6c2c783e242c2a97fe363fa104f'}

```{.r .cell-code}
library("ggpubr")
library("png")
library("raster")

myTheme <- ttheme(
    colnames.style = colnames_style(color = "white", fill = "#8cc257", linewidth = 0),
    tbody.style = tbody_style(
        color = "white", linewidth = 0,
        fill = "#8cc257"
    )
)

bgTheme <- theme(
    plot.background = element_rect(fill = "#8cc257", color = "#8cc257"),
    panel.border = element_blank(),
)

top_artist_names <- top_artists$artist_name %>% head()

artistTable <- ggtexttable(
    top_artist_names,
    rows = NULL,
    theme = myTheme, cols = c("Top Artists")
) + bgTheme

trackTable <- ggtexttable(
    top_songs$track_name,
    rows = NULL,
    theme = myTheme, cols = c("Top Songs")
) + bgTheme

minutes <- as_ggplot(text_grob(paste("Minutes Listened", toString(round(mins)), "", "Top Genre", toString(topGenres[1, 1]), sep = "\n"), color = "white")) + bgTheme

img <- readPNG("images/albums.png")

im_A <- ggplot() +
    background_image(img[1:250, 1:250, 1:3]) +
    theme(plot.margin = margin(t = .5, l = .5, r = .5, b = .5, unit = "cm")) +
    bgTheme

ggarrange(im_A, artistTable, minutes, trackTable, ncol = 2, nrow = 2)
```

::: {.cell-output-display}
![](index_files/figure-html/unnamed-chunk-17-1.png){width=576}
:::
:::
