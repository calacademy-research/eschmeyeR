
<!-- README.md is generated from README.Rmd. Please edit that file -->

## `eschmeyeR`: An R Interface for Eschmeyer’s Catalog of Fishes.

<!-- badges: start -->

<!-- badges: end -->

This package contains functions to search Eschmeyer's Catalog of Fishes through the
ECoF Data API of the California Academy of Sciences and returns the records in a tabular format.
An API key is required (see Access).

## Installation

You can install the development version of eschmeyeR from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("pedrosenna/eschmeyeR")
```

## Access

`eschmeyeR` reads the Catalog through the ECoF Data API of the California Academy of Sciences
(<https://collections.calacademy.org/ecof/data/docs>). The Catalog's web pages are no longer read.

1. Request a key at <https://collections.calacademy.org/ecof/data/>. A code is emailed to you; enter it on
   the page that follows the form. A key is valid for one year and is renewed with a code sent by email.
2. Set the key in the environment variable `ECOF_API_KEY`, for example in `~/.Renviron`, or for one session:

```r
Sys.setenv(ECOF_API_KEY = "ecof_...")
```

| Access level | Requests per minute | Requests per day | Records in any 30 days | Issued |
|---|---|---|---|---|
| Researcher | 60 | 1,000 | 5,000 | When you confirm your email address |
| Project | 120 | 20,000 | 100,000 | After review by Academy staff |

A record is one name. It counts once a day, however many times it is returned that day. `search_cas()` with
`"species"` uses one request and as many records as the Catalog has names for the query (1 for
*Astyanax lacustris*, 55 for *Salmo trutta*). `"species_genus"`, `"species_family"` and `"genera_family"` use
one request for every 500 names. `check_status()` makes one `"species"` search. When the limit of requests
per minute is reached the functions wait for the next minute; a daily or 30-day limit stops the function
with the message of the API.

## Examples

### `species`: Search for species records matching the query term:

``` r
search_cas("astyanax lacustris", "species")
#> # A tibble: 5 × 12
#>   record          scientificName taxonomicStatus family subfamily genus subgenus
#>   <chr>           <chr>          <chr>           <chr>  <chr>     <chr> <chr>   
#> 1 jacuhiensis, T… Astyanax lacu… Synonym         Acest… Acestror… Tetr… <NA>    
#> 2 lacustris, Tet… Astyanax lacu… Valid           Acest… Acestror… Tetr… <NA>    
#> 3 altiparanae, A… Astyanax lacu… Synonym         Acest… Acestror… Asty… <NA>    
#> 4 paraguayensis,… Astyanax lacu… Synonym         Acest… Acestror… Asty… Poecilu…
#> 5 asuncionensis,… Astyanax lacu… Synonym         Acest… Acestror… Asty… <NA>    
#> # ℹ 5 more variables: specificEpithet <chr>, infraspecificEpithet <chr>,
#> #   scientificNameAuthorship <chr>, namePublishedInYear <chr>, habitat <chr>
```

### `species_genus`: Retrieve all species belonging to a genus:

``` r
search_cas("astyanax", "species_genus")
#> # A tibble: 155 × 12
#>   record          scientificName taxonomicStatus family subfamily genus subgenus
#>   <chr>           <chr>          <chr>           <chr>  <chr>     <chr> <chr>   
#> 1 abramis, Tetra… Astyanax abra… Valid           Acest… Acestror… Tetr… <NA>    
#> 2 acatlanensis, … Astyanax acat… Valid           Acest… Acestror… Asty… <NA>    
#> 3 aeneus, Tetrag… Astyanax aene… Valid           Acest… Acestror… Tetr… <NA>    
#> 4 albeolus, Asty… Astyanax orst… Synonym         Acest… Acestror… Asty… <NA>    
#> 5 alosa, Tetrago… Astyanax maxi… Synonym         Acest… Acestror… Tetr… <NA>    
#> # ℹ 150 more rows
#> # ℹ 5 more variables: specificEpithet <chr>, infraspecificEpithet <chr>,
#> #   scientificNameAuthorship <chr>, namePublishedInYear <chr>, habitat <chr>
```

### `species_family`: Retrieve all species belonging to a family:

``` r
search_cas("characidae", "species_family")
#> # A tibble: 302 × 12
#>   record          scientificName taxonomicStatus family subfamily genus subgenus
#>   <chr>           <chr>          <chr>           <chr>  <chr>     <chr> <chr>   
#> 1 acutus, Acestr… Acestrocephal… Valid           Chara… Characin… Aces… <NA>    
#> 2 affinis, Anacy… Roeboides aff… Valid           Chara… Characin… Anac… <NA>    
#> 3 affinis, Aphyo… Aphyocharax a… Synonym         Chara… Aphyocha… Aphy… <NA>    
#> 4 affinis, Pseud… Pseudocheirod… Synonym         Chara… Cheirodo… Pseu… <NA>    
#> 5 agassizii, Chi… Aphyocharax a… Valid           Chara… Aphyocha… Chir… <NA>    
#> # ℹ 297 more rows
#> # ℹ 5 more variables: specificEpithet <chr>, infraspecificEpithet <chr>,
#> #   scientificNameAuthorship <chr>, namePublishedInYear <chr>, habitat <chr>
```

### `genera_family`: Retrieve all genera belonging to a family:

``` r
search_cas("characidae", "genera_family")
#> # A tibble: 65 × 8
#>   record          genus scientificNameAuthor…¹ namePublishedInYear gender family
#>   <chr>           <chr> <chr>                  <chr>               <chr>  <chr> 
#> 1 Acanthocharax … Acan… Eigenmann [C. H.]      1912                Masc.  Chara…
#> 2 Acestrocephalu… Aces… Eigenmann [C. H.]      1910                Masc.  Chara…
#> 3 Acinocheirodon… Acin… Malabarba [L. R.] & W… 1999                Masc.  Chara…
#> 4 Amazonichthys … Amaz… Esguícero [A. L. H.] … 2023                Masc.  Chara…
#> 5 Amblystilbe Fo… Ambl… Fowler [H. W.]         1940                Fem.   Chara…
#> # ℹ 60 more rows
#> # ℹ abbreviated name: ¹​scientificNameAuthorship
#> # ℹ 2 more variables: subfamily <chr>, taxonomicStatus <chr>
```

### `check_status`: Check a Taxonomic Status of a Query name

``` r
check_status("astyanax lacustris")
#> [1] "Valid"

