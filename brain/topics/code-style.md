---
read-when: Before writing or restyling Java code in the plugin, or refactoring across many files.
relates-to:
  - src/main/java/
  - .editorconfig
checked: not yet
---
# The code style used here

The conventions the code actually follows. Taken over on 2026-12-01 from the old `AGENTS.md` ("Conventions actually used here", "Agent conventions"), written from 2026-07-06 with no line saying when it was checked. `.editorconfig` sets the indentation and whitespace for new and edited files; it does not reformat existing ones.

## The conventions

- Four-space indentation, generous blank lines, braces on the same line.
- Heavy use of `static` methods and static state. Features reach global state through `AlttdUtility.getInstance()`.
- Boxed primitives (`Integer`, `Boolean`, `Double`) are used even for locals and loop counters.
- The types of soft-dependency plugins are referenced directly, but reached only **after** an `APIs.isXxxFound()` check (`brain/topics/lifecycle-and-reload.md`).
- `throwable.printStackTrace()` is the usual way errors are handled.
- No dependency injection, and no framework beyond Bukkit and Lombok.

## Rule: match the surrounding style, and don't modernise unprompted
From the old `AGENTS.md`. Do not turn boxed primitives into primitives, rename the author packages, or flatten the config-toggle pattern unless the user asks: each of those touches a lot of code and changes behaviour.
