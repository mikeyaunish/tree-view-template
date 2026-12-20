; Headless checks for optional row checkboxes. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]
p: none
sub: none

nodes: tv-from-block [
	"Project" ["main.red" "utils.red"]
	"README.md"
]

win: layout [t: tree-view 320x260 data nodes with [checkmark?: true]]
project: t/data/1
main: project/children/1
utils: project/children/2
readme: t/data/2
t/actors/expand t project/id

box-count: func [face /local n] [
	n: 0
	repeat i length? face/draw [if face/draw/:i = 'box [n: n + 1]]
	n
]
; 5 chrome boxes: two scrollbar tracks, two thumbs, bottom-right corner
check 'checkbox-rows-drawn 9 = box-count t
check 'checked-starts-empty empty? t/ui/checked
check 'get-checked-starts-empty empty? t/actors/get-checked t

; click the checkbox of the row at visible index idx
check-box: func [face idx /local depth] [
	depth: pick (pick face/visible-rows idx) 2
	face/actors/on-down face make object! [
		offset: as-pair
			face/pad + (depth * face/indent) + (face/check-w / 2)
			((idx - 1) * face/row-height) + (face/row-height / 2)
		ctrl?: no
		shift?: no
	]
]

; Project is row 1 (depth 0), main is row 2 (depth 1)
check-box t 1
check 'branch-ticked all [
	1 = length? t/ui/checked
	(t/actors/get-checked t) = reduce [reduce [project/id project/text 'branch]]
]
check-box t 2
check 'leaf-ticked all [
	2 = length? t/ui/checked
	(t/actors/get-checked t) = reduce [
		reduce [project/id project/text 'branch]
		reduce [main/id main/text 'leaf]
	]
]
check-box t 1
check 'branch-unticked all [
	1 = length? t/ui/checked
	not find t/ui/checked project/id
	find t/ui/checked main/id
]

; Space ticks the focused row instead of selecting it
space-event: make object! [key: #" " ctrl?: no shift?: no flags: []]
t/ui/focused: project/id
t/actors/on-key-down t space-event
check 'space-ticks-focused all [
	find t/ui/checked project/id
	none? t/actors/get-selected t
]
t/actors/on-key-down t space-event
check 'space-unticks-focused not find t/ui/checked project/id

; clicking the label selects the row but does not tick it
t/actors/on-down t make object! [
	offset: as-pair 60 ((0 * t/row-height) + (t/row-height / 2))
	ctrl?: no
	shift?: no
]
check 'label-click-does-not-tick all [
	1 = length? t/ui/checked
	"Project" = t/actors/get-selected t
]

; Checkbox context submenu: check-branch acts on the focused subtree
check 'menu-has-checkbox-submenu all [
	block? t/menu
	p: find t/menu "Checkbox"
	all [p  block? pick p 2]
]
t/ui/focused: project/id
t/actors/check-branch t
check 'check-branch-subtree all [
	3 = length? t/ui/checked
	not find t/ui/checked readme/id
]
t/actors/uncheck-branch t
check 'uncheck-branch-subtree empty? t/ui/checked

t/actors/check-all t
check 'check-all-tree all [
	4 = length? t/ui/checked
	4 = length? t/actors/get-checked t
]
t/actors/uncheck-all t
check 'uncheck-all-tree empty? t/ui/checked

; the submenu words are the actor names used by do-menu
check 'menu-checkbox-words all [
	sub: pick (find t/menu "Checkbox") 2
	all [
		find sub 'check-all
		find sub 'uncheck-all
		find sub 'check-branch
		find sub 'uncheck-branch
	]
]

; restore one tick so the removal test still has something to prune
t/actors/toggle-check t main/id

; removing a ticked node leaves no stale row behind
t/actors/remove-node t main/id
check 'removed-node-skipped all [
	empty? t/ui/checked
	empty? t/actors/get-checked t
]

; checkbox off: no per-row boxes, and x=5 on a branch is the caret
win2: layout [u: tree-view 320x260 data ["branch" ["x"] ]]
check 'no-checkbox-by-default all [
	not u/checkmark?
	5 = box-count u
	none? find u/menu "Checkbox"
]
u/actors/on-down u make object! [offset: 5x11 ctrl?: no shift?: no]
check 'no-checkbox-x-is-caret select u/ui/expanded u/data/1/id
u/ui/focused: u/data/1/id
u/actors/on-key-down u space-event
check 'space-selects-without-checkbox "branch" = u/actors/get-selected u

unview/all
either empty? fails [
	write %checkbox-test-result.log "CHECKBOX TESTS: all pass"
][
	write %checkbox-test-result.log rejoin ["CHECKBOX TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
