; Headless checks for file!-as-folder tree data. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]
rm-tree: func [p [file!] /local e c dir] [
	dir: dirize p
	either dir? dir [
		foreach e read dir [
			c: to-file rejoin [dir e]
			either dir? c [rm-tree c] [attempt [delete c]]
		]
		attempt [delete dir]
	] [
		if exists? p [attempt [delete p]]
	]
]

fixture: to-file rejoin [form what-dir "tv-fs-fixture-" random 1000000]
make-dir dirize fixture
write to-file rejoin [form fixture "/sample.txt"] "x"
folder: fixture
check 'folder-input-has-no-trailing-slash not dir? folder
nodes: tv-normalize-data folder
check 'folder-normalized all [
	1 = length? nodes
	nodes/1/fs?
	nodes/1/lazy?
	nodes/1/data = dirize folder
]

win: layout [t: tree-view 300x240 data folder]
root: t/data/1
check 'folder-is-tree-root all [root/fs?  root/text = form (dirize folder)]
check 'folder-starts-closed-icon same? (t/actors/node-icon-for t root) (select tv-icons 'folder-closed)
t/actors/expand t root/id
check 'folder-uses-open-icon same? (t/actors/node-icon-for t root) (select tv-icons 'folder-open)
check 'folder-loads-children all [root/loaded?  not empty? root/children]

; external disk change appears after Refresh File List, keeping existing nodes
f5-event: make object! [key: 'F5 ctrl?: no shift?: no flags: []]
check 'menu-has-refresh not none? find t/menu 'refresh-file-list
write to-file rejoin [form fixture "/external.txt"] "x"
t/actors/on-key t f5-event
external: none
foreach c root/children [if c/text = "external.txt" [external: c]]
check 'refresh-adds-external-file all [
	not none? external
	file? external/fs-path
	exists? external/fs-path
]
delete to-file rejoin [form fixture "/external.txt"]
t/actors/refresh-file-list t
check 'refresh-drops-deleted-file none? select t/actors/node-by-id t external/id

empty-folder: dirize to-file rejoin [form what-dir "tv-empty-folder-" random 1000000]
make-dir empty-folder
t/data: empty-folder
t/actors/init t
empty-root: t/data/1
t/actors/expand t empty-root/id
check 'empty-folder-loads-cleanly all [
	empty-root/loaded?
	empty? empty-root/children
	none? empty-root/error?
]
rm-tree empty-folder
check 'empty-folder-cleanup not exists? empty-folder

nested: to-file rejoin [what-dir "tv-expand-all-" random 1000000]
make-dir nested
sub: to-file rejoin [nested "/sub"]
make-dir sub
deep: to-file rejoin [nested "/sub/deep"]
make-dir deep
write to-file rejoin [deep "/x.txt"] "x"
t/data: nested
t/actors/init t
t/actors/expand-all t
while [block? t/expand-queue] [t/actors/on-time t none]
check 'expand-all-loads-folders 4 <= length? t/visible-rows
check 'expand-all-reaches-leaves 3 = t/visible-rows/4/2
check 'expand-all-closes-window none? t/expand-window
rm-tree nested
check 'nested-cleanup not exists? nested

big-kids: make block! 10001
repeat i 10001 [append/only big-kids tv-node/lazy rejoin ["f" i]]
big-root: tv-node/children "big" big-kids
t/data: reduce [big-root]
t/actors/init t
t/actors/expand-all t
while [block? t/expand-queue] [t/actors/on-time t none]
check 'expand-all-row-budget all [
	none? t/expand-queue
	t/expand-rows >= 10000
	1 = length? t/visible-rows
	none? select t/ui/expanded big-root/id
]
check 'expand-all-budget-window all [
	t/expand-window
	t/expand-status
	find t/expand-status/text "Stopped"
]
t/actors/collapse-all t
check 'expand-all-window-closes none? t/expand-window

big-root2: tv-node/children "big2" copy big-kids
bigwin: layout [bw: tree-view 200x100 data reduce [big-root2] with [expand-on-load?: yes]]
check 'expand-on-load-row-budget all [
	1 = length? bw/visible-rows
	none? select bw/ui/expanded big-root2/id
]

bad-path: dirize to-file rejoin [form what-dir "tv-unreadable-probe-" random 1000000]
check 'bad-path-does-not-exist not exists? bad-path
bad-root: tv-fs-node bad-path
t/data: reduce [bad-root]
t/actors/init t
t/actors/expand t bad-root/id
check 'unreadable-folder-blocked all [
	none? bad-root/error?
	not bad-root/fs?
	not bad-root/lazy?
	not tv-has-kids? bad-root
	same? bad-root/icon (select tv-icons 'folder-disabled)
	t/error-flash-id = bad-root/id
	t/error-flash-on?
]
t/actors/expand t bad-root/id
check 'blocked-folder-stays-closed not tv-has-kids? bad-root
t/actors/on-time t none
check 'error-flash-off-one not t/error-flash-on?
t/actors/on-time t none
check 'error-flash-on-two t/error-flash-on?
t/actors/on-time t none
check 'error-flash-off-two not t/error-flash-on?
t/actors/on-time t none
check 'error-flash-completes all [none? t/error-flash-id  not t/error-flash-on?]

unview/all
rm-tree dirize fixture
check 'fixture-cleanup not exists? dirize fixture
either empty? fails [
	write %filesystem-test-result.log "FILESYSTEM TESTS: all pass"
][
	write %filesystem-test-result.log rejoin ["FILESYSTEM TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
