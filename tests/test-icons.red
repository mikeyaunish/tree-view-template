; Headless checks for the tree-view icon pack. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

count: 0
foreach f sort read %../icons/ [
	if all [file? f  ".png" = lowercase form suffix? f] [
		count: count + 1
		name: to-word replace form f ".png" ""
		icon: select tv-icons name
		check name all [image? icon  icon/size = 16x16]
	]
]
check 'icon-count count = length? tv-icons

unview/all
either empty? fails [
	write %icon-test-result.log "ICON TESTS: all pass"
][
	write %icon-test-result.log rejoin ["ICON TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
