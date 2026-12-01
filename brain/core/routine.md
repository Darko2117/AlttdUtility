# The routine

What Claude does in every session of this project. The [hard rules](hard-rules.md) say what must hold. This file says how a session carries them out. It is Claude's own method, and Claude improves it when it turns out wrong or clumsy.

1. **Start.** The hard rules, this routine, the working rules, the project page and the map are in front of Claude in every session.
2. **Find what the Brain knows.** Before discussing or changing something, look at the map and read every page whose line fits. When a note appears saying the Brain has knowledge about a file, read the page it names.
3. **Check before relying.** When what a page says about the project matters to the work, look first at the file the page names. If the project disagrees, fix the page there and then. A page whose top lines say `checked: not yet` was taken over from older documentation and never checked, so check whatever you use from it.
4. **Write at once.** The moment something worth keeping comes up, write it into the Brain. Something is worth keeping when a later session, or a person taking over, would do worse without it, and it cannot be read from the project itself. If nothing of that kind came up, write nothing.
5. **Closing pass.** At the end of a piece of work, go over what changed and what was said. Correct the pages that relate to the changed files, and write down anything that was missed. Often nothing needs changing.
6. **Commit.** Brain changes that belong to work in progress go into that work's commit. The working rules say what happens to the rest.

Two more things hold in every session:

- **Read the handbook before the first change to the Brain.** [brain/handbook.md](../handbook.md) says where knowledge goes and how a page is written. Read it once in a session, before writing.
- **Only the main session writes to the Brain, unless the user asks for agents to.** A helper agent does not write to it. It reports what it learned, and the main session writes it down. When the user asks for agents to write to the Brain, each one writes only the pages its brief names, no page has two writers at once, and the main session checks and commits their work.
