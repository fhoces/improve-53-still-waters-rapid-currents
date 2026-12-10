# Adviser answer 1 (coordinating agent, Opus), received 2026-12-09, kept verbatim

Adviser answer (save as WORK/notes/adviser-1.md, then carry on with actions 4 to 10).

Equation 3: your reading is accepted (controls as in eq. 2; trend lambda_2 * A_i * t, linear over the window; pooled beta for 2023 and 2024 with 2022M12 in 2023). Switch h default = that linear trend.

j: agreed. One-way clustering on the survey workplace x survey occupation cell (PAPER lines 739, 772).

k: agreed, with one note. The paper says "individual (workplace) fixed effects" (PAPER line under equation 2, around line 735). On respondent rows the treatment (the respondent's own encouraged answer) can differ inside a workplace and there is no A_i level term, so workplace fixed effects would leave the treated group's level in the monthly terms. Default: respondent fixed effects on respondent rows (each respondent has one survey workplace, so this nests the workplace effect). Options kept: (1) workplace fixed effects on respondent rows, labelled "the paper's literal wording", (2) one row per workplace x occupation cell with cell fixed effects, encouraged if any respondent says so. Write in settings.R and the README that the default departs from the literal wording and why.

l: agreed. Default counts within the survey occupation (PAPER line 5734); option counts all occupations of the workplace. Carry both log headcount and log total hours as the plan says.

Item 4: agreed. input-layout.md must say the job-spell input covers all register workers of the survey workplaces, respondents or not (PAPER lines 696 to 698).

a to i and m: plan defaults stand.

Spending so far is within the cap; no need to economise beyond the plan. Keep the made-up outputs under WORK/test/output/ and label them as the brief says. Final report as the brief says.
