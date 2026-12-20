; Headless checks for single-string and multi-column meta. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

nodes: tv-from-block [
	"Assets" + ["Debit" "Credit"] [
		"Cash" + ["100" "250"]
		"Bank" + ["900" "40"]
	]
	"Memo" + "note"
]

win: layout [t: tree-view 420x220 data nodes with [meta-w: 60]]
t/actors/expand t t/data/1/id
check 'meta-count 2 = t/meta-count
check 'meta-x-set t/meta-x > 0
check 'meta-w-facet 60 = t/meta-w
check 'block-meta-drawn all [
	find t/draw "Debit"
	find t/draw "Credit"
	find t/draw "100"
	find t/draw "250"
]
check 'string-meta-drawn find t/draw "note"

; <u>...</u> underlines only the marked part; tags never render or measure
line-count: func [blk /local n] [n: 0  foreach w blk [if w = 'line [n: n + 1]]  n]
markwin:  layout [mw: tree-view 420x220 data ["Assets" + ["<u>Debit</u>" "Credit"] ["Cash" + ["100" "250"]]]]
plainwin: layout [pw: tree-view 420x220 data ["Assets" + ["Debit" "Credit"] ["Cash" + ["100" "250"]]]]
check 'markup-underlined all [
	1 = ((line-count mw/draw) - (line-count pw/draw))
	none? find mw/draw "<u>"
	find mw/draw "Debit"
]
check 'markup-width-ignores-tags mw/content-width = pw/content-width
unclosed: tv-markup "<u>x"
check 'unclosed-tag-underlines-rest all [
	true = unclosed/1/1
	"x" = unclosed/1/2
	"x" = tv-strip-markup "<u>x"
]

; underline length: trimmed when the tag ends the string, kept when text follows
markline: func [blk y /local out a b] [
	out: make block! 0
	parse blk [any [
		'line set a pair! set b pair! (if a/y = y [append out b/x - a/x])
		| skip
	]]
	out
]
midwin: layout [md: tree-view 200x100 data ["x" + ["<u>Deb</u>it"]]]
ul-mw: markline mw/draw (mw/row-height - 3)
ul-md: markline md/draw (md/row-height - 3)
check 'underline-final-trimmed all [
	1 = length? ul-mw
	ul-mw/1 = ((mw/actors/text-width mw "Debit") - (to-integer (mw/font/size / 2)))
]
check 'underline-mid-untrimmed all [
	1 = length? ul-md
	ul-md/1 = (md/actors/text-width md "Deb")
]

win2: layout [u: tree-view 320x160 data ["plain" + "solo"]]
check 'single-meta-drawn all [find u/draw "solo"  u/content-width > 0]
check 'single-meta-no-columns all [0 = u/meta-count  0 = u/meta-x]

win3: layout [v: tree-view 320x160 data ["plain"]]
check 'no-meta-zero all [0 = v/meta-count  0 = v/meta-x]

win4: layout [w: tree-view 200x120 data ["audio" + "123456789Z123456789z123456789z123456789z123456789z"]]
check 'long-meta-scrolls all [
	w/content-width > 200
	find w/draw "123456789Z123456789z123456789z123456789z123456789z"
]

unview/all
either empty? fails [
	write %meta-test-result.log "META TESTS: all pass"
][
	write %meta-test-result.log rejoin ["META TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
