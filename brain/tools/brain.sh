#!/bin/sh
# The Brain's script. It keeps the map and the trigger files in step with the
# pages, and runs the mechanical part of the check described in brain/handbook.md.
#
#   sh brain/tools/brain.sh check               report what is out of step; changes nothing
#   sh brain/tools/brain.sh rebuild             rewrite the map's topic lines and the trigger files from the pages
#   sh brain/tools/brain.sh pages <path>        list the pages that relate to a file or folder
#   sh brain/tools/brain.sh checked <page>...   set the checked line of those pages to now
#   sh brain/tools/brain.sh changes-read <page>...   record that the changes up to now were read and the page still holds
#
# It needs git and the usual shell tools. On Windows, run it in Git Bash.

set -u
set -f

top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "This is not inside a git repository."; exit 2; }
cd "$top" || exit 2

TOPICS=brain/topics
MAP=brain/map.md
RULES=.claude/rules/brain
LIMIT=150
US=$(printf '\037')
GS=$(printf '\036')
NL='
'

list_pages() {
  [ -d "$TOPICS" ] || return 0
  find "$TOPICS" -type f -name '*.md' | LC_ALL=C sort
}

list_triggers() {
  [ -d "$RULES/topics" ] || return 0
  find "$RULES/topics" -type f -name '*.md' | LC_ALL=C sort
}

# scan reads every page once. It prints one line per finding and one per page:
#   X <US> message
#   P <US> page <US> checked <US> changes read <US> paths <US> map line <US> trigger file <US> trigger text
# Paths, and the lines of the trigger text, are joined by <GS>.
scan() {
  { list_pages; echo "#triggers"; list_triggers; } | awk -v map="$MAP" -v rules="$RULES" -v limit="$LIMIT" '
    function problem(text) { print "X" US text }
    BEGIN {
      US = "\037"; GS = "\036"
      found = 0
      while ((getline line < map) > 0) {
        found = 1
        sub(/\r$/, "", line)
        if (inmap && line != "") { order[++nmap] = line; onmap[line] = 1 }
        if (line ~ /^## Topics/) inmap = 1
      }
      close(map)
      if (!found) problem(map " is missing or empty.")
      else if (!inmap) problem(map " has no \"## Topics\" line.")
    }
    $0 == "#triggers" { mode = "t"; next }
    mode == "t" {
      if (!($0 in pagetrigger)) problem($0 ": its page does not exist.")
      next
    }
    {
      page = $0
      n = 0; top = 0; intop = 0; inlist = 0; hasrel = 0; npaths = 0
      rw = ""; ck = ""; cr = ""; rel = ""; paths = ""
      while ((getline line < page) > 0) {
        n++
        sub(/\r$/, "", line)
        if (n == 1) { if (line == "---") { top = 1; intop = 1 }; continue }
        if (!intop) continue
        if (line == "---") { intop = 0; continue }
        if (line ~ /^read-when:/) { rw = line; sub(/^read-when:[ \t]*/, "", rw); sub(/[ \t]+$/, "", rw); inlist = 0; continue }
        if (line ~ /^checked:/) { ck = line; sub(/^checked:[ \t]*/, "", ck); sub(/[ \t]+$/, "", ck); inlist = 0; continue }
        if (line ~ /^changes-read:/) { cr = line; sub(/^changes-read:[ \t]*/, "", cr); sub(/[ \t]+$/, "", cr); inlist = 0; continue }
        if (line ~ /^relates-to:/) { hasrel = 1; rel = line; sub(/^relates-to:[ \t]*/, "", rel); sub(/[ \t]+$/, "", rel); inlist = 1; continue }
        if (inlist && line ~ /^[ \t]+-[ \t]+/) {
          v = line
          sub(/^[ \t]+-[ \t]+/, "", v); sub(/[ \t]+$/, "", v); gsub(/^["\047]|["\047]$/, "", v)
          if (v != "") { paths = paths (npaths ? GS : "") v; plist[++npaths] = v }
          continue
        }
        inlist = 0
      }
      close(page)

      trigger = rules "/" substr(page, 7)
      pagetrigger[trigger] = 1
      mapline = "- [" page "](" substr(page, 7) "): " rw
      wanted[mapline] = 1
      listed["brain/" substr(page, 7)] = 1

      if (page ~ / /) problem(page ": the file name has a space in it.")
      if (!top) {
        problem(page ": has no top lines.")
        print "P" US page US "" US "" US "" US mapline US trigger US ""
        next
      }
      if (rw == "") problem(page ": has no read-when line.")
      if (!hasrel) problem(page ": has no relates-to line.")
      else if (rel != "none" && npaths == 0) problem(page ": its relates-to line names no path and does not say none.")
      if (ck == "") problem(page ": has no checked line.")
      else if (ck != "not yet" && ck !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]( [0-9][0-9]:[0-9][0-9](:[0-9][0-9])?)?$/)
        problem(page ": its checked line is neither a date, a date with a time, nor \"not yet\": " ck)
      if (cr != "" && cr !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]( [0-9][0-9]:[0-9][0-9](:[0-9][0-9])?)?$/)
        problem(page ": its changes-read line is neither a date nor a date with a time: " cr)
      if (n > limit) problem(page ": is " n " lines long. About " limit " is the limit.")
      if (inmap && !(mapline in onmap)) problem(page ": its map line is missing or does not match its read-when line.")

      text = ""
      if (npaths > 0) {
        text = "---" GS "paths:"
        for (i = 1; i <= npaths; i++) text = text GS "  - \"" plist[i] (plist[i] ~ /\/$/ ? "**" : "") "\""
        text = text GS "---" GS "The Brain has knowledge about these files in `" page "`."
        text = text GS "Read that page before changing them. After changing them, bring the page up to date."
      }
      actual = ""; lines = 0; state = (getline line < trigger)
      if (state > 0) {
        do { sub(/\r$/, "", line); actual = actual (lines++ ? GS : "") line } while ((getline line < trigger) > 0)
      }
      close(trigger)
      if (npaths > 0 && state < 0) problem(page ": has no trigger file.")
      else if (npaths > 0 && actual != text) problem(page ": its trigger file does not match its relates-to lines.")
      else if (npaths == 0 && state >= 0) problem(page ": relates to nothing but has a trigger file.")

      print "P" US page US ck US cr US paths US mapline US trigger US text
    }
    END {
      for (i = 1; i <= nmap; i++) {
        line = order[i]
        if (line in wanted) continue
        target = line
        if (target !~ /^- \[[^]]*\]\([^)]*\)/) { problem(map ": this line under Topics is not a map line: " line); continue }
        sub(/^- \[[^]]*\]\(/, "", target); sub(/\).*$/, "", target)
        if (!(("brain/" target) in listed)) problem(map ": lists brain/" target ", which does not exist.")
      }
    }
  '
}

