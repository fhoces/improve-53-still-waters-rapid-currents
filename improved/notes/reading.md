# Row 53: reading of the paper for the code (action 2)

Implementer: Opus (claude-opus-5-5), 2026-12-09. Source: PAPER = database/text/53/2.txt (revision of March 2026,
7,347 lines); PDF = database/files/53/2.pdf. PDF pages rendered at 150 dpi with PyMuPDF into notes/pages/
(p023.png, p024.png, p045.png, p047.png, p048.png) and read from the images. "PDF p." is the page of the PDF file;
the printed page number is two less on these pages (PDF p. 24 = printed p. 22).

## 1. Data (PAPER lines 285 to 320, 397)

- Registers at Statistics Denmark (lines 297 to 306): BFL, monthly job spells from 2008 with earnings, hours,
  occupation and industry, all job spells in Denmark (lines 298 to 300); BEF, demographics; FORMPERS, wealth;
  FIRM, firm financials up to 2022 (lines 306 and 310). The effect analyses use labor market outcomes only (line 310).
- Respondents link to the registers by the deidentified person number pnr (lines 307 to 308).
- Records run through December 2024 (line 120).
- Surveys: 115,000 invited in each of 2023 and 2024 (lines 313 to 314), workplace-based sampling within each of 11
  occupations (lines 315 to 318; Appendix B.1, lines 2853 to 2872).
- All worker characteristics are measured in 2022 (footnote 6, line 397).

## 2. Appendix B (lines 2851 to 2946)

- B.1 (lines 2853 to 2872): 2024 sampling. Equal invitations per occupation (10,450), all workers taken where an
  occupation is smaller, random workplaces with all target-occupation workers taken, individual sampling in the top
  2.5 percent of workplaces, final random adjustment to 115,000.
- B.2 (lines 2874 to 2939): "our main analysis focuses on responses from the 2024 round" (line 2881).
  Table B.1, 2024 column: invitees 115,000; respondents 30,411 (26.4%); in target occupations 26,925 (23.4%);
  complete 25,241 (21.9%); linked to registers 24,796 (21.6%). 2023: main 100,000 invited, 17,907 linked;
  follow-up only 15,000 invited, 2,559 linked.
- Every figure note used below says "Sample: All completed (2024 survey) responses linked to registry data"
  (lines 1558 to 1559, 1643 to 1644, 1735 to 1736, 1814 to 1815).

## 3. Variables of the regressions (lines 690 to 712)

- Y_it: "a labor market outcome (e.g., earnings) for worker i in month-year t" (line 706).
- X_i: "survey-occupation fixed effects and worker pre-determined characteristics, age, gender, and potential
  experience in 2022" (lines 707 to 708).
- A_i: "whether the worker has adopted AI chatbots" (line 708). Adopter = "workers who have ever used AI chatbots
  for work" (line 1451); the question is item 5 of the questionnaire, an adopter answers "Yes, only for work" or
  "Yes, for work and leisure" for any of the listed chatbots (lines 6865 to 6875).
- All specifications include survey-occupation x time fixed effects (line 702).
- Two levels: worker-level effects (by individual usage) and workplace-level effects (by employer initiatives)
  (lines 709 to 713).

## 4. Equation 2, dynamic difference-in-differences (PDF p. 24, read from the image; PAPER lines 719 to 739)

    Y_it = sum_tau lambda_{1 tau} X_i 1{t = tau}            [brace: "Controls"]          (PDF p. 24)
         + sum_{tau != 2022M11} beta_tau A_i 1{t = tau}       [brace: "Dynamic Diff-in-Diffs"] (PDF p. 24)
         + alpha_i + epsilon_it                                                            (PDF p. 24)

Term by term:
1. Controls, sum over every month tau of lambda_{1 tau} X_i 1{t = tau}: each element of X_i (survey occupation
   indicators, age, gender, potential experience, all in 2022) times a month indicator, with its own coefficient for
   every month. The occupation part is the survey-occupation x month fixed effects of line 702. (PDF p. 24)
2. Dynamic DiD, sum over every month tau except 2022M11 of beta_tau A_i 1{t = tau}: one coefficient per month,
   reference month November 2022 (PDF p. 24; text line 737: "indexed to November 2022, the release date of ChatGPT").
3. alpha_i: "individual (workplace) fixed effects" (PDF p. 24; line 736): worker fixed effects at the worker level,
   workplace fixed effects at the workplace level.
4. epsilon_it: error. Estimation by OLS, standard errors clustered "at the survey workplace-occupation level"
   (PDF p. 24; lines 738 to 739).

## 5. Equation 3, pooled difference-in-differences (PDF p. 24, read from the image; PAPER lines 745 to 774)

The saved text scrambles it (lines 745 to 772). Read from the rendered PDF p. 24:

    Y_it = sum_tau lambda_{1 tau} X_i 1{t = tau}            [brace: "Controls"]            (PDF p. 24)
         + lambda_2 A_i t                                    [brace: "Time Trends"]         (PDF p. 24)
         + sum_{y = 2023}^{2024} beta_y A_i 1{y(t) = y}      [brace: "Pooled Diff-in-Diffs"] (PDF p. 24)
         + alpha_i + epsilon_it                                                              (PDF p. 24)

