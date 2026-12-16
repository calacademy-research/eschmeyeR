# Helpers for offline tests: recorded ECoF Data API responses in fixtures/ stand in for the API.

fixture <- function(name) {
  return(paste(readLines(test_path("fixtures", name), encoding = "UTF-8", warn = FALSE), collapse = "\n"))
}

fake_response <- function(status = 200L, body = "{}", headers = list(), url = "https://example.org/ecof/data/v1/x") {
  structure(list(url = url, status_code = status,
                 headers = httr::insensitive(c(list(`content-type` = "application/json"), headers)),
                 content = charToRaw(enc2utf8(body))),
            class = "response")
}

error_body <- function(code, message, ...) {
  return(as.character(jsonlite::toJSON(list(error = c(list(code = code, message = message), list(...))), auto_unbox = TRUE)))
}

# Replace the HTTP request of the package with a function of (url, query) for the rest of the calling test.
mock_api <- function(fun, env = parent.frame()) {
  testthat::local_mocked_bindings(ecof_http_get = fun, .env = env)
  withr::local_envvar(ECOF_API_KEY = "ecof_test", ECOF_API_URL = "", .local_envir = env)
}

# Split a recorded list response into pages of per_page records.
page_of <- function(body, page, per_page) {
  d <- jsonlite::fromJSON(body, simplifyVector = FALSE)
  first <- (page - 1) * per_page + 1
  last <- min(page * per_page, length(d$results))
  d$results <- if (first <= length(d$results)) d$results[first:last] else list()
  d$page <- page
  d$per_page <- per_page
  return(as.character(jsonlite::toJSON(d, auto_unbox = TRUE, null = "null")))
}
