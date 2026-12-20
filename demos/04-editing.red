Red [
	Title: "Tree View Demo 04 - Editing Trees and Inline Rename"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	; ---- editing tab ----
	edit-roots: tv-from-block [
		"Project" [
			"docs" ["readme.md" "guide.adoc"]
			"src" ["main.red" "utils.red"]
		]
		"notes.txt"
		"scratch.tmp"
	]
	edit-project:  edit-roots/1
	edit-docs:     edit-roots/1/children/1
	edit-src:      edit-roots/1/children/2
	edit-notes:    edit-roots/2
	edit-scratch:  edit-roots/3
	edit-counter:  0
	edit-lines:    make block! 0

	log-edit: func [lines face msg /local out] [
		append lines msg
		if 6 < length? lines [remove lines]
		out: copy ""
		foreach line lines [append out line  append out "^/"]
		face/text: out
		attempt [show face]
	]

	next-leaf: does [
		edit-counter: edit-counter + 1
		tv-node/meta rejoin ["new-" edit-counter ".txt"] "new"
	]

	collect-ids: func [node /local ids] [
		ids: copy []
		append ids node/id
		foreach c node/children [append ids collect-ids c]
		ids
	]

	; ---- rename tab ----
	rename-roots: tv-from-block [
		"Project" [
			"README.md"
			"main.red"
			"notes.txt"
		]
	]
	rename-project: rename-roots/1
	rename-readme:  rename-roots/1/children/1
	rename-main:    rename-roots/1/children/2
	rename-notes:   rename-roots/1/children/3
	rename-lines:   make block! 0

	demo-layout: [
		title "04 - Editing Trees and Inline Rename"
		tab-panel 760x560 [
			"Tree editing" [
				text 740x64 "Mutation actors: add-node (append child), add-node/index (one-based insert), add-leaf (Insert-key behavior), add-leaf-only, add-branch-only, convert-leaf-to-branch, remove-node, remove-selected-nodes, and move-node. The hook log below shows on-node-add, on-node-remove and on-node-move payloads. Keyboard: Insert adds, Delete removes, F2 renames."
				return
				t: tree-view 740x220 data edit-roots with [expand-on-load?: yes]
				return
				button 140 "add-node (child)" [
					t/actors/add-node t edit-project/id next-leaf
				]
				button 140 "add-node/index (first)" [
					t/actors/add-node/index t edit-src/id next-leaf 1
				]
				button 140 "add-leaf (Insert)" [
					t/actors/focus-node t edit-src/id
					t/actors/add-leaf t
				]
				button 140 "add-leaf-only" [
					t/actors/focus-node t edit-project/id
					t/actors/add-leaf-only t
				]
				button 140 "add-branch-only" [
					t/actors/focus-node t edit-notes/id
					t/actors/add-branch-only t
				]
				return
				button 140 "convert notes.txt" [
					t/actors/convert-leaf-to-branch t edit-notes/id
					log-edit edit-lines edit-log rejoin [
						"convert-leaf-to-branch: notes.txt is a branch now? " tv-has-kids? edit-notes
						" (lazy? " edit-notes/lazy? ")"
					]
				]
				button 140 "Remove scratch.tmp" [
					t/actors/remove-node t edit-scratch/id
				]
				button 140 "remove-selected-nodes" [
					t/actors/remove-selected-nodes t
				]
				button 140 "move-node/index -> src" [
					t/actors/move-node/index t edit-notes/id edit-src/id 1
				]
				button 140 "move-node -> root" [
					t/actors/move-node t edit-docs/id none
				]
				return
				edit-log: text 740x110 ""
			]
			"Rename" [
				text 740x64 "rename-node changes a label directly and returns no for an empty or duplicate sibling label (case-insensitive). Start Rename (F2, or the context menu) opens a native field over the label: Enter commits, Escape cancels, clicking away commits, and an empty edit cancels. Hooks log every step."
				return
				t2: tree-view 740x220 data rename-roots with [expand-on-load?: yes] [
					log-edit rename-lines rename-log rejoin [
						"on-change: face/selected = " either face/selected [face/selected/text] ["none"]
					]
				]
				return
				button 138 "Start rename (F2)" [
					if none? t2/ui/focused [t2/actors/focus-node t2 rename-readme/id]
					t2/actors/start-rename t2 t2/ui/focused
				]
				button 138 "Cancel open editor" [
					either t2/renaming-id [
						t2/actors/cancel-rename t2 t2/renaming-id
					] [
						log-edit rename-lines rename-log "cancel-rename: no editor is open"
					]
				]
				button 138 "Rename main.red -> app.red" [
					ok: t2/actors/rename-node t2 rename-main/id "app.red"
					log-edit rename-lines rename-log rejoin ["rename-node -> " either ok ["yes"] ["no"]]
				]
				button 138 "Duplicate README.md" [
					ok: t2/actors/rename-node t2 rename-notes/id "README.md"
					log-edit rename-lines rename-log rejoin ["rename-node duplicate -> " either ok ["yes"] ["no (rejected)"]]
				]
				button 138 "Empty label" [
					ok: t2/actors/rename-node t2 rename-readme/id "   "
					log-edit rename-lines rename-log rejoin ["rename-node empty -> " either ok ["yes"] ["no (rejected)"]]
				]
				return
				text 740x64 "Watch face/renaming-id and face/rename-editor while the inline field is open. rename-node also closes an editor open on the same node without re-committing. Labels are trimmed; an empty result is rejected."
				return
				rename-log: text 740x106 ""
			]
		]
	]

	win: layout demo-layout

	; ---- editing hooks: face/evt carries the payload ----
	t/actors/on-node-add: func [face event /local n pid] [
		n: face/evt/1
		pid: face/evt/2
		log-edit edit-lines edit-log rejoin [
			"on-node-add: " n/text "  parent-id=" either pid [pid] ["none"]
		]
	]
	t/actors/on-node-remove: func [face event /local n] [
		n: face/evt/1
		log-edit edit-lines edit-log rejoin ["on-node-remove: " n/text " (subtree ids: " length? collect-ids n ") "]
	]
	t/actors/on-node-move: func [face event /local n] [
		n: face/evt/1
		log-edit edit-lines edit-log rejoin [
			"on-node-move: " n/text "  from parent " mold face/evt/2
			" to " mold face/evt/3 " at index " mold face/evt/4
		]
	]
	t/actors/on-toggle: func [face event] [
		log-edit edit-lines edit-log rejoin [
			"on-toggle: " face/evt/1/text "  expanded? " face/evt/2
		]
	]

	; ---- rename hooks ----
	t2/actors/on-rename-start: func [face event] [
		log-edit rename-lines rename-log rejoin ["on-rename-start: " face/evt/1/text "  (renaming-id=" face/renaming-id ")"]
	]
	t2/actors/on-rename-commit: func [face event] [
		log-edit rename-lines rename-log rejoin [
			"on-rename-commit: " face/evt/2 " -> " face/evt/3 "  (id " face/evt/1/id ")"
		]
	]
	t2/actors/on-rename-cancel: func [face event] [
		log-edit rename-lines rename-log rejoin ["on-rename-cancel: " face/evt/1/text]
	]

	log-edit edit-lines edit-log "Hooks ready. Click a button or use Insert / Delete / F2 in the tree."
	log-edit rename-lines rename-log "Click a row or a button, then try F2, Enter and Escape."

	unless value? 'demo-smoke [view/options win [offset: 140x30]]
]
