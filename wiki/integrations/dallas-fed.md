---
title: Dallas Fed
type: concept
status: active
created: 2026-12-27
updated: 2026-12-28
sources: []
tags: [vendor, scraping]
verified_commit: 2138d04c36a3517b6ea9c28b785b98bed7467b22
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
- Sheets are read by name (`HPI`, `RHPI`, `PDI`, `RPDI`, `LAG=1`, `LAG=4`; before 1201 some carry a trailing space) and blocks by their headings (`DATE`, `Country`). An unrecognised layout stops with an error; a weekly CI run is there to notice it.
- The GSADF countries are checked against the BSADF headings of the same sheet.
- The source file itself can be wrong: in `hpta2602.xlsx` the price (`rhpi`) SADF/GSADF values of 19 of 26 countries sit against the wrong country (GSADF does not equal the maximum of the BSADF series). Ratio statistics and BSADF are right. `ihpd_get("gsadf")` passes the file on as is; the fix is on the [[projects/ihpdexcel/ihpdexcel]] side.
- By design, network failures give a message and `NULL`, as CRAN asks. All requests go through `fetch()` in `R/tf.R`.

## Code and docs
`ihpd_files()` and `ihpd_tf()` find and download; `ihpd_get_*()` parse.

Related: [[projects/ihpdr/ihpdr]], [[conventions]].
