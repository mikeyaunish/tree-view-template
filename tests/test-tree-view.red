Red [Needs: 'View]
do %../tree-view-template.red

nodes: tv-from-block [
    "Project" [
        "Source" [ "main.red" "utils.red" ]
        "Docs"   [ "readme.md" ]
    ]
    "README.md"
]

view layout [
    t: tree-view 300x360 data nodes [
        if face/selected [print ["selected:" face/selected/text]]
    ]
]
