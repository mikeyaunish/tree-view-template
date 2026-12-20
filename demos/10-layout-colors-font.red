Red [
	Title: "Tree View Demo 10 - Layout Facets, Colors, Font and Density"
	Needs: 'View
]

; Run from the project root or from this demos/ folder.
unless exists? %tree-view-template.red [change-dir %..]
do %tree-view-template.red

context [
	layout-roots: tv-from-block [
		"Layout facets" + ["column A" "column B"] 'folder-open [
			"A first child with a long label to show horizontal scrolling" + ["100.00" "200.00"]
			"Second child" + ["300.00" "400.00"] [
				"Grandchild one" + ["500.00" "600.00"]
				"Grandchild two" + ["700.00" "800.00"] [
					"Great-grandchild" + ["900.00" "1000.00"]
				]
			]
			"Third child"
			"Fourth child"
			"Fifth child"
			"Sixth child"
			"Seventh child"
			"Eighth child"
			"Ninth child"
		]
		"Second root" + ["a longer badge value" "another long value"] [
			"nested" ["leaf one" "leaf two" "leaf three"]
		]
		"Third root"
		"Fourth root"
		"Fifth root"
	]

	; ---- colors tab model ----
	color-roots: tv-from-block [
		"Selected row" + "sel" [
			"Hidden child (own visible? no)" + "disabled"
			"visible child"
		]
		"Focused row" + "focus-bg"
		"readme.md" + "filter match"
		"locked.txt" + "disabled"
		"hidden.txt" + "disabled"
		"Guide parent" + "guide lines" [
			"guide child" + "guide"
		]
		"A deliberately long row label to force the horizontal scrollbar to appear in this colors tab" + ["column one value" "column two value" "column three value" "column four value"]
	]
	color-hidden-child: color-roots/1/children/1
	color-selected:     color-roots/1
	color-focused:      color-roots/2
	color-readme:       color-roots/3
	color-locked:       color-roots/4
	color-hidden:       color-roots/5
	color-hidden-child/visible?: no
	color-locked/locked?: yes
	color-hidden/visible?: no

	default-palette: make map! [
		'text 0.0.0
		'sel 219.236.252
		'hover 235.242.250
		'guide 210.210.210
		'meta 120.120.120
		'disabled 160.160.160
		'focus 70.130.220
		'focus-bg 226.235.248
		'filter 200.60.40
		'error 200.0.0
		'scroll-track 240.240.240
		'scroll-thumb 192.192.192
		'scroll-thumb-active 160.160.160
		'border 180.180.180
	]
	custom-palette: make map! [
		'text 25.30.45
		'sel 184.226.206
		'hover 255.239.184
		'guide 150.170.160
		'meta 85.110.135
		'disabled 155.155.155
		'focus 230.120.20
		'focus-bg 255.245.214
		'filter 196.38.122
		'error 220.30.30
		'scroll-track 228.238.234
		'scroll-thumb 135.170.158
		'scroll-thumb-active 74.118.108
		'border 100.130.120
	]

	apply-palette: func [f custom? /local src] [
		src: either custom? [custom-palette] [default-palette]
		foreach [k v] src [put f/colors k v]
		f/color: either custom? [252.252.248] [white]
		f/actors/refresh f
	]

	font-roots: does [
		tv-from-block [
			"Font sample" 'folder-open [
				"README.md" 'markdown
				"src" 'folder-closed [
					"main.red" 'code
					"utils.red" 'code
				]
			]
			"Second root" + "badge text"
			"Third root"
		]
	]

	demo-layout: [
		title "10 - Layout Facets, Colors, Font and Density"
		tab-panel 760x600 [
			"Layout facets" [
				text 740x112 "All layout facets are set in the with block: pad 8, indent 26, caret-w 20, gap 8, check-w 16, icon-w 20, action-w 20, action-gap 4, meta-w 96, row-height 28, row-vpad 5, vbar-size 24, hbar-size 24, track-size 24, thumb-size 14, thumb-radius 4, scroll-gap 2, scroll-end-gap 8, font size 10, color 248.246.240. checkmark?, eye-toggle?, lock-toggle?, guide-lines? and expand-on-load? are on so the extra columns appear. Defaults: pad 3, indent 18, caret-w 16, gap 5, check-w 12, icon-w 16, action-w 16, action-gap 2, meta-w 70, row-height 22, row-vpad 4, vbar-size 18, hbar-size 18, track-size 18, thumb-size 10, thumb-radius 1.5, scroll-gap 0, scroll-end-gap 4."
				return
				tree-view 740x270 data layout-roots with [
					expand-on-load?: yes
					checkmark?: yes
					eye-toggle?: yes
					lock-toggle?: yes
					guide-lines?: yes
					pad: 8
					indent: 26
					caret-w: 20
					gap: 8
					check-w: 16
					icon-w: 20
					action-w: 20
					action-gap: 4
					meta-w: 96
					row-height: 28
					row-vpad: 5
					vbar-size: 24
					hbar-size: 24
					track-size: 24
					thumb-size: 14
					thumb-radius: 4
					scroll-gap: 2
					scroll-end-gap: 8
					font: make font! [size: 10]
					color: 248.246.240
				]
			]
			"Colors" [
				text 740x108 "Colors live in the face/colors map: change one with put face/colors 'key tuple, then call face/actors/refresh. Defaults: text 0.0.0, sel 219.236.252, hover 235.242.250, guide 210.210.210, meta 120.120.120, disabled 160.160.160, focus 70.130.220 (drop indicator line), focus-bg 226.235.248, filter 200.60.40, error 200.0.0, scroll-track 240.240.240, scroll-thumb 192.192.192, scroll-thumb-active 160.160.160, border 180.180.180. This tab starts with a custom palette: 'Selected row' shows sel, 'Focused row' shows focus-bg, readme.md shows the filter color, hidden/locked rows show disabled, guides and scrollbars are visible. Switch palettes below."
				return
				t2: tree-view 740x230 data color-roots with [
					expand-on-load?: yes
					guide-lines?: yes
					eye-toggle?: yes
					lock-toggle?: yes
					checkmark?: yes
				]
				return
				button 160 "Custom palette" [apply-palette t2 yes]
				button 160 "Default palette" [apply-palette t2 no]
				palette-note: text 388x24 "Hover or drag a thumb for hover / active colors."
			]
			"Custom font" [
				text 740x54 {font is a Red font! facet set in with: make font! [size: 12 name: "Consolas"]. The inline rename editor copies the tree font. A larger font usually pairs with a custom row-height and row-vpad; this tab also sets row-height 28.}
				return
				tree-view 740x340 data font-roots with [
					expand-on-load?: yes
					font: make font! [size: 12 name: "Consolas"]
					row-height: 28
				]
			]
			"Compact density" [
				text 740x64 "density: 'compact sets the default row height to 18px instead of 22px; the font stays size 9 unless a font facet is supplied. With density compact a custom non-22 row-height is kept, and a custom font is preserved. Compare this tab with the comfortable tabs."
				return
				tree-view 740x340 data font-roots with [
					expand-on-load?: yes
					density: 'compact
				]
			]
			"Compact + custom font" [
				text 740x54 "Both together: density: 'compact (18px default rows) plus a custom font! and a matching row-height 24. The density option only changes the default row height; it does not replace the font."
				return
				tree-view 740x340 data font-roots with [
					expand-on-load?: yes
					density: 'compact
					font: make font! [size: 11 name: "Consolas"]
					row-height: 24
				]
			]
		]
	]

	win: layout demo-layout

	; Set up the colors tab after layout so the face, its colors map and its model exist.
	apply-palette t2 yes
	t2/actors/focus-node t2 color-focused/id
	t2/actors/set-selected-ids t2 reduce [color-selected/id]
	t2/actors/set-filter t2 "read"

	unless value? 'demo-smoke [view/options win [offset: 260x10]]
]
