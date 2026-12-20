Red [
	Title: "Tree View Demo 11 - Capability Flags"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	; Fresh nodes for every tab so edits in one tab never leak into another.
	cap-data: does [
		tv-from-block [
			"Project" 'folder-open [
				"src" 'folder-closed ["main.red" 'code "utils.red" 'code]
				"docs" 'folder-closed ["readme.md" 'markdown "guide.adoc" 'document]
				"README.md" 'markdown
			]
			"Notes.txt" 'document
			"Archive" ["old.red" 'code "2020.zip" 'zip]
		]
	]

	demo-layout: [
		title "11 - Capability Flags"
		tab-panel 760x480 [
			"Defaults" [
				text 740x92 "All capability flags at their defaults: editable? yes (master switch), addable? yes, renamable? yes, removable? yes, movable? yes, convertible? yes, filterable? yes, expand-all? yes, context-menu? yes, activatable? yes, confirm-delete? yes (filesystem trees only; see demo 08). Try Insert, F2, Delete, right-click, drag, Ctrl+A, + / -, Alt+F3 and double-click. The other option groups are in demos 02 (guides, +/-, density), 03 (multi-select, selection-follows-focus), 07 (checkmark, eye, lock) and 08 (filesystem, confirm-delete)."
				return
				tree-view 740x300 data cap-data
			]
			"Edit" [
				text 740x72 "editable?: no is the master switch for add, rename, remove, move and convert. Insert, F2, Delete, drag, their actors and their menu items do nothing even though the individual flags are still yes. Search, expand/collapse, selection, checkboxes and activation still work."
				return
				tree-view 740x300 data cap-data with [editable?: no]
			]
			"Add" [
				text 740x72 "addable?: no. Insert and the Add Branch / Add Leaf menu items are gone, and add-node, add-leaf, add-leaf-only and add-branch-only do nothing. Rename, Remove, Convert, Move, search and activation still work."
				return
				tree-view 740x300 data cap-data with [addable?: no]
			]
			"Rename" [
				text 740x72 "renamable?: no. F2, the inline editor, the Rename menu item, start-rename, commit-rename and rename-node do nothing. Add, Remove, Convert, Move, search and activation still work."
				return
				tree-view 740x300 data cap-data with [renamable?: no]
			]
			"Remove" [
				text 740x72 "removable?: no. Delete, the Remove menu item, remove-node and remove-selected-nodes do nothing. Add, Rename, Convert, Move, search and activation still work."
				return
				tree-view 740x300 data cap-data with [removable?: no]
			]
			"Move" [
				text 740x72 "movable?: no. Dragging rows does nothing and move-node is ignored. Add, Rename, Remove, Convert, search and activation still work."
				return
				tree-view 740x300 data cap-data with [movable?: no]
			]
			"Convert" [
				text 740x72 "convertible?: no. Convert Leaf to Branch is gone from the menu and convert-leaf-to-branch does nothing, so leaves stay leaves. The other edit actions still work."
				return
				tree-view 740x300 data cap-data with [convertible?: no]
			]
			"Filter" [
				text 740x72 "filterable?: no. Alt+F3 does nothing, set-filter/request-filter/find-next are ignored, and Search, Find Next and Clear Search are gone from the menu. Everything else still works."
				return
				tree-view 740x300 data cap-data with [filterable?: no]
			]
			"Expand" [
				text 740x72 "expand-all?: no. + and - do nothing and Expand All / Collapse All are gone from the menu; expand-all actor is ignored. Individual carets and expand/collapse actors still work."
				return
				tree-view 740x300 data cap-data with [expand-all?: no]
			]
			"Menu" [
				text 740x72 "context-menu?: no. Right-click does nothing and the menu is not built at all. Keyboard shortcuts, drag-and-drop, selection and all non-menu actions still work."
				return
				tree-view 740x300 data cap-data with [context-menu?: no]
			]
			"Activate" [
				text 740x72 "activatable?: no. Enter and double-click no longer activate a node, and the activate actor is ignored (no on-activate event). Selection and every other action still work."
				return
				tree-view 740x300 data cap-data with [activatable?: no]
			]
			"Multi-select" [
				text 740x72 "multi-select?: no. Ctrl+click additive selection and Shift+click ranges are gone, as is Ctrl+A / Select All in the menu. A plain click still selects one row. (Selection follows focus is a separate option; see demo 03.)"
				return
				tree-view 740x300 data cap-data with [multi-select?: no]
			]
			"Checkmark" [
				text 740x72 "checkmark?: true is a display option rather than a capability. Every row gets a tick box beside its label, Space ticks or unticks the focused row, get-checked lists the ticked nodes and the Checkbox submenu appears in the context menu. See demo 07 for details."
				return
				tree-view 740x300 data cap-data with [checkmark?: true]
			]
		]
	]

	win: layout demo-layout

	unless value? 'demo-smoke [view/options win [offset: 280x20]]
]
