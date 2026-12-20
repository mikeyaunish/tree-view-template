; Headless regression checks for model parsing, selection, events and layout math. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]
texts: func [blk /local out][
	out: copy []
	foreach n blk [append out n/text]
	out
]

; --- parsing: unknown icons are ignored, icon word may follow children, trailing + is safe ---
a: tv-from-block ["Foo" 'bogus ["bar"]]
check 'unknown-icon-ignored all [
	1 = length? a
	"Foo" = a/1/text
	none? a/1/icon
	1 = length? a/1/children
	"bar" = a/1/children/1/text
]
b: tv-from-block ["Foo" ["bar"] 'code]
check 'icon-after-children all [
	1 = length? b
	"Foo" = b/1/text
	image? b/1/icon
	1 = length? b/1/children
]
c: tv-from-block ["Foo" +]
check 'trailing-plus-no-phantom all [1 = length? c  "Foo" = c/1/text]
check 'model-selftest empty? tv-selftest

; --- missing parent ids are rejected, not redirected to root ---
root: tv-node/children "root" reduce [tv-node "a"]
win: layout [t: tree-view 300x200 data reduce [root]]
before: length? t/data
t/actors/add-node t 999999 tv-node "orphan"
check 'add-missing-parent-noop before = length? t/data
t/actors/move-node t root/id 999999
check 'move-missing-parent-noop all [1 = length? t/data  root/id = t/data/1/id]

; --- selection state and range dedupe ---
root2: tv-node/children "r" reduce [tv-node "x" tv-node "y" tv-node "z"]
win2: layout [v: tree-view 300x200 data reduce [root2]]
v/actors/expand v root2/id
z: root2/children/3
v/actors/tv-select v z none
v/actors/tv-select/additive v z none
check 'additive-off-clears-selected all [none? v/selected  empty? v/ui/selected]
v/anchor-id: z/id
v/actors/tv-select/range v z none
v/actors/tv-select/range v z none
check 'range-dedupes 1 = length? v/ui/selected

; --- range shrinks, additive moves anchor ---
v/actors/clear-selection v
v/actors/tv-select v root2/children/1 none
v/actors/tv-select/range v root2/children/3 none
check 'range-grows 3 = length? v/ui/selected
v/actors/tv-select/range v root2/children/2 none
check 'range-shrinks all [
	2 = length? v/ui/selected
	find v/ui/selected root2/children/1/id
	find v/ui/selected root2/children/2/id
	not find v/ui/selected root2/children/3/id
]
v/actors/clear-selection v
v/actors/tv-select v root2/children/1 none
v/actors/tv-select/additive v root2/children/3 none
v/actors/tv-select/range v root2/children/2 none
check 'range-uses-new-anchor all [
	v/anchor-id = root2/children/3/id
	2 = length? v/ui/selected
	not find v/ui/selected root2/children/1/id
]

; --- collapsing moves hidden focus and clears hidden selection ---
rootc: tv-node/children "RC" reduce [tv-node/children "SC" reduce [tv-node "GC"]]
winc: layout [vc: tree-view 300x200 data reduce [rootc] with [expand-on-load?: yes]]
gc: rootc/children/1/children/1
vc/actors/tv-select vc gc none
vc/actors/collapse vc rootc/children/1/id
check 'collapse-moves-hidden-focus all [
	vc/ui/focused = rootc/children/1/id
	empty? vc/ui/selected
	none? vc/selected
]

; --- trailing action runs for Select All and Clear ---
change-count: copy []
wina: layout [ta: tree-view 200x150 data tv-from-block ["A" "B"] [append change-count 1]]
ta/actors/select-all ta
check 'select-all-change all [1 = length? change-count  2 = length? ta/ui/selected  not none? ta/selected]
ta/actors/clear-selection ta
check 'clear-change all [2 = length? change-count  none? ta/selected]

; --- getters and serializer return string copies ---
copyw: layout [ct: tree-view 200x120 data tv-from-block ["Label" + "Badge"]]
ct/actors/tv-select ct ct/data/1 none
label-copy: ct/actors/get-selected ct
clear label-copy
blk-copy: tv-to-block ct/data
clear blk-copy/1
clear blk-copy/3
check 'helpers-copy-strings all ["Label" = ct/data/1/text  "Badge" = ct/data/1/meta]

