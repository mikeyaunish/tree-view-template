Red [Needs: 'View]
do %../tree-view-template.red

nodes: tv-from-block [
    "project-root" [
        "docs" [ "architecture.md" "getting-started.md" ]
        "src" [
            "components" [ "Button.tsx" "Modal.tsx" "TreeView" [ "TreeNode.tsx" "TreeView.tsx" "styles.css" ] ]
            "hooks" [ "useTreeState.ts" ]
            "index.ts"
        ]
        ".gitignore"
        "package.json"
        "README.md"
    ]
]

win: layout [
    t: tree-view 420x420 data nodes with [guide-lines?: yes]
]

expand: func [nodes] [foreach n nodes [put t/ui/expanded n/id yes  expand n/children]]
expand t/data
t/actors/refresh t

assert: func [label ok] [
    either ok [
        print rejoin ["ok - " label]
    ] [
        print rejoin ["FAIL - " label]
        quit/return 1
    ]
]

assert "guide-lines? facet" t/guide-lines? = yes
assert "visible rows" (length? t/visible-rows) = 18
assert "docs is not last" (not t/actors/row-last? t 2)
assert "src is not last" (not t/actors/row-last? t 5)
assert "README.md is last" (t/actors/row-last? t 18)
assert "TreeView is last" (t/actors/row-last? t 9)
assert "styles.css is last" (t/actors/row-last? t 12)
assert "caret icons loaded" (all [image? select tv-icons 'caret-right  image? select tv-icons 'caret-down])
assert "no text carets" (none? find t/draw to-string to-char 9662)
assert "draw has guide lines" (not none? find t/draw 'line)
print "PASS"
quit
