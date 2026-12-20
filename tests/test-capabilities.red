; Headless checks for capability flags (menu filtering and actor guards).
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

nodes: tv-from-block ["A" ["B"] "C"]

f2-event: make object! [key: 'f2 ctrl?: no shift?: no flags: []]
del-event: make object! [key: 'delete ctrl?: no shift?: no flags: []]
ins-event: make object! [key: 'insert ctrl?: no shift?: no flags: []]
plus-event: make object! [key: #"=" ctrl?: no shift?: yes flags: []]
ctrl-a-event: make object! [key: #"a" ctrl?: yes shift?: no flags: []]

; --- defaults: everything except checkbox is on ---
win: layout [t: tree-view 300x220 data nodes]
check 'defaults all [
	not t/checkmark?
	t/editable? t/addable? t/renamable? t/removable? t/movable?
	t/convertible? t/filterable? t/expand-all? t/context-menu? t/activatable?
]
check 'default-menu all [
	block? t/menu
	not none? find t/menu 'add-leaf-only
	not none? find t/menu 'convert-leaf-to-branch
	not none? find t/menu 'rename
	not none? find t/menu 'remove-leaf
	not none? find t/menu 'request-filter
	not none? find t/menu 'expand-all
	not none? find t/menu 'select-all
]

; --- editable? is a master switch; explicit sub-flags cannot re-enable it ---
win2: layout [u: tree-view 300x220 data copy nodes with [editable?: no addable?: yes renamable?: yes]]
check 'editable-disables all [
	none? find u/menu 'add-leaf-only
	none? find u/menu 'add-branch-only
	none? find u/menu 'convert-leaf-to-branch
	none? find u/menu 'rename
	none? find u/menu 'remove-leaf
	not none? find u/menu 'request-filter
]
u/ui/focused: u/data/1/id
before: length? u/data/1/children
u/actors/add-leaf-only u
u/actors/rename-node u u/data/1/id "Nope"
u/actors/remove-node u u/data/1/id
u/actors/on-key u f2-event
u/actors/on-key u del-event
u/actors/on-key u ins-event
check 'editable-actors-guarded all [
	(before = length? u/data/1/children)
	"Nope" <> u/data/1/text
	not none? u/actors/node-by-id u u/data/1/id
	none? u/renaming-id
]

; --- individual flags remove only their own items and guard their actors ---
win3: layout [v: tree-view 300x220 data copy nodes with [renamable?: no removable?: no]]
check 'individual-menu all [
	none? find v/menu 'rename
	none? find v/menu 'remove-leaf
	not none? find v/menu 'add-leaf-only
	not none? find v/menu 'convert-leaf-to-branch
]
v/actors/remove-node v v/data/1/id
v/actors/rename-node v v/data/1/id "Nope"
check 'rename-remove-guarded all [
	not none? v/actors/node-by-id v v/data/1/id
	"A" = v/data/1/text
]

; --- filterable? ---
win4: layout [f: tree-view 300x220 data copy nodes with [filterable?: no]]
check 'filter-menu-absent all [
	none? find f/menu 'request-filter
	none? find f/menu 'find-next
	none? find f/menu 'clear-filter
]
f/actors/set-filter f "A"
check 'filter-actor-guarded none? f/ui/filter

; --- expand-all? ---
win5: layout [e: tree-view 300x220 data copy nodes with [expand-all?: no]]
check 'expand-menu-absent all [
	none? find e/menu 'expand-all
	none? find e/menu 'collapse-all
]
e/actors/on-key e plus-event
check 'expand-actor-guarded empty? e/ui/expanded

; --- multi-select? ---
win6: layout [m: tree-view 300x220 data copy nodes with [multi-select?: no]]
check 'select-all-menu-absent none? find m/menu 'select-all
m/actors/select-all m
m/actors/on-key m ctrl-a-event
check 'select-all-guarded empty? m/ui/selected

; --- activatable? ---
activated: 0
win7: layout [a: tree-view 300x220 data copy nodes with [activatable?: no]]
a/actors/on-activate: func [face event] [activated: activated + 1]
a/actors/activate a a/data/1/id 'api
a/actors/on-dbl-click a make object! [offset: 20x11 ctrl?: no shift?: no]
check 'activate-guarded zero? activated

win7b: layout [a2: tree-view 300x220 data copy nodes]
a2/actors/on-activate: func [face event] [activated: activated + 1]
a2/actors/activate a2 a2/data/1/id 'api
check 'activate-default (1 = activated)

; --- movable? ---
win8: layout [d: tree-view 300x220 data copy nodes with [movable?: no]]
d/actors/on-down d make object! [offset: 60x11 ctrl?: no shift?: no]
d/actors/move-node d d/data/1/children/1/id none
check 'move-guarded all [
	none? d/drag-source-id
	2 = length? d/data
]

; --- context-menu? ---
win9: layout [c: tree-view 300x220 data copy nodes with [context-menu?: no]]
check 'context-menu-absent none? c/menu

; --- checkbox off: check actors are inert ---
win10: layout [k: tree-view 300x220 data copy nodes]
k/actors/check-all k
k/actors/toggle-check k k/data/1/id
check 'check-guarded empty? k/ui/checked

; --- checkbox on still shows its submenu when editing is off ---
win11: layout [x: tree-view 300x220 data copy nodes with [checkmark?: true editable?: no]]
check 'checkbox-with-readonly all [
	block? p: find x/menu "Checkbox"
	block? pick p 2
	none? find x/menu 'rename
]

; --- expand-on-load? ---
exp-nodes: tv-from-block ["R" ["C" ["G"]] "S"]
win12: layout [q: tree-view 300x220 data exp-nodes with [expand-on-load?: yes]]
check 'expand-on-load all [
	4 = length? q/visible-rows
	"G" = q/visible-rows/3/1/text
]
win13: layout [q2: tree-view 300x220 data copy exp-nodes]
check 'expand-on-load-default 2 = length? q2/visible-rows

unview/all
either empty? fails [
	write %capabilities-test-result.log "CAPABILITIES TESTS: all pass"
][
	write %capabilities-test-result.log rejoin ["CAPABILITIES TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
