Red [
	Title: "Tree View Demo 09 - Menus, Event Hooks, Help and Saving"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

; demo-saved-tree.red and demo-snapshot.red are written here.
unless exists? %demos/generated/ [make-dir %demos/generated/]

context [
	markdown-icon: select tv-icons 'markdown
	code-icon:     select tv-icons 'code

	hook-roots: tv-from-block [
		"Project" 'folder-open [
			"src" 'folder-closed ["main.red" 'code "utils.red" 'code]
			"README.md" 'markdown
		]
		"Notes.txt" 'document
		"Archive" ["old.red" 'code]
	]
	hook-project: hook-roots/1
	hook-src:     hook-roots/1/children/1
	hook-readme:  hook-roots/1/children/2
	hook-lines:   make block! 0

	log-hook: func [msg /local out] [
		append hook-lines msg
		if 8 < length? hook-lines [remove hook-lines]
		out: copy ""
		foreach line hook-lines [append out line  append out "^/"]
		hook-log/text: out
		attempt [show hook-log]
	]

	menu-roots: tv-from-block [
		"Project" 'folder-open [
			"src" 'folder-closed ["main.red" 'code "utils.red" 'code]
			"README.md" 'markdown
		]
		"Notes.txt" 'document
	]
	menu-project: menu-roots/1
	menu-src:     menu-roots/1/children/1

	; The custom menu facet uses label / action-word pairs (or label [submenu pairs]).
	; Custom words are delivered to on-menu as event/picked.
	cm-roots: tv-from-block [
		"Custom menu tree" 'folder-open [
			"alpha.txt" 'document
			"beta.txt" 'document
		]
		"second root" 'document
	]
	cm-lines: make block! 0

	log-cm: func [msg /local out] [
		append cm-lines msg
		if 5 < length? cm-lines [remove cm-lines]
		out: copy ""
		foreach line cm-lines [append out line  append out "^/"]
		cm-log/text: out
		attempt [show cm-log]
	]

	save-roots: tv-from-block [
		"Project" + "root" 'folder-open [
			"README.md" + "1.2 KB" 'markdown
			"src" + ["1" "2"] 'folder-closed [
				"main.red" + "4 KB" 'code
				"utils.red" 'code
			]
		]
		"Assets" + ["Debit" "Credit"] [
			"Cash" + ["100" "250"]
		]
	]

	do-save: func [f /local blk reloaded] [
		blk: tv-to-block f/data
		save %demos/generated/demo-saved-tree.red blk
		reloaded: load %demos/generated/demo-saved-tree.red
		save-status/text: rejoin [
			"Wrote demos/generated/demo-saved-tree.red: " length? blk " top-level forms; reload equal: " blk = reloaded
			" ; " either tv-fs-tree? f/data ["filesystem tree"] ["text tree"]
		]
		save-preview/text: mold blk
		attempt [show save-status]
		attempt [show save-preview]
	]

	demo-layout: [
		title "09 - Menus, Event Hooks, Help and Saving"
		tab-panel 760x600 [
			"Event hooks" [
				text 740x74 "Every widget hook is a method on face/actors with its payload in face/evt. This tree logs all of them: click, Ctrl/Shift+click, Ctrl+A, Esc, arrows, Enter, double-click, Space (checkmark? is on), Insert, F2, Delete, drag a row, expand/collapse, and Alt+F3 filter. The trailing action block is the default on-change action; here it logs face/selected. Only the last 8 lines are kept."
				return
				h: tree-view 740x200 data hook-roots with [
					checkmark?: yes
					guide-lines?: yes
					expand-on-load?: yes
				] [
					log-hook rejoin ["on-change: face/selected = " either face/selected [face/selected/text] ["none"]]
				]
				return
				button 140 "focus-next" [h/actors/focus-first h  h/actors/focus-next h]
				button 140 "select-all" [h/actors/select-all h]
				button 140 "clear-selection" [h/actors/clear-selection h]
				button 140 "toggle-check README" [h/actors/toggle-check h hook-readme/id]
				button 140 "activate README 'demo" [h/actors/activate h hook-readme/id 'demo]
				return
				button 140 "add-leaf at src" [h/actors/focus-node h hook-src/id  h/actors/add-leaf h]
				button 140 "remove-selected-nodes" [h/actors/remove-selected-nodes h]
				button 140 "start-rename README" [h/actors/focus-node h hook-readme/id  h/actors/start-rename h hook-readme/id]
				button 140 "expand-all" [h/actors/expand-all h]
				button 140 "collapse-all" [h/actors/collapse-all h]
				return
				button 140 "filter 'red'" [h/actors/set-filter h "red"]
				button 140 "clear filter" [h/actors/set-filter h none]
				button 140 "clear log" [
					clear hook-lines
					hook-log/text: ""
					attempt [show hook-log]
				]
				return
				hook-log: text 740x138 ""
			]
			"Context menu" [
				text 740x94 "Right-click the tree for the built-in menu: Search (Alt+F3), Find Next, Clear Search, Add Branch, Add Leaf, Convert Leaf to Branch, Expand/Collapse Branch, Expand All/Collapse All, Select All/Deselect All, the Checkbox submenu (only when checkmark? is on), Rename, Remove, Guide Lines show/hide, Save (only for text trees), Refresh File List (F5, only for filesystem trees), and Help Documentation. A capability turned off is omitted from the menu entirely, because Red menus have no disabled state. Override face/actors/show-help to replace the help popup."
				return
				m1: tree-view 740x230 data menu-roots with [
					checkmark?: yes
					guide-lines?: yes
					expand-on-load?: yes
				]
				return
				button 140 "show-help (F1)" [m1/actors/show-help m1]
				button 140 "guide-lines-show" [m1/actors/guide-lines-show m1]
				button 140 "guide-lines-hide" [m1/actors/guide-lines-hide m1]
				button 140 "Save (file dialog)" [m1/actors/save-tree m1]
				button 140 "focus first" [m1/actors/focus-first m1]
				return
				text 740x44 "Guide Lines > show / hide updates guide-lines? on the live tree and refreshes it. save-tree opens a save dialog, appends .red when no extension is given, and writes the label/badge/icon block format from tv-to-block."
			]
			"Custom menu" [
				text 740x66 "This tree replaces the menu facet in its with block with custom label/word pairs, and overrides on-menu to handle the custom words say-hello and save-snapshot. Everything else is delegated to face/actors/do-menu, which maps the standard words to actors: expand-all, select-all, show-help. Right-click the tree and choose an item."
				return
				cm: tree-view 740x220 data cm-roots with [
					expand-on-load?: yes
					menu: [
						"Say hello (custom)" say-hello
						"Save snapshot (custom)" save-snapshot
						---
						"Expand All" expand-all
						"Select All" select-all
						"Help Documentation" show-help
					]
				]
				return
				text 740x66 "do-menu switches on event/picked: add-branch-only, add-leaf-only, convert-leaf-to-branch, rename, remove-leaf, expand-all, collapse-all, expand-branch, collapse-branch, select-all, deselect-all, check-all, uncheck-all, check-branch, uncheck-branch, show-help, request-filter, find-next, clear-filter, guide-lines-show, guide-lines-hide, save, refresh-file-list."
				return
				cm-log: text 740x84 "Custom picks and save output appear here."
			]
			"Save & serialize" [
				text 740x64 "tv-to-block serializes the model to the label / + badge / icon-word / children block format accepted by data and tv-from-block. Icon images that are not in tv-icons are skipped; visible? and locked? are UI row flags and are not saved. save-tree opens a dialog; for filesystem trees Save is left out of the menu and Refresh File List (F5) appears instead."
				return
				sv: tree-view 740x230 data save-roots with [expand-on-load?: yes]
				return
				button 170 "tv-to-block + save file" [do-save sv]
				button 170 "Save (dialog)" [sv/actors/save-tree sv]
				button 150 "Help (F1)" [sv/actors/show-help sv]
				button 150 "toggle guide-lines" [
					either sv/guide-lines? [sv/actors/guide-lines-hide sv] [sv/actors/guide-lines-show sv]
				]
				return
				save-status: text 740x40 "No file written yet."
				return
				save-preview: text 740x78 ""
			]
		]
	]

	win: layout demo-layout

	; ---- every widget hook on the hooks tab ----
	h/actors/on-focus-change: func [face event /local cur prev] [
		cur: face/evt/1
		prev: face/evt/2
		log-hook rejoin [
			"on-focus-change: " either cur [cur/text] ["none"]
			"  prev=" either prev [prev/text] ["none"]
		]
	]
	h/actors/on-select-change: func [face event /local out n] [
		out: copy ""
		foreach n face/evt/1 [append out rejoin [n/text " "]]
		log-hook rejoin ["on-select-change: mode=" form face/evt/2 "  nodes=[" trim out "]"]
	]
	h/actors/on-check-change: func [face event] [
		log-hook rejoin [
			"on-check-change: " face/evt/1/text "  checked? " either face/evt/2 ["yes"] ["no"]
		]
	]
	h/actors/on-expand:         func [face event] [log-hook rejoin ["on-expand: " face/evt/1/text]]
	h/actors/on-collapse:       func [face event] [log-hook rejoin ["on-collapse: " face/evt/1/text]]
	h/actors/on-toggle:         func [face event] [log-hook rejoin ["on-toggle: " face/evt/1/text "  expanded? " face/evt/2]]
	h/actors/on-activate:       func [face event] [log-hook rejoin ["on-activate: " face/evt/1/text "  trigger=" form face/evt/2]]
	h/actors/on-node-add:       func [face event] [log-hook rejoin ["on-node-add: " face/evt/1/text "  parent-id=" mold face/evt/2]]
	h/actors/on-node-remove:    func [face event] [log-hook rejoin ["on-node-remove: " face/evt/1/text]]
	h/actors/on-node-move:      func [face event] [log-hook rejoin [
		"on-node-move: " face/evt/1/text "  old-parent=" mold face/evt/2 "  new-parent=" mold face/evt/3 "  index=" mold face/evt/4
	]]
	h/actors/on-rename-start:   func [face event] [log-hook rejoin ["on-rename-start: " face/evt/1/text "  renaming-id=" mold face/renaming-id]]
	h/actors/on-rename-commit:  func [face event] [log-hook rejoin ["on-rename-commit: " face/evt/2 " -> " face/evt/3]]
	h/actors/on-rename-cancel:  func [face event] [log-hook rejoin ["on-rename-cancel: " face/evt/1/text]]
	h/actors/on-filter-change:  func [face event /local q label] [
		q: face/evt/1
		label: either function? :q ["predicate function"] [either none? q ["none"] [mold q]]
		log-hook rejoin ["on-filter-change: query=" label "  matching ids=" length? face/evt/2 " " mold face/evt/2]
	]

	; ---- custom context menu on the custom-menu tab ----
	cm/actors/on-menu: func [face event /local blk] [
		switch event/picked [
			say-hello [
				log-cm "on-menu: custom word say-hello picked (event/picked = 'say-hello)"
			]
			save-snapshot [
				blk: tv-to-block face/data
				save %demos/generated/demo-snapshot.red blk
				log-cm rejoin ["on-menu: save-snapshot wrote demos/generated/demo-snapshot.red (" length? blk " top-level forms)"]
			]
		]
		; Delegate every other pick to the built-in menu dispatcher.
		face/actors/do-menu face event
	]

	log-hook "Hooks installed. Click, type and use the buttons; the last 8 events appear here."
	log-cm "Right-click the tree: custom words log here; standard words run do-menu."
	do-save sv

	unless value? 'demo-smoke [view/options win [offset: 240x10]]
]
