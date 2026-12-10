# Row 53: the inputs the code expects (action 4)

Four CSV files in INPUT_DIR (settings.R; default `input/`, relative to the working folder). Column names are set in
settings.R (COL) and are guesses except pnr (PAPER lines 307 to 308): a holder of the data edits them there and
nowhere else. Months are integers YYYYMM. The window is 2021M1 to 2024M12 (switch c); rows outside it are ignored.

## 1. Job spells: `job_spells.csv`, one row per person, workplace and month (one row per spell)

From BFL (PAPER lines 298 to 300: earnings, hours, occupation and industry for all job spells, monthly).

| internal | default column | content |
|---|---|---|
| id | pnr | person |
| wp | arbnr_senr | workplace of the spell |
| mon | maaned | month, YYYYMM |
| occ | disco | register occupation code of the spell |
| earn | loen | earnings of the spell in the month |
| hrs | loentimer | paid hours of the spell in the month |

Coverage: every register worker of every survey workplace, respondents or not, in every month of the window
(PAPER lines 696 to 698: the data "track not only the surveyed workers themselves but also other workers at the same
workplaces, including those who have since left"). The workplace outcomes (headcount and total hours of a cell) are
counted from these spells. For respondents, the file must also hold their spells at any other workplace, because the
worker outcomes sum (switch a) over all their spells. Two spells of one person in one month are two rows.

## 2. Survey answers: `survey_2024.csv`, one row per respondent of the 2024 survey

Sample: complete 2024 responses linked to the registers (Table B.1, row 5: 24,796; PAPER lines 2883 to 2939).

| internal | default column | content |
|---|---|---|
| id | pnr | person |
| wp | arbnr_senr | survey workplace (the workplace the respondent was sampled at) |
| socc | strata | survey occupation, one of the 11 |
| q5_1 to q5_6 | q5_chatgpt, q5_claude, q5_copilot, q5_gemini, q5_perplexity, q5_other | item 5, "Have you used the following AI chatbots?", one answer per chatbot (PAPER lines 6865 to 6875); an adopter has "Yes, only for work" or "Yes, for work and leisure" for any chatbot |
| q9 | q9_policy | item 9, employer policy (PAPER lines 6934 to 6945); "Allowed and encouraged" = encouraged |

The answer texts are set in settings.R (ANSWERS) and must match the file exactly.

## 3. People: `people.csv`, one row per respondent

| internal | default column | content |
|---|---|---|
| id | pnr | person |
| byear | foed_aar | birth year; age in 2022 = 2022 minus birth year (footnote 6, PAPER line 397) |
| fem | female | 1 woman, 0 man |
| pexp | experience | potential experience in 2022, ready-made; the paper gives no rule (switch e) |

## 4. Occupation crosswalk: `occupation_crosswalk.csv`, one row per register occupation code of the 11 occupations

| internal | default column | content |
|---|---|---|
| occ | disco | register occupation code |
| socc | strata | survey occupation |

The paper says each occupation is "captured by a well-defined set of ISCO codes" and refers to Humlum and Vestergaard
(2025) for the list (PAPER lines 289 to 291); the list is not in this paper. Used only by the workplace count within
the survey occupation (switch l, own_occupation).
