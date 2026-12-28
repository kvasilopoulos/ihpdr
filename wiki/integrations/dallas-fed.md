---
title: Dallas Fed
type: concept
status: active
created: 2026-12-27
updated: 2026-12-28
sources: []
tags: [vendor, scraping]
verified_commit: 669e4200380bcf1e65372f5e0637857fb225dbfe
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
- The GSADF reader takes the countries from row 8 down to the first empty cell, so added countries are picked up.
- The source file itself can be wrong: in `hpta2602.xlsx` the price (`rhpi`) SADF/GSADF values of 19 of 26 countries sit against the wrong country (GSADF does not equal the maximum of the BSADF series). Ratio statistics and BSADF are right. `ihpd_get("gsadf")` passes the file on as is; the fix is on the [[projects/ihpdexcel/ihpdexcel]] side.
- By design, network failures give a message and `NULL`, as CRAN asks. All requests go through `fetch()` in `R/tf.R`.

## Code and docs
`ihpd_files()` and `ihpd_tf()` find and download; `ihpd_get_*()` parse.

Related: [[projects/ihpdr/ihpdr]], [[conventions]].
