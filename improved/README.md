# Code for "Still Waters, Rapid Currents" (Humlum and Vestergaard), written from the paper

Anders Humlum and Emilie Vestergaard, "Still Waters, Rapid Currents: Early Labor Market Transformation under
Generative AI", NBER Working Paper 33777 (May 2025, revised March 2026; earlier title "Large Language Models, Small
Labor Market Effects").

**What this is.** R code that builds the monthly worker and workplace panels from Danish job records and the
authors' 2024 survey answers, and estimates the paper's two difference-in-differences equations (equations 2 and 3,
PDF p. 24) for earnings, hours and workplace employment. The authors published no code. The code was written from the
paper alone, by an AI agent (Claude Opus) for the census of AI-economy analyses, in December 2026.

**What it is not.** It has never run on the authors' data. The registers of Statistics Denmark (BFL, BEF) and the two
surveys are private and held at Statistics Denmark; no public dataset stands in for them. The code was tested only on a
made-up panel (test/), to show that it runs from start to end and returns effects planted by hand. Those test outputs
are labelled "made-up data, execution test, no result" and are not results. Every choice the paper does not state is a
named switch with a default (below); nothing here can show that a default is what the authors did.

References: "PAPER line N" is a line of the text of the March 2026 revision as saved by the project (7,347 lines);
"PDF p. N" is a page of its PDF file (131 pages; the printed page number is two less on the pages cited).

## Files

- `code/settings.R`: every input path, every input column name, every switch a to m with its default and the line of
  the paper it rests on. The only file a holder of the data needs to edit.
- `code/00_functions.R`: shared helpers (reading and renaming inputs, the survey coding, the log rule, labelled outputs).
- `code/01_worker_panel.R`: job spells to one row per respondent and month, with survey answers and controls, in the
  sample of the worker regressions. Output `worker_panel.csv`, `worker_counts_by_month.csv`.
- `code/02_workplace_panel.R`: headcount and total hours per survey workplace x survey occupation cell and month, in
  two units (rows per respondent, rows per cell). Output `workplace_respondent_rows.csv`, `workplace_cells.csv`,
  `workplace_counts_by_month.csv`.
- `code/03_estimate.R`: equations 2 and 3 with fixest for every chain and outcome. Output `estimates_eq3_pooled.csv`
  (coefficient, standard error, both interval ends, and whether both ends lie inside plus and minus 0.02),
  `estimates_eq2_monthly.csv`, `estimates_summary.txt`.
- `code/run_all.R`: runs the three scripts in order.
- `test/micro_counts.R`: a hand-countable made-up input (8 persons, 2 months), with row counts worked out by hand.
- `test/make_test_panel.R`: a made-up panel of about 290 respondents in about 50 cells, 48 months, with planted effects.
- `test/run_test.R`: the full test (column names, hand counts, planted effects, trend, alternative switches, coverage).
- `test/output/`: written by the test (made-up data, about 17 MB). Not part of the code: leave it out of any copy or
  repository of this code.

## How to run

Software: R 4.4 with data.table and fixest (tested with fixest 0.14.0). From the folder that holds `code/`:

    Rscript code/run_all.R          # real data: inputs in input/, outputs in output/ (see settings.R)
    Rscript test/run_test.R 50      # the made-up test; 50 = further seeds for the coverage check (0 skips it)

## Inputs

Four CSV files (column names in `code/settings.R`, which describes each one):

1. Job spells, one row per person, workplace and month: person (pnr), workplace, month YYYYMM, register occupation,
   earnings, hours. Covers **every register worker of every survey workplace, respondents or not** (PAPER lines 696 to
   698), plus the respondents' spells at any other workplace.
2. Survey answers, one row per 2024 respondent: person, survey workplace, survey occupation, item 5 (use of each
   chatbot; PAPER lines 6865 to 6875), item 9 (employer policy; lines 6934 to 6945).
3. People, one row per respondent: birth year, gender, potential experience in 2022.
4. Occupation crosswalk: register occupation code to survey occupation (the ISCO lists are in Humlum and Vestergaard
   2025, PAPER lines 289 to 291, not in this paper).

