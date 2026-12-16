# Offline: recorded ECoF Data API responses (fixtures/) stand in for the API.

test_that("species: one row per name, with the columns of the earlier versions", {
  seen <- list()
  mock_api(function(url, query) {
    seen[[length(seen) + 1]] <<- list(url = url, query = query)
    fake_response(body = fixture("species-astyanax-lacustris.json"))
  })
  res <- search_cas("astyanax  lacustris", "species")
  expect_equal(seen[[1]]$url, "https://collections.calacademy.org/ecof/data/v1/species")
  expect_equal(seen[[1]]$query[c("genus", "species")], list(genus = "astyanax", species = "lacustris"))
  expect_named(res, c("record", "scientificName", "taxonomicStatus", "family", "subfamily", "genus", "subgenus",
                      "specificEpithet", "infraspecificEpithet", "scientificNameAuthorship", "namePublishedInYear",
                      "habitat"))
  expect_equal(nrow(res), 1)
  expect_equal(res$scientificName, "Astyanax lacustris (L\u00fctken 1875)")
  expect_equal(res$taxonomicStatus, "Valid")
  expect_equal(res$genus, "Tetragonopterus")
  expect_equal(res$specificEpithet, "lacustris")
  expect_true(is.na(res$infraspecificEpithet))
  expect_equal(res$namePublishedInYear, "1875")
  expect_equal(res$habitat, "freshwater")
  expect_match(res$record, "^lacustris, Tetragonopterus .* 1875$")
})

test_that("species: names described as subspecies or varieties fill infraspecificEpithet", {
  mock_api(function(url, query) fake_response(body = fixture("species-salmo-trutta.json")))
  res <- search_cas("salmo trutta", "species")
  expect_equal(nrow(res), 55)
  expect_equal(sum(res$taxonomicStatus == "Valid"), 1)
  sub <- res[res$record == res$record[grepl("^aralensis, Salmo trutta", res$record)], ]
  expect_equal(sub$genus, "Salmo")
  expect_equal(sub$specificEpithet, "trutta")
  expect_equal(sub$infraspecificEpithet, "aralensis")
})

test_that("genera_family: one row per genus-group name", {
  seen <- list()
  mock_api(function(url, query) {
    seen[[length(seen) + 1]] <<- list(url = url, query = query)
    fake_response(body = fixture("genera-salmonidae.json"))
  })
  res <- search_cas("salmonidae", "genera_family")
  expect_equal(seen[[1]]$url, "https://collections.calacademy.org/ecof/data/v1/genera")
  expect_equal(seen[[1]]$query$family, "salmonidae")
  expect_named(res, c("record", "genus", "scientificNameAuthorship", "namePublishedInYear", "gender", "family",
                      "subfamily", "taxonomicStatus"))
  expect_equal(nrow(res), 41)
  salmo <- res[res$genus == "Salmo", ]
  expect_equal(salmo$taxonomicStatus, "Valid")
  expect_equal(salmo$gender, "Masc.")
  expect_equal(salmo$namePublishedInYear, "1758")
  expect_true(all(res$family == "Salmonidae"))
})

test_that("species_genus and species_family send the genus or the family", {
  seen <- list()
  mock_api(function(url, query) {
    seen[[length(seen) + 1]] <<- list(url = url, query = query)
    fake_response(body = fixture("species-astyanax-lacustris.json"))
  })
  search_cas("astyanax", "species_genus")
  search_cas("characidae", "species_family")
  expect_equal(seen[[1]]$query$genus, "astyanax")
  expect_null(seen[[1]]$query$species)
  expect_equal(seen[[2]]$query$family, "characidae")
})

test_that("a list longer than one request is read in pages", {
  body <- fixture("genera-salmonidae.json")
  pages <- integer()
  mock_api(function(url, query) {
    pages <<- c(pages, query$page)
    fake_response(body = page_of(body, query$page, 20))
  })
  res <- search_cas("salmonidae", "genera_family")
  expect_equal(pages, 1:3)
  expect_equal(nrow(res), 41)
})

test_that("no match, a one-word species query and an unknown type stop with a message", {
  mock_api(function(url, query) fake_response(body = fixture("species-none.json")))
  expect_error(search_cas("nosuchgenus nosuch", "species"), "No matches found")
  expect_error(search_cas("astyanax", "species"), "genus and a species name")
  expect_error(search_cas("astyanax", "everything"))
})

test_that("no key, a rejected key and a reached limit stop with the reason", {
  withr::local_envvar(ECOF_API_KEY = "")
  expect_error(search_cas("astyanax lacustris", "species"), "ECOF_API_KEY")
  mock_api(function(url, query) fake_response(401L, error_body("key_invalid", "The API key is not valid.")))
  expect_error(search_cas("astyanax lacustris", "species"), "HTTP 401.*not valid.*Request a key")
  mock_api(function(url, query) {
    fake_response(429L, error_body("records_per_30_days", "Over the limit of records in 30 days.", retry_after = 86400,
                                   available_on = "2027-01-02"))
  })
  expect_error(search_cas("astyanax lacustris", "species"), "HTTP 429.*30 days.*2027-01-02")
})

test_that("the per-minute limit is waited out, then the request is repeated", {
  calls <- 0
  waited <- numeric()
  mock_api(function(url, query) {
    calls <<- calls + 1
    if (calls == 1) {
      return(fake_response(429L, error_body("requests_per_minute", "Over the limit of requests per minute.",
                                            retry_after = 7)))
    }
    fake_response(body = fixture("species-astyanax-lacustris.json"))
  })
  testthat::local_mocked_bindings(ecof_sleep = function(seconds) waited <<- c(waited, seconds))
  res <- suppressMessages(search_cas("astyanax lacustris", "species"))
  expect_equal(calls, 2)
  expect_equal(waited, 7)
  expect_equal(nrow(res), 1)
})

test_that("live: the API answers with the recorded shape", {
  skip_on_cran()
  skip_if(!nzchar(Sys.getenv("ECOF_API_KEY")), "ECOF_API_KEY is not set")
  res <- search_cas("astyanax lacustris", "species")
  expect_match(res$scientificName, "^Astyanax lacustris ")
  expect_equal(res$taxonomicStatus, "Valid")
})
