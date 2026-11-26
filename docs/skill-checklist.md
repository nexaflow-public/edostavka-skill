# Checklist — edostavka-grocery skill

- [ ] RED: pressure scenarios written in `tests/scenarios/`
- [ ] RED: run scenarios WITHOUT skill, document baseline verbatim
- [ ] RED: identify rationalizations/failure patterns
- [ ] GREEN: name uses only letters, numbers, hyphens
- [ ] GREEN: YAML frontmatter `name` + `description` (starts with "Use when...", third person, triggers/symptoms)
- [ ] GREEN: keywords for discovery throughout
- [ ] GREEN: core principle and workflow based on the observed failures
- [ ] GREEN: guidance form matched to failure type (recipe for shaping, prohibition+rationalizations for discipline)
- [ ] GREEN: one excellent runnable example (`scripts/cart.sh`)
- [ ] GREEN: `api.md` reference only if heavy (endpoints/headers/shapes)
- [ ] GREEN: run same scenarios WITH skill, verify compliance
- [ ] REFACTOR: new rationalizations found and counters added
- [ ] REFACTOR: re-test until stable
- [ ] Quality: quick reference, common mistakes, no narrative
- [ ] Deployment: commit locally; remote creation only on owner request
