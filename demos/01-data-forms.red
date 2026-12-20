Red [
	Title: "Tree View Demo 01 - Data Forms and Node Constructors"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	markdown-icon: select tv-icons 'markdown
	code-icon:     select tv-icons 'code

	; Built ahead of the window with tv-from-block. Unknown icon words are ignored.
	from-block-roots: tv-from-block [
		"Project" + "demo" 'folder-open [
			"README.md" + "1.2 KB" 'markdown
			"src" 'folder-closed [
				"main.red" + "4 KB" 'code
				"utils.red" + "2 KB" 'code
			]
			"mystery.txt" 'not-a-real-icon
		]
		"Notes" + "3 items"
		"Archive" ["2019" ["old-report.pdf" 'pdf] "2020" 'folder-closed]
	]

	; A single node map is accepted by data as one root.
	single-root: tv-node/children "Single node map root" reduce [
		tv-node/children "src" reduce [
			tv-node/meta/icon "main.red" "340 B" code-icon
			tv-node "utils.red"
		]
		tv-node/meta/icon/data "README.md" "1.2 KB" markdown-icon %README.md
		tv-node/lazy "tests (lazy branch)"
	]

	; A block of node maps is accepted as the root list.
	expanded-branch: tv-node/children "starts expanded" reduce [tv-node "opened by expanded? hint"]
	expanded-branch/expanded?: yes
	block-of-maps: reduce [
		tv-node/meta "alpha.txt" "A"
		tv-node/meta "beta.txt" "B"
		tv-node/children "folder" reduce [tv-node "one.txt" tv-node "two.txt"]
		expanded-branch
	]

	inspect-model: func [f /local out blk] [
		out: copy ""
		append out rejoin ["roots: " length? f/data "  |  "]
		append out rejoin ["tv-has-kids? first root: " tv-has-kids? f/data/1 "  |  "]
		append out rejoin ["tv-icon-key first root: " tv-icon-key f/data/1/icon "  |  "]
		blk: tv-to-block f/data
		append out rejoin ["tv-to-block: " length? blk " top-level forms  |  "]
		append out rejoin ["tv-selftest: " either empty? tv-selftest ["pass"] ["FAIL"]]
		out
	]

	demo-layout: [
		title "01 - Data Forms and Node Constructors"
		tab-panel 760x500 [
			"Inline block" [
				text 740x54 "Literal label/children pairs: label, optional + badge, optional icon word, optional children block. expand-on-load?: yes opens the loaded branches. Branch and leaf icons and badges are shown; the unknown icon word on mystery.txt is ignored."
				return
				tree-view 740x380 data [
					"Project" + "demo" 'folder-open [
						"README.md" + "1.2 KB" 'markdown
						"src" 'folder-closed [
							"main.red" + "4 KB" 'code
							"utils.red" + "2 KB" 'code
						]
						"mystery.txt" 'not-a-real-icon
					]
					"Notes" + "3 items"
					"Archive" ["2019" ["old-report.pdf" 'pdf] "2020" 'folder-closed]
				] with [expand-on-load?: yes]
			]
			"tv-from-block" [
				text 740x42 "The same block format converted ahead of time with tv-from-block and passed as a variable. Inspect runs the model helpers tv-has-kids?, tv-icon-key, tv-to-block and tv-selftest on the live face."
				return
				t2: tree-view 740x340 data from-block-roots
				return
				button 150 "Inspect model" [
					note/text: inspect-model t2
					attempt [show note]
				]
				note: text 570x24 "Press Inspect model"
			]
			"Single node map" [
				text 740x42 "data accepts one node map as the root. These nodes were built with tv-node refinements: /children, /meta, /icon, /data and /lazy. The lazy branch shows a caret even though it has no children; expanding it only flips its state and emits on-expand."
				return
				t3: tree-view 740x380 data single-root with [expand-on-load?: yes]
			]
			"Block of maps" [
				text 740x64 "A block of node maps built with tv-node is accepted as a root list. Maps created without tv-node would need the node fields, especially a unique integer id. The 'starts expanded' branch sets expanded?: yes as its initial expansion hint, so it opens without expand-on-load?."
				return
				t4: tree-view 740x380 data block-of-maps
			]
			"Data file" [
				text 740x42 "A file! naming a Red data file is loaded with load. The file holds a label/children block like the ones above, a block of node maps, or a single node map."
				return
				t5: tree-view 740x380 data %building-materials-block.red
			]
			"Folder path" [
				text 740x42 "A file! naming an existing folder becomes a lazy filesystem root. Expand the root to read the folder; see demo 08 for add, rename, move, remove and expand-all on disk."
				return
				t6: tree-view 740x380 data %scratch-folder/
			]
			"Empty (none)" [
				text 740x42 "data none (or no data) creates an empty tree. Click Add root leaf to start it from code; the tree starts with no rows and no scrollbar content."
				return
				t7: tree-view 740x340 data none
				return
				button 150 "Add root leaf" [
					t7/actors/add-node t7 none tv-node/meta "first.txt" "added from code"
					empty-note/text: rejoin ["Roots now: " length? t7/data " - " t7/data/1/text]
					attempt [show empty-note]
				]
				empty-note: text 570x24 "The tree is empty."
			]
		]
	]

	win: layout demo-layout

	unless value? 'demo-smoke [view/options win [offset: 80x40]]
]
