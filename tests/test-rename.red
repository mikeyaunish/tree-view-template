; Headless checks for in-place renaming (leaves + branches). Run with red-view.
Red [Needs: 'View]

do %../tree-view-template.red

fails: make block! 0
check: func [label cond] [unless cond [append fails label]]

nodes: tv-from-block [
    "Project" [ "Source" [ "main.red" "utils.red" ] "Docs" [ "readme.md" ] ]
    "README.md"
]
win: layout [t: tree-view 300x360 data nodes]

last-evt: none
t/actors/on-rename-commit: func [f e] [last-evt: reduce ['commit f/evt]]
t/actors/on-rename-cancel: func [f e] [last-evt: reduce ['cancel f/evt]]

; --- branch rename ---
branch: t/data/1
branch-id: branch/id
t/actors/start-rename t branch-id
check 'branch-editor-opened all [t/renaming-id = branch-id  object? t/rename-editor  (t/rename-editor/text = branch/text)]
editor-box: t/actors/rename-editor-box t branch
check 'branch-editor-parent same? t/rename-editor/parent t/parent
check 'branch-editor-offset t/rename-editor/offset = (t/offset + editor-box/1)
check 'branch-editor-topmost pick t/parent/pane (length? t/parent/pane) = t/rename-editor
check 'branch-editor-height t/rename-editor/size/y = t/row-height
check 'branch-editor-font all [
    t/rename-editor/font/name = t/font/name
    t/rename-editor/font/size = t/font/size
]
t/rename-editor/text: "MyProject"
t/rename-editor/actors/on-enter t/rename-editor none
check 'branch-renamed t/data/1/text = "MyProject"
check 'branch-editor-closed all [none? t/renaming-id  none? t/rename-editor]
check 'commit-event all [last-evt/1 = 'commit  last-evt/2/1 = t/data/1  last-evt/2/2 = "Project"  last-evt/2/3 = "MyProject"]

; --- nested leaf rename ---
leaf-id: t/data/1/children/1/children/1/id
t/actors/start-rename t leaf-id
check 'leaf-editor-opened t/renaming-id = leaf-id
t/rename-editor/text: "utils.red"
t/actors/commit-rename t
leaf: t/actors/node-by-id t leaf-id
check 'duplicate-rejected all [leaf/text = "main.red"  t/renaming-id = leaf-id  object? t/rename-editor]
t/rename-editor/text: "app.red"
t/actors/commit-rename t
leaf: t/actors/node-by-id t leaf-id
check 'leaf-renamed leaf/text = "app.red"

; --- cancel reverts ---
t/actors/start-rename t leaf-id
t/rename-editor/text: "SHOULD-NOT-STICK"
t/rename-editor/actors/on-escape t/rename-editor none
leaf: t/actors/node-by-id t leaf-id
check 'cancel-reverts leaf/text = "app.red"
check 'cancel-event all [last-evt/1 = 'cancel  last-evt/2/1 = leaf]

; --- empty label reverts to cancel ---
t/actors/start-rename t leaf-id
t/rename-editor/text: "   "
t/actors/commit-rename t
leaf: t/actors/node-by-id t leaf-id
check 'empty-reverts leaf/text = "app.red"

; --- trim on commit ---
t/actors/start-rename t leaf-id
t/rename-editor/text: "  spaced.red  "
t/actors/commit-rename t
leaf: t/actors/node-by-id t leaf-id
check 'trim leaf/text = "spaced.red"

unview/all
either empty? fails [
    write %rename-test-result.log "RENAME TESTS: all pass"
][
    write %rename-test-result.log rejoin ["RENAME TESTS FAILED: " mold fails]
]
quit/return either empty? fails [0] [1]
