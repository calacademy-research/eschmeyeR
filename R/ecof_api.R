#' Base URL of the ECoF Data API
#'
#' @details Internal function. The URL is taken from the environment variable ECOF_API_URL, or is the California Academy of Sciences server when the variable is not set.
#' @return Character vector of length one without a trailing slash
#' @noRd

ecof_api_url <- function() {
  url <- Sys.getenv("ECOF_API_URL")
  if (!nzchar(url)) {
    url <- "https://collections.calacademy.org/ecof/data"
  }
  return(sub("/+$", "", url))
}

#' ECoF Data API key
#'
#' @details Internal function. The key is taken from the environment variable ECOF_API_KEY.
#' @return Character vector of length one
#' @noRd

ecof_api_key <- function() {
  key <- Sys.getenv("ECOF_API_KEY")
  if (!nzchar(key)) {
    stop("No ECoF Data API key found. Request a key at https://collections.calacademy.org/ecof/data/ and set it in the environment variable ECOF_API_KEY, e.g. Sys.setenv(ECOF_API_KEY = \"ecof_...\"). See the section Access in the README.", call. = FALSE)
  }
  return(key)
}

#' User agent sent with each request
#' @noRd

ecof_user_agent <- function() {
  return(paste0("eschmeyeR/", utils::packageVersion("eschmeyeR"), " (ECoF Data API)"))
}

#' Error body of an ECoF Data API response
#'
#' @param response An httr response.
#' @return The list in the field error of the body, or an empty list if the body has none
#' @noRd

ecof_error <- function(response) {
  error <- tryCatch(jsonlite::fromJSON(httr::content(response, as = "text", encoding = "UTF-8"), simplifyVector = FALSE)$error,
                    error = function(cond) {return(NULL)})
  if (is.null(error)) {
    return(list())
  }
  return(error)
}

#' Stop on an ECoF Data API error
#'
#' @param response An httr response with a status of 400 or more.
#' @details Internal function. Stops with the HTTP status and the message returned by the API.
#' @noRd

ecof_stop <- function(response) {
  status <- httr::status_code(response)
  error <- ecof_error(response)
  msg <- paste0("ECoF Data API request failed (HTTP ", status, "): ", error$message)
  if (status == 401) {
    msg <- paste0(msg, " Request a key at https://collections.calacademy.org/ecof/data/ and set it in the environment variable ECOF_API_KEY.")
  }
  if (status == 429 && !is.null(error$retry_after)) {
    msg <- paste0(msg, " Retry in ", error$retry_after, " seconds")
    if (!is.null(error$available_on)) {
      msg <- paste0(msg, " (", error$available_on, ")")
    }
    msg <- paste0(msg, ".")
  }
  stop(msg, call. = FALSE)
}

#' Seconds to wait until the next minute of the per-minute request limit
#'
#' @param response An httr response.
#' @return Numeric, at least 1
#' @noRd

ecof_wait_seconds <- function(response) {
  reset <- suppressWarnings(as.numeric(httr::headers(response)[["x-ratelimit-reset"]]))
  if (length(reset) == 1 && !is.na(reset)) {
    return(max(reset - as.numeric(Sys.time()) + 1, 1))
  }
  retry <- suppressWarnings(as.numeric(ecof_error(response)$retry_after))
  if (length(retry) == 1 && !is.na(retry)) {
    return(max(retry, 1))
  }
  return(60)
}

#' Wait the given number of seconds
#'
#' @details Internal function, separate so that tests can replace it.
#' @noRd

ecof_sleep <- function(seconds) {
  Sys.sleep(seconds)
}

#' Perform one HTTP GET request to the ECoF Data API
#'
#' @param url Character. Full URL of the endpoint.
#' @param query Named list of query parameters.
#' @details Internal function, separate from ecof_get so that tests can replace it.
#' @return An httr response
#' @noRd

ecof_http_get <- function(url, query) {
  return(httr::GET(url = url, query = query,
                   httr::add_headers(`X-API-Key` = ecof_api_key()),
                   httr::user_agent(ecof_user_agent())))
}

#' Send a GET request to the ECoF Data API
#'
#' @param path Character. Endpoint below /v1/, e.g. "species" or "families".
#' @param query Named list of query parameters.
#' @details Internal function. When the last request allowed in the current minute has been used, or the API refuses a request with the per-minute limit, the function waits for the next minute. A refusal under the daily or 30-day limit stops with the message of the API and is not repeated.
#' @return The parsed JSON response as a list
#' @noRd

ecof_get <- function(path, query = list()) {
  repeat {
    response <- ecof_http_get(paste0(ecof_api_url(), "/v1/", path), query)
    status <- httr::status_code(response)
    if (status == 429 && identical(ecof_error(response)$code, "requests_per_minute")) {
      wait <- ecof_wait_seconds(response)
      message("ECoF Data API limit of requests per minute reached, waiting ", ceiling(wait), " seconds")
      ecof_sleep(wait)
      next
    }
    if (status >= 400) {
      ecof_stop(response)
    }
    break
  }
  if (identical(httr::headers(response)[["x-ratelimit-remaining"]], "0")) {
    wait <- ecof_wait_seconds(response)
    message("ECoF Data API limit of ", httr::headers(response)[["x-ratelimit-limit"]], " requests per minute reached, waiting ", ceiling(wait), " seconds")
    ecof_sleep(wait)
  }
  return(jsonlite::fromJSON(httr::content(response, as = "text", encoding = "UTF-8"), simplifyVector = FALSE))
}

#' Retrieve every page of a list from the ECoF Data API
#'
#' @param path Character. Endpoint below /v1/ that returns its records in pages, e.g. "species" or "genera".
#' @param query Named list of query parameters.
#' @param per.page Numeric. Records per request; the API allows at most 500.
#' @return List with one element per record
#' @noRd

ecof_get_all <- function(path, query = list(), per.page = 500) {
  results <- list()
  page <- 1
  repeat {
    current <- ecof_get(path, query = c(query, list(page = page, per_page = per.page)))
    results <- c(results, current$results)
    if (length(current$results) == 0 || length(results) >= current$total) {
      break
    }
    page <- page + 1
  }
  return(results)
}

#' Character value of a field of an ECoF Data API record
#'
#' @param x A field of a parsed JSON record.
#' @return Character vector of length one, NA if the field is null or empty
#' @noRd

ecof_chr <- function(x) {
  if (is.null(x) || !nzchar(trimws(x))) {
    return(NA_character_)
  }
  return(trimws(as.character(x)))
}
