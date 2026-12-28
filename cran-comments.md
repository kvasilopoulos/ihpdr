## Changes

Bug fixes: missing countries and wrong lag labels in the GSADF data, clean
failure when offline or on HTTP errors, and reading the source workbooks by
name instead of fixed cell ranges. See NEWS.md.

## Test environments

* local Windows 11, R 4.6.1
* win-builder (devel and release)
* GitHub Actions: macOS, Windows and Ubuntu (devel, release, oldrel-1)

## R CMD check results

0 errors | 0 warnings | 1 note

* "checking for non-standard things in the check directory ... NOTE: ''NULL''"
  is a local Windows artefact; the package writes no such file.
