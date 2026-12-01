# CLAUDE.md

This file is for Claude Code / AI agents. The full project guide lives in **AGENTS.md** and is
imported below so there is a single source of truth.

@AGENTS.md

## Quick reference

- **Build:** `mvn clean package` → `target/AlttdUtility.jar` (a bare `mvn` works; `clean package`
  is the POM default goal).
- **Language/target:** Java 17, Paper API 1.21.7. Lombok annotation processor is required.
- **No tests exist.** Verify changes by building; runtime testing needs a Paper server.
- **Feature catalog:** see [`docs/FEATURES.md`](docs/FEATURES.md) for every toggle, command,
  permission and required soft-dependency.
- **Open decisions:** see [`docs/open-questions.md`](docs/open-questions.md).

## The one thing to remember

Features are wired in **several** places at once. When you add or change one, keep these in sync:

1. the feature class in `com.darko.main.<author>.<featureName>`,
2. `common/register/Register.java` (listener and/or command registration),
3. the `toggles` list in `common/config/Config.java`,
4. `src/main/resources/plugin.yml` (command + permission), and
5. `common/reload/Reload.java` (only if it needs init on reload).

See the "Checklist: add a new feature" section in AGENTS.md for the full procedure, and the
"Known quirks" section before "fixing" anything that looks off in `pom.xml` or `plugin.yml`.

## Keeping the docs

- **A doc's `> Checked` line** holds one thing: when the whole file was last checked, and against what (for
  `docs/FEATURES.md`, the commit). An edit, a move or a fixed link leaves it alone: git records those.
- **One thing per file:** a section an agent would come for on its own moves, as it stands, into a file of its own
  under `docs/`.
- **Facts are rewritten in place** when they change, never added beside the old value; write only what the code and
  the git history can't tell.