Column names other than pnr are guesses (some follow the authors' package for another paper). Set them in
`settings.R`; no other script contains them (checked by `test/run_test.R`).

## The equations (PDF p. 24)

Equation 2 (dynamic): Y_it = sum_tau lambda_1tau X_i 1{t=tau} + sum_{tau != 2022M11} beta_tau A_i 1{t=tau} + alpha_i + e_it.

Equation 3 (pooled): Y_it = sum_tau lambda_1tau X_i 1{t=tau} + lambda_2 A_i t + sum_{y=2023}^{2024} beta_y A_i 1{y(t)=y}
+ alpha_i + e_it, with 2022M12 counted in 2023 (footnote 13).

X_i: survey occupation (entered as survey occupation x month fixed effects, PAPER line 702), age, gender and potential
experience in 2022 (lines 707 to 708, footnote 6 line 397). A_i: adopter (worker chain) or encouraged (workplace
chains). alpha_i: respondent or cell fixed effects (switch k). OLS, standard errors clustered on the survey workplace x
survey occupation cell.

## Switches (all in `code/settings.R`)

| Switch | Default | Alternatives | Basis |
|---|---|---|---|
| a_job_aggregation | "sum": all spells of the month summed | "main": the spell with the largest earnings | not stated in the paper; BFL has all spells (PAPER lines 298 to 300) |
| b_zero_in_log | "drop": zero months left out of the log outcome | "log1p": log(1 + value) | not stated; extensive margin shown apart (lines 5530 to 5533) |
| c_first_month, c_last_month, c_ref_month | 202101, 202412, 202211 | any | axes start 2021m1 (line 1505), records to Dec 2024 (line 120), reference (line 737), pre-period (lines 1809 to 1810) |
| d_control_form, d_band_width | "linear", 5 | "bands" of d_band_width years | form not stated; controls at lines 702, 707 to 708, 397 |
| e_experience_source | "input": a ready-made column | none | potential experience is not defined in the paper (lines 387, 708, 6168) |
| f_dont_know | "pool": "Don't know" counted as not encouraged | "drop": those respondents left out | not stated; adopter line 1451, answers lines 6865 to 6875, 6937, 6945 |
| g_worker_sample | adopters against non-encouraged non-adopters | none | stated (lines 780 to 782, 1551) |
| h_trend | "linear": lambda_2 A_i t over the whole window | "none" (not the paper; diagnostic only) | equation 3, PDF p. 24; line 768 |
| i_year_terms | 2023 = 2022M12 to 2023M12 (13 months), 2024 = 2024M1 to 2024M12 | none | footnote 13, lines 773 to 774 |
| j_cluster | "cell": one-way on survey workplace x survey occupation | none | lines 738 to 739, 771 to 772; the cell j(i), line 6142 |
| k_fe_respondent_rows | "respondent": one fixed effect per respondent | "workplace": one per cell, the paper's literal wording | see below |
| k_cell_encouraged | "any" respondent of the cell encouraged | "majority" | not stated (would sit at lines 1639 to 1640); used on the rows-per-cell unit |
| l_scope | "own_occupation": spells in the cell's survey occupation | "all_occupations": every spell at the workplace | line 5734 (Appendix F.4), Figure F.6 Panel (b) |
| m_register_exclusions | "keep": months with no spell have no row | "fill_zero": filled with zeros (matters with b = "log1p") | not stated (would sit with the BFL description, lines 297 to 310) |

Both workplace outcomes are always built: log headcount (distinct persons with a spell in the cell and month) and log
total hours. The text names "total hours" for the workplace bound (PAPER line 1011), the note of Figure 8 "log
employment" (line 1808). Both workplace units are always built and estimated: rows per respondent and month (treatment
= the respondent's own answer; the notes speak of outcomes "for workers who report encouraged usage policies",
lines 1639 to 1640), and rows per cell and month with cell fixed effects and cell means of the controls. The unit is
not stated in the paper.

