Red [
	Title: "Tree View Icon Pack"
	Needs: 'View
]

; Small 16x16 icons for use with tree-view node/icon.
; Loads every .png in icons/ and keys it by the file name without ".png".
; tree-view-template.red includes this file automatically; use select tv-icons 'code.
tv-icons: make map! 128

foreach f sort read %icons/ [
	if all [file? f  ".png" = lowercase form suffix? f] [
		put tv-icons to-word replace form f ".png" "" load rejoin [%icons/ f]
	]
]