# links prints, for every markdown file in brain/, each address it links to: file <US> address
links() {
  find brain -type f -name '*.md' | LC_ALL=C sort | awk '
    BEGIN { US = "\037" }
    {
      file = $0; fence = 0
      while ((getline line < file) > 0) {
        sub(/\r$/, "", line)
        if (line ~ /^[ \t]*(```|~~~)/) { fence = !fence; continue }
        if (fence) continue
        gsub(/`[^`]*`/, "", line)
        while (match(line, /\]\([^)]+\)/)) {
          t = substr(line, RSTART + 2, RLENGTH - 3)
          line = substr(line, RSTART + RLENGTH)
          sub(/[ \t]+".*$/, "", t); gsub(/^<|>$/, "", t)
          if (t ~ /^[a-zA-Z][a-zA-Z0-9+.-]*:/ || t ~ /^#/) continue
          sub(/#.*$/, "", t); gsub(/%20/, " ", t)
          if (t != "" && !seen[file US t]++) print file US t
        }
      }
      close(file)
    }
  '
}

# path_exists PATH: true when the file or folder exists, or the pattern matches a tracked file
path_exists() {
  case "$1" in
    *[*?[]*) [ -n "$(git ls-files -- "$1" 2>/dev/null | head -n 1)" ] ;;
    *) [ -e "$1" ] ;;
  esac
}

# wiring prints what is missing from the four things outside brain/ that connect the Brain to Claude Code
wiring() {
  if [ ! -f CLAUDE.md ]; then
    echo "CLAUDE.md is missing, so nothing loads the Brain."
  else
    loaded=$(tr -d '\r' < CLAUDE.md)
    for f in brain/core/hard-rules.md brain/core/routine.md brain/core/working-rules.md brain/core/project.md brain/map.md; do
      case "$NL$loaded$NL" in *"$NL@$f$NL"*) ;; *) echo "CLAUDE.md has no line @$f." ;; esac
      [ -f "$f" ] || echo "$f is missing."
    done
  fi
  [ -f brain/handbook.md ] || echo "brain/handbook.md is missing."
  if [ ! -f .claude/settings.json ]; then
    echo ".claude/settings.json is missing, so Claude's own memory is not switched off."
  elif ! grep -q -E '"autoMemoryEnabled"[[:space:]]*:[[:space:]]*false' .claude/settings.json; then
    echo ".claude/settings.json does not set autoMemoryEnabled to false."
  fi
  if [ ! -f .gitattributes ] || ! grep -q -E '^brain/map\.md[[:space:]]+merge=union' .gitattributes; then
    echo ".gitattributes has no line \"brain/map.md merge=union\"."
  fi
  [ -f "$RULES/handbook.md" ] || echo "$RULES/handbook.md, the handbook's trigger file, is missing."
  ignored=$(git check-ignore --no-index brain/map.md brain/topics/a-page.md .claude/settings.json "$RULES/topics/a-page.md" .gitattributes 2>/dev/null)
  [ -z "$ignored" ] || echo "Git ignores part of the Brain: $(printf '%s' "$ignored" | tr '\n' ' ')"
}

