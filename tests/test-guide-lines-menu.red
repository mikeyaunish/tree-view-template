Red [Needs: 'View]
do %../tree-view-template.red

nodes: tv-from-block [ "project" [ "docs" [ "a.md" ] ] ]

win: layout [
    t: tree-view 300x300 data nodes with [guide-lines?: no]
]

assert: func [label ok] [
    either ok [print rejoin ["ok - " label]] [print rejoin ["FAIL - " label] quit/return 1]
]

assert "starts off" t/guide-lines? = no
t/actors/guide-lines-show t
assert "show action turns it on" t/guide-lines? = yes
t/actors/guide-lines-hide t
assert "hide action turns it off" t/guide-lines? = no
gl: select t/menu "Guide Lines"
assert "menu has Guide Lines item" block? gl
assert "menu has show action" not none? find gl 'guide-lines-show
assert "menu has hide action" not none? find gl 'guide-lines-hide

print "PASS"
quit
