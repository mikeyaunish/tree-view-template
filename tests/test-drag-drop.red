; Headless checks for dragging leaves. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

nodes: tv-from-block [
	"A"
	"B"
	"Group" ["C" "D"]
	"Z"
	"Other" ["E"]
]
win: layout [t: tree-view 300x240 data nodes]
a: t/data/1
group: t/data/3
other: t/data/5
last-drop-indicator: none

drag: func [from-y to-y /target-x x /local event] [
	event: make object! [offset: 0x0 ctrl?: no shift?: no]
	event/offset: as-pair 40 from-y
	t/actors/on-down t event
	event/offset: as-pair (either target-x [x] [40]) to-y
	t/actors/on-over t event
	check 'ghost-visible all [
		t/drag-active?
		t/drag-pointer = event/offset
		find t/draw 210.230.255.170
	]
	last-drop-indicator: either t/drop-indicator [copy t/drop-indicator] [none]
	t/actors/on-up t event
	check 'ghost-cleared all [not t/drag-active?  not find t/draw 210.230.255.170]
]

; Drop a root leaf onto a branch: it becomes the branch's first child.
drag 11 55
path: t/actors/node-path t/data a/id copy []
check 'drop-onto-branch all [
	2 = length? path
	path/1 = group/id
	group/children/1/id = a/id
	group/children/2/text = "C"
	group/children/3/text = "D"
]
check 'branch-insert-line all [
	last-drop-indicator/1/y = 66
	last-drop-indicator/2/y = 66
]

; Dropping on a leaf's upper/lower half reorders it before/after that leaf.
t/actors/expand t group/id
drag 55 100
check 'reorder-after all [group/children/1/text = "C"  group/children/2/text = "D"  group/children/3/id = a/id]
check 'leaf-after-line last-drop-indicator/1/y = 110
drag 99 47
check 'reorder-before all [group/children/1/id = a/id  group/children/2/text = "C"]
check 'leaf-before-line last-drop-indicator/1/y = 44

; Dropping below the visible rows moves the leaf back to the root.
drag 55 170
path: t/actors/node-path t/data a/id copy []
root-last: pick t/data (length? t/data)
check 'drop-to-root all [1 = length? path  root-last/id = a/id]
check 'root-insert-line last-drop-indicator/1/y = 154

; Drag a branch onto another branch; its children move with it.
drag 33 121
path: t/actors/node-path t/data group/id copy []
check 'branch-first-child-line last-drop-indicator/1/y = 132
check 'branch-drop all [
	2 = length? path
	path/1 = other/id
	path/2 = group/id
	other/children/1/id = group/id
	other/children/2/text = "E"
	2 = length? group/children
	group/children/1/text = "C"
	group/children/2/text = "D"
]

; A branch cannot be dropped into its own descendant.
t/actors/expand t other/id
drag/target-x 55 77 28
path: t/actors/node-path t/data other/id copy []
check 'reject-branch-cycle all [1 = length? path  path/1 = other/id]
check 'invalid-drop-no-line none? last-drop-indicator

; Dropping a branch on another branch's caret places it beside that branch.
drag/target-x 77 55 10
path: t/actors/node-path t/data group/id copy []
other-index: t/actors/node-index t/data other/id
next-root: pick t/data (other-index + 1)
check 'caret-drop-places-peer all [
	1 = length? path
	path/1 = group/id
	next-root/id = group/id
	other/children/1/text = "E"
]
check 'caret-drop-indicator all [
	last-drop-indicator/1/x = t/pad
	last-drop-indicator/1/y = 66
]

; Dragging past the top/bottom edge scrolls on timer ticks.
t/size/y: 100
t/actors/refresh t
t/drag-active?: yes
t/drag-pointer: 40x98
t/scroll-y: 0
t/actors/on-time t none
down-scroll: t/scroll-y
check 'drag-scrolls-below all [down-scroll > 0  t/rate = 8]
t/scroll-y: 40
t/drag-pointer: 40x-5
t/actors/on-time t none
check 'drag-scrolls-above t/scroll-y < 40
t/drag-active?: no
t/actors/on-time t none
check 'drag-scroll-stops none? t/rate
t/drag-active?: yes
t/drag-pointer: 40x98
away-event: make object! [offset: 40x98]
t/actors/on-away t away-event
check 'drag-continues-outside all [t/drag-active?  t/rate = 8]
t/drag-active?: no
t/actors/on-time t none
check 'drag-stop-after-away none? t/rate

unview/all
either empty? fails [
	write %drag-drop-test-result.log "DRAG-DROP TESTS: all pass"
][
	write %drag-drop-test-result.log rejoin ["DRAG-DROP TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
