---
name: neat-cv-optimize
description: Checks and optimizes the CV — finds duplicates/inconsistencies in item-with-level skills, validates entry dates/chronology, checks grammar and typos per document language, and limits the PDF to 2 pages. Use when the CV should be cleaned up, corrected, condensed, or cut to 2 pages. Changes only after user confirmation.
---

# CV: Optimize (duplicates, consistency, 2-page limit)

Optimizes the CV `.typ` file(s) the user is working on. If multiple language
variants exist, apply all changes consistently to every variant. **All changes
are presented to the user as proposals first and only applied after
confirmation.**

## Part 1: Duplicates & inconsistencies in `#item-with-level`

1. Read the CV file and collect all `item-with-level` entries.
2. Check for:
   - **Duplicates** of identical/similar skills across multiple categories.
   - **Inconsistent levels** for similar entries.
   - **Wrong categorization**: each skill belongs in the category matching its
     domain — platform/tech skills under the corresponding tech category,
     programming languages under the corresponding language category, never in
     unrelated categories.
   - **Descending level order**: within a category sort descending by level
     (5 before 4 before 3) for a clean reading pattern.
   - **Invalid levels**: every level must be an integer in 1–5; flag levels
     outside this range or non-integer values.
   - **Typst errors**: `item-with-level` accepts `title` and `level` only as
     *positional arguments* (`#item-with-level("Name", 4)`) — `title:`/`level:`
     as named arguments break the build. The optional `subtitle:` named
     argument (`#item-with-level("Name", 4, subtitle: "Detail")`) is allowed.
3. Present each finding as: *finding → proposed resolution (with level)* and
   **wait for confirmation**. Mark uncertain levels and ask the user, do not guess.
4. After confirmation, apply the changes; if multiple language variants exist,
   apply the same structure 1:1 translated to each variant (technical terms stay
   English, `#set text(lang)` unchanged).

## Part 1b: Entries (`#entry`)

Checks for professional experience, education, and other `#entry` blocks:

- **Consistent date formats** across all entries (same pattern for single dates
  and ranges), matching the selected document language
  (`#set text(lang: "en")`) — such as English `Jan 2020 – Mar 2022`, German
  `Jan. 2020 – Mär. 2022`.
- **Strictly descending chronology**: entries listed newest first within each
  section.
- **No unexplained gaps** longer than ~6 months between positions.
- **Typst errors**: `entry` takes `title`, `date`, `institution`, `location` as
  *named arguments* and `description` as the single *positional argument* —
  passing `description:` as a named argument breaks the build. (`reference` is
  a semantic alias with the same signature.)

Present findings as in Part 1 (*finding → proposed resolution*) and **wait for
confirmation** before applying; apply to every language variant.

## Part 1c: Language quality (cross-cutting)

Generic validation of grammar and typos, applied in the context of all other
scopes (Part 1, Part 1b, Part 2) — every user-visible text is checked:

- **Grammar**: correct and consistent grammar in all titles, descriptions,
  bullets, and sidebar texts — consistent tense in professional experience
  bullets, complete sentences where intended, consistent capitalization.
- **Typos**: no spelling errors; spelling and hyphenation must follow the
  document language selected via `#set text(lang: ...)`.

Technical terms stay English in every language variant (see Part 1). Findings
are presented as in Part 1 (*finding → proposed correction*) and **wait for
confirmation** before applying; apply to every language variant.

## Part 2: Limit PDF to a maximum of 2 pages

1. Count pages (the skill script uses `pdfinfo`):

   ```sh
   <path-to-skill>/scripts/pages.sh <cv-file>.typ
   ```

2. Fundamental approach when cutting: activities and contributions to employers are
   summarized **less from a technological and more from a business-impact
   perspective**.

   **Formulation rules (business impact first):**

   1. Ideally every bullet follows the pattern: *result/benefit → context/technology*:
      - Good: "Enabled faster release cycles through automated build pipelines
        (CI optimization, tooling)."
      - Bad: "Optimization of build systems for improved pipeline resource usage
        (tooling)."
   2. Technologies are named as context in parentheses or after the fact — they are
      never the hook of the sentence. Technology lists may be shortened as long as
      the impact remains convincing.
   3. Use impact vocabulary: enabled, reduced, accelerated, secured, prevented,
      prepared market launch/certification, protected revenue, prevented reputational
      damage — instead of: implemented, configured, refactored.
   4. Business categories for prioritization (highest benefit is kept):
      revenue/market launch, compliance/certification (CRA, IEC 62443, ...),
      risk avoidance (reputation, security, safety), cost/efficiency, team enablement/scalability.
   5. Quantification: prefer bullets with measurable results (percentages,
      durations, revenue, headcount); flag bullets without any number as cut
      candidates.
   6. Pure implementation details that transport no recognizable benefit are dropped
      first — even if technically interesting.

3. Cutting stages, prioritized (business-impact rules apply in every stage):
   0. Layout levers before content cuts (cheaper than deleting content, only
      after confirmation): adjust page margins / `layout-sizes`
      (`DEFAULT_LAYOUT_SIZES` in `state.typ`), sidebar font scale
      (`SIDE_CONTENT_FONT_SIZE_SCALE`), `item-pills` font scale
      (`ITEM_PILLS_FONT_SIZE_SCALE`) — recompile and re-check the page count
      before any content is touched.
   1. Summarize bullets in professional experience (most recent position detailed,
      older ones strongly condensed; positions before 2018 down to 1 bullet) —
      condensing each to *result/benefit → context/technology*.
   2. Remove redundancy between sidebar and main content (skills appear only in the
      sidebar, results only in the main content).
   3. Make sidebar entries (languages/interests/personal) more compact, `item-pills`
      instead of many `item-with-level` entries for niche topics.
   4. Last resort: merge positions (only after confirmation).
4. **Never** remove levels/standards (CRA, IEC 62443, NIS2, IEC 61508) from the
   skills overview to save space — they are the profile core.
5. Present each cutting stage to the user for confirmation, then apply, recompile,
   and re-check the page count until ≤ 2.

## Wrap-up

- Compile (`typst compile ... cv-check.pdf`) and report page count + change
  summary.