Term by term:
1. Controls: identical to equation 2, sum over every month tau of lambda_{1 tau} X_i 1{t = tau}, the subscript
   "1 tau" and the index "tau" under the sum as in equation 2 (PDF p. 24).
2. Time trend: lambda_2 A_i t. One coefficient lambda_2 (no tau or y subscript), times the adopter indicator A_i,
   times t, the month. So a single adopter-specific linear trend in calendar month over the whole window, before and
   after the launch. Nothing else is printed under the brace. The text below calls it "adopter-specific time trends"
   that "guard against spurious pre-trends" (PDF p. 24; line 768). The origin of t is not stated and does
   not matter with alpha_i (A_i times a constant is absorbed); the unit is one month because t indexes month-year
   (line 706).
3. Pooled DiD: sum from y = 2023 to y = 2024 of beta_y A_i 1{y(t) = y}: two coefficients, one per year after the
   launch. y(t) is the year of month t, except that 2022M12 counts in 2023 (footnote 13, PDF p. 24, lines 773 to 774).
   So the omitted period is 2021M1 to 2022M11 (pre-period), the 2023 term covers 2022M12 to 2023M12 (13 months), the
   2024 term covers 2024M1 to 2024M12 (12 months).
4. alpha_i + epsilon_it: as in equation 2. OLS, clustered at the survey workplace-occupation level (PDF p. 24;
   lines 771 to 772).

Certainty: the trend term and the control term are printed clearly on PDF p. 24 and leave no doubt about their form.
What the equation leaves open is listed as switches (notes/switches-proposal.md), not as a reading problem.

## 6. Worker earnings (lines 778 to 810)

- Comparison: "Each group is compared to non-encouraged non-adopters" (lines 780 to 782; note of Figure 5, line 1551).
  Figure 5, Panel (c) and the row All of Figure 7 pool encouraged and non-encouraged adopters (lines 1549 to 1550).
- Before the launch, adopters earn about 9 percent more (encouraged) and 4 percent more (not encouraged) (line 785).
- Monthly intervals rule out changes larger than 3 percent (line 797), pooled ones larger than 2 percent (line 798),
  footnote 14 (lines 803 to 806) names Figure 7, Panel (a) for the 2 percent bound.
- Appendix F.2 (lines 5530 to 5533) shows hourly wages, intensive-margin hours and extensive-margin employment
  separately.

## 7. Workplace employment (lines 1003 to 1040; Appendix F.4, F.6)

- "Panel (a) shows that workplaces encouraging chatbot use have seen no differential change in total hours"
  (lines 1010 to 1011), "ruling out effects larger than 2%" (lines 1011 to 1012).
- Early-career share: effects above a third of a percentage point ruled out (lines 1015 to 1016).
- About 43 percent of workplaces encourage chatbot use (footnote 21, line 1026).
- Treatment at this level is the encouraged policy reported by the worker: "workplace outcomes ... for workers who
  report encouraged usage policies relative to those without encouragement" (lines 1639 to 1640, 1733 to 1735).
  The main analysis "relies on self-reported employer encouragement" (line 6120); the coworker robustness check
  uses the "workplace-occupation cell j(i)" (line 6142).
- Scope of employment: "our main analysis focuses on employment within workers' respective occupations, Panel (b)
  shows that overall workplace employment remains flat as well" (Appendix F.4, lines 5733 to 5735).
- The registers let the authors follow "other workers at the same workplaces, including those who have since left"
  (lines 696 to 698): workplace outcomes are built from all register workers of the workplace, not only respondents.

## 8. Figures read from the rendered pages

- Figure 5 (PDF p. 45, printed p. 43): Panel (a) log earnings, differences in means; Panel (b) DiD by equation 2,
  encouraged and non-encouraged adopters; Panel (c) occupational mobility. Horizontal axis 2021m1 to 2024m12, dashed
  line at 2022m11. Note: lines 1549 to 1559.
- Figure 7 (PDF p. 47, printed p. 45): pooled equation 3, whiskers 95 percent. Panel (a) worker earnings (Adopter
  DiD), Panel (c) workplace employment (Encouraged DiD); rows All then 10 occupations; markers 2023 (triangle) and
  2024 (dot). Read by eye, row All of Panel (a): 2023 point about 0.004, 2024 point about 0.008, both whiskers inside
  about -0.005 and 0.02. Row All of Panel (c), 2024: point about -0.01, left whisker past -0.02 (about -0.03). These
  agree with the triage's eye readings (WIKI, "The main output"). Note: lines 1730 to 1736.
- Figure 8 (PDF p. 48, printed p. 46): monthly equation 2, Encouraged DiD. Panel (a) is titled "Log Total
  Employment" on the page; the note says "Panel (a) reports log employment" (line 1808), the text says "total
  hours" (line 1011). Panel (c) log hours of incumbent workers, "employed at the workplace throughout the
  pre-period, 2021M1 to 2022M11" (lines 1809 to 1810). Axis 2021m1 to 2024m12. Residual standard deviations in
  December 2024: 0.56, 0.04, 0.08, 0.026, 0.01 (lines 1812 to 1814). Note: lines 1807 to 1815.
- The window of every monthly figure starts at 2021m1 (axis label at line 1505 and others) and ends at 2024m12.
