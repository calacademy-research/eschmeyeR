query_cas <- function(query, type){

  baseurl <- "https://researcharchive.calacademy.org/research/ichthyology/catalog/fishcatget.asp?"

  type <- match.arg(type, c("genera_family","species_family","species_genus", "species"))

  switch(type,
         `genera_family` = {

           url <- glue::glue("{baseurl}tbl=genus&family={query}")

           },
         `species_family` = {

           url <- glue::glue("{baseurl}tbl=species&family={query}")

           },
         `species_genus` = {

           url <- glue::glue("{baseurl}tbl=species&genus={query}")

           },
         `species` = {

           query <- stringr::str_split(query, pattern = " ", simplify = TRUE)

           url <- glue::glue("{baseurl}tbl=species&genus={query[1]}&species={query[2]}")

           }

         )

  return(url)

}

