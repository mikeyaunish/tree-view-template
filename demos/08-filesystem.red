Red [
	Title: "Tree View Demo 08 - Filesystem Trees and Live Disk Editing"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	; All live edits in this demo are confined to demos/sandbox-tree/.
	; Delete that folder and run the demo again to restore the sample files.
	sandbox: %demos/sandbox-tree/
	unless exists? sandbox [
		s: form sandbox
		make-dir sandbox
		foreach dir ["docs/" "src/" "archive/"] [make-dir to-file rejoin [s dir]]
		write to-file rejoin [s "README.txt"] "Sandbox readme for the tree-view filesystem demo."
		write to-file rejoin [s "docs/guide.adoc"] "= Guide^/Sample documentation file."
		write to-file rejoin [s "docs/notes.md"] "# Notes^/Sample notes file."
		write to-file rejoin [s "src/main.red"] {Red []^/print "hello from main.red"}
		write to-file rejoin [s "src/util.red"] "Red []^/"
	]

	log-append: func [lines face msg /local out] [
		append lines msg
		if 7 < length? lines [remove lines]
		out: copy ""
		foreach line lines [append out line  append out "^/"]
		face/text: out
		attempt [show face]
	]

	child-named: func [parent label /local c] [
		unless parent [return none]
		foreach c parent/children [if c/text = label [return c]]
		none
	]

	find-prefix: func [parent prefix /local c] [
		unless parent [return none]
		foreach c parent/children [
			if find/match form c/text prefix [return c]
		]
		none
	]

	ensure-root: func [f /local root] [
		root: f/data/1
		if all [root  not root/loaded?] [f/actors/expand f root/id]
		root
	]

	ensure-child: func [f parent label /local c] [
		unless parent [return none]
		unless parent/loaded? [f/actors/expand f parent/id]
		child-named parent label
	]

	list-names: func [node /local out names] [
		unless all [node  node/fs-path] [return "(no folder)"]
		out: copy ""
		names: attempt [read node/fs-path]
		if block? names [
			foreach n names [append out rejoin [form n " "]]
		]
		either empty? out ["(empty)"] [trim out]
	]

	fs-lines: make block! 0
	fs2-lines: make block! 0

	; ---- tab 1 button handlers ----
	expand-src-docs: does [
		root: ensure-root t
		unless root [log-append fs-lines fs-log "Root is not available."  exit]
		foreach label ["src" "docs"] [
			n: ensure-child t root label
			if n [t/actors/expand t n/id]
		]
	]

	focus-readme: does [
		root: ensure-root t
		readme: either root [find-prefix root "README"] [none]
		either readme [
			t/actors/focus-node t readme/id
		] [
			log-append fs-lines fs-log "No README* entry is currently loaded at the root."
		]
	]

	add-file-in-src: does [
		root: ensure-root t
		src: either root [ensure-child t root "src"] [none]
		either src [
			t/actors/add-node t src/id tv-node/meta "created-by-demo.txt" "from demo"
		] [
			log-append fs-lines fs-log "src/ was not found; nothing added."
		]
	]

	add-folder-in-docs: does [
		root: ensure-root t
		docs: either root [ensure-child t root "docs"] [none]
		either docs [
			t/actors/add-node t docs/id tv-node/lazy "created-folder"
		] [
			log-append fs-lines fs-log "docs/ was not found; nothing added."
		]
	]

	rename-readme: does [
		root: ensure-root t
		readme: either root [find-prefix root "README"] [none]
		either readme [
			log-append fs-lines fs-log rejoin [
				"rename-node " readme/text " -> README-renamed.txt : "
				either t/actors/rename-node t readme/id "README-renamed.txt" ["yes"] ["no"]
			]
		] [
			log-append fs-lines fs-log "No README* entry to rename."
		]
	]

	rename-duplicate: does [
		root: ensure-root t
		src: either root [ensure-child t root "src"] [none]
		either all [src  2 <= length? src/children] [
			a: src/children/1
			b: src/children/2
			log-append fs-lines fs-log rejoin [
				"rename-node " b/text " -> " a/text " (duplicate sibling) : "
				either t/actors/rename-node t b/id copy a/text ["yes"] ["no (rejected)"]
			]
		] [
			log-append fs-lines fs-log "src/ needs two entries for the duplicate rename check."
		]
	]

	move-main-to-archive: does [
		root: ensure-root t
		src: either root [ensure-child t root "src"] [none]
		archive: either root [ensure-child t root "archive"] [none]
		main: either src [find-prefix src "main"] [none]
		either all [main archive] [
			t/actors/move-node t main/id archive/id
		] [
			log-append fs-lines fs-log "main* under src/ or archive/ was not found."
		]
	]

	remove-readme: does [
		root: ensure-root t
		readme: either root [find-prefix root "README"] [none]
		either readme [
			t/actors/remove-node t readme/id
		] [
			log-append fs-lines fs-log "No README* entry to remove."
		]
	]

	; ---- tab 2 button handlers (confirm-delete?: no) ----
	t2-root: does [ensure-root t2]

	add-scratch: does [
		root: t2-root
		either root [
			t2/actors/expand t2 root/id
			t2/actors/add-node t2 root/id tv-node/meta "scratch.txt" "immediate"
		] [
			log-append fs2-lines fs2-log "Root is not available."
		]
	]

	remove-scratch: does [
		root: t2-root
		found: either root [find-prefix root "scratch"] [none]
		either found [
			t2/actors/remove-node t2 found/id
		] [
			log-append fs2-lines fs2-log "No scratch* entry at the root; add one first."
		]
	]

	show-listing: does [
		root: t2-root
		either root [
			log-append fs2-lines fs2-log rejoin ["disk listing of " form root/fs-path ": " list-names root]
		] [
			log-append fs2-lines fs2-log "Root is not available."
		]
	]

	demo-layout: [
		title "08 - Filesystem Trees and Live Disk Editing"
		tab-panel 760x600 [
			"Live filesystem tree" [
				text 740x76 "Passing a folder path as data creates a lazy filesystem root. Expanding reads the folder synchronously; subfolders are lazy nodes, files are leaves, and folder icons switch closed/open. Edits are real: add-node creates files or folders (collisions get a numeric suffix), rename-node and move-node rename on disk, and remove-node deletes files or whole folders. confirm-delete?: yes asks before each disk delete. Refresh File List (F5) re-reads loaded folders from disk and keeps matching nodes. All edits stay inside demos/sandbox-tree/."
				return
				t: tree-view 740x210 data sandbox with [confirm-delete?: yes]
				return
				button 134 "expand root" [t/actors/expand t t/data/1/id]
				button 134 "expand src + docs" [expand-src-docs]
				button 160 "expand-all (progressive)" [t/actors/expand-all t]
				button 134 "collapse-all (-)" [t/actors/collapse-all t]
				button 134 "Focus README.txt" [focus-readme]
				return
				button 134 "Add file in src/" [add-file-in-src]
				button 134 "Add folder in docs/" [add-folder-in-docs]
				button 160 "Rename README.txt" [rename-readme]
				button 134 "Duplicate rename (src)" [rename-duplicate]
				button 134 "Move main.red -> archive" [move-main-to-archive]
				return
				button 134 "Remove README (asks)" [remove-readme]
				button 134 "Refresh File List (F5)" [t/actors/refresh-file-list t]
                return 
				text 592x40 "expand-all runs in timer slices; it stops at 10,000 rows or 32 levels (Esc cancels). Save is omitted from the menu for filesystem trees; Refresh File List (F5) is shown instead."
				return
				fs-log: text 740x112 "Hook events (on-expand, on-collapse, on-node-add, on-node-remove, on-node-move, on-rename-commit) appear here."
			]
			"confirm-delete?: no" [
				text 740x76 "This tree sets confirm-delete?: no, so Remove and Delete act on the disk immediately without a prompt. Everything here still targets demos/sandbox-tree/: add scratch.txt at the root, delete it again, and compare the listing with the folder on disk. Deleting a folder removes its whole subtree on disk."
				return
				t2: tree-view 740x260 data sandbox with [confirm-delete?: no]
				return
				button 160 "expand root" [t2/actors/expand t2 t2/data/1/id]
				button 180 "Add scratch.txt at root" [add-scratch]
				button 190 "Remove scratch*.txt at root" [remove-scratch]
				button 170 "Show disk listing" [show-listing]
				return
				fs2-log: text 740x112 "Hooks and listing appear here."
			]
			"Explicit fs node & read error" [
				text 740x76 "tv-fs-node builds a lazy filesystem root from code, so reduce [broken] works as data. This node points at a folder that does not exist: expanding tries to read it, fails, flashes the row red for four timer steps, clears fs? and lazy? and switches to the folder-disabled icon. error? is reserved and stays none. Right-click shows the filesystem menu with Refresh File List (F5) and without Save."
				return
				t3: tree-view 740x180 data reduce [broken]
				return
				button 200 "Call expand on the missing folder" [
					t3/actors/expand t3 broken/id
					missing-note/text: rejoin [
						"after expand:  fs? " broken/fs? "   lazy? " broken/lazy?
						"   loaded? " broken/loaded? "   error? " mold broken/error?
						"   label: " broken/text
					]
					attempt [show missing-note]
				]
				return
				missing-note: text 740x44 "before expand: fs? yes   lazy? yes   loaded? no   error? none"
				return
				text 740x48 "A failed entry stays in the model and is not expandable until reloaded. Filesystem trees cannot be saved as text trees: tv-to-block is meant for in-memory label/badge/icon trees, and the folder itself is the source of truth."
			]
		]
	]

	; Build the broken node before the layout references it.
	broken: tv-fs-node %demos/sandbox-tree/does-not-exist/

	win: layout demo-layout

	; ---- filesystem hooks ----
	t/actors/on-expand: func [face event] [
		log-append fs-lines fs-log rejoin ["on-expand: " face/evt/1/text " (children: " length? face/evt/1/children ")"]
	]
	t/actors/on-collapse: func [face event] [
		log-append fs-lines fs-log rejoin ["on-collapse: " face/evt/1/text]
	]
	t/actors/on-node-add: func [face event /local n pid] [
		n: face/evt/1
		pid: face/evt/2
		log-append fs-lines fs-log rejoin [
			"on-node-add: " n/text either n/fs? [" (folder on disk)"] [" (file on disk)"]
			"  under parent " either pid [pid] ["root"]
		]
	]
	t/actors/on-node-remove: func [face event] [
		log-append fs-lines fs-log rejoin ["on-node-remove: " face/evt/1/text " (disk entry deleted or removed)"]
	]
	t/actors/on-node-move: func [face event /local n] [
		n: face/evt/1
		log-append fs-lines fs-log rejoin [
			"on-node-move: " n/text "  new parent=" mold face/evt/3
			"  path=" either n/fs-path [form n/fs-path] ["none"]
		]
	]
	t/actors/on-rename-commit: func [face event] [
		log-append fs-lines fs-log rejoin ["on-rename-commit: " face/evt/2 " -> " face/evt/3]
	]

	t2/actors/on-node-add: func [face event] [
		log-append fs2-lines fs2-log rejoin ["on-node-add: " face/evt/1/text "  path " form face/evt/1/fs-path]
	]
	t2/actors/on-node-remove: func [face event] [
		log-append fs2-lines fs2-log rejoin ["on-node-remove: " face/evt/1/text " (no prompt: deleted from disk)"]
	]
	t2/actors/on-expand: func [face event] [
		log-append fs2-lines fs2-log rejoin ["on-expand: " face/evt/1/text " -> " list-names face/evt/1]
	]

		log-append fs-lines fs-log rejoin [
			"tv-fs-tree? t/data -> " tv-fs-tree? t/data
			" ; expand the root, or use the buttons. Edits are live in demos/sandbox-tree/."
		]
		log-append fs2-lines fs2-log "confirm-delete? is off on this tree. Try Add scratch.txt, then Remove scratch*.txt."

	unless value? 'demo-smoke [view/options win [offset: 220x20]]
]