**Where the default departs from the paper's wording (switch k).** The paper says "individual (workplace) fixed
effects" (PAPER line 736). On rows per respondent the treatment is the respondent's own answer, which can differ inside
a workplace, and equation 2 has no separate treatment level term. With workplace fixed effects the treated group's
level would then stay in the monthly terms. The default therefore uses one fixed effect per respondent; each respondent
has one survey workplace, so this nests the workplace effect. The literal wording is the option "workplace".

## Not stated in the paper

The aggregation of spells (a), zero months (b), the form of the controls (d), the rule for potential experience (e),
the treatment of "Don't know" (f), the unit and weights of the workplace regressions (k), the scope of the workplace
count (l), register-side exclusions (m), the occupation codes of the 11 occupations, whether earnings are deflated (a
common deflator is absorbed by the month effects), and the software (the authors' package for another paper is in
Stata).

## Numbers of the authors to compare with (for a holder of the data, in the order of the chain)

1. Table B.1, 2024 survey: 115,000 invited, 30,411 respondents, 26,925 in target occupations, 25,241 complete,
   24,796 linked to registers (PAPER lines 2883 to 2939). The worker sample is at most 24,796 before item g.
2. About 43 percent of workplaces encourage chatbot use (line 1026).
3. Differences in means before the launch: earnings premia of about 9 percent for encouraged adopters and about
   4 percent for the others (line 785; Figure 5, Panel (a)).
4. Residual standard deviations in December 2024: 0.285 and 0.287 for earnings changes of the two adopter groups,
   0.217 for occupational mobility (lines 1556 to 1558); 0.56 for workplace employment changes, 0.04 for the
   early-career share, 0.08 for incumbent hours (lines 1812 to 1814).
5. Monthly worker estimates: intervals rule out changes larger than 3 percent (line 797).
6. The main output: pooled worker estimates (row All of Figure 7, Panel (a), PDF p. 47) rule out effects larger than
   2 percent (line 798, footnote 14 lines 803 to 806). Read by eye from the figure, as targets only: 2023 about 0.004
   (about -0.002 to 0.011), 2024 about 0.008 (about -0.002 to 0.018).
7. Workplace level: effects larger than 2 percent ruled out (lines 1010 to 1012); early-career share, effects above a
   third of a percentage point ruled out (line 1016). Read by eye, the 2024 whisker of the row All of Figure 7,
   Panel (c) reaches about -0.028, past that bound: a disagreement inside the paper, not a target.

`estimates_eq3_pooled.csv` gives, for each chain and year, whether both ends of the 95 percent interval lie inside plus
and minus 0.02. The rule for calling a match is not settled.

## The made-up test (no result)

`test/run_test.R` builds two made-up panels (seed 53) with a planted effect of 0 and of 0.05 log points on adopters'
earnings and on encouraged cells' total hours from 2022M12 on, a planted adopter trend of 0.001 per month, and age
effects that change by month. It checks the row counts by month against the generator's own counts, the hand counts of
`test/micro_counts.R`, that the 95 percent intervals of the pooled coefficients hold the planted values, that the trend
term absorbs the planted trend (without it the estimates miss), that every alternative switch value runs, and coverage
over further seeds. Its outputs are in `test/output/`, every file named `MADEUP-execution-test-no-result_...` and
starting with the line "# made-up data, execution test, no result".

Result of the test run of 9 December 2026 (made-up data, execution test, no result): 47 of 47 checks passed. Seed 53,
worker log earnings, pooled: planted 0 gave 2023 -0.0012 [-0.0092, 0.0068] and 2024 -0.0027 [-0.0160, 0.0106]; planted
0.05 gave 2023 0.0488 [0.0408, 0.0568] and 2024 0.0473 [0.0340, 0.0606]. Without the trend term the planted 0.05 came
back as 0.0708 and 0.0845, outside their intervals. Over 50 further seeds the mean estimate was within 0.001 of the
planted value, but the 95 percent intervals held it in only 88 to 90 percent of seeds (the standard errors average
about 15 to 20 percent below the spread of the estimates; clustered, per-worker and plain standard errors agree on one
run). With 50 seeds this shortfall is about two standard errors from chance; it was not investigated further.
