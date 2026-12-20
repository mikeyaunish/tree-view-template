; Headless checks for set-filter/scroll-to. Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

long-help-line: "Delete removes selected nodes, or the focused node if none are selected."
help-size: prompt-message-size long-help-line
check 'prompt-width-fits-long-line help-size/x >= (((length? long-help-line) * 6) + 20)
multiline-help-size: prompt-message-size rejoin ["Short line^/" long-help-line]
check 'prompt-preserves-line-layout all [
	multiline-help-size/y = 36
	multiline-help-size/x = help-size/x
]

nodes: tv-from-block [
	"Root" [
		"target branch" ["unmatched"]
		"Folder" ["target-leaf" "target-two"]
	]
]
win: layout [t: tree-view 300x240 data nodes]
t/size/y: 65
root: t/data/1
branch: root/children/1
leaf: root/children/2/children/1
last-leaf: root/children/2/children/2

t/actors/set-filter/scroll-to t "target"
check 'filter-ancestors-unique 5 = length? t/filter-ancestor
ids: t/actors/visible-ids t
leaf-index: index? find ids leaf/id
expected-scroll: max 0 (((leaf-index - 1) * t/row-height + t/row-height) - (t/size/y - t/hbar-size))
check 'string-scrolls-to-first-matching-leaf all [
	find t/filter-direct branch/id
	find t/filter-direct leaf/id
	t/filter-direct/2 = leaf/id
	t/scroll-y = expected-scroll
]

old-scroll: t/scroll-y
t/actors/set-filter/scroll-to t "no-match"
check 'no-match-keeps-scroll all [empty? t/filter-direct  t/scroll-y = old-scroll]

t/actors/set-filter/scroll-to t func [node] [find node/text "target-two"]
ids: t/actors/visible-ids t
last-index: index? find ids last-leaf/id
expected-scroll: max 0 (((last-index - 1) * t/row-height + t/row-height) - (t/size/y - t/hbar-size))
check 'predicate-scrolls-to-matching-leaf all [
	1 = length? t/filter-direct
	t/filter-direct/1 = last-leaf/id
	t/scroll-y = expected-scroll
]

saved-prompt: :prompt
prompt-result: "target"
prompt-prefill: none
prompt: func [message /text /prefill prefill-text /win-title title-text] [
	prompt-prefill: prefill-text
	prompt-result
]
t/actors/request-filter t
check 'request-filter-applies-string all [prompt-prefill = ""  t/ui/filter = "target"  t/scroll-y > 0]
prompt-result: none
t/actors/request-filter t
check 'request-filter-cancel-keeps-filter all [prompt-prefill = "target"  t/ui/filter = "target"]

t/ui/focused: none
f3-event: make object! [key: 'f3 flags: copy []]
t/actors/on-key-down t f3-event
branch-index: index? find (t/actors/visible-ids t) branch/id
branch-scroll: (branch-index - 1) * t/row-height
check 'f3-finds-first all [t/ui/focused = branch/id  t/scroll-y = branch-scroll]
t/actors/on-key-down t f3-event
check 'f3-finds-next all [t/ui/focused = leaf/id  t/scroll-y > 0]
t/actors/on-key-down t f3-event
check 'f3-finds-last all [t/ui/focused = last-leaf/id  t/scroll-y > 0]
t/actors/on-key-down t f3-event
check 'f3-wraps all [t/ui/focused = branch/id  t/scroll-y = branch-scroll]

prompt-result: "target-two"
alt-f3-event: make object! [key: 'f3 flags: [alt]]
t/actors/on-key-down t alt-f3-event
check 'alt-f3-requests-filter all [prompt-prefill = "target"  t/ui/filter = "target-two"]
shift-f3-event: make object! [key: 'f3 flags: [shift]]
t/actors/on-key-down t shift-f3-event
check 'shift-f3-clears-filter none? t/ui/filter
prompt: :saved-prompt

unview/all
either empty? fails [
	write %filter-test-result.log "FILTER TESTS: all pass"
][
	write %filter-test-result.log rejoin ["FILTER TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
