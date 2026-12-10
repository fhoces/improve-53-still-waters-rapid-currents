# Improvement report: Still Waters, Rapid Currents

| | |
|---|---|
| Study | Still Waters, Rapid Currents: Early Labor Market Transformation under Generative AI (earlier title: Large Language Models, Small Labor Market Effects) |
| Authors | Anders Humlum and Emilie Vestergaard, 2025 |
| Version used | NBER Working Paper 33777, revision of March 2026, https://www.nber.org/papers/w33777 |
| Census score before | 3 of 7: method described in detail; no code or data published |
| Census score after | 4 of 7: code exists, the data are private, so it cannot be run to the paper's result; mark "our code" |
| Date | 9 December 2026 |
| Done by | Claude Opus 5.5, as the agent that wrote the code and as a second agent that advised it and checked the work, under the census project's improvement protocol |
| Cost | 14.51 dollars at list prices (search for materials and checks 7.11, writing the code and its test 7.40) |

## 1. Summary
The paper describes its method with equations, but the authors published no code and no data. This repository adds R
code, written from the paper, that builds the monthly worker and workplace panels and estimates the paper's two
difference-in-differences equations. The data are held by Statistics Denmark and are private. So the code has run
only on a made-up panel, and the score rises from 3 to 4 of 7, not higher.

## 2. What the authors published
The paper and its earlier versions. No code and no data. Searched on 9 December 2026, before any code was written:

- OSF: the public projects, preprints and registrations of both authors' accounts. One project each, the same one: the
  package of their other paper (https://osf.io/xswkb). Nothing for this paper.
- ICPSR and openICPSR, by both authors' names: three studies of the first author, all for other papers.
- Harvard Dataverse: six entries of the first author, all for other papers. Both titles: none.
- The first author's site (research and code pages), GitHub account and Chicago Booth page; the second author's site.
  Each lists the paper with no code or data.
- Three earlier versions (Becker Friedman Institute Working Paper 2025-56): no data or code statement. The two
  earlier NBER versions could not be read that day (the NBER site was down).

The full list is in `original/README.md`.

## 3. What was improved
- **Code for the whole chain to the headline** (`improved/code/`). From monthly job records and the 2024 survey
  answers to one row per worker and month, and to headcount and total hours per workplace and month. Then the paper's
  equation 2 (monthly effects) and equation 3 (effects pooled by year, with a trend for adopters), estimated with the
  R package fixest, with errors clustered as the paper states. The output is a table per outcome with each estimate,
  its interval, and whether the interval lies inside plus and minus 2 percent, the bound the paper reports.
- **A settings file** (`improved/code/settings.R`). Every input column name and every choice the paper leaves open
  sit in one file, each with its default and the line of the paper it rests on.
- **A test on made-up data** (`improved/test/`). A small panel built by hand with known effects, to show that the
  code runs from start to end and returns what was put in.

## 4. How it was checked
- The made-up test: 47 of 47 checks pass. It was run by the agent that wrote the code and again by the second agent.
  Effects of 0 and 0.05 put in by hand come back inside their 95 percent intervals, for workers and for workplaces. A
  trend put in by hand is absorbed by the trend term, and is not without it. Row counts match counts worked out by
  hand.
- One shortfall: over 50 further draws of the made-up panel, the 95 percent intervals hold the true value 88 to 90
  percent of the time. The standard errors run 15 to 20 percent small on this small panel. Noted in
  `improved/README.md`.
- No check against the paper's own numbers was possible: the code has never run on the real data.

## 5. What it does not do
- It does not reproduce the paper's results. It has never run on the authors' data.
- The outputs of the made-up test are not results. They are labelled so and are not kept in this repository.
- It cannot show that its defaults are what the authors did (see section 6).

## 6. Choices the paper does not state
The paper leaves open how job spells are combined per month, how months with zero earnings enter the log, the form of
the controls, the rule for potential experience, how "Don't know" answers on the employer's policy are counted, the
unit and fixed effects of the workplace regressions, the scope of the workplace count, and register exclusions. Each
is a named switch in `improved/code/settings.R`, with a default and its alternatives (table in `improved/README.md`).
One default departs from the paper's wording: the workplace regressions use one fixed effect per survey respondent,
not per workplace, because each respondent's own answer sets the treatment. The paper's wording is kept as an option.

## 7. How to get the data
None of the data is in this repository, and none was obtained in the improvement.

- **Danish registers** (monthly job spells with earnings, hours, occupation and workplace; population and firm
  registers). Held by Statistics Denmark. Access only on its research servers, for researchers at an authorised
  institution, by application: https://www.dst.dk/en/TilSalg/Forskningsservice/Dataadgang. The code must run there.
- **The authors' two surveys** (2023 and 2024). Held at Statistics Denmark inside the authors' project. A user needs
  the authors' agreement as well as access from Statistics Denmark.
- **Occupation crosswalk** (register codes to the paper's survey occupations). Built by the user from the ISCO lists
  in the authors' related paper (Humlum and Vestergaard 2025, PNAS).

The input column names in the settings file are guesses and must be checked by whoever holds the data.

## 8. How to run it
R 4.4 with the packages data.table and fixest (tested with fixest 0.14.0). From `improved/`:

    Rscript code/run_all.R        # real data, on the Statistics Denmark servers
    Rscript test/run_test.R 50    # the made-up test; writes test/output/, never kept in the repository

## 9. Files
- `original/`: the authors' materials. None were published; its README lists where we looked.
- `improved/`: the code, the test, the code's README (inputs, switches, the authors' numbers to compare with) and the
  notes from reading the paper.
