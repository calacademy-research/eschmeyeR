test_that("a query that is the valid name is Valid; another name gives its own status", {
  mock_api(function(url, query) fake_response(body = fixture("species-astyanax-lacustris.json")))
  expect_equal(check_status("astyanax lacustris"), "Valid")
  mock_api(function(url, query) fake_response(body = fixture("species-salmo-trutta.json")))
  expect_equal(check_status("Salmo trutta"), "Valid")
})
