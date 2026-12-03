#!/bin/sh
# Log check: measures the sentence of each pog's newest log line.
# Usage: log-check.sh <pog files>
# Prints each pog whose sentence runs over 200 characters and exits 1;
# prints nothing and exits 0 when all are within it.
# The sentence is the text after "- <date> <machine> <id>: " and before
# the first commit id in backticks.
awk -v max=200 '
FNR == 1 { inlog = 0; done = 0 }
/^## / { inlog = ($0 == "## Log"); next }
inlog && !done && /^- / {
    done = 1
    s = $0
    sub(/^- [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9][^:]*: /, "", s)
    if (match(s, /`[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]+`/))
        s = substr(s, 1, RSTART - 1)
    sub(/[ ;,.:(-]+$/, "", s)
    gsub(/[\200-\277]/, "", s)  # count UTF-8 characters, not bytes
    if (length(s) > max) {
        print FILENAME ": log sentence is " length(s) " characters, over " max
        bad = 1
    }
}
END { exit bad }
' "$@"
