# Download Data from the International House Price Database

Available downloads:

1.  raw: Raw Data

2.  gsadf: Generalized sup ADF statistics

3.  bsadf: Backward sup ADF statistic sequence

## Usage

``` r
ihpd_get(symbol = c("raw", "gsadf", "bsadf"), version = NULL, verbose = TRUE)
```

## Arguments

- symbol:

  Which dataset to download.

- version:

  Which version to download. Version number should be a character of the
  following format %Y%q (e.g. '1801' - corresponds to year 2018, Quarter
  1). Versions start from '1102'. Defaults at the latest available.

- verbose:

  whether to print the url of the excel file that is accessing.

## Value

Returns a tibble in long format.

## Details

- raw:

  Includes the following time series for the countries covered:

  - hpi: The house price index.

  - rhpi: The house price index expressed in real terms.

  - pdi: The personal disposable income index.

  - rpdi: The personal disposable income expressed in real terms index.

  All variables in real terms are deflated with the personal consumption
  expenditure (PCE) deflator.

The exuberance indicators include

- gsadf:

  - type: real house price index (rhpi) and the ratio of rhpi to real
    personal disposable income (rpdi)

  - lag: lag length of 1 and 4

  - sig: significance level for the critical value

  - value: test statistics for explosive behavior

  - crit: 95 percent critical values.

- bsadf:

  The exuberance indicators include

  - type: real house price index (rhpi) and the ratio of rhpi to real
    personal disposable income (rpdi)

  - lag: lag length of 1 and 4,

  - value: test statistics for explosive behavior

  - crit: 95 percent critical values.

## Examples

``` r

ihpd_get()
#> # A tibble: 5,768 × 6
#>    Date       country   hpi              rhpi             pdi              rpdi 
#>    <date>     <chr>     <chr>            <chr>            <chr>            <chr>
#>  1 1975-01-01 Australia 7.59145934795881 38.8394759827938 14.3813274885368 73.5…
#>  2 1975-04-01 Australia 7.74814838606938 38.2363574440342 14.6747484534756 72.4…
#>  3 1975-07-01 Australia 8.04896986989744 38.3515930661706 15.0397774334091 71.6…
#>  4 1975-10-01 Australia 8.28817880526699 37.4453664435362 15.4827199813276 69.9…
#>  5 1976-01-01 Australia 8.57289384406357 37.6381365195318 15.8764083348733 69.7…
#>  6 1976-04-01 Australia 8.83828917920004 37.8654690687115 16.3848943537097 70.1…
#>  7 1976-07-01 Australia 9.07777594188841 38.0945951454098 17.2293773998966 72.3…
#>  8 1976-10-01 Australia 9.24783582500751 37.5879673815753 17.6867769195219 71.8…
#>  9 1977-01-01 Australia 9.46893076756437 37.6267708444907 18.010113080206  71.5…
#> 10 1977-04-01 Australia 9.66862989906234 37.4775147425499 18.2985468256032 70.9…
#> # ℹ 5,758 more rows
```
