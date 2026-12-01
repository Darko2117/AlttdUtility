# Rebuild in progress

This Brain is being rebuilt from the project's older documentation, by seed version 5. The work started on 2026-12-01. The newest commit before it started was `a5bde4f`.

Each line under "The old files" is one old file. Until its line is ticked, that file is still where its knowledge lives, so read it when the Brain has nothing on a topic. This file holds everything needed to carry on, in this session or a later one.

## How to carry on

Start at the first line that is not ticked. Take one old file at a time, and finish it before starting the next:

1. Read the old file. Read `brain/handbook.md` if you have not read it in this session.
2. Move its information into the Brain, by the handbook and by the rules below.
3. Run `sh brain/tools/brain.sh rebuild`, which writes the map lines and the trigger files for the pages.
4. Delete the old file, unless its line says "not in history" or "outside this repository".
5. Tick its line. Say where its information went, and what was left out and why:

   ```markdown
   - [x] Docs/build.md -> brain/topics/build.md. The list of build targets was left out: the build script prints it.
   ```

You may stop between any two files. Before you stop, commit what the session did: the files under `brain/` and `.claude/rules/brain/` that it made or changed, and the old files it deleted. Stage them with `git add -A -- <paths>`, which records a deleted file too, and name the same paths when you commit, so that nothing else goes in. Use a message such as "Rebuild the Brain: 12 of 35 old files moved". Push only if the working rules or the user's own instructions say that Claude pushes.

## The rules for moving knowledge

- **Carry over the information, not the shape.** Fit the old knowledge to the Brain: one topic per page, entries with their kinds, the top lines. Split, merge, re-order and re-word as much as that takes.
- **Lose no detail.** Every number, name, date, reason, condition and warning in what you keep must still be there afterwards. Do not summarise. Where the old text already fits, copy it with file tools or a script: that is the fastest way, and it cannot drop anything.
- **Decide what is kept.** Keep whatever a later session would do worse without: a reason, a decision, a rule, a measurement, a trap, an open question, a record of something that happened. Leave out what only repeats what the project already shows, what is said twice, what is no longer true, and a log of the work day by day. When unsure, keep it.
- **Say where a page came from once**, in a line under its title: the old file's name, today's date, and anything the old file said about when it was last checked. An entry that came from somewhere else says so itself.
- **Leave out the user's own places.** The names of the user's computers, and of their folders outside the project, stay out of the Brain. That includes a line saying when an old file was checked: say what it was checked against, not on which computer.
- **Check what can be checked from here.** A path inside the project that the text names must still exist: correct it or leave it out. Do not try to prove every other claim now. A page whose claims you did not check gets `checked: not yet`, and it is checked the first time it is relied on.
- **Point references at where the knowledge is now.** The line of each old file below names the page it goes to, so a reference can be re-pointed before that file has moved.
- **Write down what you decide.** A choice that later files will need again, such as what kind of table is left out, goes under "Decisions for this rebuild". Every session then makes it the same way.
- **Ask the user** about an old instruction that goes against the hard rules, and before anything that would be hard to undo.
- **If a file turns out to be needed where it is**, because a program reads it or the user says so, leave it there, take its line off the list, and add it under "Files that stay".

Where the old documentation does not fit these rules, fit it to the Brain as best you can, and say what you did on the file's line.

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

## When every line is ticked

1. **Carry over an older Brain's own rules**, if the old documentation was a Brain.
   - Its working rules are the user's. Move all of them.
   - Look at the log of changes at the bottom of its hard rules. If the new hard rules already cover a change, nothing needs doing. If they do not, ask the user whether to make the change again or to drop it. A change that is made again is logged in `brain/core/hard-rules.md`.
   - If its routine or its handbook holds a method that the new one lacks, and the method still fits the new rules, add it to the new one.
2. **Look for what still points at the old files.** Search the whole project for the paths and names of the files that were deleted, code and its comments included. Tell the user what you found, grouped by folder. Do not change the project's own files without asking. Ask once whether to re-point the code comments, in a commit of their own. A string that a program reads or prints, and a file that a tool generates, is changed only at its source, or not at all.
3. **Turn this file into a page.** Make `brain/topics/old-documentation.md`, starting like this:

   ```markdown
   ---
   read-when: When something in the project points at a file of the old documentation.
   relates-to: none
   checked: not yet
   ---
   # Where the old documentation went
   ```

   Under the title, say that the old documentation is in the repository's history up to the commit named at the top of this file. Then move in what stands under "What was agreed", "Decisions for this rebuild", "The old files" and "Files that stay". Mark the page checked with `sh brain/tools/brain.sh checked brain/topics/old-documentation.md`.
4. **Delete this file**, and take its line off the map. Then run `sh brain/tools/brain.sh rebuild`.
5. **Run the check**: `sh brain/tools/brain.sh check`. Put right whatever it lists under "Out of step".
6. **Commit**, as "How to carry on" says, with the message "Finish rebuilding the Brain from seed version 5". Push only if the working rules or the user's own instructions say that Claude pushes.
7. **Tell the user:**
   - that the rebuild is finished;
   - what was left out and why, in a few lines;
   - which old files are still in place because the history did not hold them, and that they are the user's to keep, commit or delete;
   - which old files outside this repository have moved in, so that they can be cut where they live;
   - what in the project still points at the old files;
   - how many pages say `checked: not yet`.