cmd_check() {
  problems=""; changed=""; never=""; outside=""; count=0
  records=$(scan)

  while IFS=$US read -r kind page checked changesread paths mapline trigger text; do
    case "$kind" in
      X) problems="$problems$page$NL"; continue ;;
      P) ;;
      *) continue ;;
    esac
    count=$((count + 1))
    if [ "$checked" = "not yet" ]; then
      never="$never  $page$NL"
    elif [ -z "$paths" ]; then
      [ -z "$checked" ] || outside="$outside$checked  $page$NL"
    fi
    [ -n "$paths" ] || continue
    old=$IFS; IFS=$GS; set -- $paths; IFS=$old
    for p in "$@"; do
      path_exists "$p" || problems="$problems$page: relates to $p, which does not exist.$NL"
    done
    case "$checked" in
      "not yet" | "") since="" ;;
      [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) since="$checked 00:00" ;;
      *) since="$checked" ;;
    esac
    case "$changesread" in
      "") read="" ;;
      [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) read="$changesread 00:00" ;;
      *) read="$changesread" ;;
    esac
    if [ -n "$read" ]; then
      if [ -z "$since" ] || expr "x$read" \> "x$since" > /dev/null; then since="$read"; fi
    fi
    own=$(git log --format=%h -- "$page" 2>/dev/null)
    found=""
    if [ -n "$own" ]; then
      found=$(git log --format='%h %ad %s' --date=short "${own%%"$NL"*}..HEAD" -- "$@" 2>/dev/null)
    fi
    later=""
    if [ -n "$since" ]; then
      later=$(git log --format='%h %ad %s' --date=short --since="$since" -- "$@" 2>/dev/null)
    fi
    seen=" $(printf '%s' "$own" | tr '\n' ' ') "
    listed=""
    while IFS= read -r c; do
      [ -n "$c" ] || continue
      h=${c%% *}
      case "$seen" in *" $h "*) continue ;; esac
      seen="$seen$h "
      listed="$listed      $c$NL"
    done <<EOF
$found
$later
EOF
    [ -z "$listed" ] || changed="$changed  $page$NL$listed"
  done <<EOF
$records
EOF

  while IFS=$US read -r file address; do
    [ -n "$file" ] || continue
    [ -e "${file%/*}/$address" ] || problems="$problems$file: links to $address, which does not exist.$NL"
  done <<EOF
$(links)
EOF

  marks=$(grep -r -n -E '^(<<<<<<<|>>>>>>>)( |$)' brain "$RULES" CLAUDE.md 2>/dev/null | sed 's/^/Leftover conflict mark: /')
  [ -z "$marks" ] || problems="$problems$marks$NL"
  wired=$(wiring)
  [ -z "$wired" ] || problems="$problems$wired$NL"

  if [ "$count" = 1 ]; then echo "The Brain's check: 1 page."; else echo "The Brain's check: $count pages."; fi
  echo
  if [ -n "$problems" ]; then
    echo "Out of step:"
    printf '%s' "$problems" | sed 's/^/  /'
    echo
  fi
  if [ -n "$changed" ]; then
    echo "Pages to read against these changes, which they have not taken into account:"
    printf '%s' "$changed"
    echo
  fi
  if [ -n "$never" ]; then
    echo "Pages never checked against the project (checked: not yet):"
    printf '%s' "$never"
    echo
  fi
  if [ -n "$outside" ]; then
    echo "Pages that relate to nothing in the project, oldest check first."
    echo "No change in the project can flag them, so the tidy pass reads the oldest:"
    printf '%s' "$outside" | LC_ALL=C sort | head -n 10 | sed 's/^/  /'
    echo
  fi
  if [ -z "$problems" ] && [ -z "$changed" ]; then
    echo "Nothing is out of step."
    return 0
  fi
  return 1
}

