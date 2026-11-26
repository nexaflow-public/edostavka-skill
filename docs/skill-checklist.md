# Checklist — edostavka-grocery skill

- [x] RED: pressure scenarios written in `tests/scenarios/`
- [x] RED: run scenarios WITHOUT skill, document baseline verbatim (`tests/BL_BASELINE.md`)
- [x] RED: identify patterns in rationalizations/failures — missing concrete API knowledge, not discipline
- [x] GREEN: name uses only letters, numbers, hyphens (`edostavka-grocery`)
- [x] GREEN: YAML frontmatter `name` + `description` (starts with "Use when...", third person, triggers/symptoms)
- [x] GREEN: keywords for discovery throughout (cart, usual purchase, replacement, edostavka.by)
- [x] GREEN: core principle and workflow based on the observed failures
- [x] GREEN: guidance form matched to failure type — recipe plus runnable helper, no heavy prohibition table
- [x] GREEN: one excellent runnable example (`scripts/cart.sh`)
- [x] GREEN: `api.md` reference for endpoints/headers/field shapes
- [x] GREEN: run same scenarios WITH skill, verify compliance (`tests/GREEN.md`)
- [x] REFACTOR: no new rationalizations found; nothing to counter
- [x] REFACTOR: re-test until stable — three scenarios + contract test green
- [x] Quality: quick reference table, common mistakes, no narrative
- [x] Deployment: committed locally; remote creation only on owner request
