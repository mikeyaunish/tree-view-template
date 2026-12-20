; Headless checks for multi-node deletion. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

nodes: tv-from-block [
	"Project" [
		"Source" ["main.red" "utils.red"]
		"Docs" ["readme.md"]
	]
	"README.md"
]
win: layout [t: tree-view 300x360 data nodes]
removed: make block! 0
t/actors/on-node-remove: func [face event] [append removed face/evt/1/id]
delete-event: make object! [key: 'delete ctrl?: no]

project: t/data/1
source: project/children/1
main: source/children/1
utils: source/children/2
docs: project/children/2
shifted-plus-event: make object! [key: #"=" ctrl?: no shift?: yes]
t/actors/on-key t shifted-plus-event
check 'shifted-plus-expands-all all [
	select t/ui/expanded project/id
	select t/ui/expanded source/id
	select t/ui/expanded docs/id
]
t/actors/collapse-all t
plus-event: make object! [key: 'add ctrl?: no shift?: no]
t/actors/on-key t plus-event
check 'numpad-plus-still-expands-all all [
	select t/ui/expanded project/id
	select t/ui/expanded source/id
	select t/ui/expanded docs/id
]
minus-event: make object! [key: #"-" ctrl?: no shift?: no]
t/actors/on-key t minus-event
check 'minus-collapses-all all [
	none? select t/ui/expanded project/id
	none? select t/ui/expanded source/id
	none? select t/ui/expanded docs/id
]
t/actors/expand-all t
numpad-minus-event: make object! [key: 'subtract ctrl?: no shift?: no]
t/actors/on-key t numpad-minus-event
check 'numpad-minus-still-collapses-all all [
	none? select t/ui/expanded project/id
	none? select t/ui/expanded source/id
	none? select t/ui/expanded docs/id
]
t/actors/collapse-all t
t/actors/set-selected-ids t reduce [main/id utils/id]
t/ui/focused: main/id
t/anchor-id: main/id
t/hovered-id: main/id
t/actors/on-key t delete-event
check 'multi-leaf-removed all [
	empty? source/children
	none? (t/actors/node-by-id t main/id)
	none? (t/actors/node-by-id t utils/id)
	empty? t/ui/selected
	none? t/selected
	none? t/ui/focused
	none? t/anchor-id
	none? t/hovered-id
]
check 'multi-leaf-events all [
	2 = length? removed
	find removed main/id
	find removed utils/id
]

docs: project/children/2
; Page navigation moves focus by one visible page.
t/actors/expand-all t
t/size/y: 70
ids: t/actors/visible-ids t
t/ui/focused: ids/1
page-down-event: make object! [key: 'page-down ctrl?: no shift?: no]
t/actors/on-key t page-down-event
check 'page-down-focus all [t/ui/focused = ids/3  t/scroll-y > 0]
page-up-event: make object! [key: 'page-up ctrl?: no shift?: no]
t/actors/on-key t page-up-event
check 'page-up-focus all [t/ui/focused = ids/1  t/scroll-y = 0]

; Insert adds a sibling branch after the focused branch.
t/ui/focused: docs/id
before-children: length? project/children
insert-event: make object! [key: 'insert ctrl?: no shift?: no]
t/actors/on-key t insert-event
inserted: project/children/3
check 'insert-key all [
	(length? project/children) = (before-children + 1)
	project/children/2/id = docs/id
	project/children/3/id = inserted/id
	tv-has-kids? inserted
	empty? inserted/children
]
t/actors/remove-node t inserted/id
clear removed

readme: docs/children/1
; The Add Leaf actor always creates a leaf inside the focused branch.
before-count: length? docs/children
t/ui/focused: docs/id
t/actors/add-leaf-only t
inserted: docs/children/2
check 'add-leaf-to-branch all [
	(length? docs/children) = (before-count + 1)
	not tv-has-kids? inserted
]
t/actors/remove-node t inserted/id
clear removed

; Add Branch Only creates a peer branch after the focused branch.
before-count: length? project/children
t/ui/focused: docs/id
t/actors/add-branch-only t
inserted: project/children/3
check 'add-branch-peer all [
	(length? project/children) = (before-count + 1)
	project/children/2/id = docs/id
	project/children/3/id = inserted/id
	tv-has-kids? inserted
	inserted/lazy?
	1 = length? docs/children
]
t/actors/remove-node t inserted/id
clear removed

; Add Branch Only creates a sibling branch after a focused leaf.
t/ui/focused: readme/id
t/actors/add-branch-only t
inserted: docs/children/2
check 'add-branch-after-leaf all [
	docs/children/1/id = readme/id
	tv-has-kids? inserted
	inserted/lazy?
]
t/actors/remove-node t inserted/id
clear removed

; Insert on a leaf adds its sibling immediately below it.
before-count: length? docs/children
t/ui/focused: readme/id
t/actors/on-key t insert-event
inserted: docs/children/2
check 'insert-leaf-key all [
	(length? docs/children) = (before-count + 1)
	docs/children/1/id = readme/id
	not tv-has-kids? inserted
]
t/actors/remove-node t inserted/id
clear removed

root-readme: t/data/2
root-readme-text: root-readme/text
t/actors/convert-leaf-to-branch t root-readme/id
check 'convert-leaf-to-branch all [
	root-readme/text = root-readme-text
	tv-has-kids? root-readme
	root-readme/lazy?
	empty? root-readme/children
]
clear removed
t/actors/set-selected-ids t reduce [docs/id readme/id root-readme/id]
t/ui/focused: readme/id
t/anchor-id: readme/id
t/hovered-id: docs/id
t/actors/on-key t delete-event
check 'mixed-selection-removed all [
	1 = length? project/children
	none? (t/actors/node-by-id t docs/id)
	none? (t/actors/node-by-id t readme/id)
	none? (t/actors/node-by-id t root-readme/id)
	empty? t/ui/selected
	none? t/selected
	none? t/ui/focused
	none? t/anchor-id
	none? t/hovered-id
]
check 'mixed-selection-events all [
	2 = length? removed
	find removed docs/id
	find removed root-readme/id
	not find removed readme/id
]

clear removed
t/ui/focused: project/id
t/actors/on-key t delete-event
check 'focused-fallback all [
	empty? t/data
	none? t/ui/focused
	1 = length? removed
	removed/1 = project/id
]

unview/all
either empty? fails [
	write %remove-test-result.log "REMOVE TESTS: all pass"
][
	write %remove-test-result.log rejoin ["REMOVE TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
