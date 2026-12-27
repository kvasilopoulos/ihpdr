# Quickly browse to important links

This function take you to webpages associated with the International
House Price Database and returns the url invisibly. Option `app` take
you the International Housing Observatory, while `info` take you to
Dallas Fed info page of the data.

## Usage

``` r
ihpd_browse(pick = c("info", "app"))
```

## Arguments

- pick:

  whether to browse the shiny `info` or the `app` page. Defaults at
  `info`.

## Examples

``` r

ihpd_browse()
```
