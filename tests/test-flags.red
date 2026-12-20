; Visual demo of every capability flag. Run with red-view.
; Each tab (except the first) turns one flag off, or on for checkmark?.
; The first tab shows the defaults, which are all on.
Red [
	Title: "Tree View Capability Flags"
	Needs: View
]

do %../tree-view-template.red

; A fresh tree each time, so edits in one tab do not leak into another.
tree-data: does [
	tv-from-block [
		"Project" [
			"src" ["main.red" "utils.red"]
			"docs" ["readme.md" "guide.adoc"]
		]
		"README.md"
		"LICENSE"
	]
]

flags-layout: [
	title "Tree View Capability Flags"
	tab-panel 740x370 [
		"Defaults" [
			text 720x44 "All capability flags at their defaults (on except checkmark?, shown in the Check tab). Try Insert, F2, Del, right-click, drag, Ctrl+A, +/-, Alt+F3, double-click."
            return
			tree-view 720x270 data tree-data
		]
		"Edit" [
			text 720x44 "editable?: no (master). Insert, F2, Del, drag, Convert and their menu items do nothing; search, expand and selection still work."
            return
			tree-view 720x270 data tree-data with [editable?: no]
		]
		"Add" [
			text 720x44 "addable?: no. Insert and the Add Branch / Add Leaf items are gone; rename, remove and convert still work."
            return
			tree-view 720x270 data tree-data with [addable?: no]
		]
		"Rename" [
			text 720x44 "renamable?: no. F2, inline editing and the Rename menu item are gone; the other edit actions still work."
            return
			tree-view 720x270 data tree-data with [renamable?: no]
		]
		"Remove" [
			text 720x44 "removable?: no. Del is ignored and the Remove menu item is gone; the other edit actions still work."
            return
			tree-view 720x270 data tree-data with [removable?: no]
		]
		"Move" [
			text 720x44 "movable?: no. Dragging a row does nothing; everything else still works."
            return
			tree-view 720x270 data tree-data with [movable?: no]
		]
		"Convert" [
			text 720x44 "convertible?: no. Convert Leaf to Branch is gone; leaves stay leaves."
            return
			tree-view 720x270 data tree-data with [convertible?: no]
		]
		"Filter" [
			text 720x44 "filterable?: no. Alt+F3 does nothing and Search, Find Next and Clear Search are gone from the menu."
            return
			tree-view 720x270 data tree-data with [filterable?: no]
		]
		"Expand" [
			text 720x44 "expand-all?: no. + and - do nothing and their menu items are gone; individual carets still expand and collapse."
            return
			tree-view 720x270 data tree-data with [expand-all?: no]
		]
		"Menu" [
			text 720x44 "context-menu?: no. Right-click does nothing; keyboard shortcuts and drag still work."
            return
			tree-view 720x270 data tree-data with [context-menu?: no]
		]
		"Activate" [
			text 720x44 "activatable?: no. Enter and double-click do not activate; selection still works."
            return
			tree-view 720x270 data tree-data with [activatable?: no]
		]
		"Multi" [
			text 720x44 "multi-select?: no. Ctrl+A is gone; Ctrl+click and Shift+click no longer add to the selection."
            return
			tree-view 720x270 data tree-data with [multi-select?: no]
		]
		"Check" [
			text 720x44 "checkmark?: true (on). Click a box or press Space to tick the focused row; see get-checked in the docs."
            return
			tree-view 720x270 data tree-data with [checkmark?: true]
		]
	]
]

view/options flags-layout [offset: 600x80]
