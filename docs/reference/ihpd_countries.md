# List all the countries

List all the countries

## Usage

``` r
ihpd_countries(version = NULL)
```

## Arguments

- version:

  Which version to download. Version number should be a character of the
  following format %Y%q (e.g. '1801' - corresponds to year 2018, Quarter
  1). Versions start from '1102'. Defaults at the latest available.

## Value

A character vector all the countries.

## Examples

``` r
ihpd_countries()
#>  [1] "Australia"                      "Belgium"                       
#>  [3] "Canada"                         "Switzerland"                   
#>  [5] "Germany"                        "Denmark"                       
#>  [7] "Spain"                          "Finland"                       
#>  [9] "France"                         "UK"                            
#> [11] "Ireland"                        "Italy"                         
#> [13] "Japan"                          "S. Korea"                      
#> [15] "Luxembourg"                     "Netherlands"                   
#> [17] "Norway"                         "New Zealand"                   
#> [19] "Sweden"                         "US"                            
#> [21] "S. Africa"                      "Croatia"                       
#> [23] "Israel"                         "Slovenia"                      
#> [25] "Colombia"                       "Portugal"                      
#> [27] "Aggregate - 2005 Fixed Weights" "Aggregate - Dynamic Weights"   
```
