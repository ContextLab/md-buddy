#!/bin/bash
# qlopen.sh FILE OUT.png [SETTLE_SECONDS]: open a Finder Quick Look panel on FILE, screenshot
# the screen region it occupies (real pixels, so an occluded panel shows as occluded), and
# leave it open. Prints "x y w h" of the panel.   qlopen.sh --close closes an open panel.
set -euo pipefail
ql_geom() {  # "x y w h" of Finder's Quick Look window, or nothing
  osascript -e 'tell application "System Events" to tell process "Finder"
    repeat with w in windows
      if subrole of w is "Quick Look" then
        set p to position of w
        set s to size of w
        return ((item 1 of p) as text) & " " & (item 2 of p) & " " & (item 1 of s) & " " & (item 2 of s)
      end if
    end repeat
    return ""
  end tell' 2>/dev/null
}
close_panel() {
  if [[ -n "$(ql_geom)" ]]; then
    osascript -e 'tell application "Finder" to activate' >/dev/null
    sleep 0.4
    osascript -e 'tell application "System Events" to keystroke space'
    for _ in $(seq 1 20); do sleep 0.25; [[ -z "$(ql_geom)" ]] && break; done
  fi
}
close_panel
[[ "${1:-}" == "--close" ]] && exit 0
file="$1"; out="$2"
osascript -e "tell application \"Finder\"
  activate
  set f to POSIX file \"$file\" as alias
  reveal f
  select f
end tell" >/dev/null
sleep 0.8
osascript -e 'tell application "System Events" to keystroke space'
geom=""
for _ in $(seq 1 40); do sleep 0.25; geom="$(ql_geom)"; [[ -n "$geom" ]] && break; done
[[ -n "$geom" ]] || { echo "no panel" >&2; exit 1; }
sleep "${3:-4}"
geom="$(ql_geom)"
read -r x y w h <<< "$geom"
screencapture -x -R "$x,$y,$w,$h" "$out"
echo "$geom"
