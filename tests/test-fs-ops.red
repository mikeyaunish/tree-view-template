; Headless checks for real filesystem add/rename/move/remove. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

random/seed now/time/precise
base: to-file rejoin [what-dir "tv-fs-ops-" random 1000000]
make-dir base
make-dir to-file rejoin [base "/sub"]
write to-file rejoin [base "/a.txt"] "a"
write to-file rejoin [base "/sub/b.txt"] "b"

win: layout [t: tree-view 320x260 data base with [confirm-delete?: no]]
root: t/data/1
t/actors/expand t root/id
check 'folder-showed-paths all [
	root/fs?
	file? root/fs-path
	2 = length? root/children
]
child-by-label: func [parent label][
	foreach n parent/children [
		if any [n/text = label  (form n/text) = rejoin [label "/"]] [return n]
	]
	none
]
sub: child-by-label root "sub"
a:   child-by-label root "a.txt"
check 'children-have-paths all [
	not none? a
	not none? sub
	file? a/fs-path
	file? sub/fs-path
	a/fs-path = to-file rejoin [base "/a.txt"]
]

; --- add: a leaf creates a file, a branch creates a folder ---
t/actors/add-node t root/id tv-node "newfile.txt"
new-file: child-by-label root "newfile.txt"
check 'add-creates-file all [
	exists? to-file rejoin [base "/newfile.txt"]
	not new-file/fs?
	file? new-file/fs-path
]
t/actors/add-node t root/id tv-node/lazy "newdir"
new-dir: child-by-label root "newdir"
check 'add-creates-folder all [
	exists? to-file rejoin [base "/newdir"]
	new-dir/fs?
	dir? new-dir/fs-path
]
; a name collision gets a suffix instead of overwriting
t/actors/add-node t root/id tv-node "newfile.txt"
check 'add-avoids-collision exists? to-file rejoin [base "/newfile.txt 2"]

; with no focus, adding to a folder tree creates the file inside its root
t/ui/focused: none
before-add: length? root/children
t/actors/add-leaf-only t
added: last root/children
check 'add-root-routes-to-folder all [
	(length? root/children) = (before-add + 1)
	file? added/fs-path
	exists? added/fs-path
]
t/actors/remove-node t added/id

; --- rename a file and a loaded folder (descendant paths rebased) ---
t/actors/expand t sub/id
t/actors/rename-node t a/id "renamed.txt"
check 'rename-file-disk all [
	not exists? to-file rejoin [base "/a.txt"]
	exists? to-file rejoin [base "/renamed.txt"]
	"renamed.txt" = a/text
	a/fs-path = to-file rejoin [base "/renamed.txt"]
]
t/actors/rename-node t a/id "RENAMED.txt"
check 'rename-case-disk "RENAMED.txt" = a/text
t/actors/rename-node t a/id "renamed.txt"
t/actors/rename-node t sub/id "sub2"
sub: t/actors/node-by-id t sub/id
b:   t/actors/node-by-id t sub/children/1/id
check 'rename-folder-rebases all [
	not exists? to-file rejoin [base "/sub"]
	exists? to-file rejoin [base "/sub2"]
	exists? b/fs-path
	find form b/fs-path "sub2"
]

; --- a disk node cannot be moved out to a model-only root ---
t/actors/move-node t a/id none
check 'move-fs-to-root-rejected all [
	2 = length? t/actors/node-path t/data a/id copy []
	exists? to-file rejoin [base "/renamed.txt"]
	not exists? to-file rejoin [base "/sub2/renamed.txt"]
]

; --- move a file into the renamed folder ---
t/actors/move-node t a/id sub/id
check 'move-file-disk all [
	not exists? to-file rejoin [base "/renamed.txt"]
	exists? to-file rejoin [base "/sub2/renamed.txt"]
	a/fs-path = to-file rejoin [base "/sub2/renamed.txt"]
]

; --- guards: a disabled capability leaves the disk alone ---
win2: layout [u: tree-view 320x260 data base with [
	confirm-delete?: no renamable?: no removable?: no movable?: no
]]
ur: u/data/1
u/actors/expand u ur/id
ua: none
foreach n ur/children [if find form n/text "newfile.txt" [ua: n]]
check 'guard-has-target not none? ua
u/actors/rename-node u ua/id "blocked.txt"
u/actors/move-node u ua/id none
u/actors/remove-node u ua/id
check 'guard-keeps-disk all [
	exists? to-file rejoin [base "/newfile.txt"]
	not exists? to-file rejoin [base "/blocked.txt"]
	not none? u/actors/node-by-id u ua/id
]

; --- remove a file, then a folder recursively ---
t/actors/remove-node t a/id
check 'remove-file-disk all [
	not exists? to-file rejoin [base "/sub2/renamed.txt"]
	none? t/actors/node-by-id t a/id
]
t/actors/remove-node t sub/id
check 'remove-folder-disk all [
	not exists? to-file rejoin [base "/sub2"]
	none? t/actors/node-by-id t sub/id
]

unview/all
rm-tree: func [p [file!] /local e c] [
	either dir? dirize p [
		foreach e read dirize p [
			c: to-file rejoin [dirize p e]
			either dir? c [rm-tree c] [delete c]
		]
		delete dirize p
	] [
		if exists? p [delete p]
	]
]
rm-tree base
either empty? fails [
	write %fs-ops-test-result.log "FS OPS TESTS: all pass"
][
	write %fs-ops-test-result.log rejoin ["FS OPS TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
