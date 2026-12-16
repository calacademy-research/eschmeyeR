#' Check the Taxonomic Status of a Query Name
#'
#' @description
#' `check_status()` searches Eschmeyer's Catalog of Fishes for records
#' matching a given query term and returns the taxonomic status (e.g., *Valid*,
#' *Synonym*, *Uncertain*) associated with that name.
#'
#' @param query character. A species name (genus and species) used to search Eschmeyer's Catalog of Fishes
#' through the ECoF Data API. An API key is required; see [search_cas()].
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
#' @examplesIf nzchar(Sys.getenv("ECOF_API_KEY"))
#' check_status("Astyanax bimaculatus")
#'
#'
#' @export
check_status <- function(query){

  # search for species records matching the query term
  records <- search_cas(query, "species")

  records <- records |>
    dplyr::mutate(species= dplyr::case_when(
      !is.na(.data$subgenus) ~ stringr::str_c(.data$genus, .data$subgenus, .data$specificEpithet, sep = " "),
      !is.na(.data$infraspecificEpithet) ~ stringr::str_c(.data$genus, .data$specificEpithet, .data$infraspecificEpithet, sep= " "),
      !is.na(.data$subgenus) & !is.na(.data$infraspecificEpithet) ~ stringr::str_c(.data$genus, .data$subgenus, .data$specificEpithet, .data$infraspecificEpithet, sep= " "),
      .default= stringr::str_c(.data$genus, .data$specificEpithet, sep= " ")))

  # check if query is a valid name
  check_status <- grepl(query, unique(records$scientificName), ignore.case = TRUE)

  if(isTRUE(check_status)){

    status <- "Valid"

  } else {

    status <- dplyr::pull(records, "taxonomicStatus")[grepl(query, dplyr::pull(records, "species"), ignore.case = TRUE)]

    }

  return(status)

}