cmd_rebuild() {
  [ -f "$MAP" ] || { echo "$MAP is missing."; exit 2; }
  grep -q '^## Topics' "$MAP" || { echo "$MAP has no \"## Topics\" line."; exit 2; }
  records=$(scan)
  count=0; lines=""; lastdir=""

  while IFS=$US read -r kind page checked changesread paths mapline trigger text; do
    [ "$kind" = P ] || continue
    count=$((count + 1))
    lines="$lines$mapline$NL"
    if [ -n "$text" ]; then
      dir=${trigger%/*}
      if [ "$dir" != "$lastdir" ]; then mkdir -p "$dir"; lastdir=$dir; fi
      old=$IFS; IFS=$GS; set -- $text; IFS=$old
      printf '%s\n' "$@" > "$trigger"
    elif [ -f "$trigger" ]; then
      rm -f "$trigger"
      echo "Removed $trigger: its page relates to nothing."
    fi
  done <<EOF
$records
EOF

  while IFS= read -r trigger; do
    [ -n "$trigger" ] || continue
    if [ ! -f "brain/${trigger#"$RULES"/}" ]; then
      rm -f "$trigger"
      echo "Removed $trigger: its page is gone."
    fi
  done <<EOF
$(list_triggers)
EOF
  [ ! -d "$RULES/topics" ] || find "$RULES/topics" -depth -type d -empty -exec rmdir {} \; 2>/dev/null

  { awk '{ print } /^## Topics/ { exit }' "$MAP"; echo; printf '%s' "$lines"; } > "$MAP.new" && mv "$MAP.new" "$MAP"
  if [ "$count" = 1 ]; then echo "Rebuilt the map and the trigger files from 1 page."; else echo "Rebuilt the map and the trigger files from $count pages."; fi
}

cmd_pages() {
  target=$(printf '%s' "$1" | tr '\\' '/')
  target=${target#./}
  case "$target" in "$top"/*) target=${target#"$top"/} ;; esac
  target=${target%/}
  while IFS=$US read -r kind page checked changesread paths mapline trigger text; do
    [ "$kind" = P ] && [ -n "$paths" ] || continue
    old=$IFS; IFS=$GS; set -- $paths; IFS=$old
    for p in "$@"; do
      hit=0
      case "$p" in
        */)
          case "$target/" in "$p"*) hit=1 ;; esac
          case "$p" in "$target"/*) hit=1 ;; esac
          ;;
        *[*?[]*)
          case "$target" in $p) hit=1 ;; esac
          ;;
        *)
          [ "$p" = "$target" ] && hit=1
          case "$p" in "$target"/*) hit=1 ;; esac
          ;;
      esac
      if [ "$hit" = 1 ]; then
        echo "$page"
        break
      fi
    done
  done <<EOF
$(scan)
EOF
}

cmd_checked() {
  now=$(date '+%Y-%m-%d %H:%M:%S')
  for page in "$@"; do
    if [ ! -f "$page" ]; then
      echo "$page: no such file."
      continue
    fi
    if ! grep -q '^checked:' "$page"; then
      echo "$page: has no checked line."
      continue
    fi
    awk -v now="$now" '
      NR == 1 { intop = ($0 ~ /^---\r?$/); print; next }
      intop && /^---\r?$/ { intop = 0; print; next }
      intop && /^checked:/ { print "checked: " now (($0 ~ /\r$/) ? "\r" : ""); next }
      intop && /^changes-read:/ { next }
      { print }
    ' "$page" > "$page.new" && mv "$page.new" "$page"
    echo "$page: checked $now"
  done
}

cmd_changes_read() {
  now=$(date '+%Y-%m-%d %H:%M:%S')
  for page in "$@"; do
    if [ ! -f "$page" ]; then
      echo "$page: no such file."
      continue
    fi
    if ! grep -q '^checked:' "$page"; then
      echo "$page: has no checked line."
      continue
    fi
    awk -v now="$now" '
      NR == 1 { intop = ($0 ~ /^---\r?$/); print; next }
      intop && /^changes-read:/ { next }
      intop && /^---\r?$/ { intop = 0; print "changes-read: " now (($0 ~ /\r$/) ? "\r" : ""); print; next }
      { print }
    ' "$page" > "$page.new" && mv "$page.new" "$page"
    echo "$page: changes read up to $now"
  done
}

case "${1:-}" in
  check) cmd_check ;;
  rebuild) cmd_rebuild ;;
  pages)
    [ $# -ge 2 ] || { echo "Usage: sh brain/tools/brain.sh pages <path>"; exit 2; }
    cmd_pages "$2"
    ;;
  checked)
    [ $# -ge 2 ] || { echo "Usage: sh brain/tools/brain.sh checked <page>..."; exit 2; }
    shift
    cmd_checked "$@"
    ;;
  changes-read)
    [ $# -ge 2 ] || { echo "Usage: sh brain/tools/brain.sh changes-read <page>..."; exit 2; }
    shift
    cmd_changes_read "$@"
    ;;
  *)
    echo "Usage: sh brain/tools/brain.sh check | rebuild | pages <path> | checked <page>... | changes-read <page>..."
    exit 2
    ;;
esac
