---
read-when: When something in the project points at a file of the old documentation.
relates-to: none
checked: 2026-12-01 21:26:47
---
# Where the old documentation went

The old documentation is in the repository's history up to the commit `a5bde4f`. It was rebuilt into this Brain by seed version 5 on 2026-12-01.

What pointed at the old files when the rebuild closed: `README.md` (lines 12 to 15, 81 and 88) and `docs/FEATURES.md` (lines 18 and 59) cite `AGENTS.md`, whose knowledge moved here, and `CLAUDE.md` as the full guide. They were re-pointed to the Brain's pages in a commit of their own after the rebuild's finish, with the user's agreement: the AI-agent note in `README.md` to `brain/` and its map, its two "see `AGENTS.md`" lines to `brain/topics/lifecycle-and-reload.md`, `brain/topics/feature-wiring.md` and `brain/topics/code-style.md`, and `docs/FEATURES.md`'s two to `brain/topics/feature-wiring.md` and `brain/topics/quirks.md`. No code, comment or string cites the old files, and `docs/open-questions.md` is named nowhere.

## What was agreed

The user agreed the plan on 2026-12-01. The old documentation's rules about how it was kept ("Keeping the docs" in the old `CLAUDE.md`, the header of `AGENTS.md`, and the preamble of `docs/open-questions.md`), and what replaces each:

- **A doc's `> Checked` line holds when the whole file was last checked, and against what (for `docs/FEATURES.md`, the commit):** each page's `checked` top line; what an old file was checked against goes into its page's source line. `docs/FEATURES.md` stays, and keeps its own `> Checked` line as that document's convention.
- **One thing per file; a section an agent would come for on its own moves into a file of its own under `docs/`:** hard rule 12 and the handbook's splitting.
- **Facts are rewritten in place, never added beside the old value; write only what the code and the git history can't tell:** hard rules 6 and 9, and the routine's step 4.
- **`AGENTS.md` is the single source of truth, which `CLAUDE.md` imports:** the Brain and its `CLAUDE.md`. Dropped.
- **Read the whole of `AGENTS.md` before making changes:** hard rule 3 and the routine's step 2, with the map line of `brain/topics/feature-wiring.md`. Dropped.
- **Open items are dated, labelled ("Decide"), and deleted once settled:** the handbook's `Open question:` entries, which become decisions or findings once answered. The labels are dropped.

The user also agreed on 2026-12-01 that:

- `AGENTS.md`'s knowledge moves into the Brain, and the file is replaced by a three-line `AGENTS.md` that points other AI tools at `brain/`, because other developers of the plugin may use Codex or Cursor here.
- `docs/FEATURES.md` stays, as the product's feature reference, with a short Brain page that points at it and a rule to update it whenever a feature's wiring changes.
- `README.md` (lines 12 to 15, 81 and 88) and `docs/FEATURES.md` (lines 18 and 59), which cite `AGENTS.md` and `CLAUDE.md`, are re-pointed after the rebuild is finished, in a commit of their own.
- The seed's first working rule is kept, and "Where it stands" says "Not known yet", plus the open question on the quirks, which stays open.

## Decisions for this rebuild

- **The scratch files and the seed's `seed-files/` were kept in the user's workbench,** outside the project, as the user's instructions for the rebuild said.
- **The whole rebuild runs in one session,** as the user asked on 2026-12-01: every old file is moved before the first commit, so the start and the moves are one commit, and the close a second. The re-pointing of `README.md` and `docs/FEATURES.md` is a third.
- **What only repeats a document that stays is left out.** `README.md` and `docs/FEATURES.md` stay in the project, so a page points at them for what they already say, and keeps only what they do not.

## The old files

- [x] brain/old-claude.md -> the build, Java 17 and Lombok, and "no tests" to brain/topics/building.md; "The one thing to remember" (the five places a feature is wired in) to brain/topics/feature-wiring.md; its warning to read the known quirks before "fixing" `pom.xml` or `plugin.yml` into the map line of brain/topics/quirks.md; "Keeping the docs" under "What was agreed" above, its `> Checked` rule kept for `docs/FEATURES.md` on brain/topics/feature-catalog.md. Left out: its line that `AGENTS.md` is imported as the single source of truth, and its pointers to `docs/FEATURES.md` and `docs/open-questions.md`, which the map replaces.
- [x] AGENTS.md -> what the project is to brain/core/project.md; the live-server caution to brain/core/working-rules.md; "Build / run / test" and the rule on `lib/` to brain/topics/building.md; "Architecture & lifecycle", the global helpers, the database and the flags to brain/topics/lifecycle-and-reload.md; "The feature pattern", the checklist, "Config conventions", the author packages and "Where to look first" to brain/topics/feature-wiring.md; logging to brain/topics/logging.md; the conventions and the rule against modernising to brain/topics/code-style.md; "Known quirks" to brain/topics/quirks.md. Corrected on the way: `onLoad()` registers the flags only when WorldGuard is found, and SavedItems keeps its items in the config, not the database, whose users are now listed from the code. Found on the way: `lib/` holds a seventh jar, `LiteFlags.jar`, that nothing names (brain/topics/building.md). Left out: the main class and the plugin descriptor's contents, which `plugin.yml` shows; the rest of "Directory / package layout", which the tree shows; what `README.md` already says about building and installing, which a page points at; its header on which file is canonical. The file was replaced by a three-line pointer to `brain/` for other AI tools, as the user agreed.
- [x] docs/open-questions.md -> its one "Decide" item to brain/topics/quirks.md as an `Open question:` entry, which points at the quirks above it instead of naming them twice. Its preamble on how open items are kept is under "What was agreed".
- [x] projects/AlttdUtility/README.md in the user's global Brain (outside this repository) -> its one line (about 70 features; Java 17, Maven, the Paper API 1.21.7) to brain/core/project.md. Its check line (2026-11-16, against the repository and the old `AGENTS.md`) is not carried over, since `brain/core/project.md` names its own sources. It can be cut there.

## Files that stay

- `README.md`: the product's landing page for whoever builds, installs and configures the plugin. It cites `AGENTS.md` and `CLAUDE.md`, re-pointed with the user's agreement after the rebuild.
- `docs/FEATURES.md`: the product's feature reference, which `README.md` offers the plugin's users (the user, 2026-12-01). `brain/topics/feature-catalog.md` points at it.
- `AGENTS.md`, as a three-line pointer: for other AI tools, which read it and not `CLAUDE.md` (the user, 2026-12-01).
- `.editorconfig`: read by editors; its comments hold nothing that is not in `brain/topics/code-style.md`.
- `.claude/settings.json`: Claude Code's settings. It keeps its permission list and holds `"autoMemoryEnabled": false`.
- `.gitignore`: git's own file, unchanged.
- `src/`, `pom.xml` and `lib/`: the plugin. `META-INF/` (empty, not tracked), `.vscode/` and `target/` are ignored or stray, left as they are.
- `CLAUDE.local.md`: private, left as it is.
