# Improvement of "Still Waters, Rapid Currents" (Humlum and Vestergaard)

Anders Humlum and Emilie Vestergaard, "Still Waters, Rapid Currents: Early Labor Market Transformation under
Generative AI", NBER Working Paper 33777, May 2025, revised March 2026 (earlier title "Large Language Models, Small
Labor Market Effects"). Paper: https://www.nber.org/papers/w33777

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds the code of one improvement made by the census of quantitative analyses of AI and the US
economy (row 53 of that census). The improvement was carried out on 9 December 2026. The repository holds code and
notes only. It holds no data, real or made up.

## What is original and what is improved

| Folder | Who wrote it | What it holds |
|---|---|---|
| `original/` | The authors | Nothing. The authors published no code and no data for this paper. `original/README.md` lists every place that was searched, and when. |
| `improved/` | The census project (Claude Opus, as the agent that wrote the code and as a second agent that checked it) | R code written from the paper: it builds the monthly worker and workplace panels and estimates the paper's equations 2 and 3. A test on a made-up panel. Notes on how the paper was read. |

The improved code has never run on the authors' data. It was tested only on a made-up panel, to show that it runs
from start to end and returns effects planted by hand. The paper does not state every choice. Each unstated choice
is a named switch in `improved/code/settings.R`, with a default and the line of the paper it rests on. Nothing here
can show that a default matches what the authors did. `improved/README.md` lists the switches.

Level in the census: 3 of 7 as published (method described in detail, no code or data). Level 4 of 7 with this
code (code exists, the data are private, so the chain does not run to the paper's result).

## How to get the data

None of the data is in this repository. Nothing was obtained during the improvement. Every input stays where it was.

1. **Danish registers.** The employment statistics of employees (BFL: monthly job spells with earnings, hours,
   occupation and workplace), the population register (BEF) and the firm registers (FORMPERS, FIRM). They are held by
   Statistics Denmark. Access is only through its research servers, for researchers at an authorised Danish
   institution, by application to its Research Service:
   https://www.dst.dk/en/TilSalg/Forskningsservice/Dataadgang
   The data cannot leave the servers, so the code has to be run there.
2. **The authors' two surveys** (2023 and 2024, about 115,000 workers invited each year). The answers are held at
   Statistics Denmark, linked to the registers, inside the authors' research project. A user would need the
   authors' agreement as well as access from Statistics Denmark. The questionnaire is printed in the paper's
   Appendix I.
3. **Occupation crosswalk.** The code needs a list that maps register occupation codes to the paper's survey
   occupations. The ISCO lists are in the authors' related paper (Humlum and Vestergaard 2025, PNAS), not in this one.
   The user builds this file.

The input column names in `improved/code/settings.R` are guesses. They borrow the names used in the authors'
package for their other paper (https://osf.io/xswkb), which reads different files. A holder of the data must check
and fill them.

## Running

R 4.4 with data.table and fixest (tested with fixest 0.14.0). From `improved/`:

    Rscript code/run_all.R        # real data, on the Statistics Denmark servers
    Rscript test/run_test.R 50    # the made-up test; it writes test/output/, which is never committed
