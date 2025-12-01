#' Search Eschmeyer's Catalog of Fishes
#'
#' @description
#' `search_cas()` searches Eschmeyer's Catalog of Fishes for a user-supplied
#' query and returns all matching records. The function retrives data directly from
#' the Catalog's web inferface.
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
#' This function queries Eschmeyer's Catalog of Fishes using its public web
#' interface and parses the resulting HTML with [rvest][rvest::read_html].
#' An active internet connection is required for the function to work properly.
#'
#' @examples
#' # Search for a species by name
#' result <- search_cas(query= "astyanax lacustris", type= "species")
#' print(result)
#'
#' @references
#' Fricke, R., Eschmeyer, W. N. & Van der Laan, R. (eds) 2025.
#' ESCHMEYER'S CATALOG OF FISHES: GENERA, SPECIES, REFERENCES.
#' (http://researcharchive.calacademy.org/research/ichthyology/catalog/fishcatmain.asp).
#' Electronic version accessed 29 Nov 2025.
#'
#' @export
search_cas <- function(query, type){

  # create url
  url <- query_cas(query, type)

  # search for query
  search_res <- rvest::read_html(url)

  # extract records
  records <- search_res |>
    rvest::html_elements(css= "p.result") |>
    rvest::html_text()

  # parse records by its type
  if(type == "genera_family") {

    results <- if(length(records) == 1){

      parse_genera(records)

    } else if(length(records) > 1) {

      purrr::map(records, parse_genera) |>
        purrr::list_rbind()

    } else {

      cli::cli_abort("No matches found!")

    }

  } else{

    results <- if(length(records) == 1){

      parse_species(records)

    } else if(length(records) > 1) {

      purrr::map(records, parse_species) |>
        purrr::list_rbind()

    } else {

      cli::cli_abort("No matches found!")

    }
  }

  return(results)

}

