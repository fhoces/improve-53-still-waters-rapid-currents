# settings.R: the one place for every input path, every input column name and every switch.
#
# Code for: Humlum and Vestergaard, "Still Waters, Rapid Currents: Early Labor Market Transformation
# under Generative AI", NBER Working Paper 33777 (revision of March 2026). Written from the paper; the
# authors published no code. "PAPER line N" refers to the line of the text of that revision as saved by the
# project (7,347 lines); "PDF p. N" to the page of its PDF file (131 pages).
#
# Run every script from the folder that holds code/ (the working folder):
#   Rscript code/01_worker_panel.R ; Rscript code/02_workplace_panel.R ; Rscript code/03_estimate.R
# or Rscript code/run_all.R. All paths below are relative to that folder.

# ---------------------------------------------------------------------------------------------------------
# Paths. Three environment variables can redirect them (the made-up test uses them); a holder of the data
# edits the defaults here instead.
# ---------------------------------------------------------------------------------------------------------
INPUT_DIR  <- Sys.getenv("R53_INPUT_DIR",  "input")
OUTPUT_DIR <- Sys.getenv("R53_OUTPUT_DIR", "output")
# Label for outputs made from made-up data. Empty for a real run. When set, every output file name starts
# with OUT_PREFIX and every output file starts with the line "# <label>".
RUN_LABEL  <- Sys.getenv("R53_LABEL", "")
OUT_PREFIX <- if (nzchar(RUN_LABEL)) "MADEUP-execution-test-no-result_" else ""

IN <- list(
  spells     = file.path(INPUT_DIR, "job_spells.csv"),     # job spells, person x workplace x month
  survey     = file.path(INPUT_DIR, "survey_2024.csv"),    # one row per 2024 respondent
  people     = file.path(INPUT_DIR, "people.csv"),         # one row per respondent: birth year, gender, experience
  crosswalk  = file.path(INPUT_DIR, "occupation_crosswalk.csv")  # register occupation code -> survey occupation
)

# ---------------------------------------------------------------------------------------------------------
# Input column names. GUESSES: the paper names only pnr (PAPER lines 307 to 308). The others follow the
# package of the same authors' other paper (pnr, arbnr_senr, strata, female, experience, loentimer) or are
# placeholders. A holder of the data must check every one. No other script contains these names: each script
# renames the columns to internal names on reading (see rename_in() in 00_functions.R).
# ---------------------------------------------------------------------------------------------------------
COL <- list(
  spells = c(
    id   = "pnr",          # person
    wp   = "arbnr_senr",   # workplace of the spell
    mon  = "maaned",       # month as an integer YYYYMM (placeholder name)
    occ  = "disco",        # register occupation code of the spell (placeholder name)
    earn = "loen",         # earnings of the spell in the month (placeholder name)
    hrs  = "loentimer"     # paid hours of the spell in the month
  ),
  survey = c(
    id     = "pnr",
    wp     = "arbnr_senr",  # survey workplace (the workplace the respondent was sampled at)
    socc   = "strata",      # survey occupation, one of the 11 (PAPER lines 284 to 287)
    q5_1   = "q5_chatgpt",  # questionnaire item 5, one answer per chatbot (PAPER lines 6865 to 6875)
    q5_2   = "q5_claude",
    q5_3   = "q5_copilot",
    q5_4   = "q5_gemini",
    q5_5   = "q5_perplexity",
    q5_6   = "q5_other",
    q9     = "q9_policy"    # questionnaire item 9, employer policy (PAPER lines 6934 to 6945)
  ),
  people = c(
    id    = "pnr",
    byear = "foed_aar",     # birth year (placeholder name); age in 2022 = 2022 - birth year
    fem   = "female",       # 1 = woman, 0 = man
    pexp  = "experience"    # potential experience in 2022, ready-made (switch e)
  ),
  crosswalk = c(
    occ  = "disco",
    socc = "strata"
  )
)

# Answer texts of the questionnaire (PAPER lines 6865 to 6875 and 6934 to 6945).
ANSWERS <- list(
  q5_work        = c("Yes, only for work", "Yes, for work and leisure"),   # an adopter has one of these
  q9_encouraged  = "Allowed and encouraged",
  q9_dont_know   = "Don't know"
)

