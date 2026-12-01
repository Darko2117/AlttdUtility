# Handbook

How this Brain is kept. The [hard rules](core/hard-rules.md) say what must hold, and the [routine](core/routine.md) says what Claude does in every session. This file holds the rest: where knowledge goes, how a page is written, and how the Brain is checked. It is Claude's own, and Claude improves it when a method here turns out wrong or clumsy.

## What goes in and what stays out

The routine gives the test for what is worth keeping. Things that usually pass it:

- a rule the user gave for how to work
- a decision, with its reason and what was rejected
- a problem, with its symptom, its cause, and the fix or workaround
- something that took effort to find out
- what a tool that was built is for, and when to use it
- an open question, and what is known so far
- a record of something that happened, when later work leans on it: a release, a milestone, a measurement
- who works on the project and in what role
- where the project stands

What stays out:

- **Secrets.** Never a password, key or token. A note on where a secret is kept may go in.
- **Private details about people.** Contact details, and anything about a person that the work does not need. Names and roles go in, as the project itself uses them: the Brain has to be able to say who is who.
- **Anything the project already says.** Not what the code does, how the files are laid out, or what the history shows. Point to the file instead.
- **A log of the work.** What was done day by day is in the repository's history.
- **Binary files.** Point to where the asset sits in the project.
- **Text copied from outside.** A web page, an issue or a tool's output is never pasted in. Write what was learned in your own words and say where it came from.

The Brain can point to a document that stays in the project, such as a tool's own README or a pack of rules that comes from outside. It does not keep such a document true. That is the job of whoever owns it. When sessions need to know that such a document is there, give it a short page that says what it is and when to read it.

## Where it goes

- A rule from the user that has to hold in every session goes in [core/working-rules.md](core/working-rules.md).
- What the project is for and where it stands goes in [core/project.md](core/project.md).
- Everything else goes on a topic page under `topics/`.

To place something on a topic page:

1. Look at the map. If a page already covers the topic, open it and add to it or correct it there.
2. If the knowledge is already written somewhere, update it where it is. Link to it from other pages instead of writing it again.
3. Only when no page fits, make a new one.

## Pages

A page is one markdown file under `topics/`, about one topic. Topics follow what future work will be about: a part of the project, a tool, a recurring task. They do not follow the type of knowledge. The decisions, problems and open questions about logins all go on the page about logins.

- **Name** the file after its topic, plainly, in lower case with hyphens, so that the right file can be guessed from a question: `topics/login-sessions.md`.
- **Folders** appear only when several pages form a group, and never more than one level deep: `topics/auth/sessions.md`.
- **Size** is about 150 lines. Split a page that outgrows that.

A page looks like this. The example is about an imaginary login system:

```markdown
---
read-when: Before discussing or changing logins, tokens or session expiry.
relates-to:
  - src/auth/
  - config/session.yaml
checked: 2026-11-29 14:05:30
---
# Login sessions

How login sessions work, why they were built this way, and what has gone wrong.

## Decision: tokens are replaced on every request
Decided with the user on 2026-10-02. A stolen token stops working after one use.
Long-lived tokens were tried first and dropped, because one leaked token gave access for weeks.

## Problem: sessions end early when the server clock drifts
Seen on 2026-11-12 in `src/auth/session.ts`, cause confirmed by a test.
The expiry check compares against the server's clock. Workaround: allow thirty seconds either way.

## Open question: should sessions survive a deploy?
Raised on 2026-11-20, not answered yet. It decides whether sessions can stay in memory.
```

### The top lines

- **`read-when`** is one line saying when this page should be read. Write it as a cue: "Before discussing or changing ...".
- **`relates-to`** lists the files and folders whose change could make this page wrong, one to a line, as paths from the top of the project.
  - A folder ends in `/` and means everything inside it.
  - A `*` may stand for part of a file name when many files share one: `src/settings/Game*.cs`.
  - Keep the list as narrow as is true.
  - A page that depends on no file in the project says `relates-to: none`. That goes for a page about an outside service, a person, or a tag or branch.
- **`checked`** is the date and time at which the whole page was last brought in line with the project. For a page about something outside the project, it is when the page was last confirmed. Set it with `sh brain/tools/brain.sh checked <page>`. A page taken over from older documentation without being checked says `checked: not yet`.
- **`changes-read`** is a line a page has only when it needs one. It is the time up to which the changes in the things the page relates to were read against the page, and the page still held, without the whole page being checked. Set it with `sh brain/tools/brain.sh changes-read <page>`. Marking the page checked takes the line away.

### Entries

Each section of a page is one entry.

- **The heading** says what the entry is, and names its kind when it has one: `Decision:`, `Problem:`, `How-to:`, `Finding:`, `Open question:`, `Idea:`, `Rule:`. A section that only explains how something works needs no kind.
- **A number that something outside the Brain cites** stays in the entry's heading, after the kind: `## Decision D-17: the demo never saves`. One search then still finds every entry of a kind, and another finds the number.
- **Every entry says how it is known**: the user said it, it was seen in a named file, it was tested, it was read at a link, or it is a guess. Give the date. When a whole page comes from one source, say so once, in a line under the title.
- **A claim about the project names the file it is about**, as a path in backticks.
- **Write for a reader who was not there**: present tense, full sentences, no "as discussed" and no "yesterday".

Entries change shape instead of piling up:

- An open question that gets answered is rewritten as a decision or a finding.
- An idea that is taken up becomes a decision. One that is turned down is deleted, unless the reason is worth keeping.
- A fixed problem is deleted, unless it leaves a lesson.
- A reversed decision becomes the new decision, plus a line on why the old one was dropped.

## The map and the trigger files

Every page has two copies of its top lines. The page is the original, and the script makes the copies:

