# Row 53: switches a to m, proposed defaults (for the adviser, action 3)

Implementer: Opus (claude-opus-5-5), 2026-12-09. "Plan" = improve/plans/53.md, "What is missing", item 5.
Line numbers are PAPER lines (database/text/53/2.txt). Readings of the equations are in notes/reading.md.

| Switch | Proposed default | Rests on | Same as the plan? |
|---|---|---|---|
| a. Monthly earnings and hours from job spells | sum over all job spells of the person in the month | not stated; BFL holds all spells (lines 298 to 300) | yes |
| b. Zero earnings or hours under the log | drop the worker-month from the log outcome; alternative log(1 + value) | not stated; extensive margin shown apart (lines 5530 to 5533) | yes |
| c. Months | 2021M1 to 2024M12, reference 2022M11 | axes start 2021m1 (line 1505), records to Dec 2024 (line 120), reference (line 737), pre-period 2021M1 to 2022M11 (lines 1809 to 1810) | yes |
| d. Controls | age, female, potential experience, all in 2022, each linear, each times month indicators; survey occupation x month fixed effects | lines 702, 707 to 708, footnote 6 line 397; form not stated | yes |
| e. Potential experience | an input column the data holder supplies; rule unknown | not defined in the paper (3 hits, lines 387, 708, 6168) | yes |
| f. Adopter and encouraged | adopter = item 5 "Yes, only for work" or "Yes, for work and leisure" for any chatbot; encouraged = "Allowed and encouraged"; the four other answers pooled as not encouraged; alternative: "Don't know" dropped | lines 1451, 6865 to 6875, 6937, 6945 | yes |
| g. Worker sample | adopters (encouraged and not) against non-encouraged non-adopters; encouraged non-adopters left out | lines 780 to 782, 1551 | yes |
| h. Trend of equation 3 | one term lambda_2 A_i t, t a linear month count | PDF p. 24, read from the image (certain) | yes |
| i. Year terms of equation 3 | 2023 term = 2022M12 to 2023M12 (13 months), 2024 term = 2024M1 to 2024M12 | footnote 13, lines 773 to 774 | yes |
| j. Standard errors | one-way clustered on the survey workplace x survey occupation cell (one cluster id per cell) | lines 738 to 739, 771 to 772; the cell is j(i), line 6142 | yes, with a clarification (below) |
| k. Workplace regressions, unit | default: one row per respondent and month, outcome of the respondent's survey workplace x survey occupation cell, treatment = the respondent's own encouraged answer, all respondents (adopters and not), no weights, respondent fixed effects; alternative: one row per cell and month, encouraged if any respondent in the cell says so, cell fixed effects | lines 1639 to 1640, 1733 to 1735, 6120, 6142, 736 | partly: the fixed effect differs (below) |
| l. Workplace outcome | both: log headcount and log total hours of the cell; plus a scope option: within the survey occupation (default) or all occupations of the workplace | lines 1011, 1808, 5733 to 5735; Figure 8 (a) title "Log Total Employment" (PDF p. 48) | adds a scope option (below) |
| m. Register-side exclusions | keep every worker-month and cell-month; the log drops zero months as in b | not stated (WIKI, corrections) | yes |

## Where I differ from the plan or add to it

1. Switch j, a clarification, not a disagreement in substance. The plan writes "clustered by survey workplace and
   occupation". The paper says "at the survey workplace-occupation level" (lines 739, 772): one level, the cell made
   by the pair. I read it as one-way clustering on a cell id, not two-way clustering on workplace and on occupation.
   The cell is the same object the paper calls the workplace-occupation cell j(i) (line 6142).

2. Switch k, the fixed effect in the respondent-row unit. The plan's default puts workplace fixed effects on
   respondent rows. At the workplace level the treatment is the respondent's own answer (lines 1639 to 1640, 6120),
   and respondents in one cell can answer differently. In equation 2 there is no separate treatment level term: the
   level of the treated in the reference month is absorbed only by alpha_i. With cell fixed effects and a treatment
   that varies inside the cell, that level is not absorbed and the monthly terms would carry it. With one fixed effect
   per respondent, alpha_i absorbs it, and since the outcome is the same for every respondent of a cell this nests the
   cell effect. The paper's "individual (workplace) fixed effects" (line 736) reads to me as "workplace fixed effects
   when i is a workplace", which is the alternative unit. Proposal: default unit A with respondent fixed effects; the
   switch also offers cell fixed effects on unit A, and unit B with cell fixed effects. If the adviser prefers the
   plan's wording, I will set the default to cell fixed effects and keep respondent fixed effects as the alternative.

3. Switch l, an added option for the scope of the workplace count. The text of Appendix F.4 says the main analysis
   counts "employment within workers' respective occupations" and that "overall workplace employment" is shown in
   Figure F.6, Panel (b) (lines 5733 to 5735). Figure F.6, Panel (b) is titled "Log Total Employment", and so is
   Figure 8, Panel (a) on PDF p. 48. So the title does not settle the scope. Default: within the survey occupation
   (line 5734); option: all occupations of the workplace.

4. The workplace outcome is built from every register worker of the cell, not only from respondents (lines 696 to 698,
   "track not only the surveyed workers themselves but also other workers at the same workplaces"). The job-spell
   input must cover all workers of the survey workplaces in the window, not only respondents. This goes in
   input-layout.md; it is not a switch.

5. Treatment comparison at the workplace level: all respondents, encouraged against not encouraged, with no restriction
   on adoption ("relative to those without encouragement", lines 1639 to 1640). Stated, so it is not a switch; I note
   it because item g restricts only the worker chain.

## Equation 3, term by term from PDF p. 24 (rendered image notes/pages/p024.png)

- Control term: sum over tau of lambda_{1 tau} X_i 1{t = tau}, under a brace labelled "Controls". Identical to
  equation 2. X_i = survey occupation indicators and age, gender, potential experience in 2022 (lines 707 to 708).
  Each of them gets its own coefficient in every month; the occupation part is the survey-occupation x month fixed
  effect (line 702).
- Trend term: lambda_2 A_i t, under a brace labelled "Time Trends". A single coefficient (subscript 2, no tau or y),
  times the adopter (or, at the workplace level, the encouraged) indicator, times the month t. Linear in t over the
  whole window 2021M1 to 2024M12, not only the pre-period. The origin of t does not matter because alpha_i absorbs
  A_i times a constant.
- Pooled term: sum from y = 2023 to 2024 of beta_y A_i 1{y(t) = y}, brace "Pooled Diff-in-Diffs", with 2022M12
  in 2023 (footnote 13).
- alpha_i + epsilon_it, OLS, clustered at the survey workplace-occupation level.

Readability: equation 3 is printed clearly on PDF p. 24. The trend term and the control term can be read with
certainty. No stop on this point.

## Not switches, recorded for the README

- Survey round: 2024 only for every chain used here (line 2881; figure notes).
- Earnings in nominal kroner or deflated: not stated; a common deflator is absorbed by the month effects.
- Outcome of the worker chain for the bound: log monthly earnings (Figure 7, Panel (a), footnote 14, lines 803 to 806);
  log monthly hours is carried as a second outcome (abstract, "earnings and recorded hours", line 41).
