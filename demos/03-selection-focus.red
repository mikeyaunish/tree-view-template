Red [
	Title: "Tree View Demo 03 - Selection, Focus and Scrolling"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	; ---- main (multi-select) tab data ----
	main-roots: tv-from-block [
		"Animals" [
			"Mammals" [
				"Felidae" ["lion" "tiger" "leopard"]
				"Canidae" ["wolf" "fox" "dog"]
			]
			"Birds" ["eagle" "parrot" "owl"]
		]
		"Plants" [
			"Trees" ["oak" "pine" "cedar"]
			"Flowers" ["rose" "tulip"]
		]
		"Minerals" ["quartz" "feldspar" "mica"]
	]
	main-animals:   main-roots/1
	main-mammals:   main-roots/1/children/1
	main-felidae:   main-roots/1/children/1/children/1
	main-minerals:  main-roots/3
	main-lines:     make block! 0

	text-of-block: func [blk /local out] [
		out: copy ""
		foreach v blk [append out rejoin [form v " "]]
		trim out
	]

	log-line: func [lines face msg /local out] [
		append lines msg
		if 5 < length? lines [remove lines]
		out: copy ""
		foreach line lines [append out line  append out "^/"]
		face/text: out
		attempt [show face]
	]

	update-main-status: func [f /local sel det focus-id focus-node line1 line2 types] [
		sel: f/actors/get-selected f
		line1: rejoin [
			"selected IDs: " mold f/ui/selected
			"   focused: " either focus-id: f/ui/focused [
				either focus-node: f/actors/node-by-id f focus-id [focus-node/text] ["?"]
			] ["none"]
			"   get-selected: " either none? sel [
				"none"
			] [
				either string? sel [sel] [text-of-block sel]
			]
		]
		det: f/actors/get-selected/details f
		line2: copy "details [id text leaf|branch]: "
		either empty? det [append line2 "(none)"] [
			foreach row det [append line2 rejoin ["[" row/1 " " row/2 " " row/3 "] "]]
		]
		status/text: rejoin [line1 "^/" line2]
		attempt [show status]
	]

	; ---- follows-focus / single-select tabs ----
	small-data: does [
		tv-from-block [
			"Fruits" ["apple" "pear" "banana" "kiwi"]
			"Vegetables" ["carrot" "potato" "beans" "tomato"]
			"Grains" ["rice" "wheat" "oats"]
		]
	]

	update-simple-status: func [f face /local sel focus-id n] [
		sel: f/actors/get-selected f
		focus-id: f/ui/focused
		face/text: rejoin [
			"face/selected: " either face/selected [face/selected/text] ["none"]
			"   |   get-selected: " either none? sel ["none"] [either string? sel [sel] [text-of-block sel]]
			"   |   focused: " either focus-id [either n: f/actors/node-by-id f focus-id [n/text] ["?"]] ["none"]
		]
		attempt [show face]
	]

	; ---- scrolling tab data ----
	long-roots: make block! 64
	long-folder: tv-node/children "Top folder" reduce [
		tv-node/meta "A long label in a child row to demonstrate horizontal scrolling with Shift+wheel" ["column one" "column two" "column three"]
		tv-node/meta "short.txt" "ok"
	]
	append long-roots long-folder
	repeat i 60 [
		append long-roots tv-node/meta rejoin ["Row " i] rejoin ["badge " i]
	]
	long-row-50: pick long-roots 51

	update-scroll-status: func [f /local n] [
		scroll-status/text: rejoin [
			"scroll-x: " f/scroll-x "   scroll-y: " f/scroll-y
			"   visible rows: " length? f/visible-rows
			"   content-width: " f/content-width
		]
		attempt [show scroll-status]
	]

	demo-layout: [
		title "03 - Selection, Focus and Scrolling"
		tab-panel 760x560 [
			"Selection & focus" [
				text 740x64 "Click a label to select. Ctrl+click toggles a row; Shift+click selects the range from the anchor; Ctrl+A selects visible unlocked rows; Esc clears. Keyboard focus is separate from selection: arrows move focus, Enter selects and activates, double-click activates. The trailing block logs the default on-change action; on-select-change and on-focus-change log the full payload."
				return
				t: tree-view 740x210 data main-roots [
					log-line main-lines main-log rejoin ["on-change: face/selected = " either face/selected [face/selected/text] ["none"]]
					update-main-status face
				]
				return
				button 126 "Select all" [t/actors/select-all t]
				button 126 "Clear (Esc)" [t/actors/clear-selection t]
				button 150 "Set IDs: Animals + Minerals" [t/actors/set-selected-ids t reduce [main-animals/id main-minerals/id]]
				button 136 "Focus Felidae" [t/actors/focus-node t main-felidae/id]
				button 90 "Focus next" [t/actors/focus-next t]
				return
				button 126 "Expand all (+)" [t/actors/expand-all t]
				button 126 "Collapse all (-)" [t/actors/collapse-all t]
				button 150 "Type-ahead 'pl' -> Plants" [t/actors/type-ahead t "pl"]
				button 136 "Expand path: Felidae" [t/actors/expand-path t reduce [main-animals/id main-mammals/id main-felidae/id]]
				button 90 "Log clear" [
					clear main-lines
					main-log/text: ""
					attempt [show main-log]
				]
				return
				status: text 740x64 ""
				return
				main-log: text 740x88 ""
			]
			"Follows focus" [
				text 740x64 "selection-follows-focus?: yes makes keyboard navigation (and focus-node, focus-next, focus-first, type-ahead) select each newly focused node. Click the tree once so it has keyboard focus, then use Up/Down/Home/End/PgUp/PgDn. The buttons call the focus actors directly."
				return
				t2: tree-view 740x300 data small-data with [selection-follows-focus?: yes  expand-on-load?: yes] [
					update-simple-status t2 follow-status
				]
				return
				button 130 "Focus first" [t2/actors/focus-first t2]
				button 130 "Focus last" [t2/actors/focus-last t2]
				button 130 "Focus next" [t2/actors/focus-next t2]
				button 130 "Focus prev" [t2/actors/focus-prev t2]
				button 130 "Type-ahead 'ba'" [t2/actors/type-ahead t2 "ba"]
				return
				follow-status: text 740x36 "Focus a row with the arrow keys or the buttons."
			]
			"Single select" [
				text 740x64 "multi-select?: no turns off Ctrl+click additive selection, Shift+click ranges and Ctrl+A. A plain click still selects one row; Enter and double-click still activate. The buttons show focus still moves independently of selection unless selection-follows-focus? is also on; Focus parent moves from the focused node to its parent (parent of a root does nothing)."
				return
				t3: tree-view 740x300 data small-data with [multi-select?: no  expand-on-load?: yes] [
					update-simple-status t3 single-status
				]
				return
				button 130 "Focus first" [t3/actors/focus-first t3]
				button 130 "Focus last" [t3/actors/focus-last t3]
				button 130 "Focus next" [t3/actors/focus-next t3]
				button 130 "Focus prev" [t3/actors/focus-prev t3]
				button 130 "Focus parent" [if id: t3/ui/focused [t3/actors/focus-parent t3 id]]
				return
				single-status: text 740x36 "Try Ctrl+click and Shift+click: only one row can be selected."
			]
			"Scrolling" [
				text 740x64 "The wheel scrolls vertically one row per notch; Shift+wheel scrolls horizontally 20 px per notch. Drag a scrollbar thumb, or click its track to page by one viewport. With focus: Home/End, PgUp/PgDn, Up/Down, and type-ahead. scroll-to-node scrolls a visible node into view; focus-node expands its ancestors too."
				return
				t4: tree-view 740x230 data long-roots
				return
				button 130 "Expand Top folder" [
					t4/actors/expand t4 long-folder/id
					update-scroll-status t4
				]
				button 130 "Focus Row 50" [
					t4/actors/focus-node t4 long-row-50/id
					update-scroll-status t4
				]
				button 130 "Scroll to Row 50" [
					t4/actors/scroll-to-node t4 long-row-50/id
					update-scroll-status t4
				]
				button 130 "Scroll to 0,0" [
					t4/scroll-x: 0  t4/scroll-y: 0
					t4/actors/refresh t4
					update-scroll-status t4
				]
				button 130 "Collapse all" [
					t4/actors/collapse-all t4
					update-scroll-status t4
				]
				return
				scroll-status: text 740x24 ""
			]
		]
	]

	win: layout demo-layout

	; Hooks are methods on face/actors; payload is in face/evt.
	t/actors/on-select-change: func [face event /local labels n] [
		labels: copy ""
		foreach n face/evt/1 [append labels rejoin [n/text " "]]
		log-line main-lines main-log rejoin ["select-change mode=" form face/evt/2 " nodes=[" trim labels "]"]
		update-main-status face
	]
	t/actors/on-focus-change: func [face event /local cur prev] [
		cur: face/evt/1
		prev: face/evt/2
		log-line main-lines main-log rejoin [
			"focus-change " either cur [cur/text] ["none"]
			" (was " either prev [prev/text] ["none"] ")"
		]
		update-main-status face
	]
	t2/actors/on-focus-change: func [face event] [update-simple-status face follow-status]
	t3/actors/on-focus-change: func [face event] [update-simple-status face single-status]
	t4/actors/on-focus-change: func [face event] [update-scroll-status face]
	t4/actors/on-select-change: func [face event] [update-scroll-status face]

	update-main-status t
	update-scroll-status t4

	unless value? 'demo-smoke [view/options win [offset: 120x20]]
]
