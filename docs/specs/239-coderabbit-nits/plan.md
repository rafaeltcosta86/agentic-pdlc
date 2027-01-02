# Plan — #239 Minor CodeRabbit fixes from #228 and #234

1. `bin/cli.js`: new `needsClaudeExtension(dir)` (root `CLAUDE.md` exists and lacks `<!-- agentic-full -->`); `runUpdate` returns early only when QA Agent and Sentinel are active **and** no extension is needed.
2. `bin/cli.js`: `migrateQaAgentToGemini` replaces the file only when it mentions `models.github.ai` **and** does not already call `generativelanguage.googleapis.com`.
3. `bin/cli.js`: the QA Agent activation message and the migration notice move to `i18n` keys (`update_qa_configured`, `update_qa_migrated`), three languages each.
4. `SETUP.md`, `docs/pdlc.md`, `templates/full/docs/pdlc.md`: after `spec:approved`, ask the same assistant to implement the issue; nothing starts it automatically.
5. `AGENTS.md`: Template Purity gets an exception for placeholders of retired configuration (e.g. `{{IMPLEMENTATION_AGENT}}` after Jules).
6. `tests/cli.test.js`: tests for AC1 (`needsClaudeExtension`) and AC2 (migration skips a Gemini workflow that only mentions the old host in a comment).

## Files
- `bin/cli.js`
- `tests/cli.test.js`
- `SETUP.md`
- `docs/pdlc.md`
- `templates/full/docs/pdlc.md`
- `AGENTS.md`
- `docs/specs/239-coderabbit-nits/spec.md`
- `docs/specs/239-coderabbit-nits/plan.md`
