try_GET <- function(x, ...) {
  tryCatch(
    GET(url = x, timeout(10), ...),
    error = function(e) conditionMessage(e),
    warning = function(w) conditionMessage(w)
  )
}
is_response <- function(x) {
  class(x) == "response"
}

# GET that fails cleanly: a message and NULL when offline or on an HTTP error
fetch <- function(url, ...) {
  if (!curl::has_internet()) {
    message("No internet connection.")
    return(invisible(NULL))
  }
  resp <- try_GET(url, ...)
  if (!is_response(resp)) {
    message(resp)
    return(invisible(NULL))
  }
  if (httr::http_error(resp)) { # network is down = message (not an error anymore)
    httr::message_for_status(resp)
    return(invisible(NULL))
  }
  resp
}

ihpd_files <- function(regex = "hp[0-9]") {
  resp <- fetch("https://www.dallasfed.org/institute/houseprice#tab2")
  resp %||% return(invisible(NULL))

  links <- xml2::read_html(resp) %>%
    rvest::html_nodes("a") %>%
    rvest::html_attr("href") %>%
    grep(".xlsx$", ., value = TRUE) %>%
    grep(regex, ., value = TRUE)
  if (length(links) == 0) layout_changed("no Excel links on the page")

  # newest first, whatever order the page lists them in
  links[order(file_version(links, regex), decreasing = TRUE)]
}

file_version <- function(x, regex) {
  type <- gsub("\\[0-9]", "", regex)
  gsub(paste0(".*", type, "(.+)", ".xlsx"), "\\1", x)
}

layout_changed <- function(what) {
  stop(
    "The Dallas Fed has changed its layout (", what, "). Please report it at ",
    "https://github.com/kvasilopoulos/ihpdr/issues", call. = FALSE
  )
}

# GET File ----------------------------------------------------------------

#' @importFrom httr GET write_disk timeout
#' @importFrom rvest html_nodes html_attrs html_attr
#' @importFrom xml2 read_html
#' @importFrom rlang %||%
ihpd_tf <- function(version = NULL, regex = "hp[0-9]", access_info = FALSE){

  search_url <- ihpd_files(regex = regex)
  search_url %||% return(invisible(NULL))
  if (is.null(version)) {
    relative_url <- search_url[1]
  } else {
    versions <- file_version(search_url, regex)
    if (!version %in% versions) {
      versions_mgs <- paste0(sQuote(versions, FALSE), collapse = " ")
      error_msg <- paste("wrong version number should be one of", versions_mgs)
      stop(error_msg, call. = FALSE)
    }
    relative_url <- grep(version, search_url, value = TRUE)
  }

  url <- xml2::url_absolute(relative_url, "https://www.dallasfed.org")

  if (interactive() && access_info) {
    message("Accessing ", url)
  }
  tf <- tempfile(fileext = ".xlsx")
  if (is.null(fetch(url, write_disk(tf)))) {
    unlink(tf) # an error page may have been written to it
    return(invisible(NULL))
  }
  version <- file_version(relative_url, regex)
  structure(tf, source = url, version = version, class = "access_url")
}

enclose <- function(x) {
  paste0("[", x, "]")
}

print.access_url <- function(x) {
  cat(enclose("Local file"), "\n\t", x, "\n")
  cat(enclose("Remote file"), "\n\t", attr(x, "source"))
}