check_status("salmo trutta")
#> [1] "Valid"
```

### Summary Statistics

Using `eschmeyeR` we can also generate the accumulation curve of the
valid genera of Characidade *sensu lato* of [Melo *et al.*
2024](https://doi.org/10.1093/zoolinnean/zlae101):

``` r

library(tidyverse)

# characidae sensu lato
chara_sl <- c("Acestrorhamphidae", "Characidae", "Spintherobolidae", "Stevardiidae")

# search for genera in each family
genus_records <- purrr::map(chara_sl, search_cas, "genera_family") |>
  purrr::list_rbind()

# counts the number of genera described per year
genus_counts <- genus_records |>
  dplyr::filter(taxonomicStatus == "Valid") |>
  dplyr::group_by(namePublishedInYear) |>
  dplyr::tally() |>
  dplyr::mutate(counts= cumsum(n),
                namePublishedInYear= as.numeric(namePublishedInYear))

# plot
ggplot(genus_counts, aes(x= namePublishedInYear, y= counts))+
  geom_path(linewidth= 1, colour= "grey30")+
  geom_vline(xintercept = c(1900, 1955), linetype= "dashed")+
  scale_x_continuous(limits= c(1770, 2025), n.breaks = 20, expand = c(0,0))+
  scale_y_continuous(limits= c(0, 150), n.breaks = 20)+
  labs(title = "Descriptions of Genera-Characidae Sensu Lato",
       x= "Year of Description",
       y = "Valid Genera")+
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size= 10),
        axis.text.y = element_text(size= 10),
        axis.ticks = element_blank(),
        axis.title = element_text(size= 12),
        panel.background = element_blank(),
        panel.grid.major = element_line(colour= "grey80"),
        panel.border = element_rect(colour = "grey80"))
```

<img src="man/figures/README-unnamed-chunk-8-1.png" width="100%" />

## Current contributors

- [Pedro S. Bittencourt](https://github.com/pedrosenna)

## Meta

- Please [report here any issues or bugs or
  suggestions](https://github.com/pedrosenna/eschmeyeR/issues).
- License: MIT.
- Get citation information for `eschmeyeR` in R by running
  `citation(package='eschmeyeR')`.
