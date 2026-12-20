Red [
	Title: "Tree View Demo 07 - Checkboxes, Visibility and Lock Row Actions"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	log-append: func [lines face msg /local out] [
		append lines msg
		if 6 < length? lines [remove lines]
		out: copy ""
		foreach line lines [append out line  append out "^/"]
		face/text: out
		attempt [show face]
	]

	; ---- checkboxes tab ----
	check-roots: tv-from-block [
		"Project" 'folder-open [
			"main.red" 'code
			"utils.red" 'code
			"README.md" 'markdown
		]
		"Notes.txt" 'document
		"Budget.xls" 'spreadsheet
	]
	check-project: check-roots/1
	check-main:    check-roots/1/children/1
	check-utils:   check-roots/1/children/2
	check-readme:  check-roots/1/children/3
	check-lines:   make block! 0

	update-checked: func [f face /local rows out] [
		rows: f/actors/get-checked f
		out: copy ""
		foreach r rows [append out rejoin [r/2 " (" r/3 ") "]]
		face/text: rejoin [
			"get-checked: " either empty? rows ["(none)"] [trim out]
			"   |   face/ui/checked: " mold f/ui/checked
		]
		attempt [show face]
	]

	; ---- eye / lock tab ----
	secret-child: tv-node "child-of-secret.txt"
	secret: tv-node/children "secret.txt" reduce [secret-child]
	secret/locked?: yes

	hidden: tv-node/meta "hidden-note.txt" "own visible? no"
	hidden/visible?: no

	inherited-child: tv-node "inherited-locked.txt"
	explicit-child: tv-node "also-explicitly-locked.txt"
	deep-child: tv-node "below-explicit-and-inherited.txt"
	append explicit-child/children deep-child
	explicit-child/locked?: yes
	locked-folder: tv-node/children "locked-folder" reduce [inherited-child explicit-child]
	locked-folder/locked?: yes

	hidden-branch-child: tv-node "child keeps its own visible eye"
	hidden-branch: tv-node/children "hidden-folder" reduce [hidden-branch-child]
	hidden-branch/visible?: no

	public: tv-node/meta "public.txt" "free to select"
	project: tv-node/children "Project" reduce [
		hidden secret locked-folder hidden-branch public
	]
	action-lines: make block! 0

	update-action-checked: func [f face /local rows out] [
		rows: f/actors/get-checked f
		out: copy ""
		foreach r rows [append out rejoin [r/2 " (" r/3 ") "]]
		face/text: rejoin [
			"get-checked: " either empty? rows ["(none)"] [trim out]
			"   |   ui/checked: " mold f/ui/checked
		]
		attempt [show face]
	]

	demo-layout: [
		title "07 - Checkboxes, Visibility and Lock Row Actions"
		tab-panel 760x570 [
			"Checkboxes" [
				text 740x64 "checkmark?: yes draws a tick box beside every row. Click a box or press Space on the focused row to tick or untick it without changing selection. get-checked returns [id text leaf|branch] rows; ticks are UI state in face/ui/checked. The context menu gains a Checkbox submenu: Check All, Clear All, Check All in Branch, Clear All in Branch. Locked rows ignore ticks."
				return
				t: tree-view 740x200 data check-roots with [
					checkmark?: yes
					expand-on-load?: yes
				]
				return
				button 134 "check-all" [t/actors/check-all t]
				button 134 "uncheck-all" [t/actors/uncheck-all t]
				button 146 "toggle-check main.red" [t/actors/toggle-check t check-main/id]
				button 146 "check-branch (focused)" [t/actors/check-branch t]
				button 146 "uncheck-branch (focused)" [t/actors/uncheck-branch t]
				return
				button 150 "Focus Project" [t/actors/focus-node t check-project/id]
				button 140 "Focus main.red" [t/actors/focus-node t check-main/id]
				text 420x40 "Click a row first to focus its branch; then use the branch buttons. Space ticks the focused row."
				return
				check-status: text 740x48 ""
				return
				check-log: text 740x100 ""
			]
			"Eye & lock" [
				text 740x76 "eye-toggle? and lock-toggle? add inline action icons to every row; clicking them does not change selection or focus. Eye flips the row's own visible? flag: hidden rows dim and show eye-off, and hiding a branch dims its descendants without changing their own eye state. Lock flips locked?: the node and its descendants cannot be selected, ticked or activated. Red lock = explicit, gray unlocked + red up-arrow = inherited only, wider red lock + arrow = explicit and inherited."
				return
				t2: tree-view 740x200 data project with [
					expand-on-load?: yes
					eye-toggle?: yes
					lock-toggle?: yes
					checkmark?: yes
				]
				return
				button 180 "toggle-visible hidden-note.txt" [
					t2/actors/toggle-visible t2 hidden/id
					log-append action-lines action-log rejoin ["toggle-visible hidden-note.txt -> visible? " hidden/visible?]
				]
				button 180 "toggle-visible hidden-folder" [
					t2/actors/toggle-visible t2 hidden-branch/id
					log-append action-lines action-log rejoin ["toggle-visible hidden-folder -> visible? " hidden-branch/visible?]
				]
				button 160 "toggle-lock secret.txt" [
					t2/actors/toggle-lock t2 secret/id
					log-append action-lines action-log rejoin ["toggle-lock secret.txt -> locked? " secret/locked?]
				]
				button 180 "toggle-lock locked-folder" [
					t2/actors/toggle-lock t2 locked-folder/id
					log-append action-lines action-log rejoin ["toggle-lock locked-folder -> locked? " locked-folder/locked?]
				]
				return
				button 160 "select-all (skips locked)" [t2/actors/select-all t2]
				button 160 "check-all (skips locked)" [t2/actors/check-all t2]
				button 160 "uncheck-all" [t2/actors/uncheck-all t2]
				button 160 "Focus public.txt" [t2/actors/focus-node t2 public/id]
				return
				action-status: text 740x48 ""
				return
				action-log: text 740x100 ""
			]
		]
	]

	win: layout demo-layout

	t/actors/on-check-change: func [face event /local n] [
		n: face/evt/1
		log-append check-lines check-log rejoin [
			"on-check-change: " n/text " checked? " either face/evt/2 ["yes"] ["no"]
		]
		update-checked face check-status
	]
	t/actors/on-select-change: func [face event] [
		log-append check-lines check-log rejoin ["on-select-change: mode=" form face/evt/2 " nodes=" length? face/evt/1]
	]

	t2/actors/on-check-change: func [face event /local n] [
		n: face/evt/1
		log-append action-lines action-log rejoin [
			"on-check-change: " n/text " checked? " either face/evt/2 ["yes"] ["no"]
		]
		update-action-checked face action-status
	]
	t2/actors/on-select-change: func [face event /local out n] [
		out: copy ""
		foreach n face/evt/1 [append out rejoin [n/text " "]]
		log-append action-lines action-log rejoin [
			"on-select-change: mode=" form face/evt/2 " nodes=[" trim out "]"
		]
	]

	update-checked t check-status
	update-action-checked t2 action-status

	unless value? 'demo-smoke [view/options win [offset: 200x30]]
]
