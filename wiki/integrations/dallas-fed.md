---
title: Dallas Fed
type: concept
status: active
created: 2026-12-27
updated: 2026-12-27
sources: []
tags: [vendor, scraping]
verified_commit: 2874d035b8be35fc8db2692c505d63dfb3bffae4
files: [R]
---
# Dallas Fed

The package reads Excel workbooks from the Dallas Fed's house price page. There is no API.

## Auth
None.

## Data exchanged
- `hp<yyqq>.xlsx`: prices and incomes. `hpta<yyqq>.xlsx`: SADF, GSADF and BSADF statistics.
- Versions are found by scraping the `.xlsx` links on the page. The first link is taken as the latest.
- Versions run from `1102`. Before `1201` the layout differs.

## Failure modes
- The readers depend on fixed sheet numbers and cell ranges, so a new country or a moved block changes the result without an error.
- By design, network failures give a message and `NULL`, as CRAN asks.

## Code and docs
`ihpd_files()` and `ihpd_tf()` find and download; `ihpd_get_*()` parse.

Related: [[projects/ihpdr/ihpdr]], [[conventions]].
