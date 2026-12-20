Red [Needs: 'View]
do %../tree-view-template.red

nodes: tv-from-block [
    "project" [
        "docs" ["a.md" "b.md"]
    ]
]

win: layout [
    t: tree-view 300x300 data nodes with [guide-lines?: no]
]

assert: func [label ok] [
    either ok [print rejoin ["ok - " label]] [print rejoin ["FAIL - " label] quit/return 1]
]

assert "starts off" t/guide-lines? = no
t/actors/guide-lines-show t
assert "show action turns it on" t/guide-lines? = yes
assert "show draws lines" not none? find t/draw 'line
t/actors/guide-lines-hide t
assert "hide action turns it off" t/guide-lines? = no

print "PASS"
quit
