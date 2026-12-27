---
title: ihpdr
type: project
status: active
created: 2026-12-27
updated: 2026-12-27
sources: []
tags: [project, tool]
verified_commit: 2874d035b8be35fc8db2692c505d63dfb3bffae4
files: [DESCRIPTION, R, .github/workflows]
---
# ihpdr

R package on CRAN that downloads the Dallas Fed's International House Price Database (prices, incomes and exuberance statistics) as tidy tibbles.

## Stack
R, with httr, rvest and readxl. No compiled code, no API key. Imports: `DESCRIPTION`.

## Run and test
`devtools::load_all()`, `devtools::test()`, `devtools::check()`, `devtools::document()`. The tests need the network and skip when dallasfed.org is unreachable. CI is GitHub Actions from the r-lib/actions v2 templates (`.github/workflows/`).

## Layout
- `R/` `ihpd_get()` with one reader per dataset (`raw`, `gsadf`, `bsadf`), plus helpers for versions, countries and release dates
- `docs/` the built pkgdown site. GitHub Pages serves it from `master` `/docs`, so it is rebuilt and committed by hand; there is no pkgdown workflow

## Pages
- [Dallas Fed](integrations/dallas-fed.md): where the files come from and what breaks

Related: [[projects/ihpdexcel/ihpdexcel]] builds the exuberance workbook this package reads; [[projects/exuber/exuber]] has the tests behind it. [[conventions]].