```
sh brain/tools/brain.sh rebuild
```

Run it whenever a page is created, renamed or deleted, or its `read-when` or `relates-to` changes. It can be run at any time, and it is also how a conflict in the map or a trigger file is solved. The handbook is not a page: its map line and its trigger file, `.claude/rules/brain/handbook.md`, are fixed and the script leaves them alone.

**A map line** is in [map.md](map.md) under "Topics", sorted by path. It is a link to the page, then the page's `read-when` line. The link's text is the page's path from the top of the project. The link itself is the path from `brain/`:

```markdown
- [brain/topics/auth/sessions.md](topics/auth/sessions.md): Before discussing or changing logins, tokens or session expiry.
```

**A trigger file** is in `.claude/rules/brain/`, at the same path as its page. The page `brain/topics/auth/sessions.md` has the trigger file `.claude/rules/brain/topics/auth/sessions.md`:

```markdown
---
paths:
  - "src/auth/**"
  - "config/session.yaml"
---
The Brain has knowledge about these files in `brain/topics/auth/sessions.md`.
Read that page before changing them. After changing them, bring the page up to date.
```

- Claude Code shows the trigger file's text the moment a matching file is read or edited. That is the note the routine speaks of.
- A page with `relates-to: none` has no trigger file.
- A path with characters that mean something in a pattern, such as square brackets, may not match. Name the folder above it instead.
- If the script cannot be run, write the two copies by hand, in exactly these shapes.

## Finding the pages for a file

The trigger files do this by themselves when a file is read or edited. When no note appeared, for example because a file was changed by a command, ask the script:

```
sh brain/tools/brain.sh pages src/auth/session.ts
```

## Changing pages

- **Small edits.** Change only the lines that need changing. Never rewrite a whole page. Rewriting loses detail and collides with other sessions.
- **Marking a page checked.** Do it only when the whole page has been read against the project. After a small change, it is enough to put right the entries that the change touches, and to leave the page's `checked` line as it is.
- **Splitting.** When a page passes about 150 lines, split it by sub-topic into new pages. Give each new page its own top lines, then run the script's `rebuild`. A new page says `checked: not yet`, unless the whole of it was read against the project during the split. It does not take over the old page's time. A page made by merging two takes the older of their two times, or `not yet` if either of them says so.
- **Renaming or moving.** Search the Brain for links to the old path and fix them, then run `rebuild`.
- **Deleting.** When nothing on a page is true or useful any more, delete the page and run `rebuild`. The repository's history keeps it.

## Working alongside other sessions

- **Helper agents.** Only the main session writes to the Brain, unless the user asks for agents to. When a helper agent needs knowledge from the Brain, hand it the pages. When the user asks for agents to write to it, give each agent its own pages, so that no page has two writers at once, and check and commit their work in the main session.
- **Read again before editing** a page that another session may have changed.
- **If two versions of a page collide**, keep both, then check them against the project and merge them into one.
- **If the map or a trigger file collides or looks wrong**, run `rebuild`.

## The check

Run it when the user asks, before a handover, and whenever the Brain seems out of step with the project. It reports. It never blocks work.

```
sh brain/tools/brain.sh check
```

**What the script reports, and what to do about it:**

- **Out of step.** A page without its top lines, a `relates-to` path that no longer exists, a map line or trigger file that does not match its page, a link that leads nowhere, a page over about 150 lines, a leftover conflict mark, or wiring that is missing. Put each one right. `rebuild` repairs the map and the trigger files.
- **Pages to read against changes.** For each page it asks git what changed in the things the page relates to, both since the page's last commit and since its `checked` time, or its `changes-read` time if that is later. A commit that also changed the page is left out. Read the page against each change listed, and fix it or confirm it. If the whole page was read, mark it checked. If only the changes were read and the page still holds, record that with `sh brain/tools/brain.sh changes-read <page>`. Either way, the page leaves the list once it is committed.
- **Pages never checked.** These say `checked: not yet`. Nothing needs doing at once: each is checked when it is first relied on.
- **Pages that relate to nothing in the project**, oldest check first. No change in the project can flag these, so the tidy pass reads the oldest.

**The tidy pass** needs reading, so the script cannot do it. Look for:

- the same knowledge written in two places
- entries that could be read from the project
- entries that contradict each other
- entries that do not say how they are known
- secrets, and private details about people
- the oldest pages about things outside the project

Fix what it finds with small edits.

## The wiring

Four things outside `brain/` connect the Brain to Claude Code. If one is lost, the Brain can still be read as plain files, but it stops reaching sessions by itself.

- **`CLAUDE.md`** at the top of the project loads the four core files and the map, with one line starting with `@` for each.
- **`.claude/settings.json`** holds `"autoMemoryEnabled": false`, which switches Claude's own memory off for this project.
- **`.gitattributes`** holds the line `brain/map.md merge=union`, which lets git merge the map without conflicts, and two lines that keep the line endings of the Brain's files the same on every computer.
- **`.claude/rules/brain/`** holds the trigger files.

The script `brain/tools/brain.sh` is part of the Brain. It needs git and a shell. On Windows, run it in Git Bash.

## The core files

The core files are the four files in `core/`. Every change to one of them is mentioned to the user in one line. A new line on the map is an ordinary update and is not announced.

- **`hard-rules.md`** changes only when the user and Claude both agree. Each time, add an entry to its log: what changed, when, why, and that the user agreed.
- **`routine.md`** is Claude's own method. Keep it short, because every session reads it.
- **`working-rules.md`** holds what the user said, close to their own words, with the date. When the user gives an instruction that is meant to last, write it here at once, or on the topic's page if it matters only for that topic.
- **`project.md`** stays very short. Its "Where it stands" part goes out of date fastest: correct it whenever it is wrong, and update it when the work moves on.
