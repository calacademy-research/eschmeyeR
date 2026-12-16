# Rows of the tables returned by search_cas(), made from the records of the ECoF Data API.

# Character value of a field of a record: NA when the field is null or empty.
chr <- function(x) {
  if (is.null(x) || !nzchar(trimws(as.character(x)))) {
    return(NA_character_)
  }
  trimws(as.character(x))
}

# The catalog's habitat words for a species record, in the order the catalog prints them.
habitat_text <- function(habitat) {
  words <- c(freshwater = "freshwater", brackish = "brackish", marine = "marine")
  found <- words[vapply(names(words), function(n) isTRUE(habitat[[n]]), logical(1))]
  if (length(found) == 0) {
    return(NA_character_)
  }
  paste(found, collapse = ", ")
}

# One species-group name. `described_in` is what the name was described in: a genus ("Salmo"), a
# genus with a subgenus ("Salmo (Trutta)"), or, for a name described as a subspecies or variety,
# a genus and species ("Salmo trutta").
species_row <- function(x) {
  described_in <- chr(x$described_in)
  genus <- stringr::str_match(described_in, "^([A-Z][\\p{L}'-]+)")[, 2]
  subgenus <- stringr::str_match(described_in, "\\(([^)]+)\\)")[, 2]
  words <- strsplit(described_in, "\\s+")[[1]]
  words <- words[!grepl("^\\(", words)]
  described_under <- if (length(words) >= 2) words[2] else NA_character_
  epithet <- chr(x$epithet)
  tibble::tibble(
    record = paste(stats::na.omit(c(paste0(epithet, ","), described_in, chr(x$author), chr(x$year))), collapse = " "),
    # the current name with its author, as the catalog's "Current status" line gives them
    scientificName = paste(stats::na.omit(c(chr(x$current_name), chr(x$current_author))), collapse = " "),
    taxonomicStatus = chr(x$status),
    family = chr(x$family),
    subfamily = chr(x$subfamily),
    genus = genus,
    subgenus = subgenus,
    specificEpithet = if (is.na(described_under)) epithet else described_under,
    infraspecificEpithet = if (is.na(described_under)) NA_character_ else epithet,
    scientificNameAuthorship = chr(x$author),
    namePublishedInYear = chr(x$year),
    habitat = habitat_text(x$habitat)
  )
}

# One genus-group name. The gender is written as the catalog's page writes it.
genus_row <- function(x) {
  gender <- c(m = "Masc.", f = "Fem.", n = "Neut.")[chr(x$gender)]
  tibble::tibble(
    record = paste(stats::na.omit(c(chr(x$name), chr(x$author), chr(x$year))), collapse = " "),
    genus = chr(x$name),
    scientificNameAuthorship = chr(x$author),
    namePublishedInYear = chr(x$year),
    gender = unname(gender),
    family = chr(x$family),
    subfamily = chr(x$subfamily),
    taxonomicStatus = chr(x$status)
  )
}
