parse_species <- function(record){

  # pattern to search
  pattern <- paste0(
    "^([^,]+),\\s+",                              # 1 epithet before comma
    "([A-Z][\\p{L}'-]+(?:\\s*\\([^)]*\\))?)\\s+", # 2 genus [+ optional (subgenus)]
    "(.*?)(?=\\s+\\d{4}:)\\s+",                   # 3 species+author OR author (non-greedy) - lookahead for year
    "(\\d{4}):(\\d+|\\[\\d+\\])"                  # 4 year 5 page (digits or [digits])
  )

  # run regex over record
  m <- stringr::str_match(record, pattern)

  if(is.na(m[1,1])){

    cli::cli_abort("Failed to find regex matches for this record.")

  }

  # make a tibble
  df <- tibble::tibble(record= m[, 1],
                       genus_sub= m[, 3],
                       specificEpithet= m[, 2],
                       species_auth= m[, 4],
                       namePublishedInYear= m[, 5]) |>
    # split genus and subgenus if any
    dplyr::mutate(genus= stringr::str_match(.data$genus_sub, "^([A-Z][\\p{L}'-]+)")[,2],
                  subgenus = stringr::str_match(.data$genus_sub, "\\(([^)]+)\\)")[,2]) |>
    # split author and subspecies if any
    dplyr::mutate(species_detected = stringr::str_match(.data$species_auth, "^([a-z][\\p{L}'-]+)")[,2],
                  infraspecificEpithet= NA_character_,
                  scientificNameAuthorship = dplyr::if_else(!is.na(.data$species_detected) & .data$species_detected != "",
                                                            stringr::str_trim(sub("^\\S+\\s*", "", .data$species_auth)),
                                                            .data$species_auth),
                  scientificNameAuthorship = dplyr::if_else(.data$scientificNameAuthorship == "",
                                                            NA_character_,
                                                            .data$scientificNameAuthorship))

  # if any subspecies
  if(!is.na(df$species_detected)){

    df <- df |>
      dplyr::mutate(infraspecificEpithet= .data$specificEpithet,
                    specificEpithet= .data$species_detected)

  }

  # extract species status
  cur_status <- stringr::str_match(record, "Current status:\\s*(.*?)\\.")[, 2]

  spp_status <- stringr::str_split_fixed(cur_status, " ", 2)[, 1]

  cur_name <- stringr::str_split_fixed(cur_status, " ", 2)[, 2]

  cur_name <- stringr::str_remove(cur_name, "[a-z]+\\s")

  # extract family and subfamily
  spp_family <- stringr::str_match(record, "([A-Z][a-z]+idae)(?::\\s*([A-Z][a-z]+inae))?\\.")

  # extract habitat
  spp_habitat <- stringr::str_match(record, "Habitat:\\s*(.*?)\\.")[, 2]

  # append species status, family and habitat and select columns
  df <- df |>
    dplyr::mutate(scientificName= cur_name,
                  taxonomicStatus= spp_status,
                  family= spp_family[, 2],
                  subfamily= spp_family[, 3],
                  habitat= spp_habitat)

  # select columns
  df <- df |>
    dplyr::select("record",
                  "scientificName",
                  "taxonomicStatus",
                  "family",
                  "subfamily",
                  "genus",
                  "subgenus",
                  "specificEpithet",
                  "infraspecificEpithet",
                  "scientificNameAuthorship",
                  "namePublishedInYear",
                  "habitat")

  return(df)

}
