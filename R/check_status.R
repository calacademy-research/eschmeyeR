#' Check the Taxonomic Status of a Query Name
#'
#' @description
#' `check_status()` searches Eschmeyer's Catalog of Fishes for records
#' matching a given query term and returns the taxonomic status (e.g., *Valid*,
#' *Synonym*, *Uncertain*) associated with that name.
#'
#' @param query character. A taxon name or string used to search Eschmeyer's Catalog of Fishes.
#'
#' @details
#' If an exact match to a scientific name is found, the function returns `"Valid"`.
#' Otherwise, it returns the taxonomic status associated with the best matching species entry.
#' The function is case-insensitive and returns the status as a character
#' vector. If multiple matches occur, multiple statuses may be returned.
#'
#' @return
#' A character vector indicating the taxonomic status of the query
#' (e.g., `"Valid"`, `"Synonym"`, `"Uncertain"`). If no matches are found,
#' an empty character vector may be returned.
#'
#' @examples
#' check_status("Astyanax bimaculatus")
#'
#' @seealso [search_cas()]
#'
#' @export
check_status <- function(query){

  # search for species records matching the query term
  records <- search_cas(query, "species")

  records <- records |>
    dplyr::mutate(species= dplyr::case_when(
      !is.na(subgenus) ~ stringr::str_c(genus, subgenus, specificEpithet, sep = " "),
      !is.na(infraspecificEpithet) ~ stringr::str_c(genus, specificEpithet, infraspecificEpithet, sep= " "),
      !is.na(subgenus) & !is.na(infraspecificEpithet) ~ stringr::str_c(genus, subgenus, specificEpithet, infraspecificEpithet, sep= " "),
      .default= stringr::str_c(genus, specificEpithet, sep= " ")))

  # check if query is a valid name
  check_status <- grepl(query, unique(records$scientificName), ignore.case = TRUE)

  if(isTRUE(check_status)){

    status <- "Valid"

  } else {

    status <- dplyr::pull(records, taxonomicStatus)[grepl(query, dplyr::pull(records, species), ignore.case = TRUE)]

    }

  return(status)

}
