# search for a query and store records
records <- search_cas("astyanax lacustris", "species")

# test
test_that("search for a user-supplied query", {
  expect_shape(search_cas("astyanax lacustris", "species"), dim= dim(records))
})
