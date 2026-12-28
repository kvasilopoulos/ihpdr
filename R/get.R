

set_source <- function(tbl, url) {
  attr(tbl, "source") <- attr(url, "source")
  tbl
}

set_version <- function(tbl, url) {
  attr(tbl, "version") <- attr(url, "version")
  tbl
}


# Raw ---------------------------------------------------------------------


#' @importFrom dplyr mutate full_join
#' @importFrom lubridate yq
#' @importFrom rlang !! enquo
format_excel_raw <- function(x, sheet, nm, ...) {
  # some older files have "HPI " with a trailing space
  sheets <- readxl::excel_sheets(x)
  sheet <- c(sheets[trimws(sheets) == sheet], sheet)[1]
  suppressMessages({
    read_excel(x, sheet = sheet) %>%
      dplyr::rename(Date = 1) %>%
      dplyr::mutate(Date = Date %>% lubridate::yq()) %>%
      tidyr::gather(country, !!enquo(nm), -Date, ...)
  })
}

#' @importFrom readxl read_excel
#' @importFrom tidyr drop_na gather
ihpd_get_raw <- function(.version, .access_info) {

  tf <- ihpd_tf(version = .version, regex = "hp[0-9]", access_info = .access_info)
  tf %||% return(invisible(NULL))
  on.exit(file.remove(tf))

  list(
    format_excel_raw(tf, "HPI", "hpi"),
    format_excel_raw(tf, "RHPI", "rhpi"),
    format_excel_raw(tf, "PDI", "pdi"),
    format_excel_raw(tf, "RPDI", "rpdi")) %>%
    reduce(full_join, by = c("Date", "country")) %>%
    drop_na() %>%
    set_source(tf) %>%
    set_version(tf)
}

# Exuberance --------------------------------------------------------------

# The sheets are read as text and the blocks are found by their headings, so
# that added countries or quarters are picked up without a code change.
read_sheet <- function(tf, sheet, ...) {
  readxl::read_excel(tf, sheet = sheet, col_types = "text", na = c("", "NA"),
                     .name_repair = "minimal", ...)
}

# BSADF: one block for prices and one for the ratio, each starting at a DATE
# column, followed by the critical values and one column per country
parse_bsadf <- function(x, lag) {
  start <- which(names(x) == "DATE")
  if (length(start) != 2) layout_changed("expected two DATE columns")
  ends <- c(start[2] - 1, ncol(x))

  blocks <- lapply(1:2, function(i) {
    block <- x[, start[i]:ends[i]]
    block <- block[, !is.na(names(block)) & names(block) != ""]
    if (ncol(block) < 3 || !grepl("CRITICAL", names(block)[2])) {
      layout_changed("no critical values next to DATE")
    }
    names(block)[1:2] <- c("Date", "crit")
    block %>%
      dplyr::filter(!is.na(Date)) %>%
      tidyr::gather(country, value, -Date, -crit) %>%
      dplyr::mutate(
        Date = lubridate::yq(Date), crit = as.numeric(crit),
        value = as.numeric(value), type = c("rhpi", "ratio")[i], lag = lag
      )
  })
  if (!setequal(blocks[[1]]$country, blocks[[2]]$country)) {
    layout_changed("price and ratio blocks list different countries")
  }
  dplyr::bind_rows(blocks) %>%
    select(Date, country, type, lag, value, crit)
}

# GSADF: a table of critical values and, under the "Country" heading, one row
# per country with the price (columns 2-3) and ratio (columns 4-5) statistics
parse_gsadf <- function(x, lag) {
  first <- x[[1]]
  header <- which(first %in% "Country")
  if (length(header) != 1 || header < 2 || header == nrow(x)) {
    layout_changed("no Country table")
  }
  titles <- unlist(x[header - 1, c(2, 4)])
  if (!all(startsWith(titles, c("Real", "Ratio")) %in% TRUE)) {
    layout_changed("price and ratio columns have moved")
  }
  rows <- seq(header + 1, nrow(x))
  rows <- rows[cumsum(is.na(first[rows])) == 0]

  sig <- suppressWarnings(as.numeric(first))
  cv_rows <- which(seq_along(sig) < header & sig %in% c(0.9, 0.95, 0.99))
  if (length(rows) == 0 || length(cv_rows) != 3) {
    layout_changed("no countries or critical values")
  }
  cv <- x[cv_rows, 1:3] %>%
    set_names("sig", "sadf", "gsadf") %>%
    gather(tstat, crit, -sig) %>%
    mutate_at(vars(crit, sig), as.numeric)

  stats <- function(cols, type) {
    x[rows, cols] %>%
      set_names("country", "sadf", "gsadf") %>%
      mutate(type = type, lag = lag) %>%
      mutate_at(vars(sadf, gsadf), as.numeric) %>%
      gather(tstat, value, -country, -type, -lag)
  }
  dplyr::bind_rows(stats(1:3, "rhpi"), stats(c(1, 4:5), "ratio")) %>%
    dplyr::full_join(cv, by = "tstat", relationship = "many-to-many") %>%
    select(country, type, tstat, lag, value, crit, sig)
}

