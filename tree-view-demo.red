Red [
	Title: "tree-view-demo.red"
	Needs: View
	Comment: "Generated with Direct Code"
]

do setup: [
	do %tree-view-template.red

	; "All Icons": every PNG in %icons/, each row drawn with its own image.
	all-icon-data: copy []
	foreach f sort read %icons/ [
		if find f ".png" [
			w: to-word replace form f ".png" ""
			put tv-icons w load rejoin [%icons/ f]
			append all-icon-data reduce [form w w]
		]
	]
]



;Direct Code VID Code source marker - DO NOT MODIFY THIS LINE OR THE NEXT LINE!
tree-view-demo-layout: [
    title "Tree View Demo"
	tab-panel1: tab-panel 420x300
		[
		"File Folder" [	t2: tree-view 400x255 data %scratch-folder/ ]        
        "Animals" [
            tree-view 400x255 data %animal-tree.red
                with [ guide-lines?: yes  ]
        ]
        "Lock/Visibility" [ 
            t10: tree-view 400x255 data %animal-tree.red 
                with [ 
                    expand-on-load?: yes 
                    checkmark?: yes 
                    guide-lines?: yes 
                    eye-toggle?: yes
                    lock-toggle?: yes
                    branch-plus-minus?: yes
                ]
        ]
        "Badges" [
                t8: tree-view 400x255 
                data [ ;-- meta-roots
                    "Assets" + ["<u>Debit</u>" "<u>Credit</u>"] [
                        "Cash" + ["$100.00" "$250.00"]
                        "Bank" + ["$900.00" "$40.00"]
                        "Cheques" + ["$1900.00" "$8,940.00"]
                    ]
                ]
            ]
            "Checkmarks" [ 
                t7: tree-view 400x255 data %building-materials-block.red 
                    with [ checkmark?: yes guide-lines?: yes branch-plus-minus?: yes ] 
            ]            
			"Red Block" 
				[
					t1: tree-view 400x255 data [
                        "Vegetable" + "(4)"
                        ["carrot" "potato" "beans" "tomato"]
                        "Fruit" + "(5)"
                        ["apple" "pear" "banana" "kiwi" "cherry"]
                    ]
				]

			"Data from file" [ t3: tree-view 400x255 data %building-materials-block.red ]
			"All Icons" [ t6: tree-view 400x255 data all-icon-data ]
		]
	return 
	button "Console" [system/console/run/no-banner]
]

;Direct Code Show Window source marker - DO NOT MODIFY THIS LINE OR THE NEXT LINE!
do show-window: [
	view/options tree-view-demo-layout [ offset: 1300x10 ]
]
