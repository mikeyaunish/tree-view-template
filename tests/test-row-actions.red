Red [Needs: 'View]
do %../tree-view-template.red

assert: func [label ok] [
	either ok [print rejoin ["ok - " label]] [print rejoin ["FAIL - " label] quit/return 1]
]

nodes: tv-from-block [
	"Root" [
		"Child" [
			"Grandchild"
		]
	]
]

activated: 0
win: layout [
	t: tree-view 360x300 data nodes with [checkmark?: true eye-toggle?: yes lock-toggle?: yes]
]

expand: func [ns] [foreach n ns [put t/ui/expanded n/id yes  expand n/children]]
expand t/data
t/actors/refresh t

root: t/data/1
child: root/children/1
grand: child/children/1

assert "defaults visible" root/visible? = yes
assert "defaults unlocked" root/locked? = no
assert "rows carry flags" all [5 = length? t/visible-rows/1  t/visible-rows/1/3 = no  t/visible-rows/1/4 = no  t/visible-rows/1/5 = no]

; eye at the row action slot
eye-pos: as-pair (t/pad + t/check-w + t/gap + t/caret-w + t/gap + (t/action-w / 2)) (t/row-height / 2)
lock-pos: as-pair (t/pad + t/check-w + t/gap + t/caret-w + t/gap + t/action-w + t/action-gap + (t/action-w / 2)) (t/row-height / 2)
assert "hit eye" (t/actors/hit t eye-pos)/3 = 'eye
assert "hit lock" (t/actors/hit t lock-pos)/3 = 'lock

; action toggle must not change selection
t/actors/tv-select t child none
before: copy t/ui/selected
t/actors/toggle-visible t root/id
assert "eye toggles hidden" root/visible? = no
assert "hidden row flag" t/visible-rows/1/3 = yes
assert "toggle keeps selection" t/ui/selected = before
t/actors/toggle-visible t root/id
assert "eye toggles back" root/visible? = yes

; hiding a branch suppresses descendants without changing their own flags
t/actors/toggle-visible t root/id
assert "root hidden" root/visible? = no
assert "child own flag stays visible" child/visible? = yes
assert "child local hidden flag stays no" t/visible-rows/2/3 = no
assert "child inherited suppression" t/visible-rows/2/5 = yes
assert "grandchild inherited suppression" t/visible-rows/3/5 = yes
t/actors/toggle-visible t child/id
assert "child hidden locally" child/visible? = no
t/actors/toggle-visible t root/id
assert "root unhidden" root/visible? = yes
assert "child stays hidden after ancestor unhide" child/visible? = no
assert "child local hidden row" t/visible-rows/2/3 = yes
assert "child no longer inherited-suppressed" t/visible-rows/2/5 = no
assert "grandchild still suppressed by child" t/visible-rows/3/5 = yes
t/actors/toggle-visible t child/id
assert "child restored" child/visible? = yes
assert "grandchild unsuppressed" t/visible-rows/3/5 = no

; lock inherits and blocks selection/checking/activation
t/actors/clear-selection t
t/actors/toggle-lock t root/id
assert "root locked" root/locked? = yes
assert "child inherited locked" t/visible-rows/2/4 = yes
assert "grandchild inherited locked" t/visible-rows/3/4 = yes
t/actors/tv-select t child none
assert "locked blocks selection" empty? t/ui/selected
t/actors/toggle-check t child/id
assert "locked blocks checkbox" empty? t/ui/checked
t/actors/on-activate: func [face event] [activated: activated + 1]
t/actors/activate t child/id 'api
assert "locked blocks activation" activated = 0

t/actors/toggle-lock t root/id
assert "root unlocked" root/locked? = no
assert "child unlocked" t/visible-rows/2/4 = no
t/actors/tv-select t child none
assert "unlocked selection works" t/ui/selected = reduce [child/id]

; toggles are off by default and can be enabled independently
defaults-win: layout [td: tree-view 260x160 data nodes]
assert "default eye off" td/eye-toggle? = no
assert "default lock off" td/lock-toggle? = no

eye-win: layout [te: tree-view 260x160 data nodes with [eye-toggle?: yes]]
assert "eye-only eye on" te/eye-toggle? = yes
assert "eye-only lock off" te/lock-toggle? = no
e-pos: as-pair (te/pad + te/caret-w + te/gap + (te/action-w / 2)) (te/row-height / 2)
assert "eye-only hit eye" (te/actors/hit te e-pos)/3 = 'eye

lock-win: layout [tl: tree-view 260x160 data nodes with [lock-toggle?: yes]]
assert "lock-only eye off" tl/eye-toggle? = no
assert "lock-only lock on" tl/lock-toggle? = yes
l-pos: as-pair (tl/pad + tl/caret-w + tl/gap + (tl/action-w / 2)) (tl/row-height / 2)
assert "lock-only hit lock" (tl/actors/hit tl l-pos)/3 = 'lock

print "PASS"
quit