ihpd_get_bsadf <- function(.version, .access_info) {

  tf <- ihpd_tf(version = .version, regex = "hpta[0-9]", access_info = .access_info)
  tf %||% return(invisible(NULL))
  on.exit(file.remove(tf))

  dplyr::bind_rows(
    parse_bsadf(read_sheet(tf, "LAG=1", skip = 1), lag = 1),
    parse_bsadf(read_sheet(tf, "LAG=4", skip = 1), lag = 4)
  ) %>%
    set_source(tf) %>%
    set_version(tf)
}

ihpd_get_gsadf <- function(.version, .access_info) {

  tf <- ihpd_tf(version = .version, regex = "hpta[0-9]", access_info = .access_info)
  tf %||% return(invisible(NULL))
  on.exit(file.remove(tf))

  out <- lapply(c(1, 4), function(lag) {
    sheet <- paste0("LAG=", lag)
    gsadf <- parse_gsadf(read_sheet(tf, sheet, col_names = FALSE), lag)
    # the BSADF headings are a second list of countries: catch a cut-off table
    bsadf <- parse_bsadf(read_sheet(tf, sheet, skip = 1), lag)
    if (!setequal(gsadf$country, bsadf$country)) {
      layout_changed("GSADF and BSADF list different countries")
    }
    gsadf
  })

  dplyr::bind_rows(out) %>%
    set_source(tf) %>%
    set_version(tf)
}

# GET ---------------------------------------------------------------------


#' Download Data from the International House Price Database
#'
#' Available downloads:
#' \enumerate{
#'   \item raw: Raw Data
#'   \item gsadf: Generalized sup ADF statistics
#'   \item bsadf: Backward sup ADF statistic sequence
#'  }
#'
#' @param symbol Which dataset to download.
#' @param version Which version to download. Version number should be a character
#' of the following format %Y%q (e.g. '1801' - corresponds to year 2018,
#' Quarter 1). Versions start from '1102'. Defaults at the latest available.
#' @param verbose whether to print the url of the excel file that is accessing.
#'
#' @details
#'
#' \describe{
#'   \item{raw}{
#'
#'Includes the following time series for the countries covered:
#' \itemize{
#'  \item hpi: The house price index.
#'  \item rhpi: The house price index expressed in real terms.
#'  \item pdi: The personal disposable income index.
#'  \item rpdi: The personal disposable income expressed in real terms index.
#' }
#' All variables in real terms are deflated with the personal consumption
#' expenditure (PCE) deflator.}
#' }
#'
#'The exuberance indicators include
#'\describe{
#' \item{gsadf}{
#'   \itemize{
#'     \item type: real house price index (rhpi) and the ratio of rhpi to real
#'     personal disposable income (rpdi)
#'     \item lag: lag length of 1 and 4
#'     \item sig: significance level for the critical value
#'     \item value: test statistics for explosive behavior
#'     \item crit: 95 percent critical values.
#'  }
#' }
#'
#' \item{bsadf}{
#'   The exuberance indicators include
#'   \itemize{
#'     \item type: real house price index (rhpi) and the ratio of rhpi to real
#'     personal disposable income (rpdi)
#'     \item lag: lag length of 1 and 4,
#'     \item value: test statistics for explosive behavior
#'     \item crit: 95 percent critical values.
#'     }
#'  }
#' }
#'
#' @importFrom purrr reduce
#' @importFrom dplyr slice rename select mutate_at vars
#'
#' @return Returns a tibble in long format.
#' @export
#'
#' @examples
#'
#' ihpd_get()
ihpd_get <- function(symbol = c("raw", "gsadf", "bsadf"), version = NULL,
                     verbose = TRUE) {
  symbol <- match.arg(symbol)
  switch(
    symbol,
    raw = ihpd_get_raw(.version = version, .access_info = verbose),
    gsadf = ihpd_get_gsadf(.version = version, .access_info = verbose),
    bsadf = ihpd_get_bsadf(.version = version, .access_info = verbose)
  )
}


#' Fetches the latest release dates
#'
#' @export
#' @importFrom rvest html_table
#' @importFrom rlang set_names
#'
#' @return A data.frame with 2 variables with the latest release dates data.
#'
#' @examples
#' ihpd_release_dates()
ihpd_release_dates <- function() {

  resp <- fetch("https://www.dallasfed.org/institute/houseprice")
  resp %||% return(invisible(NULL))

  tbl <- xml2::read_html(resp) %>%
    rvest::html_nodes("table") %>%
    rvest::html_table()

  tbl[[1]][-1, ] %>%
    set_names("Last Quarter Included", "Data Release Date")
}

#' Get all the available versions
#'
#' @export
#' @return A character vector with all the available versions.
#' @examples
#' ihpd_versions()
#'
ihpd_versions <- function() {
  search_url <- ihpd_files(regex = "hp[0-9]")
  search_url %||% return(invisible(NULL))
  file_version(search_url, "hp[0-9]")
}

#' List all the countries
#'
#' @inheritParams ihpd_get
#' @export
#' @return A character vector all the countries.
#' @examples
#' ihpd_countries()
#'
ihpd_countries <- function(version = NULL) {
  unique(ihpd_get("raw", version = version, verbose = FALSE)$country)
}
