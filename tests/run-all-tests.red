Red [
	Title: "Tree View Test Runner"
	Needs: 'View
]

skip-tests: reduce [%test-flags.red %test-tree-view.red]

log-files: func [/local out f] [
	out: copy []
	foreach f sort read %. [
		if all [file? f  ".log" = lowercase form suffix? f] [
			append out f
		]
	]
	out
]

clear-logs: func [/local f] [
	foreach f log-files [attempt [delete f]]
]

test-files: func [/local out f name] [
	out: copy []
	foreach f sort read %. [
		name: form f
		if all [
			file? f
			find/match name "test-"
			".red" = lowercase form suffix? f
			not find skip-tests f
		] [append out f]
	]
	out
]

collect-log-text: func [/local out f txt] [
	out: copy ""
	foreach f log-files [
		unless empty? out [append out "^/^/"]
		append out rejoin ["=== " form f " ==="]
		append out "^/"
		txt: attempt [read f]
		if string? txt [append out txt]
	]
	either empty? out ["No .log files yet. Click Run All Tests."] [out]
]

run-all: func [/local t cmd] [
	results/text: "Running tests..."
	attempt [show win]
	clear-logs
	foreach t test-files [
		cmd: rejoin [{"} form system/options/boot {" "} form t {"}]
		call/wait cmd
	]
	results/text: collect-log-text
	attempt [show results]
]

win: layout [
	title "Tree View Tests"
	button "Run All Tests" [run-all]
	results: area 760x460
]
results/text: collect-log-text
view win
