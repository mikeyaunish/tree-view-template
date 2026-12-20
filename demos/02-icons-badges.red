Red [
	Title: "Tree View Demo 02 - Icons, Badges, Guides and Row Styles"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	; Every icon in icons/ is loaded into tv-icons when the template loads.
	all-icon-data: copy []
	foreach f sort read %icons/ [
		if find f ".png" [
			w: to-word replace form f ".png" ""
			put tv-icons w load rejoin [%icons/ f]
			append all-icon-data reduce [form w w]
		]
	]

	sample-data: does [
		tv-from-block [
			"Project" + "tree" 'folder-open [
				"README.md" + "1.2 KB" 'markdown
				"docs" + "2 files" 'folder-closed [
					"guide.adoc" 'document
					"diagram.png" 'image
				]
				"src" + "2 files" [
					"main.red" 'code
					"data.db" 'database
				] 'folder-closed
				"release.zip" + "3.4 MB" 'zip
			]
			"Media" [
				"clip.mp4" 'video
				"song.mp3" 'audio
			]
		]
	]

	demo-layout: [
		title "02 - Icons, Badges, Guides and Row Styles"
		tab-panel 760x500 [
			"Icons & badges" [
				text 740x64 "Icons come from the icon word after a label or its children block (src shows the icon word after its children); node/icon can also be set to any image. Badges come from + value after the label. Unknown icon words are ignored. expand-on-load?: yes opens loaded branches at startup, as shown here and in tabs 3-6."
				return
				tree-view 740x380 data sample-data with [expand-on-load?: yes]
			]
			"Badges & underline" [
				text 740x64 "Block badges (+ [a b]) give one right-aligned column per item. Columns start together after the widest block label and widen to fit their longest value, so a long value adds horizontal scroll (Shift+wheel). <u>...</u> underlines a label or badge, meant for headings."
				return
				tree-view 740x380 data [
					"Assets" + ["<u>Debit</u>" "<u>Credit</u>"] [
						"Cash" + ["$100.00" "$250.00"]
						"Bank" + ["$900.00" "$40.00"]
						"Cheques" + ["$1900.00" "$8,940.00"]
						"Long-term investments" + ["$12,000.00" "$1,000,000.00"]
					]
					"Memo" + "note"
					"<u>Total</u>" + ["$14,900.00" "$1,001,290.00"]
				] with [expand-on-load?: yes]
			]
			"Guide lines" [
				text 740x54 "guide-lines?: yes draws classic tree connectors: a branch with a following sibling, a last child, and vertical continuation lines through ancestors. The expand control stays clickable at the end of each connector."
				return
				tree-view 740x380 data sample-data with [
					guide-lines?: yes
					expand-on-load?: yes
				]
			]
			"Branch +/-" [
				text 740x54 "branch-plus-minus?: yes draws boxed + and - expand/collapse symbols instead of the caret icons. Click the box to expand or collapse a branch."
				return
				tree-view 740x380 data sample-data with [
					branch-plus-minus?: yes
					expand-on-load?: yes
				]
			]
			"Guides + +/-" [
				text 740x54 "The two options combine: boxed +/- controls sit at the connector ends. With checkmark? on too, the boxes follow the checkbox column; try the Checkboxes and row actions demo (07) for that combination."
				return
				tree-view 740x380 data sample-data with [
					guide-lines?: yes
					branch-plus-minus?: yes
					expand-on-load?: yes
				]
			]
			"Compact density" [
				text 740x54 "density: 'compact uses 18px rows instead of the comfortable 22px rows. The font stays size 9 unless a font facet is supplied. Compare the row spacing with the other tabs."
				return
				tree-view 740x380 data sample-data with [
					density: 'compact
					expand-on-load?: yes
				]
			]
			"All 112 icons" [
				text 740x54 "The icon pack loads every PNG in icons/ into tv-icons under its file-name word. Each row below is drawn with that image. Scroll the viewport; this is the model form of the pack, handy as a reference."
				return
				tree-view 740x380 data all-icon-data
			]
		]
	]

	win: layout demo-layout

	unless value? 'demo-smoke [view/options win [offset: 100x55]]
]