# ---------------------------------------------------------------------------------------------------------
# Switches a to m. Each: default, the PAPER line it rests on, or "not stated in the paper".
# ---------------------------------------------------------------------------------------------------------
SW <- list(
  # a. Monthly earnings and hours of a worker from job spells. "sum": all spells of the month summed;
  #    "main": the spell with the largest earnings. Not stated in the paper; BFL records all job spells
  #    (PAPER lines 298 to 300).
  a_job_aggregation = "sum",

  # b. Months with zero earnings or hours under the log. "drop": the worker-month is left out of that log
  #    outcome; "log1p": log(1 + value). Not stated in the paper; extensive-margin employment is shown apart
  #    (Appendix F.2, PAPER lines 5530 to 5533). Applies to the workplace outcomes too.
  b_zero_in_log = "drop",

  # c. Months used and the reference month. Axes start at 2021m1 (PAPER line 1505), records run through
  #    December 2024 (line 120), reference November 2022 (line 737; equation 2, PDF p. 24), pre-period
  #    2021M1 to 2022M11 (lines 1809 to 1810).
  c_first_month = 202101L,
  c_last_month  = 202412L,
  c_ref_month   = 202211L,

  # d. Form of the controls age, gender and potential experience, measured in 2022 (PAPER lines 707 to 708,
  #    footnote 6 line 397), each interacted with month indicators, plus survey occupation x month fixed
  #    effects (line 702). "linear": age and experience enter linearly; "bands": in bands of d_band_width
  #    years. The form is not stated in the paper.
  d_control_form = "linear",
  d_band_width   = 5,

  # e. Potential experience. No definition in the paper (3 hits: PAPER lines 387, 708, 6168). Taken as a
  #    ready-made input column (COL$people["pexp"]); the rule that makes it is unknown. Only "input".
  e_experience_source = "input",

  # f. Adopter: ever used AI chatbots for work in the 2024 survey (PAPER line 1451), item 5 answered with a
  #    work answer for any chatbot (lines 6865 to 6875). Encouraged: "Allowed and encouraged" (line 6937).
  #    Whether the other four answers, "Don't know" among them (line 6945), are pooled as not encouraged is
  #    not stated. "pool": pooled as not encouraged; "drop": respondents answering "Don't know" are left out.
  f_dont_know = "pool",

  # g. Worker sample: adopters (encouraged and not) against non-encouraged non-adopters; non-adopters at
  #    encouraged workplaces are left out (PAPER lines 780 to 782, 1551). Stated. Only this value.
  g_worker_sample = "adopters_vs_nonencouraged_nonadopters",

  # h. Trend of equation 3: lambda_2 A_i t, one coefficient, t a linear month count over the whole window
  #    (equation 3, PDF p. 24; text "adopter-specific time trends", PAPER line 768). "linear" is the paper;
  #    "none" drops the term and is NOT the paper (diagnostic only).
  h_trend = "linear",

  # i. Year terms of equation 3: 2022M12 counts in the 2023 term (footnote 13, PAPER lines 773 to 774), so the
  #    2023 term covers 2022M12 to 2023M12 (13 months) and the 2024 term 2024M1 to 2024M12. Stated.
  i_year_terms = list(y2023 = c(202212L, 202312L), y2024 = c(202401L, 202412L)),

  # j. Standard errors: one-way clustered on the survey workplace x survey occupation cell
  #    ("at the survey workplace-occupation level", PAPER lines 738 to 739 and 771 to 772; the cell j(i),
  #    line 6142). Stated. Only "cell".
  j_cluster = "cell",

  # k. Workplace regressions. The unit is not stated in the paper. The notes speak of workplace outcomes
  #    "for workers who report encouraged usage policies relative to those without" (PAPER lines 1639 to 1640,
  #    1733 to 1735); the main analysis uses self-reported encouragement (line 6120); no weights are stated.
  #    02_workplace_panel.R builds both units; 03_estimate.R estimates both.
  #    k_fe_respondent_rows, on one row per respondent and month:
  #      "respondent" (default): one fixed effect per respondent. DEPARTS from the paper's literal wording
  #        "individual (workplace) fixed effects" (PAPER line 736). Reason: the treatment is the respondent's own
  #        answer, which can differ inside a workplace, and equation 2 has no separate treatment level term, so
  #        workplace fixed effects would leave the treated group's level in the monthly terms. Each respondent has
  #        one survey workplace, so respondent effects nest the workplace effect. (Adviser, 2026-12-09.)
  #      "workplace": one fixed effect per survey workplace x survey occupation cell: the paper's literal wording.
  #    The other unit, one row per cell and month with cell fixed effects, is always built and estimated;
  #    k_cell_encouraged says when a cell counts as encouraged: "any" respondent says so (default) or the
  #    "majority" of its respondents. Not stated in the paper; it would sit with the notes on workplace outcomes
  #    "for workers who report encouraged usage policies" (PAPER lines 1639 to 1640).
  k_fe_respondent_rows = "respondent",
  k_cell_encouraged    = "any",

  # l. Workplace outcomes: the text says "total hours" (PAPER line 1011), the note of Figure 8 "log employment"
  #    (line 1808); both are built: log headcount (distinct persons with a spell in the cell and month) and log
  #    total hours. Scope: "own_occupation" counts only spells in the cell's survey occupation ("employment
  #    within workers' respective occupations", Appendix F.4, line 5734); "all_occupations" counts every spell
  #    at the workplace (Figure F.6, Panel (b), lines 5734 to 5735).
  l_scope = "own_occupation",

  # m. Register-side exclusions (workers with no job in a month, workplaces with no worker in a month). Not
  #    stated in the paper; it would sit with the description of BFL (PAPER lines 297 to 310) or the sample
  #    lines of the figure notes (e.g. line 1558). "keep": nothing is excluded beyond what the log drops under b (a month with no
  #    spell has no row); "fill_zero": such months are filled with zero earnings, hours and headcount, which
  #    matters only with b = "log1p".
  m_register_exclusions = "keep"
)

# Bound printed by the paper for the pooled estimates (PAPER line 798, footnote 14 lines 803 to 806;
# workplace level lines 1010 to 1012): an interval inside plus and minus BOUND rules out effects larger than 2%.
BOUND <- 0.02
CONF_LEVEL <- 0.95

# Test hook: a file named by R53_SWITCH_OVERRIDE may change entries of SW after this point (the made-up test
# uses it to run the alternative values). Empty for a real run.
SWITCH_OVERRIDE <- Sys.getenv("R53_SWITCH_OVERRIDE", "")
if (nzchar(SWITCH_OVERRIDE)) source(SWITCH_OVERRIDE)
