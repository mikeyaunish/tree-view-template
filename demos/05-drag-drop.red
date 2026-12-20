Red [
	Title: "Tree View Demo 05 - Drag and Drop, Reordering and Cycle Protection"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	drag-roots: tv-from-block [
		"Project" 'folder-open [
			"src" 'folder-closed ["main.red" 'code "utils.red" 'code]
			"docs" 'folder-closed ["guide.adoc" 'document "notes.md" 'markdown]
			"README.md" 'markdown
		]
		"CHANGELOG.md" 'markdown
		"Zebra.txt" 'document
	]
	drag-project:   drag-roots/1
	drag-src:       drag-roots/1/children/1
	drag-docs:      drag-roots/1/children/2
	drag-readme:    drag-roots/1/children/3
	drag-changelog: drag-roots/2
	drag-zebra:     drag-roots/3
	drag-main:      drag-roots/1/children/1/children/1
	drag-lines:     make block! 0

	log-drag: func [lines face msg /local out] [
		append lines msg
		if 5 < length? lines [remove lines]
		out: copy ""
		foreach line lines [append out line  append out "^/"]
		face/text: out
		attempt [show face]
	]

	; A tall tree for auto-scroll while dragging.
	long-roots: make block! 50
	long-folder: tv-node/children "Folder with children" reduce [
		tv-node "child A"
		tv-node "child B"
	]
	append long-roots long-folder
	repeat i 44 [
		append long-roots tv-node/meta rejoin ["Item " i] rejoin ["# " i]
	]
	long-last: last long-roots

	demo-layout: [
		title "05 - Drag and Drop, Reordering and Cycle Protection"
		tab-panel 760x560 [
			"Drag & drop" [
				text 740x64 "Drag a row label (not its caret). Drop on a branch label to make it the first child; on a branch caret to place it as the next peer; on a leaf's upper or lower half to place it before or after; below the rows to append at the root. A branch cannot be dropped into its own descendants. A translucent ghost and an insertion line preview the drop."
				return
				t: tree-view 740x260 data drag-roots with [expand-on-load?: yes]
				return
				button 175 "move-node/index: Zebra -> src[1]" [
					t/actors/move-node/index t drag-zebra/id drag-src/id 1
				]
				button 175 "move-node: src -> root" [
					t/actors/move-node t drag-src/id none
				]
				button 175 "move-node: docs -> Project" [
					t/actors/move-node t drag-docs/id drag-project/id
				]
				button 175 "Try cycle: Project -> src" [
					t/actors/move-node t drag-project/id drag-src/id
					path: t/actors/node-path t drag-project/id copy []
					log-drag drag-lines drag-log rejoin [
						"move-node: Project -> src : "
						either all [path  1 = length? path] ["rejected, still at root"] ["MOVED"]
					]
				]
				return
				drag-log: text 740x90 "Successful drags and moves appear here via on-node-move."
			]
			"Auto-scroll" [
				text 740x64 "Drag a row label to the top or bottom edge of the tree and hold it there: a timer auto-scrolls the viewport while the ghost follows the pointer. A four-pixel movement threshold distinguishes a drag from a click. Drop below the rows to append the node at the root."
				return
				t2: tree-view 740x340 data long-roots
				return
				long-note: text 740x24 "on-node-move will appear here."
			]
		]
	]

	win: layout demo-layout

	t/actors/on-node-move: func [face event /local n] [
		n: face/evt/1
		log-drag drag-lines drag-log rejoin [
			"on-node-move: " n/text "  old-parent=" mold face/evt/2
			"  new-parent=" mold face/evt/3 "  index=" mold face/evt/4
		]
	]
	t2/actors/on-node-move: func [face event /local n] [
		n: face/evt/1
		long-note/text: rejoin ["moved " n/text " to parent " mold face/evt/3 " at index " mold face/evt/4]
		attempt [show long-note]
	]

	unless value? 'demo-smoke [view/options win [offset: 160x35]]
]
