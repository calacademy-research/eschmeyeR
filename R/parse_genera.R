parse_genera <- function(record){
  
  # pattern to search
  pattern <- paste0("^([A-Z][a-z]+)", # 1 genus
                    "\\s+(.+?)\\s",   # 2 author
                    "(\\d{4})")       # 3 year
                     
  # run regex over record
  m <- stringr::str_match(record, pattern)
  
  # make a tibble
  df <- tibble::tibble(record= m[, 1],
                       genus= m[, 2],
                       scientificNameAuthorship= m[, 3],
                       namePublishedInYear= m[, 4])
  # extract gender
  gender <- stringr::str_extract(record, "\\b(Masc\\.|Fem\\.?|Feminine\\.|Neut\\.?|Neuter\\.)")
  
  # extract family
  genus_family <- stringr::str_match(record, "([A-Z][a-zA-Z]+idae):\\s*([A-Z][a-zA-Z]+inae)\\.")
  
  # extract status
  cur_status <- stringr::str_match(record, "Current status:\\s*(.*?)\\.")[, 2]
  
  genus_status <- stringr::str_split_fixed(cur_status, " ", 2)[, 1]
  
  cur_name <- stringr::str_split_fixed(cur_status, " ", 2)[, 2]
  
  cur_name <- stringr::str_remove(cur_name, "[a-z]+\\s")
  
  # append gender, family, subfamily and genus status
  df <- df |>
    dplyr::mutate(gender= gender,
                  family= genus_family[, 2],
                  subfamily= genus_family[, 3],
                  taxonomicStatus= genus_status)
                  
  
  return(df)
}

