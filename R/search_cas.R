#' Search Eschmeyer's Catalog of Fishes
#'
#' @description
#' `search_cas()` searches Eschmeyer's Catalog of Fishes for a user-supplied
#' query and returns all matching records. The function reads the Catalog through
#' the ECoF Data API of the California Academy of Sciences.
#'
#' @param query character. A search term to be passed to Eschmeyer's Catalog of Fishes.
#' @param type character. Specifies which section of the Catalog to query. Available options are:
#' \itemize{
#'    \item "species": Search for species records matching the query term.
#'    \item "species_genus": Retrieve all species belonging to a genus.
#'    \item "species_family": Retrieve all species belonging to a family.
#'    \item "genera_family": Retrieve all genera belonging to a family.
#' }
#'
#' @return
#' A [tbl_df][tibble::tbl_df] containing the results returned from the Catalog.
#'
#' @details
#' This function queries Eschmeyer's Catalog of Fishes through the ECoF Data API
#' (<https://collections.calacademy.org/ecof/data/docs>). An internet connection and
#' an API key are required. Request a key at <https://collections.calacademy.org/ecof/data/>
#' and set it in the environment variable `ECOF_API_KEY`, e.g.
#' `Sys.setenv(ECOF_API_KEY = "ecof_...")`. The environment variable `ECOF_API_URL`
#' changes the address of the API.
#'
#' `"species"` calls `/v1/species?genus=&species=`, `"species_genus"` calls
#' `/v1/species?genus=`, `"species_family"` calls `/v1/species?family=` and
#' `"genera_family"` calls `/v1/genera?family=`. A list of more than 500 names is
#' read in several requests. Each name returned counts once a day towards the
#' record limit of the key.
#'
#' The columns are those of the versions that read the Catalog's web pages. `record`
#' holds the epithet, genus, author and year of the original description; it no longer
#' holds the page number.
#'
#' @examplesIf nzchar(Sys.getenv("ECOF_API_KEY"))
#' # Search for a species by name
#' result <- search_cas(query= "astyanax lacustris", type= "species")
#' print(result)
#'
#' @references
#' Fricke, R., Eschmeyer, W. N. & Van der Laan, R. (eds) 2026.
#' ESCHMEYER'S CATALOG OF FISHES: GENERA, SPECIES, REFERENCES.
#' (http://researcharchive.calacademy.org/research/ichthyology/catalog/fishcatmain.asp).
#' Electronic version accessed 16 Dec 2026.
#'
#' @export
search_cas <- function(query, type){

  type <- match.arg(type, c("genera_family","species_family","species_genus", "species"))

  query <- stringr::str_squish(query)

  # request the records
  records <- switch(type,
                    `genera_family` = ecof_get_all("genera", list(family = query)),
                    `species_family` = ecof_get_all("species", list(family = query)),
                    `species_genus` = ecof_get_all("species", list(genus = query)),
                    `species` = {

                      words <- stringr::str_split(query, pattern = " ", simplify = TRUE)

                      if(ncol(words) < 2){

                        cli::cli_abort("A species query needs a genus and a species name, e.g. {.val astyanax lacustris}.")

                      }

                      ecof_get_all("species", list(genus = words[1], species = words[2]))

                    })

  if(length(records) == 0){

    cli::cli_abort("No matches found!")

  }

  # one row per record, by its type
  results <- if(type == "genera_family") {

    purrr::map(records, genus_row) |>
      purrr::list_rbind()

  } else {

    purrr::map(records, species_row) |>
      purrr::list_rbind()

  }

  return(results)

}
