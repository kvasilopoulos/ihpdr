context("layout")

gsadf_sheet <- function(countries) {
  n <- length(countries)
  as.data.frame(rbind(
    c(NA, "SADF", "GSADF", NA, NA),
    c("0.9", "1", "2", NA, NA),
    c("0.95", "1", "2", NA, NA),
    c("0.99", "1", "2", NA, NA),
    c(NA, "Real House Prices", NA, "Ratio", NA),
    c("Country", "SADF", "GSADF", "SADF", "GSADF"),
    cbind(countries, matrix("1", n, 4)),
    rep(NA, 5)
  ))
}

bsadf_sheet <- function(header) {
  x <- as.data.frame(matrix(ifelse(header == "DATE", "1975:Q1", "1"), 1))
  stats::setNames(x, header)
}

test_that("every country in the GSADF table is read", {
  countries <- paste("Country", 1:40)
  expect_setequal(parse_gsadf(gsadf_sheet(countries), 1)$country, countries)
})

test_that("added countries are read from the BSADF blocks", {
  block <- c("DATE", "95% CRITICAL VALUES", paste("Country", 1:40))
  out <- parse_bsadf(bsadf_sheet(c(block, "", block)), 4)
  expect_equal(nrow(out), 80)
  expect_equal(unique(out$lag), 4)
})

test_that("an unknown layout stops with a message", {
  expect_error(parse_gsadf(gsadf_sheet("A")[-6, ], 1), "changed its layout")
  expect_error(parse_bsadf(bsadf_sheet(c("DATE", "x")), 1), "changed its layout")
})

test_that("the latest version does not depend on the order of the links", {
  local_mocked_bindings(fetch = function(url, ...) {
    "<a href='/hp2504.xlsx'>a</a><a href='/hp2602.xlsx'>b</a>"
  })
  expect_equal(ihpd_versions(), c("2602", "2504"))
})
