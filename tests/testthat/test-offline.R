context("offline")

calls <- list(
  function() ihpd_get("raw"),
  function() ihpd_get("gsadf"),
  function() ihpd_get("bsadf"),
  ihpd_versions,
  ihpd_countries,
  ihpd_release_dates
)

expect_clean_failure <- function() {
  for (f in calls) expect_message(expect_null(f()))
}

test_that("no connection gives a message and NULL", {
  local_mocked_bindings(has_internet = function() FALSE, .package = "curl")
  expect_clean_failure()
})

test_that("an HTTP error gives a message and NULL", {
  local_mocked_bindings(has_internet = function() TRUE, .package = "curl")
  local_mocked_bindings(try_GET = function(x, ...) {
    structure(list(url = x, status_code = 404L), class = "response")
  })
  expect_clean_failure()
})

test_that("a failed file download gives a message and NULL", {
  local_mocked_bindings(has_internet = function() TRUE, .package = "curl")
  local_mocked_bindings(
    ihpd_files = function(regex) "/hp2601.xlsx",
    try_GET = function(x, ...) {
      structure(list(url = x, status_code = 404L), class = "response")
    }
  )
  expect_message(expect_null(ihpd_get("raw")))
})
