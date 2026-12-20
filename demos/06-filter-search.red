Red [
	Title: "Tree View Demo 06 - Filtering and Search"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	filter-roots: tv-from-block [
		"Project" 'folder-open [
			"src" 'folder-closed [
				"main.red" 'code
				"render.red" 'code
				"filter.red" 'code
				"utils.red" 'code
				"README.md" 'markdown
			]
			"docs" 'folder-closed [
				"read-guide.adoc" 'document
				"release-notes.md" 'markdown
				"credits.txt" 'document
			]
			"CHANGELOG.md" 'markdown
		]
		"Archive" [
			"old-reader.red" 'code
			"reference.pdf" 'pdf
		]
	]
	filter-lines: make block! 0

	log-filter: func [lines face msg /local out] [
		append lines msg
		if 6 < length? lines [remove lines]
		out: copy ""
		foreach line lines [append out line  append out "^/"]
		face/text: out
		attempt [show face]
	]

	show-filter-state: func [f /local q] [
		q: f/ui/filter
		filter-state/text: rejoin [
			"face/ui/filter: " either none? q ["none"] [
				either string? q [mold q] ["predicate (function)"]
			]
			"   filter-direct matches: " length? f/filter-direct
			"   filter-ancestor ids: " length? f/filter-ancestor
		]
		attempt [show filter-state]
	]

	demo-layout: [
		title "06 - Filtering and Search"
		tab-panel 760x560 [
			"Filter & search" [
				text 740x80 "Filtering highlights matches and expands their ancestors; it does NOT hide nonmatching rows. A string filter matches a case-insensitive substring of form node/text. A predicate function receives each node map and returns truthy for a match. Alt+F3 opens the search prompt; F3 find-next cycles through matches and scrolls to each; Shift+F3 clears. set-filter/scroll-to scrolls to the first matching leaf."
				return
				t: tree-view 740x240 data filter-roots
				return
				button 180 "Search prompt (Alt+F3)" [t/actors/request-filter t]
				button 170 "set-filter 'red'" [t/actors/set-filter t "red"]
				button 180 "set-filter/scroll-to 'read'" [t/actors/set-filter/scroll-to t "read"]
				button 174 "Clear filter (Shift+F3)" [t/actors/set-filter t none]
				return
				button 180 "Predicate: .red files" [
					t/actors/set-filter t func [node] [all [string? node/text  find node/text ".red"]]
				]
				button 170 "Predicate: label > 8 chars" [
					t/actors/set-filter t func [node] [8 < length? form node/text]
				]
				button 180 "find-next (F3)" [t/actors/find-next t]
				button 174 "Focus next row" [t/actors/focus-next t]
				return
				filter-state: text 740x24 "face/ui/filter: none"
				return
				filter-log: text 740x100 "on-filter-change payloads will appear here."
			]
		]
	]

	win: layout demo-layout

	t/actors/on-filter-change: func [face event /local q ids label] [
		q: face/evt/1
		ids: face/evt/2
		label: either function? :q ["predicate function"] [
			either none? q ["none"] [mold q]
		]
		log-filter filter-lines filter-log rejoin [
			"on-filter-change: query=" label "  matching ids=" length? ids " " mold ids
		]
		show-filter-state face
	]
	t/actors/on-select-change: func [face event /local n out] [
		out: copy ""
		foreach n face/evt/1 [append out rejoin [n/text " "]]
		log-filter filter-lines filter-log rejoin [
			"on-select-change: mode=" form face/evt/2 " nodes=[" trim out "]"
		]
	]

	show-filter-state t

	unless value? 'demo-smoke [view/options win [offset: 180x40]]
]