; --- bulk check and removal emit events ---
chk: copy []
sel: copy []
win3: layout [q: tree-view 300x200 data tv-from-block ["A" ["B"]] with [checkmark?: yes]]
q/actors/on-check-change: func [f e][append chk f/evt/2]
q/actors/on-select-change: func [f e][append sel f/evt/2]
q/actors/check-all q
check 'check-all-events all [2 = length? chk  true = chk/1  true = chk/2]
q/actors/uncheck-all q
check 'uncheck-all-events 4 = length? chk
q/actors/tv-select q q/data/1 none
clear sel
q/actors/remove-node q q/data/1/id
check 'remove-selected-event all [1 = length? sel  'clear = sel/1]

; --- focus-node reveals an offscreen node ---
root3: tv-node/children "R" reduce [tv-node "A" tv-node "B" tv-node "C"]
win4: layout [g: tree-view 300x60 data reduce [root3]]
g/actors/expand g root3/id
g/actors/focus-node g root3/children/3/id
vh: g/size/y - g/hbar-size
row-top: 3 * g/row-height
row-bot: row-top + g/row-height
check 'focus-node-scrolls all [
	g/scroll-y > 0
	row-top >= g/scroll-y
	row-bot <= (g/scroll-y + vh)
]

; --- compact density keeps custom facets and defaults to 18px rows ---
win5: layout [u: tree-view 300x200 data tv-from-block ["R" ["A"]]
	with [density: 'compact font: make font! [size: 13 name: "Consolas"] row-height: 30]]
check 'compact-keeps-custom all [30 = u/row-height  13 = u/font/size  "Consolas" = u/font/name]
win6: layout [u2: tree-view 300x200 data tv-from-block ["R" ["A"]] with [density: 'compact]]
check 'compact-defaults all [18 = u2/row-height  9 = u2/font/size]

; --- filesystem auto icon contributes to content width ---
win7: layout [p: tree-view 500x200 data tv-from-block ["label"]]
fsn: tv-node/fs "label" %somewhere
win8: layout [fw: tree-view 500x200 data reduce [fsn]]
check 'fs-icon-width (fw/content-width - p/content-width) = (p/icon-w + p/gap)

; --- plus-minus boxes and guide ends share the row geometry with or without checkmarks ---
make-pm-tree: func [checked? /local win] [
	win: layout [gm: tree-view 400x200 data tv-from-block ["R" ["A" ["B"]]]
		with [branch-plus-minus?: yes guide-lines?: yes expand-on-load?: yes]]
	gm/checkmark?: checked?
	gm/actors/refresh gm
	gm
]
foreach with-check? [no yes] [
	pm: make-pm-tree with-check?
	row-idx: 2
	y: (row-idx - 1) * pm/row-height
	d: make block! 0
	pm/actors/render-guides pm d 1 row-idx y
	lines: collect [
		parse d [any ['line set l1 pair! set l2 pair! (keep reduce [l1 l2]) | skip]]
	]
	last-pair: last lines
	end-x: last-pair/x
	box-x: (pm/actors/row-parts-x pm 1) + to-integer ((pm/caret-w - 11) / 2)
	check either with-check? ['pm-guide-end-checkmark] ['pm-guide-end-no-checkmark]
		(end-x = box-x)
	hit-part: pm/actors/hit pm as-pair (box-x + 5) (y + (pm/row-height / 2))
	check either with-check? ['pm-hit-caret-checkmark] ['pm-hit-caret-no-checkmark]
		(hit-part/4 = 'caret)
]

; --- checkmark/plus-minus controls are drawn where their hit boxes start ---
pmwin: layout [pmf: tree-view 400x200 data tv-from-block ["R" ["A"]] with [
	checkmark?: yes branch-plus-minus?: yes eye-toggle?: yes lock-toggle?: yes expand-on-load?: yes]]
boxes: collect [
	parse pmf/draw [any ['box set b1 pair! set b2 pair! (keep b1 keep b2) | skip]]
]
check-box: boxes/1
pm-box: boxes/3
pm-x: (pmf/actors/row-parts-x pmf 0) + to-integer ((pmf/caret-w - 11) / 2)
check 'checkbox-drawn-at-hit-x check-box/x = pmf/pad
check 'pm-box-drawn-at-hit-x pm-box/x = pm-x

; --- lock icons distinguish explicit, inherited, and combined locks ---
lock-parent: tv-node/children "P" reduce [tv-node "plain" tv-node "both"]
plain-lock: lock-parent/children/1
both-lock: lock-parent/children/2
lock-parent/locked?: yes
both-lock/locked?: yes
explicit-lock: tv-node "explicit"
explicit-lock/locked?: yes
lockwin: layout [lf: tree-view 320x220 data reduce [lock-parent explicit-lock]
	with [lock-toggle?: yes expand-on-load?: yes]]
red-count: 0
light-red-count: 0
extension-xs: collect [
	parse lf/draw [any [
		'box set b1 pair! set b2 pair!
		(if all [(b2/x - b1/x) = 1  (b2/y - b1/y) = 8][keep b1/x])
		| skip
	]]
]
foreach v lf/draw [
	if v = 255.0.0 [red-count: red-count + 1]
	if v = 255.107.107 [light-red-count: light-red-count + 1]
]
check 'inherited-lock-flags all [
	no = lf/actors/inherited-locked? lf lock-parent
	yes = lf/actors/inherited-locked? lf plain-lock
	yes = lf/actors/inherited-locked? lf both-lock
	no = lf/actors/inherited-locked? lf explicit-lock
]
check 'inherited-lock-arrows all [
	3 = red-count
	2 = light-red-count
	2 = length? extension-xs
	11 = (extension-xs/2 - extension-xs/1)
]

; --- on-time rate stays active during error flashes and drag auto-scroll ---
win10: layout [tm: tree-view 300x200 data tv-from-block ["R"]]
tm/measure-pending?: no
tm/error-flash-id: tm/data/1/id
tm/error-flash-step: 0
tm/error-flash-on?: yes
tm/actors/sync-rate tm
check 'flash-rate-on 8 = tm/rate
tm/actors/on-time tm none
check 'flash-rate-persists all [8 = tm/rate  1 = tm/error-flash-step  not tm/error-flash-on?]
repeat i 3 [tm/actors/on-time tm none]
check 'flash-completes all [none? tm/error-flash-id  none? tm/rate]

; --- prompt does not mutate shared dialog flags or retain stale result ---
saved-view: :view
seen-flags: none
seen-res: none
view: func [spec /options opts /no-wait /local o][
	o: make object! opts
	seen-flags: copy o/flags
	seen-res: std-dialog-actors/res
]
std-dialog-actors/res: yes
prompt "test" "Title"
check 'prompt-modal-flag not none? find seen-flags 'modal
check 'prompt-resets-result none? seen-res
prompt/no-wait "test" "Title"
view: :saved-view
check 'prompt-no-wait-omits-modal none? find seen-flags 'modal

; --- rename trims and empty rename is rejected ---
r5: tv-node/children "R" reduce [tv-node "Alpha" tv-node "Beta"]
win11: layout [rn: tree-view 300x200 data reduce [r5]]
check 'rename-trim all [
	yes = rn/actors/rename-node rn r5/children/1/id "  Gamma  "
	"Gamma" = r5/children/1/text
]
check 'rename-empty-rejected all [
	no = rn/actors/rename-node rn r5/children/1/id "   "
	"Gamma" = r5/children/1/text
]
check 'rename-case-conflict no = rn/actors/rename-node rn r5/children/1/id "beta"

; --- empty filesystem folder can be removed ---
empty-dir: dirize to-file rejoin [form what-dir "tv-empty-del-" random 1000000]
make-dir empty-dir
empty-node: tv-fs-node empty-dir
win12: layout [ew: tree-view 300x200 data reduce [empty-node] with [confirm-delete?: no]]
ew/actors/expand ew empty-node/id
ew/actors/remove-node ew empty-node/id
check 'empty-folder-removed not exists? empty-dir

; --- failed filesystem rename/delete leave the model node untouched ---
gone: tv-node/fs "ghost.txt" %/no-such-dir-xyz/ghost.txt
win13: layout [gw: tree-view 300x200 data reduce [gone] with [confirm-delete?: no]]
check 'fs-rename-missing-noop all [
	no = gw/actors/rename-node gw gone/id "new.txt"
	"ghost.txt" = gone/text
]
gw/actors/remove-node gw gone/id
check 'fs-remove-missing-keeps-node all [
	not none? gw/actors/node-by-id gw gone/id
	gw/error-flash-id = gone/id
]

unview/all
either empty? fails [
	write %regressions-test-result.log "REGRESSION TESTS: all pass"
][
	write %regressions-test-result.log rejoin ["REGRESSION TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
