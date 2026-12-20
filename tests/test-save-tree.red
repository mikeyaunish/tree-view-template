Red [Needs: 'View]
do %../tree-view-template.red

assert: func [label ok] [
	either ok [print rejoin ["ok - " label]] [print rejoin ["FAIL - " label] quit/return 1]
]

nodes: tv-from-block [
	"Project" + "root" 'folder-open [
		"README.md" 'markdown
		"src" + ["1" "2"] [
			"main.red" 'code
		]
	]
]

blk: tv-to-block nodes
assert "label" blk/1 = "Project"
assert "badge marker" blk/2 = '+
assert "badge" blk/3 = "root"
assert "icon" blk/4 = 'folder-open
assert "children" block? blk/5
assert "child label" blk/5/1 = "README.md"
assert "child icon" blk/5/2 = 'markdown

save %test-save-output.red blk
assert "round-trip" (load %test-save-output.red) = blk
delete %test-save-output.red

win: layout [t: tree-view 300x300 data nodes]
assert "text tree has Save" not none? find t/menu "Save"
assert "text tree has no Refresh File List" none? find t/menu 'refresh-file-list
t5-event: make object! [key: 'F5 ctrl?: no shift?: no flags: []]
before-f5: mold t/data
t/actors/on-key t t5-event
assert "F5 does nothing on text tree" before-f5 = mold t/data

fs-win: layout [tf: tree-view 300x300 data what-dir]
assert "folder tree has no Save" none? find tf/menu "Save"
assert "folder tree has Refresh File List" not none? find tf/menu 'refresh-file-list

print "PASS"
quit
