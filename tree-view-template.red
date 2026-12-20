Red [
	title:   "tree-view-template"
	author:  @mikeyaunish
	file:    %tree-view-template.red
	version: 0.1.0
	date:    24-11-2026
	Needs:   'View
	Notes: {
		A reusable Red/View tree widget, registered as the VID style `tree-view`.
		Do this file, then use `tree-view <size> data <nodes> [action-block]`.

			`data` is the standard VID facet and accepts any of:
				- a block! of nodes (maps from `tv-node`/`tv-from-block`)
				- a block! of `label [children...]` pairs (auto-converted; a
				  trailing literal word sets the icon, and `+ value` sets a
				  badge, e.g. "main.red" + "1.2 KB" 'folder-closed;
				  `+ [v1 v2]` gives one right-aligned column per item)
				- a single node map!
				- a file! loaded with `load` (then the above), or a folder path
				  displayed as a lazy filesystem tree
				- none (empty tree)
		`selected` facet holds the selected node (map!) or none.
		With `checkmark?: yes` (an option, settable via `with`) every row shows a
		checkbox; click one to tick it. `actors/get-checked` returns a block of
		`[id text type]` for every ticked node, `type` being 'branch or 'leaf.
		The context menu's Checkbox submenu is left out when the option is off.
		The trailing action block runs on change (default actor `on-change`),
		with `face` bound to the tree and `face/selected` set to the node:

		Data model: a node is a map! with fields
			id        auto-assigned integer (UI state is keyed by id)
			text      string!
			icon      none or image!
			meta      none, string!, or block! (badges drawn in right-aligned
			          columns; a block gives one column per item; `<u>...</u>`
			          in a label or badge underlines it, meant for headings;
			          an unclosed `<u>` underlines the rest of the string)
			children  block! of nodes
			data      any-type payload (e.g. a file path)
			lazy?     hint that children come later
			fs?       children come from the filesystem (lazy-loaded on expand)
			fs-path   file!/url! the node represents on disk, or none
			expanded? initial expand hint (runtime state lives in face/ui; used
			          as fallback when an id is absent from that map)
			visible?  yes/no; the row's own eye state. A hidden row is dimmed
			          and shows eye-off. Hiding a branch suppresses descendants
			          visually without changing their own visible? flags.
			locked?   yes/no; explicit lock shows the red locked icon (#FF0000)
			          and locks descendants (selection, checkbox changes, and
			          activation blocked). Inherited-only lock shows the gray
			          unlocked icon (#2D2D2D) with a small red up-arrow; explicit
			          plus inherited shows the red locked icon with the arrow.

		UI state is decoupled from the model in face/ui:
			expanded  map! id -> logic!
			selected  block! of ids
			checked   block! of ids   (checkbox ticks, when checkmark? is on)
			focused   id or none   (roving focus, separate from selection)
			filter    string! or none

		Model constructors (global; usable before a face exists):
			tv-node, tv-fs-node, tv-from-block, tv-to-block, tv-has-kids?

		Style internals live in the template's `actors:` block. Call them as
		`face/actors/<word> face ...`. Actions:
			focus-node/first/last/next/prev/parent, type-ahead
			expand/collapse/toggle-expand, expand-path, expand-all/collapse-all
			tv-select(/additive /range), deselect, toggle-select,
			select-all, set-selected-ids, clear-selection
			toggle-check, check-all/uncheck-all, check-branch/uncheck-branch
			activate, add-node, add-leaf-only, add-branch-only, remove-node, remove-selected-nodes, move-node,
			start-rename, rename-node, cancel-rename, commit-rename
			set-filter(/scroll-to) (string!|function!|none!), scroll-to-node
			get-selected (/details)   ; none, string! (one) or block! (many)
			get-checked              ; block of [id text item-type] for checked nodes

		Events (override e.g. `face/actors/on-expand: func [face event][...]`;
		the payload is in `face/evt`):
			on-focus-change  [node prev-node]
			on-select-change [nodes meta]      meta: single|additive|range|select-all|deselect|set|clear
			on-check-change  [node checked?]   checked?: logic!
			on-expand / on-collapse / on-toggle [node] / [node expanded]
			on-activate      [node trigger]     trigger: enter|dbl-click
			on-node-add / on-node-remove / on-node-move  [node parent-id ...]
			on-rename-start / on-rename-commit / on-rename-cancel  [node old new]
			on-filter-change [query matching-ids]

		Options: multi-select? (yes), selection-follows-focus? (no),
		guide-lines? (no: ├──/└── branch connectors
		with │ continuation lines; expansion carets stay clickable),
		checkmark? (no: checkboxes beside every row),
		eye-toggle? (no: visibility toggle beside every row),
		lock-toggle? (no: lock toggle beside every row),
		branch-plus-minus? (no: boxed +/- symbol instead of the expansion caret),
		expand-on-load? (no: expand loaded branches at startup),
		density ('comfortable|'compact).

		Capability options (all settable in a `with` block, all default yes
		except checkmark?): editable? is a master switch for add/rename/remove/
		move/convert; addable?, renamable?, removable?, movable?, convertible?,
		filterable?, expand-all?, context-menu?, activatable?, multi-select?.
		A disabled capability is left out of the context menu and its actor
		and keyboard shortcut do nothing. confirm-delete? (yes) asks before
		deleting a filesystem-backed node from disk.

		The menu's Save item writes a text tree as a Red data block in the
		`label [children]` format; it is left out for filesystem trees. The
		Refresh File List (F5) item appears only for filesystem trees and re-reads
		loaded folders from disk.

		Filesystem trees are live: add/rename/move/remove act on the disk
		entries behind `fs?`/`fs-path` nodes. Removing a folder recursively
		deletes its entries. A failed operation keeps the failed node/path in
		the model, though a recursive delete is not transactional on disk.

		Interactions: click the expand control to expand/collapse, click a label to select,
		drag a leaf or branch onto a branch label to insert it as the first child,
		onto a branch caret to place it after that branch, onto a leaf to reorder, or
		below the rows to move it to the root, double-click activates, hover highlight,
		Ctrl/Shift multi-select, mouse
		wheel scrolling (Shift+wheel for horizontal), drag the scrollbar thumbs,
		and keyboard nav (Up/Down/Left/Right/Home/End/PageUp/PageDown/Insert/
		Enter/Space/Escape/+/- + type-ahead) once the face has focus. With
		`checkmark?` on, Space ticks the focused row instead of selecting it.
		Rows show eye and lock action icons; clicking them toggles visible? or
		locked? without changing focus or selection. Locked and hidden rows are
		dimmed, lock is inherited by descendants, and a hidden branch dims its
		descendants without changing their own eye state.

		Scrollbars are Draw-based (vertical + horizontal), floating with a gap,
		with a visible track and a rounded, centered thumb. Tunable via
		`track-size`, `thumb-size`, `thumb-radius`, `scroll-gap`, and the
		`scroll-track`/`scroll-thumb`/`scroll-thumb-active` colors.

		In-place renaming: `start-rename` (F2, or the context menu) opens a native
		`field` editor over the node label, for leaves and branches alike.
		Enter commits (`rename-node` -> on-rename-commit), Escape cancels
		(-> on-rename-cancel); clicking away commits. The label is trimmed on
		commit; an empty result reverts (-> on-rename-cancel).

		Deferred (not implemented): async lazy loading, ARIA roles.
	}
]

; ============================================================================
; Model helpers (global: usable before any face exists)
; ============================================================================
#include %tree-view-icons.red 

count-newlines: func [
    value
][
    length? split value #"^/"
]

prompt-message-size: func [formatted-msg [string!] /local line-width line] [
	line-width: 0
	; shortcut: 6px per character; use font metrics if prompt fonts change.
	foreach line split formatted-msg #"^/" [
		line-width: max line-width ((length? line) * 6)
	]
	as-pair (max 350 (line-width + 20)) ((count-newlines formatted-msg) * 18)
]

std-dialog-actors: object [
	res: none
	on-key: func [face event] [
		;print [mold event/key mold event/flags]
		;!! If control is down, keys are always uppercase chars, including
		;	the caret, so we don't really need to check for 'control in
		;	event/flags if that is by design. Nice for char-key mapping.
		switch event/key [
			#"^M" [res: true  unview]	; enter
			#"^[" [res: none  unview]	; escape
			#"^O" #"^Y"  [if find event/flags 'control [res: true  unview]]
			#"^C" [if find event/flags 'control [res: none  unview]]
			#"^N" [if find event/flags 'control [res: false unview]]
		]
	]
]

prompt: func [
    {Display a dialog with a short message, and OK/Cancel buttons}
    msg "Message to display"
    /text "Include a text box for a simple, typed response"
    /prefill prefill-text "Text entry field prefilled value"
    /no-wait "Return immediately after window has displayed"
    /win-title title-text "The title that displays on the requester window" /local formatted-msg msg-size f-fld res res-blk1 res-blk2 opts
][
    formatted-msg: copy msg
    msg-size: prompt-message-size formatted-msg
    if not prefill [prefill-text: copy ""]
    if not win-title [title-text: copy "User Input Required"]
    std-dialog-actors/res: none
    opts: either no-wait [
        compose [
            flags: [no-min no-max]
            actors: (std-dialog-actors)
        ]
    ] [
        compose [
            flags: [modal no-min no-max]
            actors: (std-dialog-actors)
        ]
    ]
    res-blk1: either no-wait [[]][ [res: true ] ]
    res-blk2: either no-wait [[]][ [res: none ] ]
    view/options/:no-wait compose/deep [
        title (title-text)
        across
        base (msg-size) 240.240.240 top left font-size 10 (form formatted-msg)
        return
        (
            either text [
                compose [
                    f-fld: field (prefill-text) 350 [
                        res: true
                        unview
                    ]
                    return
                ]
            ]
            []
        )
        pad 200x0
        button "  OK  " [(res-blk1)  unview]
        button "Cancel" [(res-blk2) unview]
        (either text [[do [set-focus f-fld]]] [])
    ] opts
    either any [std-dialog-actors/res res] [
        either text [f-fld/text] [true]
    ] [none]
]

tv-next-id: 0

tv-node: func [
	"Create a tree node (map!)."
	text [string!]
	/children ch [block!]
	/data d
	/lazy
	/fs fpath [file! url!]
	/icon ic
	/meta m
	/local n
] [
	tv-next-id: tv-next-id + 1
	n: make map! 16
	put n 'id          tv-next-id
	put n 'text        text
	put n 'icon        either icon [ic] [none]
	put n 'meta        either meta [m]  [none]
	put n 'children    either children [ch] [make block! 0]
	put n 'data        either data [d] [none]
	put n 'lazy?       either lazy [yes] [no]
	put n 'fs?         either fs [yes] [no]
	put n 'fs-path     either fs [fpath] [none]
	put n 'expanded?   no
	put n 'visible?    yes
	put n 'locked?     no
	put n 'loaded?     no
	put n 'loading?    no
	put n 'error?      none
	if fs [n/data: fpath]
	n
]

tv-fs-node: func [
	"Make a lazy filesystem node for a path."
	path [file! url!]
] [
	tv-node/children/lazy/fs form path (make block! 0) path
]

tv-from-block: func [
	"Build nodes from `label` / `label [children...]` pairs, with optional `+ badge` and icon word."
	blk [block!]
	/local out i item icon kids meta v find-icon
] [
	out: make block! length? blk
	i: 1
	while [i <= length? blk] [
		item: pick blk i
		i: i + 1
		icon: none
		meta: none
		if i <= length? blk [
			v: pick blk i
			if v = first [+] [
				either i < length? blk [
					v: pick blk i + 1
					meta: either block? v [copy v] [form v]
					i: i + 2
				] [
					i: i + 1
				]
			]
		]
		if all [i <= length? blk  any-word? pick blk i] [
			find-icon: either value? 'tv-icons [select tv-icons pick blk i] [none]
			if find-icon [icon: find-icon]
			i: i + 1
		]
		either all [i <= length? blk  block? pick blk i] [
			kids: tv-from-block pick blk i
			i: i + 1
			if all [i <= length? blk  any-word? pick blk i] [
				find-icon: either value? 'tv-icons [select tv-icons pick blk i] [none]
				if find-icon [icon: find-icon]
				i: i + 1
			]
			append/only out tv-node/children/icon/meta form item kids icon meta
		] [
			append/only out tv-node/icon/meta form item icon meta
		]
	]
	out
]

tv-icon-key: func [
	"Return the tv-icons key for an image, or none."
	img
	/local k v
] [
	if all [img  value? 'tv-icons] [
		foreach [k v] tv-icons [
			if same? v img [return k]
		]
	]
	none
]

tv-to-block: func [
	"Serialize nodes to the `label [children...]` block format accepted by `tv-from-block`."
	nodes [block!]
	/local out k n
] [
	out: make block! length? nodes
	foreach n nodes [
		append out copy n/text
		case [
			block? n/meta [
				append out '+
				append/only out copy/deep n/meta
			]
			n/meta [
				append out '+
				append out copy n/meta
			]
		]
		if n/icon [
			k: tv-icon-key n/icon
			if k [append out k]
		]
		if not empty? n/children [append/only out tv-to-block n/children]
	]
	out
]

tv-fs-tree?: func [
	"True when any node comes from the filesystem."
	nodes [block!]
	/local n
] [
	foreach n nodes [
		if any [n/fs?  n/fs-path] [return yes]
		if tv-fs-tree? n/children [return yes]
	]
	no
]

tv-normalize-data: func [
	"Coerce a tree `data` value into a block! of nodes."
	data [block! file! map! none!]
	/local d folder
] [
		case [
		none? data [make block! 0]
		file? data [
			folder: dirize data
			either any [dir? data  all [exists? data  exists? folder]] [
				reduce [tv-fs-node folder]
			] [
				d: attempt [load data]
				either any [block? d  map? d] [tv-normalize-data d] [make block! 0]
			]
		]
		map? data [reduce [data]]
		block? data [
			either all [not empty? data  map? data/1] [data] [tv-from-block data]
		]
	]
]

tv-has-kids?: func [node] [
	any [not empty? node/children  node/lazy?  node/fs?]
]

; Split a string on <u>...</u> into [underlined? text] pairs. The tags are
; not part of any segment, so callers measure and draw only real text.
tv-markup: func [s /local out txt pos stop] [
	out: make block! 4
	txt: form s
	while [not empty? txt] [
		either pos: find txt "<u>" [
			if (index? pos) > (index? txt) [append/only out reduce [no copy/part txt pos]]
			txt: skip pos 3
			either stop: find txt "</u>" [
				append/only out reduce [yes copy/part txt stop]
				txt: skip stop 4
			] [
				append/only out reduce [yes copy txt]
				txt: copy ""
			]
		] [
			append/only out reduce [no copy txt]
			txt: copy ""
		]
	]
	out
]

tv-strip-markup: func [s /local out seg] [
	out: copy ""
	foreach seg tv-markup s [append out seg/2]
	out
]

; ============================================================================
; Style registration
;   - `actors:` lives INSIDE `template:`. Functions defined there become
;     methods of the face: call them as `face/actors/x face ...`.
;   - `init:` runs once per face and reaches them via `self/actors`.
;   - The model constructors above (tv-node, tv-from-block, ...) stay global:
;     tree data is built before any face exists.
; ============================================================================

system/view/VID/styles/tree-view: [
	default-actor: on-change
	template: [
		type: 'base
		size: 240x320
		color: white
		flags: [all-over focusable]

		; --- custom facets (declared so face/x is valid) ---
		selected: none
		evt: none
		nodes-by-id: none
		selection-follows-focus?: no
		ui: none
		visible-rows: none
		parent-of: none
		scroll-y: 0
		scroll-x: 0
		content-width: 0
		meta-x: 0
		meta-count: 0
		meta-cols: none
		vbar-size: 18
		hbar-size: 18
		track-size: 18
		thumb-size: 10
		thumb-radius: 1.5
		scroll-gap: 0
		scroll-end-gap: 4
		dragging: none
		drag-source-id: none
		drag-start: none
		drag-active?: no
		drag-pointer: none
		drop-indicator: none
		error-flash-id: none
		error-flash-step: 0
		error-flash-on?: no
		expand-queue: none
		expand-folders: 0
		expand-rows: 0
		expand-window: none
		expand-status: none
		hover-scroll: none
		drag-offset: 0
		hovered-id: none
		anchor-id: none
		renaming-id: none
		rename-editor: none
		rename-busy: no
		type-buffer: none
		filter-direct: none
		filter-ancestor: none
		pad: 3
		indent: 18
		caret-w: 16
		gap: 5
		check-w: 12
		icon-w: 16
		eye-toggle?: no
		lock-toggle?: no
		action-w: 16
		action-gap: 2
		meta-w: 70
		row-height: 22
		row-vpad: 4
		guide-lines?: no
		branch-plus-minus?: no
		expand-on-load?: no
		measure-pending?: no
		width-cache: none
		multi-select?: yes
		checkmark?: no
		editable?: yes
		addable?: yes
		renamable?: yes
		removable?: yes
		movable?: yes
		convertible?: yes
		filterable?: yes
		expand-all?: yes
		context-menu?: yes
		activatable?: yes
		confirm-delete?: yes
		perm: none
		density: 'comfortable
		font: make font! [size: 9]
		colors: none
		draw: [pen black]
        menu: [
            "Search                    Alt+F3"  request-filter
            "Find Next                    F3"  find-next
            "Clear Search             Shift+F3" clear-filter
            ---
            "Add Branch"                    add-branch-only
            "Add Leaf"                      add-leaf-only
            "Convert Leaf to Branch"             convert-leaf-to-branch
            ---
            "Expand Branch"                  expand-branch
            "Collapse Branch"                collapse-branch            
            ---
            "Expand All                      +"  expand-all
            "Collapse All                    -"  collapse-all
            ---            
            "Select All                Ctrl+A"  select-all 
            "Deselect All                  Esc"  deselect-all
            ---
            "Checkbox" [
                "Check All"                check-all
                "Clear All"                uncheck-all
                "Check All in Branch"      check-branch
                "Clear All in Branch"      uncheck-branch
            ]
            ---
            "Rename                         F2"  rename 
            "Remove                        Del"  remove-leaf
            ---
            "Guide Lines" [
                "show"  guide-lines-show
                "hide"  guide-lines-hide
            ]
            "Save"                          save
            "Refresh File List              F5" refresh-file-list
            ---
            "Help Documentation   F1"  show-help 
        ]
        
        
        
		; --- style internals (methods of face/actors) ---
        
		actors: [
            on-menu: function [face [object!] event [event! none!]][do-menu face event]
            do-menu: function [face [object!] event [event! none!]][
                unless face/context-menu? [exit]
                switch event/picked [
                    add-branch-only [face/actors/add-branch-only face]
                    add-leaf-only [face/actors/add-leaf-only face]
                    convert-leaf-to-branch [face/actors/convert-leaf-to-branch face face/ui/focused]
                    rename [ face/actors/start-rename face face/ui/focused ]
                    remove-leaf [face/actors/remove-selected-nodes face]
                    expand-all [face/actors/expand-all face]
                    collapse-all [face/actors/collapse-all face]
                    expand-branch [face/actors/expand face face/ui/focused]
                    collapse-branch [face/actors/collapse face face/ui/focused]
                    select-all [face/actors/select-all face]
                    deselect-all [face/actors/clear-selection face]                
                    check-all [face/actors/check-all face]
                    uncheck-all [face/actors/uncheck-all face]
                    check-branch [face/actors/check-branch face]
                    uncheck-branch [face/actors/uncheck-branch face]
                    show-help [face/actors/show-help face]
                    request-filter [face/actors/request-filter face]
                    find-next [face/actors/find-next face]
                    clear-filter [face/actors/set-filter face none]
                    guide-lines-show [face/actors/guide-lines-show face]
                    guide-lines-hide [face/actors/guide-lines-hide face]
                    save [face/actors/save-tree face]
                    refresh-file-list [face/actors/refresh-file-list face]
                ]
            ]        

            ; Red menus have no disabled state, so a disabled capability is
            ; implemented by leaving its menu items out entirely.
            permitted?: func [face what] [select face/perm what]

            build-perms: func [face] [
                face/perm: make map! 16
                put face/perm 'add        all [face/editable? face/addable?]
                put face/perm 'rename     all [face/editable? face/renamable?]
                put face/perm 'remove     all [face/editable? face/removable?]
                put face/perm 'move       all [face/editable? face/movable?]
                put face/perm 'convert    all [face/editable? face/convertible?]
                put face/perm 'filter     face/filterable?
                put face/perm 'expand-all face/expand-all?
                put face/perm 'activate   face/activatable?
                put face/perm 'check      face/checkmark?
                put face/perm 'save       not tv-fs-tree? face/data
                put face/perm 'refresh    tv-fs-tree? face/data
            ]

            menu-word-allowed?: func [face w] [
                case [
                    find [add-branch-only add-leaf-only] w [face/perm/add]
                    find [convert-leaf-to-branch] w      [face/perm/convert]
                    find [rename] w                      [face/perm/rename]
                    find [remove-leaf] w                 [face/perm/remove]
                    find [request-filter find-next clear-filter] w [face/perm/filter]
                    find [expand-all collapse-all] w     [face/perm/expand-all]
                    find [select-all] w                  [face/multi-select?]
                    find [check-all uncheck-all check-branch uncheck-branch] w [face/checkmark?]
                    find [save] w                        [face/perm/save]
                    find [refresh-file-list] w           [face/perm/refresh]
                    true [yes]
                ]
            ]

            build-menu: func [face blk /local out i label act] [
                out: make block! length? blk
                i: 1
                while [i <= length? blk] [
                    label: pick blk i
                    either label = first [---] [
                        if all [not empty? out  (last out) <> first [---]] [append out label]
                        i: i + 1
                    ] [
                        act: pick blk (i + 1)
                        either block? act [
                            if either label = "Checkbox" [face/checkmark?] [yes] [
                                append out label
                                append/only out build-menu face copy act
                            ]
                        ] [
                            if menu-word-allowed? face act [append out label  append out act]
                        ]
                        i: i + 2
                    ]
                ]
                if all [not empty? out  (last out) = first [---]] [remove back tail out]
                out
            ]

			ui-expanded?: func [face node /local v] [
				; the ui map overrides the model's initial expanded? hint
				v: select face/ui/expanded node/id
				either none? v [node/expanded?] [v]
			]

			node-locked?: func [face node /local path id n] [
				if node/locked? = yes [return yes]
				either select face/nodes-by-id node/id [
					inherited-locked? face node
				] [
					path: node-path face/data node/id copy []
					if path [
						foreach id path [
							n: node-by-id face id
							if all [n  n/locked? = yes] [return yes]
						]
					]
					no
				]
			]

			inherited-locked?: func [face node /local p] [
				p: select face/parent-of node/id
				while [p] [
					if p/locked? = yes [return yes]
					p: select face/parent-of p/id
				]
				no
			]

			toggle-visible: func [face id /local node] [
				node: node-by-id face id
				if none? node [exit]
				node/visible?: either node/visible? = no [yes] [no]
				refresh face
			]

			toggle-lock: func [face id /local node] [
				node: node-by-id face id
				if none? node [exit]
				node/locked?: either node/locked? = yes [no] [yes]
				refresh face
			]

			; --- recursive lookups (unqualified calls resolve in face/actors) ---

			node-in: func [nodes id /local n r] [
				foreach n nodes [
					if n/id = id [return n]
					if r: node-in n/children id [return r]
				]
				none
			]

			node-by-id: func [face id /local n] [
				either id [
					n: select face/nodes-by-id id
					either n [n] [node-in face/data id]
				] [none]
			]

			; Expand-all runs from on-time: a queue of [node depth] pairs is
			; loaded a slice at a time so the UI stays responsive.
			expand-limit: 10000
			expand-depth: 32

			sync-rate: func [face] [
				unless face/drag-active? [
					face/rate: either any [face/error-flash-id  block? face/expand-queue  face/measure-pending?] [8] [none]
				]
			]

			cancel-expand: func [face] [
				face/expand-queue: none
				expand-window-close face
				sync-rate face
			]

			expand-window-close: func [face] [
				if face/expand-window [attempt [unview face/expand-window]]
				face/expand-window: none
				face/expand-status: none
			]

			expand-window-show: func [face txt /local win] [
				unless face/expand-window [
					win: layout [
						title "Expand All"
						text 260x40 "Expanding…"
						button "Close" [face/parent/data/actors/cancel-expand face/parent/data]
					]
					win/data: face
					face/expand-window: win
					face/expand-status: win/pane/1
					view/no-wait win
				]
				face/expand-status/text: txt
				attempt [show face/expand-window]
			]

			expand-tick: func [face /local job n k depth ok t0 was unloaded? stop-note? over-budget? new-rows] [
				job: face/expand-queue
				if none? job [exit]
				if all [face/expand-window  not block? face/expand-window/state] [
					cancel-expand face
					exit
				]
				t0: now/time/precise
				while [all [not empty? job  face/expand-rows < expand-limit]] [
					n: job/1
					depth: job/2
					remove/part job 2
					if tv-has-kids? n [
						was: ui-expanded? face n
						unloaded?: all [n/fs?  not n/loaded?]
						ok: either unloaded? [
							load-children/quiet face n
						] [yes]
						if all [ok  depth < expand-depth] [
							new-rows: either any [not was  unloaded?] [length? n/children] [0]
							if (face/expand-rows + new-rows) > expand-limit [
								over-budget?: yes
								face/expand-rows: expand-limit
							]
							if not over-budget? [
								put face/ui/expanded n/id yes
								face/expand-folders: face/expand-folders + 1
								face/expand-rows: face/expand-rows + new-rows
								foreach k n/children [
									if tv-has-kids? k [append job reduce [k depth + 1]]
								]
							]
						]
					]
					if any [over-budget?  (now/time/precise - t0) > 0:00:00.04] [break]
				]
				either any [empty? job  face/expand-rows >= expand-limit] [
					face/expand-queue: none
					if any [not empty? job  over-budget?] [stop-note?: yes]
				] [face/rate: 8]
				refresh face
				either stop-note? [
					expand-window-show face rejoin ["Stopped at " length? face/visible-rows " rows — expand branches manually."]
				] [
					either block? face/expand-queue [
						expand-window-show face rejoin ["Expanding… " face/expand-folders " branches"]
					] [
						expand-window-close face
					]
				]
				sync-rate face
			]

			; --- flatten visible rows ---

			build-walk: func [face nodes depth parent path inherited-locked? inherited-hidden? /local node locked? hidden?] [
				foreach node nodes [
					locked?: either any [inherited-locked?  node/locked? = yes] [yes] [no]
					hidden?: node/visible? = no
					append/only face/visible-rows reduce [node depth hidden? locked? inherited-hidden?]
					put face/parent-of node/id parent
					put face/nodes-by-id node/id node
					if ui-expanded? face node [
						if not find path node/id [
							build-walk face node/children depth + 1 node append copy path node/id locked?
								either any [inherited-hidden? hidden?] [yes] [no]
						]
					]
				]
			]

			text-width: func [face txt /local s sz n key w] [
				s: tv-strip-markup txt
				key: rejoin [face/font/size "|" face/font/name "|" s]
				either w: select face/width-cache key [w] [
					n: length? s
					sz: attempt [size-text/with face s]
					; Some Red builds report one unit per character instead of pixels.
					w: either all [sz  sz/x > n] [
						to-integer (sz/x + 0.999999)
					] [
						to-integer (n * face/font/size * 0.6)
					]
					put face/width-cache key w
					w
				]
			]

			actions-width: func [face /local n] [
				n: 0
				if face/eye-toggle? [n: n + 1]
				if face/lock-toggle? [n: n + 1]
				either n = 0 [0] [n * face/action-w + ((n - 1) * face/action-gap)]
			]

			row-parts-x: func [face depth] [
				either face/checkmark? [
					face/pad + (depth * face/indent) + face/check-w + face/gap
				] [
					face/pad + (depth * face/indent)
				]
			]

			compute-content-width: func [face /local node depth x meta-label j m mw r right-side-pad] [
				face/content-width: 0
				face/meta-x: 0
				face/meta-count: 0
				face/meta-cols: make block! 0
				meta-label: 0
				foreach r face/visible-rows [
					node: r/1
					depth: r/2
					x: row-parts-x face depth
					x: x + face/caret-w + face/gap
					x: x + actions-width face
					if node-icon-for face node [x: x + face/icon-w + face/gap]
					x: x + (text-width face node/text) + face/pad
					either block? node/meta [
						if x > meta-label [meta-label: x]
						j: 0
						foreach m node/meta [
							j: j + 1
							if j > length? face/meta-cols [append face/meta-cols face/meta-w]
							mw: text-width face m
							if mw > pick face/meta-cols j [poke face/meta-cols j mw]
						]
						if j > face/meta-count [face/meta-count: j]
					] [
						if node/meta [
							x: x + (text-width face node/meta) + face/gap
							if x > face/content-width [face/content-width: x]
						]
					]
					if x > face/content-width [face/content-width: x]
				]
				; block badges start together after the widest block label and
				; each column widens to its longest value, so columns stay aligned
				if face/meta-count > 0 [
					face/meta-x: meta-label + face/gap
					x: face/meta-x
					foreach mw face/meta-cols [x: x + mw + face/gap]
					if x > face/content-width [face/content-width: x]
				]
				; slack so rendered width can never exceed measured (hide text under the vbar)
				right-side-pad: 15
				face/content-width: face/content-width + right-side-pad
			]

			build-visible: func [face] [
				face/visible-rows: make block! 32
				face/parent-of:    make map! 32
				face/nodes-by-id:  make map! 32
				if none? face/data [face/content-width: 0  exit]
				build-walk face face/data 0 none copy [] no no
				compute-content-width face
			]

			visible-ids: func [face /local out r] [
				out: make block! length? face/visible-rows
				foreach r face/visible-rows [append out r/1/id]
				out
			]

			node-icon-for: func [face node /local icon-name] [
				if node/icon [return node/icon]
				if all [node/fs?  value? 'tv-icons] [
					icon-name: either ui-expanded? face node ['folder-open] ['folder-closed]
					return select tv-icons icon-name
				]
				none
			]

			; --- rendering ---

			; Is this visible row the last child at its level?
			row-last?: func [face i /local depth j next-depth] [
				depth: pick pick face/visible-rows i 2
				j: i + 1
				while [j <= length? face/visible-rows] [
					next-depth: pick pick face/visible-rows j 2
					if next-depth <= depth [
						return next-depth < depth
					]
					j: j + 1
				]
				true
			]

			; Find the visible ancestor at `ancestor-depth` for row `i`.
			ancestor-row: func [face i ancestor-depth /local j d] [
				j: i - 1
				while [j >= 1] [
					d: pick pick face/visible-rows j 2
					if d <= ancestor-depth [
						if d = ancestor-depth [return j]
						return none
					]
					j: j - 1
				]
				none
			]

			; Classic ├──/└── connectors, with │ on continuing ancestors.
			; The expand control starts at the row content x.
			render-guides: func [face d depth i y /local x0 vx level last? ai line-y] [
				x0: (row-parts-x face depth) - face/scroll-x
				line-y: y + to-integer (face/row-height / 2)
				if depth > 0 [
					last?: row-last? face i
					repeat level depth [
						vx: either face/branch-plus-minus? [
							(row-parts-x face (level - 1)) + to-integer ((face/caret-w - 11) / 2) + 5 - face/scroll-x
						] [
							(row-parts-x face level) - to-integer (face/indent / 2) - face/scroll-x
						]
						either level < depth [
							ai: ancestor-row face i level
							if all [ai  not row-last? face ai] [
								append d compose [pen (face/colors/guide)
									line (as-pair vx y) (as-pair vx y + face/row-height)]
							]
						] [
							either last? [
								append d compose [pen (face/colors/guide)
									line (as-pair vx y) (as-pair vx line-y)]
							] [
								append d compose [pen (face/colors/guide)
									line (as-pair vx y) (as-pair vx y + face/row-height)]
							]
							append d compose [pen (face/colors/guide)
								line (as-pair vx line-y) (as-pair x0 + either face/branch-plus-minus? [to-integer ((face/caret-w - 11) / 2)] [0] line-y)]
						]
					]
				]
			]

			; Draw text with the parts wrapped in <u>...</u> underlined. The
			; text is drawn once and lines use prefix widths, so no gaps appear.
			; size-text returns an advance, which runs about half a character
			; past the ink, so a line ending the string is trimmed to the ink.
			draw-marked-text: func [face d x y line-y txt color /local parts part plain seen sx ex] [
				parts: tv-markup txt
				plain: copy ""
				foreach part parts [append plain part/2]
				append d compose [pen (color) fill-pen (color) text (as-pair x y) (plain)]
				seen: copy ""
				foreach part parts [
					either part/1 [
						sx: x + text-width face seen
						append seen part/2
						ex: x + text-width face seen
						if (length? seen) = (length? plain) [ex: ex - (to-integer (face/font/size / 2))]
						append d compose [pen (color) fill-pen (color)
							line (as-pair sx line-y) (as-pair ex line-y)]
					] [
						append seen part/2
					]
				]
			]

			draw-row: func [face d node depth y i hidden? locked? inherited-hidden? /local x bx by caret-x caret-icon expanded? action-x label-x txt icon cv mx mw tx cw j items m txt-color meta-color check-color icon-y check-size own-locked? inherited-lock?] [
				; row background fills (pen matches fill so there's no dark border)
				if face/ui/focused = node/id [
					append d compose [fill-pen (face/colors/focus-bg) pen (face/colors/focus-bg)
						box (as-pair 0 y) (as-pair face/size/x (y + face/row-height))]
				]
				if find face/ui/selected node/id [
					append d compose [fill-pen (face/colors/sel) pen (face/colors/sel)
						box (as-pair 0 y) (as-pair face/size/x (y + face/row-height))]
				]
				if face/hovered-id = node/id [
					append d compose [fill-pen (face/colors/hover) pen (face/colors/hover)
						box (as-pair 0 y) (as-pair face/size/x (y + face/row-height))]
				]
				if all [face/error-flash-id = node/id  face/error-flash-on?] [
					append d compose [fill-pen (face/colors/error) pen (face/colors/error)
						box (as-pair 0 y) (as-pair face/size/x (y + face/row-height))]
				]
				if find face/ui/selected node/id [
					; 1px black outline so multiple selections stand out
					append d compose [pen (0.0.0)
						fill-pen (either face/hovered-id = node/id [face/colors/hover] [face/colors/sel])
						box (as-pair 1 (y + 1)) (as-pair (face/size/x - 2) (y + face/row-height - 2))]
				]
				either face/guide-lines? [
					render-guides face d depth i y
				] []
				x: face/pad + (depth * face/indent) - face/scroll-x
				icon-y: y + max 0 (to-integer ((face/row-height - 16) / 2))
				txt-color: either any [hidden? inherited-hidden? locked?] [face/colors/disabled] [face/colors/text]
				meta-color: either any [hidden? inherited-hidden? locked?] [face/colors/disabled] [face/colors/meta]
				check-color: either any [hidden? inherited-hidden? locked?] [face/colors/disabled] [face/colors/text]
				if face/checkmark? [
					check-size: face/check-w
					cv: (face/row-height - check-size) / 2
					append d compose [pen (either any [hidden? inherited-hidden? locked?] [face/colors/disabled] [face/colors/meta]) fill-pen (face/color)
						box (as-pair x (y + cv)) (as-pair (x + check-size) (y + cv + check-size)) 2]
					if find face/ui/checked node/id [
						append d compose [pen (check-color) fill-pen (check-color) line-width 2
							line (as-pair (x + to-integer (check-size / 6)) (y + cv + to-integer (check-size / 2)))
								(as-pair (x + to-integer (check-size * 5 / 12)) (y + cv + to-integer (check-size * 3 / 4)))
							line (as-pair (x + to-integer (check-size * 5 / 12)) (y + cv + to-integer (check-size * 3 / 4)))
								(as-pair (x + to-integer (check-size * 3 / 4)) (y + cv + to-integer (check-size / 6)))]
						append d [line-width 1]
					]
					x: x + check-size + face/gap
				]
				if tv-has-kids? node [
					expanded?: ui-expanded? face node
					caret-x: x + either expanded? [1] [0]
					either face/branch-plus-minus? [
						bx: x + to-integer ((face/caret-w - 11) / 2)
						by: y + to-integer (face/row-height / 2) - 5
						append d compose [
							pen off fill-pen (white)
							box (as-pair bx by) (as-pair bx + 11 by + 11)
							fill-pen (meta-color)
							box (as-pair bx by) (as-pair bx + 11 by + 1)
							box (as-pair bx by + 10) (as-pair bx + 11 by + 11)
							box (as-pair bx by + 1) (as-pair bx + 1 by + 10)
							box (as-pair bx + 10 by + 1) (as-pair bx + 11 by + 10)
							fill-pen (txt-color)
							box (as-pair bx + 3 by + 5) (as-pair bx + 8 by + 6)
						]
						unless expanded? [
							append d compose [box (as-pair bx + 5 by + 3) (as-pair bx + 6 by + 8)]
						]
					] [
						caret-icon: select tv-icons either expanded? ['caret-down] ['caret-right]
						if caret-icon [
							append d compose [image (caret-icon) (as-pair caret-x icon-y)]
						]
					]
				]
				action-x: x + face/caret-w + face/gap
				if face/eye-toggle? [
					icon: select tv-icons either hidden? ['eye-off] ['eye]
					if icon [append d compose [image (icon) (as-pair action-x icon-y)]]
					action-x: action-x + face/action-w
					if face/lock-toggle? [action-x: action-x + face/action-gap]
				]
				if face/lock-toggle? [
					own-locked?: node/locked? = yes
					inherited-lock?: inherited-locked? face node
					icon: select tv-icons either own-locked? ['locked] ['unlocked]
					if icon [append d compose [image (icon) (as-pair action-x icon-y)]]
					if all [own-locked? inherited-lock?] [
						; explicit+inherited widens the lock body outward 1px on each side
						append d compose [
							anti-alias off pen off fill-pen (255.0.0)
							box (as-pair (action-x + 2) (icon-y + 7))
								(as-pair (action-x + 3) (icon-y + 15))
							box (as-pair (action-x + 13) (icon-y + 7))
								(as-pair (action-x + 14) (icon-y + 15))
							anti-alias on
						]
					]
					if inherited-lock? [
						; red up-arrow centered in the lock body, 1px gap to each border;
						; aliased fill-only boxes keep the pixels crisp
						append d compose [
							anti-alias off pen off
							fill-pen (255.107.107)
							box (as-pair (action-x + 7) (icon-y + 8))
								(as-pair (action-x + 9) (icon-y + 9))
							box (as-pair (action-x + 6) (icon-y + 9))
								(as-pair (action-x + 7) (icon-y + 10))
							box (as-pair (action-x + 9) (icon-y + 9))
								(as-pair (action-x + 10) (icon-y + 10))
							fill-pen (255.0.0)
							box (as-pair (action-x + 7) (icon-y + 9))
								(as-pair (action-x + 9) (icon-y + 10))
							box (as-pair (action-x + 5) (icon-y + 10))
								(as-pair (action-x + 11) (icon-y + 11))
							box (as-pair (action-x + 7) (icon-y + 11))
								(as-pair (action-x + 9) (icon-y + 14))
							anti-alias on
						]
					]
					action-x: action-x + face/action-w
				]
				label-x: action-x
				if icon: node-icon-for face node [
					append d compose [image (icon) (as-pair label-x icon-y)]
					label-x: label-x + face/icon-w + face/gap
				]
				txt: node/text
				draw-marked-text face d label-x (y + face/row-vpad) (y + face/row-height - 3) txt
					either all [face/ui/filter  find face/filter-direct node/id]
						[face/colors/filter] [txt-color]
				if any [block? node/meta  node/meta] [
					either block? node/meta [
						; one right-aligned column per item; columns share one x
						items: node/meta
						if not empty? items [
							mx: face/meta-x - face/scroll-x
							j: 0
							foreach m items [
								j: j + 1
								mw: text-width face m
								cw: any [pick face/meta-cols j  face/meta-w]
								tx: mx + (max 0 (cw - mw))
								draw-marked-text face d tx (y + face/row-vpad)
									(y + face/row-height - 3) m meta-color
								mx: mx + cw + face/gap
							]
						]
					] [
						; a single badge sits just after its label
						label-x: label-x + (text-width face node/text) + face/gap
						draw-marked-text face d label-x (y + face/row-vpad)
							(y + face/row-height - 3) node/meta meta-color
					]
				]
				if node/loading? [
					append d compose [pen (face/colors/meta) fill-pen (face/colors/meta)
						text (as-pair x + face/caret-w + face/gap y + face/row-vpad) ("…")]
				]
				if node/error? [
					append d compose [pen (face/colors/error) fill-pen (face/colors/error)
						text (as-pair x + face/caret-w + face/gap y + face/row-vpad) (rejoin ["! " node/error?])]
				]
			]

			render: func [face /local d i y vh row] [
				d: make block! 64
				append d compose [line-width 1 font (face/font)]
				vh: face/size/y - face/hbar-size
				i: 0
				foreach row face/visible-rows [
					i: i + 1
					y: ((i - 1) * face/row-height) - face/scroll-y
					if y + face/row-height < 0 [continue]
					if y > vh [break]
					draw-row face d row/1 row/2 y i row/3 row/4 row/5
				]
				if face/drop-indicator [
					append d compose [pen (face/colors/focus) line-width 2
						line (face/drop-indicator/1) (face/drop-indicator/2) line-width 1]
				]
				draw-scrollbars face d
				draw-drag-ghost face d
				; 1px border around the whole tree-view (four stroked edges)
				append d compose [pen (face/colors/border) line-width 1
					line (as-pair 0 0) (as-pair (face/size/x - 1) 0)
					line (as-pair (face/size/x - 1) 0) (as-pair (face/size/x - 1) (face/size/y - 1))
					line (as-pair (face/size/x - 1) (face/size/y - 1)) (as-pair 0 (face/size/y - 1))
					line (as-pair 0 (face/size/y - 1)) (as-pair 0 0)]
				face/draw: d
				attempt [show face]
			]

			; --- scrollbars (drawn in Draw, thumb-dragged with the mouse) ---

			vbar-geom: func [face /local V T M th ty travel] [
				V: face/size/y - face/hbar-size
				T: (length? face/visible-rows) * face/row-height
				if T <= V [return reduce [face/scroll-end-gap (max 1 (V - (2 * face/scroll-end-gap)))]]
				M: T - V
				th: max 16 (to-integer (V * V / T))
				travel: V - (2 * face/scroll-end-gap) - th
				if travel < 0 [travel: 0]
				ty: face/scroll-end-gap + (to-integer (face/scroll-y * travel / M))
				reduce [ty th]
			]

			hbar-geom: func [face /local V T M tw tx travel] [
				V: face/size/x - face/vbar-size
				T: face/content-width
				if T <= V [return reduce [face/scroll-end-gap (max 1 (V - (2 * face/scroll-end-gap)))]]
				M: T - V
				tw: max 16 (to-integer (V * V / T))
				travel: V - (2 * face/scroll-end-gap) - tw
				if travel < 0 [travel: 0]
				tx: face/scroll-end-gap + (to-integer (face/scroll-x * travel / M))
				reduce [tx tw]
			]

			scrollbar-x: func [face] [face/size/x - face/scroll-gap - face/track-size]
			scrollbar-y: func [face] [face/size/y - face/scroll-gap - face/track-size]

			draw-scrollbars: func [face d /local vh vw g tx tw ty th x0 y0 off c] [
				vh: face/size/y - face/hbar-size
				vw: face/size/x - face/vbar-size
				off: (face/track-size - face/thumb-size) / 2
				; vertical: floating track + centered rounded thumb
				x0: scrollbar-x face
				append d compose [fill-pen (face/colors/scroll-track) pen (face/colors/scroll-track)
					box (as-pair x0 0) (as-pair (x0 + face/track-size) vh)]
				g: vbar-geom face
				ty: g/1  th: g/2
				c: either any [face/dragging = 'vbar  face/hover-scroll = 'vbar] [face/colors/scroll-thumb-active] [face/colors/scroll-thumb]
				append d compose [fill-pen (c) pen (c)
					box (as-pair (x0 + off) ty) (as-pair (x0 + off + face/thumb-size) (ty + th)) (face/thumb-radius)]
				; horizontal: floating track + centered rounded thumb
				y0: scrollbar-y face
				append d compose [fill-pen (face/colors/scroll-track) pen (face/colors/scroll-track)
					box (as-pair 0 y0) (as-pair vw (y0 + face/track-size))]
				g: hbar-geom face
				tx: g/1  tw: g/2
				c: either any [face/dragging = 'hbar  face/hover-scroll = 'hbar] [face/colors/scroll-thumb-active] [face/colors/scroll-thumb]
				append d compose [fill-pen (c) pen (c)
					box (as-pair tx (y0 + off)) (as-pair (tx + tw) (y0 + off + face/thumb-size)) (face/thumb-radius)]
				; opaque bottom-right corner so text can't show through where the scrollbars meet
				append d compose [fill-pen (face/colors/scroll-track) pen (face/colors/scroll-track)
					box (as-pair vw vh) (as-pair face/size/x face/size/y)]
			]

			draw-drag-ghost: func [face d /local node x y w h] [
				if not face/drag-active? [exit]
				node: node-by-id face face/drag-source-id
				if none? node [exit]
				h: face/row-height
				w: min (face/size/x - 2) (max 60 ((text-width face node/text) + 12))
				x: max 1 (min (face/drag-pointer/x + 12) (face/size/x - w - 1))
				y: max 1 (min (face/drag-pointer/y + 12) (face/size/y - face/hbar-size - h - 1))
				append d compose [
					fill-pen (210.230.255.170) pen (60.110.180.220)
					box (as-pair x y) (as-pair (x + w) (y + h)) 3
				]
				draw-marked-text face d (x + 6) (y + face/row-vpad) (y + h - 3)
					node/text (0.0.0.220)
			]

			scroll-hover: func [face offset /local g tx tw ty th x0 y0 off] [
				off: (face/track-size - face/thumb-size) / 2
				x0: scrollbar-x face
				g: vbar-geom face
				ty: g/1  th: g/2
				if all [
					offset/x >= (x0 + off)
					offset/x <= (x0 + off + face/thumb-size)
					offset/y >= ty
					offset/y <= (ty + th)
				] [return 'vbar]
				y0: scrollbar-y face
				g: hbar-geom face
				tx: g/1  tw: g/2
				if all [
					offset/y >= (y0 + off)
					offset/y <= (y0 + off + face/thumb-size)
					offset/x >= tx
					offset/x <= (tx + tw)
				] [return 'hbar]
				none
			]

			vbar-down: func [face y /local g ty th] [
				g: vbar-geom face
				ty: g/1  th: g/2
				either all [y >= ty  y <= (ty + th)] [
					face/dragging: 'vbar
					face/drag-offset: y - ty
				] [
					face/scroll-y: face/scroll-y + (either y < ty [0 - (face/size/y - face/hbar-size)] [face/size/y - face/hbar-size])
					clamp-scroll face
					render face
				]
			]

			hbar-down: func [face x /local g tx tw] [
				g: hbar-geom face
				tx: g/1  tw: g/2
				either all [x >= tx  x <= (tx + tw)] [
					face/dragging: 'hbar
					face/drag-offset: x - tx
				] [
					face/scroll-x: face/scroll-x + (either x < tx [0 - (face/size/x - face/vbar-size)] [face/size/x - face/vbar-size])
					clamp-scroll face
					render face
				]
			]

			vbar-drag: func [face y /local V T M th travel] [
				V: face/size/y - face/hbar-size
				T: (length? face/visible-rows) * face/row-height
				if T <= V [exit]
				M: T - V
				th: max 16 (to-integer (V * V / T))
				travel: V - (2 * face/scroll-end-gap) - th
				if travel <= 0 [exit]
				face/scroll-y: to-integer ((y - face/drag-offset - face/scroll-end-gap) * M / travel)
				clamp-scroll face
				render face
			]

			hbar-drag: func [face x /local V T M tw travel] [
				V: face/size/x - face/vbar-size
				T: face/content-width
				if T <= V [exit]
				M: T - V
				tw: max 16 (to-integer (V * V / T))
				travel: V - (2 * face/scroll-end-gap) - tw
				if travel <= 0 [exit]
				face/scroll-x: to-integer ((x - face/drag-offset - face/scroll-end-gap) * M / travel)
				clamp-scroll face
				render face
			]

			clamp-scroll: func [face /local maxs maxx] [
				maxs: ((length? face/visible-rows) * face/row-height) - (face/size/y - face/hbar-size)
				if maxs < 0 [maxs: 0]
				if face/scroll-y > maxs [face/scroll-y: maxs]
				if face/scroll-y < 0 [face/scroll-y: 0]
				maxx: face/content-width - (face/size/x - face/vbar-size)
				if maxx < 0 [maxx: 0]
				if face/scroll-x > maxx [face/scroll-x: maxx]
				if face/scroll-x < 0 [face/scroll-x: 0]
			]

			ensure-visible: func [face idx /local top bot vh] [
				vh: face/size/y - face/hbar-size
				top: (idx - 1) * face/row-height
				bot: top + face/row-height
				if top < face/scroll-y [face/scroll-y: top]
				if bot > (face/scroll-y + vh) [face/scroll-y: bot - vh]
				clamp-scroll face
			]

			refresh: func [face] [
				build-visible face
				clamp-scroll face
				render face
			]

			redraw: func [face] [
				clamp-scroll face
				render face
			]

			; --- hit testing / interaction ---

			hit: func [face offset /local i row node depth x hidden? locked?] [
				if empty? face/visible-rows [return none]
				i: to-integer (offset/y + face/scroll-y) / face/row-height + 1
				if any [i < 1  i > length? face/visible-rows] [return none]
				row: pick face/visible-rows i
				node: row/1  depth: row/2  hidden?: row/3  locked?: row/4
				x: face/pad + (depth * face/indent) - face/scroll-x
				if all [face/checkmark?  offset/x >= x  offset/x <= (x + face/check-w)] [
					return reduce [node depth i 'check locked?]
				]
				x: (row-parts-x face depth) - face/scroll-x
				if all [tv-has-kids? node  offset/x >= x  offset/x <= (x + face/caret-w)] [
					return reduce [node depth i 'caret locked?]
				]
				x: x + face/caret-w + face/gap
				if face/eye-toggle? [
					if all [offset/x >= x  offset/x <= (x + face/action-w)] [
						return reduce [node depth i 'eye locked?]
					]
					x: x + face/action-w
					if face/lock-toggle? [x: x + face/action-gap]
				]
				if face/lock-toggle? [
					if all [offset/x >= x  offset/x <= (x + face/action-w)] [
						return reduce [node depth i 'lock locked?]
					]
					x: x + face/action-w
				]
				reduce [node depth i 'label locked?]
			]

			load-children: func [face node /quiet /local entries child p load-ok? e err] [
				load-ok?: yes
				node/loading?: yes
				unless quiet [render face]
				either error? err: try [entries: read node/data] [
					; Some Windows builds report an empty directory as a read error.
					either all [
						dir? node/data
						find (lowercase form err) "folder is empty"
					] [
						node/error?: none
						node/loaded?: yes
					] [
						fs-read-failed face node
						load-ok?: no
					]
				] [
					node/error?: none
					foreach e entries [
						p: to-file rejoin [node/data e]
						child: tv-node/children form e (make block! 0)
						child/data: p
						child/fs-path: p
						if attempt [dir? p] [
							child/lazy?: yes  child/fs?: yes
						]
						append node/children child
					]
					node/loaded?: yes
				]
				node/loading?: no
				unless quiet [refresh face]
				load-ok?
			]

			; --- events & helpers ---

			emit: func [face type payload /local act] [
				face/evt: payload
				act: select face/actors to-word rejoin ["on-" type]
				if function? :act [act face none]
			]

			selected-nodes: func [face /local out id] [
				out: make block! length? face/ui/selected
				foreach id face/ui/selected [append out node-by-id face id]
				out
			]

			node-path: func [nodes id path /local n r] [
				foreach n nodes [
					if n/id = id [return append copy path n/id]
					if r: node-path n/children id append copy path n/id [return r]
				]
				none
			]

			tv-set-focus: func [face id /local prev] [
				prev: face/ui/focused
				if prev = id [exit]
				face/ui/focused: id
				emit face 'focus-change reduce [node-by-id face id  node-by-id face prev]
			]

			; --- navigation actions ---

			focus-node: func [face id /local node path pid ids idx] [
				node: node-by-id face id
				if none? node [exit]
				path: node-path face/data id copy []
				if path [foreach pid path [put face/ui/expanded pid yes]]
				build-visible face
				ids: visible-ids face
				if idx: attempt [index? find ids id] [ensure-visible face idx]
				tv-set-focus face id
				if face/selection-follows-focus? [tv-select face node-by-id face id none]
				refresh face
			]

			focus-first: func [face] [
				if empty? face/visible-rows [exit]
				tv-set-focus face face/visible-rows/1/1/id
				if face/selection-follows-focus? [tv-select face face/visible-rows/1/1 none]
				redraw face
			]

			focus-last: func [face /local row] [
				if empty? face/visible-rows [exit]
				row: last face/visible-rows
				tv-set-focus face row/1/id
				if face/selection-follows-focus? [tv-select face row/1 none]
				redraw face
			]

			focus-next: func [face /local ids idx id] [
				if empty? face/visible-rows [exit]
				ids: visible-ids face
				idx: any [attempt [index? find ids any [face/ui/focused first ids]] 1]
				if idx < length? ids [
					idx: idx + 1
					id: pick ids idx
					tv-set-focus face id
					if face/selection-follows-focus? [tv-select face node-by-id face id none]
					ensure-visible face idx
					redraw face
				]
			]

			focus-prev: func [face /local ids idx id] [
				if empty? face/visible-rows [exit]
				ids: visible-ids face
				idx: any [attempt [index? find ids any [face/ui/focused first ids]] 1]
				if idx > 1 [
					idx: idx - 1
					id: pick ids idx
					tv-set-focus face id
					if face/selection-follows-focus? [tv-select face node-by-id face id none]
					ensure-visible face idx
					redraw face
				]
			]

			focus-parent: func [face id /local p] [
				if p: select face/parent-of id [
					tv-set-focus face p/id
					if face/selection-follows-focus? [tv-select face p none]
					redraw face
				]
			]

			type-ahead: func [face query /local buf i r] [
				buf: form query
				i: 1
				foreach r face/visible-rows [
					if find/match (form r/1/text) buf [
						tv-set-focus face r/1/id
						ensure-visible face i
						if face/selection-follows-focus? [tv-select face r/1 none]
						redraw face
						exit
					]
					i: i + 1
				]
			]

			; --- expansion actions ---

			settle-collapsed: func [face fallback-id /local changed? id keep new-focus prev-id] [
				changed?: no
				prev-id: face/ui/focused
				if all [prev-id  not select face/nodes-by-id prev-id] [
					new-focus: either all [fallback-id  select face/nodes-by-id fallback-id] [fallback-id] [none]
					tv-set-focus face new-focus
					changed?: yes
				]
				keep: make block! length? face/ui/selected
				foreach id face/ui/selected [
					if select face/nodes-by-id id [append keep id]
				]
				if (length? keep) <> (length? face/ui/selected) [
					face/ui/selected: keep
					face/selected: either empty? keep [none] [node-by-id face last keep]
					changed?: yes
					emit face 'select-change reduce [selected-nodes face  either empty? keep ['clear] ['set]]
					emit face 'change reduce [face/selected]
				]
				if changed? [redraw face]
			]

			toggle: func [face node /local was] [
				unless tv-has-kids? node [exit]
				was: ui-expanded? face node
				either was [
					put face/ui/expanded node/id no
				] [
					if all [node/fs?  not node/loaded?] [
						unless load-children face node [exit]
					]
					put face/ui/expanded node/id yes
				]
				refresh face
				emit face 'toggle reduce [node  not was]
				emit face either was ['collapse] ['expand] reduce [node]
			]

			expand: func [face id /local node] [
				node: node-by-id face id
				if any [none? node  not tv-has-kids? node  ui-expanded? face node] [exit]
				if all [node/fs?  not node/loaded?] [
					unless load-children face node [exit]
				]
				put face/ui/expanded node/id yes
				refresh face
				emit face 'expand reduce [node]
			]

			collapse: func [face id /local node] [
				node: node-by-id face id
				if any [none? node  not ui-expanded? face node] [exit]
				put face/ui/expanded node/id no
				refresh face
				settle-collapsed face node/id
				emit face 'collapse reduce [node]
			]

			toggle-expand: func [face id /local node] [
				node: node-by-id face id
				if node [toggle face node]
			]

			expand-path: func [face ids [block!] /local id] [
				foreach id ids [put face/ui/expanded id yes]
				refresh face
			]

			; --- selection actions ---

			tv-select: func [face node event /additive /range /local ids a b i lo hi ctrl shift meta id n row] [
				if node-locked? face node [exit]
				ctrl:  any [additive  attempt [event/ctrl?]]
				shift: any [range  attempt [event/shift?]]
				either all [face/multi-select?  ctrl] [
					meta: 'additive
					either find face/ui/selected node/id [
						remove find face/ui/selected node/id
					] [
						append face/ui/selected node/id
					]
					face/anchor-id: node/id
				] [
					either all [face/multi-select?  shift] [
						meta: 'range
						ids: visible-ids face
						a: any [attempt [index? find ids face/anchor-id] 1]
						b: any [attempt [index? find ids node/id] 1]
						lo: min a b
						hi: max a b
						clear face/ui/selected
						repeat i (hi - lo + 1) [
							row: pick face/visible-rows (lo + i - 1)
							id: row/1/id
							unless row/4 [append face/ui/selected id]
						]
					] [
						meta: 'single
						clear face/ui/selected
						append face/ui/selected node/id
						face/anchor-id: node/id
					]
				]
				tv-set-focus face node/id
				either find face/ui/selected node/id [
					face/selected: node
				] [
					if all [face/selected  face/selected/id = node/id] [
						face/selected: either empty? face/ui/selected [
							none
						] [
							node-by-id face last face/ui/selected
						]
					]
				]
				redraw face
				emit face 'select-change reduce [selected-nodes face  meta]
				emit face 'change reduce [node]
			]

			deselect: func [face id /local fnd] [
				if fnd: find face/ui/selected id [remove fnd]
				if all [face/selected  face/selected/id = id] [
					face/selected: either empty? face/ui/selected [
						none
					] [
						node-by-id face last face/ui/selected
					]
				]
				redraw face
				emit face 'select-change reduce [selected-nodes face  'deselect]
				emit face 'change reduce [face/selected]
			]

			toggle-select: func [face id /local node] [
				node: node-by-id face id
				if node [tv-select/additive face node none]
			]

			toggle-check: func [face id /local node pos] [
				unless face/checkmark? [exit]
				node: node-by-id face id
				if none? node [exit]
				if node-locked? face node [exit]
				either pos: find face/ui/checked id [remove pos] [append face/ui/checked id]
				redraw face
				emit face 'check-change reduce [node  not not find face/ui/checked id]
			]

			select-all: func [face /local r] [
				unless face/multi-select? [exit]
				clear face/ui/selected
				foreach r face/visible-rows [unless r/4 [append face/ui/selected r/1/id]]
				face/selected: either empty? face/ui/selected [none] [node-by-id face last face/ui/selected]
				redraw face
				emit face 'select-change reduce [selected-nodes face  'select-all]
				emit face 'change reduce [face/selected]
			]

			check-all: func [face /local node ids id n locked-checked old-checked changed now-checked was-checked item] [
				unless face/checkmark? [exit]
				ids: make block! 32
				locked-checked: make block! 8
				old-checked: copy face/ui/checked
				foreach id face/ui/checked [
					n: node-by-id face id
					if all [n  node-locked? face n] [append locked-checked id]
				]
				foreach node face/data [collect-subtree-ids node ids]
				clear face/ui/checked
				foreach id ids [
					n: node-by-id face id
					unless all [n  node-locked? face n] [append face/ui/checked id]
				]
				foreach id locked-checked [
					unless find face/ui/checked id [append face/ui/checked id]
				]
				changed: make block! 8
				foreach id ids [
					n: node-by-id face id
					if n [
						now-checked: not not find face/ui/checked id
						was-checked: not not find old-checked id
						if now-checked <> was-checked [
							append/only changed reduce [n now-checked]
						]
					]
				]
				redraw face
				foreach item changed [emit face 'check-change item]
			]

			uncheck-all: func [face /local id n pos changed item] [
				unless face/checkmark? [exit]
				changed: make block! 8
				foreach id copy face/ui/checked [
					n: node-by-id face id
					unless all [n  node-locked? face n] [
						if pos: find face/ui/checked id [
							remove pos
							if n [append/only changed reduce [n no]]
						]
					]
				]
				redraw face
				foreach item changed [emit face 'check-change item]
			]

			check-branch: func [face /local node ids id n changed item] [
				unless face/checkmark? [exit]
				node: node-by-id face face/ui/focused
				if none? node [exit]
				ids: make block! 16
				collect-subtree-ids node ids
				changed: make block! 8
				foreach id ids [
					n: node-by-id face id
					unless any [find face/ui/checked id  all [n node-locked? face n]] [
						unless none? n [
							append face/ui/checked id
							append/only changed reduce [n yes]
						]
					]
				]
				redraw face
				foreach item changed [emit face 'check-change item]
			]

			uncheck-branch: func [face /local node ids id pos n changed item] [
				unless face/checkmark? [exit]
				node: node-by-id face face/ui/focused
				if none? node [exit]
				ids: make block! 16
				collect-subtree-ids node ids
				changed: make block! 8
				foreach id ids [
					n: node-by-id face id
					unless all [n  node-locked? face n] [
						if pos: find face/ui/checked id [
							remove pos
							unless none? n [append/only changed reduce [n no]]
						]
					]
				]
				redraw face
				foreach item changed [emit face 'check-change item]
			]

			set-selected-ids: func [face ids [block!] /local n id] [
				clear face/ui/selected
				foreach id ids [
					n: node-by-id face id
					unless any [none? n  find face/ui/selected id  node-locked? face n] [
						append face/ui/selected id
					]
				]
				face/selected: either empty? face/ui/selected [
					none
				] [
					node-by-id face last face/ui/selected
				]
				redraw face
				emit face 'select-change reduce [selected-nodes face  'set]
				emit face 'change reduce [face/selected]
			]

			; --- activation / mutation / rename ---

			activate: func [face id trigger /local node] [
				unless permitted? face 'activate [exit]
				node: node-by-id face id
				if none? node [exit]
				if node-locked? face node [exit]
				emit face 'activate reduce [node trigger]
			]

			; --- real filesystem operations (nodes loaded from a folder) ---

			fs-path-of: func [node] [
				either all [node/fs-path  file? node/fs-path] [node/fs-path] [none]
			]

			fs-read-failed: func [face node] [
				node/error?: none
				node/loaded?: no
				node/lazy?: no
				node/fs?: no
				node/children: make block! 0
				if value? 'tv-icons [
					node/icon: select tv-icons 'folder-disabled
				]
				face/error-flash-id: node/id
				face/error-flash-step: 0
				face/error-flash-on?: yes
				face/rate: 8
			]

			; Re-read loaded folders on disk, reusing matching child nodes so
			; expansion and selection state survive the refresh.
			fs-sync-node: func [face node /local entries e p name child kids new-kids is-dir err k] [
				unless all [node/fs?  node/loaded?  any [file? node/data  file? node/fs-path]] [exit]
				either error? err: try [entries: read node/data] [
					either all [
						dir? node/data
						find (lowercase form err) "folder is empty"
					] [
						entries: make block! 0
					] [
						fs-read-failed face node
						exit
					]
				] [
					node/error?: none
				]
				kids: node/children
				new-kids: make block! length? entries
				foreach e entries [
					p: to-file rejoin [node/data e]
					name: lowercase form e
					child: none
					foreach k kids [
						if all [none? child  (lowercase form k/text) = name] [child: k]
					]
					is-dir: attempt [dir? p]
					either child [
						child/text: form e
						child/data: p
						child/fs-path: p
						either is-dir [
							child/lazy?: yes
							child/fs?: yes
							if all [value? 'tv-icons  same? child/icon select tv-icons 'folder-disabled] [
								child/icon: none
							]
						] [
							child/lazy?: no
							child/fs?: no
							child/loaded?: no
							child/loading?: no
							child/children: make block! 0
						]
						append/only new-kids child
					] [
						child: tv-node/children form e (make block! 0)
						child/data: p
						child/fs-path: p
						if is-dir [child/lazy?: yes  child/fs?: yes]
						append/only new-kids child
					]
				]
				node/children: new-kids
				node/loaded?: yes
				node/loading?: no
				foreach k new-kids [
					if all [k/fs?  k/loaded?] [fs-sync-node face k]
				]
			]

			fs-sync-all: func [face nodes /local n] [
				foreach n nodes [
					either n/fs? [
						if n/loaded? [fs-sync-node face n]
					] [
						fs-sync-all face n/children
					]
				]
			]

			refresh-file-list: func [face] [
				unless permitted? face 'refresh [exit]
				fs-sync-all face face/data
				refresh face
				settle-collapsed face none
			]

			; Red filesystem actions return false (not an error) on failure.
			fs-ok?: func [result] [
				either any [error? :result  none? :result] [no] [
					either logic? :result [true = :result] [yes]
				]
			]

			fs-undir: func [p [file!] /local s] [
				s: form p
				if all [not empty? s  #"/" = last s] [remove back tail s]
				to-file s
			]

			fs-parent-dir: func [p [file!]] [pick split-path fs-undir p 1]
			fs-base:       func [p [file!]] [form pick split-path fs-undir p 2]

			fs-safe-name: func [name /local out c] [
				out: copy ""
				foreach c form name [
					append out either find {/\:*?"<>|} c [#"_"] [c]
				]
				while [all [not empty? out  find " ." last out]] [remove back tail out]
				if any [empty? out  out = "."  out = ".."] [out: "New"]
				out
			]

			fs-unique-name: func [dir base /local name path n] [
				name: base
				path: to-file rejoin [dirize dir name]
				n: 1
				while [exists? path] [
					n: n + 1
					name: rejoin [base " " n]
					path: to-file rejoin [dirize dir name]
				]
				reduce [name path]
			]

			; rewrite a renamed/moved subtree's stored paths from old-str to new-str
			fs-rebase: func [node old-str new-str /local p child] [
				if all [node/fs-path  file? node/fs-path] [
					p: form node/fs-path
					if find/match p old-str [
						node/fs-path: to-file rejoin [new-str copy skip p length? old-str]
						if all [node/data  file? node/data] [node/data: node/fs-path]
					]
				]
				foreach child node/children [fs-rebase child old-str new-str]
			]

			create-fs-node: func [parent node /local dir name pair path] [
				dir: fs-path-of parent
				if none? dir [return none]
				pair: fs-unique-name dir fs-safe-name node/text
				name: pair/1
				path: pair/2
				either tv-has-kids? node [
					unless (not error? try [make-dir path]) [return none]
					path: dirize path
					node/fs?: yes
					node/lazy?: yes
					node/children: make block! 0
				] [
					unless (not error? try [write path ""]) [return none]
					node/fs?: no
					node/lazy?: no
				]
				node/text: name
				node/data: path
				node/fs-path: path
				node/loaded?: yes
				node/expanded?: no
				path
			]

			confirm-fs-delete: func [face roots /local n node id] [
				if not face/confirm-delete? [return yes]
				n: 0
				foreach id roots [
					node: node-by-id face id
					if all [node  fs-path-of node] [n: n + 1]
				]
				if n = 0 [return yes]
				true = prompt/win-title rejoin ["Permanently delete " n " filesystem item(s)?^/This cannot be undone."] "Delete Files"
			]

			delete-fs-tree: func [p [file!] /local dir e c entries err] [
				dir: dirize p
				either dir? dir [
					either fs-ok? try [delete dir] [
						yes
					] [
						either error? err: try [entries: read dir] [
							no
						] [
							foreach e entries [
								c: to-file rejoin [dir e]
								either dir? c [
									unless delete-fs-tree c [return no]
								] [
									unless fs-ok? try [delete c] [return no]
								]
							]
							fs-ok? try [delete dir]
						]
					]
				] [
					fs-ok? try [delete p]
				]
			]

			delete-fs-node: func [node /local p] [
				p: fs-path-of node
				if none? p [return yes]
				either node/fs? [
					fs-ok? try [delete-fs-tree p]
				] [
					fs-ok? try [delete p]
				]
			]

			add-node: func [face parent-id node /index idx [integer!] /local parent root] [
				unless permitted? face 'add [exit]
				if all [none? parent-id  tv-fs-tree? face/data] [
					if 1 <> length? face/data [exit]
					root: pick face/data 1
					unless root/fs? [exit]
					parent-id: root/id
				]
				parent: either parent-id [node-by-id face parent-id] [none]
				if all [parent-id  none? parent] [exit]
				if all [parent  parent/fs?  not parent/loaded?] [
					unless load-children face parent [exit]
				]
				if all [parent  parent/fs?] [
					unless create-fs-node parent node [exit]
				]
				either parent [
					either index [insert at parent/children idx node] [append/only parent/children node]
				] [
					either index [insert at face/data idx node] [append/only face/data node]
				]
				refresh face
				emit face 'node-add reduce [node parent-id]
			]

			remove-node-in: func [nodes id /local i n] [
				; find! can't match map! values in this Red build, so remove by id
				repeat i (length? nodes) [
					n: pick nodes i
					if n/id = id [remove at nodes i  return yes]
				]
				no
			]

			collect-subtree-ids: func [node ids /local child] [
				append ids node/id
				foreach child node/children [collect-subtree-ids child ids]
			]

			remove-nodes: func [face ids /local roots doomed removed new-selected old-selected id path parent-id parent node nested? i fnd] [
				unless permitted? face 'remove [exit]
				roots: make block! length? ids
				foreach id ids [
					path: node-path face/data id copy []
					if path [
						nested?: no
						if 1 < (length? path) [
							repeat i ((length? path) - 1) [
								if find ids pick path i [nested?: yes  break]
							]
						]
						unless nested? [append roots id]
					]
				]
				if empty? roots [exit]
				unless confirm-fs-delete face roots [exit]

				doomed: make block! 16
				removed: make block! length? roots
				foreach id roots [
					node: node-by-id face id
					if node [
						either delete-fs-node node [
							append/only removed node
							collect-subtree-ids node doomed
							path: node-path face/data id copy []
							either all [path  1 < (length? path)] [
								parent-id: pick path ((length? path) - 1)
								parent: node-by-id face parent-id
								if parent [remove-node-in parent/children id]
							] [
								remove-node-in face/data id
							]
						] [
							; keep the model node when the disk delete fails
							face/error-flash-id: node/id
							face/error-flash-step: 0
							face/error-flash-on?: yes
							face/rate: 8
						]
					]
				]

				old-selected: copy face/ui/selected
				new-selected: make block! length? face/ui/selected
				foreach id face/ui/selected [
					unless find doomed id [append new-selected id]
				]
				face/ui/selected: new-selected
				if all [face/ui/focused  find doomed face/ui/focused] [face/ui/focused: none]
				if all [face/anchor-id  find doomed face/anchor-id] [face/anchor-id: none]
				if all [face/hovered-id  find doomed face/hovered-id] [face/hovered-id: none]
				if all [face/selected  find doomed face/selected/id] [face/selected: none]
				foreach id doomed [
					remove/key face/ui/expanded id
					if fnd: find face/ui/checked id [remove fnd]
					if fnd: find face/filter-direct id [remove fnd]
					if fnd: find face/filter-ancestor id [remove fnd]
				]
				if not empty? new-selected [face/selected: node-by-id face last new-selected]
				refresh face
				if old-selected <> new-selected [
					emit face 'select-change reduce [selected-nodes face  either empty? new-selected ['clear] ['set]]
					emit face 'change reduce [face/selected]
				]
				foreach node removed [emit face 'node-remove reduce [node]]
			]

			remove-node: func [face id] [
				remove-nodes face reduce [id]
			]

			remove-selected-nodes: func [face /local ids] [
				ids: either empty? face/ui/selected [
					either face/ui/focused [reduce [face/ui/focused]] [copy []]
				] [
					copy face/ui/selected
				]
				remove-nodes face ids
			]

			move-node: func [face id target-parent-id /index idx [integer!] /local node target path pid pn old-parent-id fs-p target-p old-name pair new-p new-pref is-dir] [
				unless permitted? face 'move [exit]
				node: node-by-id face id
				if any [none? node  id = target-parent-id] [exit]
				if target-parent-id [
					target: node-by-id face target-parent-id
					if none? target [exit]
					; reject a move into the node's own subtree (would create a cycle)
					if node-in node/children target-parent-id [exit]
				]
				path: node-path face/data id copy []
				old-parent-id: either all [path  1 < (length? path)] [
					pick path ((length? path) - 1)
				] [
					none
				]
				fs-p: fs-path-of node
				if all [fs-p  old-parent-id <> target-parent-id] [
					unless all [target  target/fs?  fs-path-of target] [exit]
				]
				if all [target  target/fs?  none? fs-p] [exit]
				if all [target  target/fs?  not target/loaded?] [
					unless load-children face target [exit]
				]
				; A move between two filesystem folders renames the entry on disk.
				if all [target  target/fs?  old-parent-id <> target-parent-id] [
					target-p: fs-path-of target
					if all [fs-p  target-p] [
						is-dir: node/fs?
						old-name: fs-base fs-p
						pair: fs-unique-name target-p old-name
						new-p: pair/2
						unless fs-ok? try [rename fs-undir fs-p fs-undir new-p] [exit]
						new-pref: either is-dir [dirize new-p] [new-p]
						fs-rebase node form fs-p form new-pref
						if node/text = old-name [node/text: pair/1]
					]
				]
				either all [path  1 < (length? path)] [
					pid: pick path ((length? path) - 1)
					if pn: node-by-id face pid [remove-node-in pn/children id]
				] [
					remove-node-in face/data id
				]
				either target [
					either index [insert at target/children idx node] [append/only target/children node]
				] [
					either index [insert at face/data idx node] [append/only face/data node]
				]
				refresh face
				emit face 'node-move reduce [node old-parent-id target-parent-id idx]
			]

			node-index: func [nodes id /local i node] [
				repeat i (length? nodes) [
					node: pick nodes i
					if node/id = id [return i]
				]
				none
			]

			drag-target-id: func [face offset /local h] [
				if any [
					offset/x >= scrollbar-x face
					offset/y >= scrollbar-y face
				] [return none]
				h: hit face offset
				either h [h/1/id] [none]
			]

			drag-scroll: func [face /local vh max-y step old-scroll edge] [
				unless face/drag-active? [return no]
				vh: face/size/y - face/hbar-size
				edge: face/hbar-size
				max-y: max 0 (((length? face/visible-rows) * face/row-height) - vh)
				step: max 1 (to-integer (face/row-height / 2))
				old-scroll: face/scroll-y
				either face/drag-pointer/y < edge [
					face/scroll-y: max 0 (face/scroll-y - step)
				] [
					if face/drag-pointer/y > (vh - edge) [
						face/scroll-y: min max-y (face/scroll-y + step)
					]
				]
				either all [face/drag-pointer/y < edge  face/scroll-y > 0] [
					face/rate: 8
				] [
					either all [face/drag-pointer/y > (vh - edge)  face/scroll-y < max-y] [
						face/rate: 8
					] [
						face/rate: none
					]
				]
				face/scroll-y <> old-scroll
			]

			drop-location: func [face source-id offset /local source h target parent target-parent-id siblings idx target-idx row-top depth x path source-parent-id source-parent source-siblings source-idx] [
				source: node-by-id face source-id
				if any [
					none? source
					offset/x >= scrollbar-x face
					offset/y >= scrollbar-y face
				] [return none]
				h: hit face offset
				either none? h [
					target-parent-id: none
					siblings: face/data
					idx: (length? siblings) + 1
					x: face/pad - face/scroll-x
					row-top: ((length? face/visible-rows) * face/row-height) - face/scroll-y
				] [
					target: h/1
					either all [tv-has-kids? target  tv-has-kids? source  h/4 = 'caret] [
						parent: select face/parent-of target/id
						target-parent-id: either parent [parent/id] [none]
						siblings: either parent [parent/children] [face/data]
						target-idx: node-index siblings target/id
						if none? target-idx [return none]
						idx: target-idx + 1
						depth: h/2
						x: face/pad + (depth * face/indent) - face/scroll-x
						row-top: ((h/3 - 1) * face/row-height) - face/scroll-y + face/row-height
					] [
						either tv-has-kids? target [
							target-parent-id: target/id
							siblings: target/children
							idx: 1
							depth: h/2 + 1
							x: face/pad + (depth * face/indent) - face/scroll-x
							row-top: ((h/3 - 1) * face/row-height) - face/scroll-y + face/row-height
						] [
							parent: select face/parent-of target/id
							target-parent-id: either parent [parent/id] [none]
							siblings: either parent [parent/children] [face/data]
							target-idx: node-index siblings target/id
							if none? target-idx [return none]
							idx: target-idx
							row-top: ((h/3 - 1) * face/row-height) - face/scroll-y
							depth: h/2
							x: face/pad + (depth * face/indent) - face/scroll-x
							if offset/y >= (row-top + (face/row-height / 2)) [
								idx: idx + 1
								row-top: row-top + face/row-height
							]
						]
					]
				]
				path: node-path face/data source-id copy []
				either all [path  1 < (length? path)] [
					source-parent-id: pick path ((length? path) - 1)
					source-parent: node-by-id face source-parent-id
					source-siblings: either source-parent [source-parent/children] [face/data]
				] [
					source-parent-id: none
					source-siblings: face/data
				]
				if all [tv-has-kids? source  target-parent-id  node-in source/children target-parent-id] [return none]
				if all [tv-has-kids? source  source-id = target-parent-id] [return none]
				source-idx: node-index source-siblings source-id
				if all [source-parent-id = target-parent-id  source-idx < idx] [idx: idx - 1]
				if all [source-parent-id = target-parent-id  source-idx = idx] [return none]
				reduce [
					target-parent-id
					idx
					as-pair x row-top
					as-pair (face/size/x - face/vbar-size - face/pad) row-top
				]
			]

			drop-node-at: func [face source-id offset /local location] [
				location: drop-location face source-id offset
				if none? location [exit]
				move-node/index face source-id location/1 location/2
			]

			; --- in-place rename (native field! overlaid on the node label) ---

			; where to place the inline editor; none if node isn't visible
			rename-editor-box: func [face node /local i idx depth y x w h r] [
				idx: 0
				depth: 0
				i: 1
				foreach r face/visible-rows [
					if r/1/id = node/id [idx: i  depth: r/2  break]
					i: i + 1
				]
				if idx = 0 [return none]
				y: ((idx - 1) * face/row-height) - face/scroll-y
				x: (row-parts-x face depth) - face/scroll-x
				x: x + face/caret-w + face/gap
				x: x + actions-width face
				if node-icon-for face node [x: x + face/icon-w + face/gap]
				w: max 60 ((text-width face node/text) + 16)
				if (x + w) > (face/size/x - face/vbar-size - 1) [
					w: max 30 ((face/size/x - face/vbar-size - 1) - x)
				]
				h: face/row-height
				reduce [as-pair x y as-pair w h]
			]

			teardown-editor: func [face ed /local pos] [
				if all [ed  ed/parent  ed/parent/pane] [
					pos: find ed/parent/pane ed
					if pos [remove pos]
				]
				face/rename-editor: none
				attempt [show face/parent]
			]

			name-conflict?: func [face id new-label /local path siblings parent parent-id other] [
				path: node-path face/data id copy []
				if none? path [return no]
				siblings: face/data
				if 1 < (length? path) [
					parent-id: pick path ((length? path) - 1)
					parent: node-by-id face parent-id
					if parent [siblings: parent/children]
				]
				foreach other siblings [
					if all [other/id <> id  other/text = new-label] [return yes]
				]
				no
			]

			start-rename: func [face id /local node box ed parent] [
				unless permitted? face 'rename [exit]
				node: node-by-id face id
				if none? node [exit]
				if face/renaming-id [commit-rename face]
				if face/renaming-id [exit]      ; previous commit kept its editor open (conflict)
				focus-node face node/id
				node: node-by-id face id
				face/rename-busy: no
				box: rename-editor-box face node
				if all [box  face/parent  block? face/parent/pane] [
					parent: face/parent
					face/renaming-id: node/id
					ed: make face! [
						type: 'field
						size:   box/2
						offset: face/offset + box/1
						text:   copy node/text
						color:  white
					]
					ed/font: copy face/font
					ed/actors: make object! [
						tree: none
						on-key: func [ed event] [
							switch event/key [
								#"^M" [ed/actors/tree/actors/commit-rename ed/actors/tree]                 ; Enter
								#"^[" [ed/actors/tree/actors/cancel-rename ed/actors/tree ed/actors/tree/renaming-id] ; Esc
							]
						]
						on-enter:    func [ed event] [ed/actors/tree/actors/commit-rename ed/actors/tree]
						on-escape:   func [ed event] [ed/actors/tree/actors/cancel-rename ed/actors/tree ed/actors/tree/renaming-id]
						on-unfocus:  func [ed event] [if ed/actors/tree/renaming-id [ed/actors/tree/actors/commit-rename ed/actors/tree]]
					]
					ed/actors/tree: face
					append parent/pane ed
					ed/parent: parent
					face/rename-editor: ed
					attempt [show face]
					attempt [set-focus ed]
				]
				emit face 'rename-start reduce [node]
			]

			commit-rename: func [face /local id new ed] [
				if any [face/rename-busy  none? face/renaming-id] [exit]
				id: face/renaming-id
				ed: face/rename-editor
				new: trim copy any [all [ed ed/text] ""]
				if all [not empty? new  name-conflict? face id new] [
					attempt [set-focus ed]
					exit
				]
				face/rename-busy: yes
				face/renaming-id: none
				teardown-editor face ed
				face/rename-busy: no
				if empty? new [                         ; empty label reverts -> cancel
					cancel-rename face id
					attempt [set-focus face]
					exit
				]
				either rename-node face id new [
					attempt [set-focus face]
				] [
					face/error-flash-id: id
					face/error-flash-step: 0
					face/error-flash-on?: yes
					refresh face
					attempt [set-focus face]
				]
			]

			cancel-rename: func [face id /local node] [
				if face/rename-busy [exit]
				node: node-by-id face id
				face/rename-busy: yes
				face/renaming-id: none
				teardown-editor face face/rename-editor
				face/rename-busy: no
				attempt [set-focus face]
				if node [emit face 'rename-cancel reduce [node]]
			]

			rename-node: func [face id new-label [string!] /local node old fs-p new-name new-p path is-root disk-moved?] [
				unless permitted? face 'rename [return no]
				node: node-by-id face id
				if none? node [return no]
				new-label: trim copy new-label
				if empty? new-label [return no]
				if name-conflict? face id new-label [return no]
				old: node/text
				fs-p: fs-path-of node
				disk-moved?: no
				if fs-p [
					path: node-path face/data id copy []
					is-root: 1 = length? path
					new-name: fs-safe-name new-label
					if new-name <> new-label [return no]
					unless any [new-name == fs-base fs-p  new-name == old] [
						new-p: to-file rejoin [dirize fs-parent-dir fs-p new-name]
						if exists? new-p [return no]
						unless fs-ok? try [rename fs-undir fs-p fs-undir new-p] [return no]
						fs-rebase node form fs-p form either node/fs? [dirize new-p] [new-p]
						node/text: either is-root [form dirize new-p] [new-name]
						disk-moved?: yes
					]
				]
				; close an inline editor open on this node without re-committing
				if face/renaming-id = id [
					face/renaming-id: none
					teardown-editor face face/rename-editor
				]
				either fs-p [
					if all [not disk-moved?  not is-root] [node/text: copy new-label]
				] [
					node/text: copy new-label
				]
				refresh face
				emit face 'rename-commit reduce [node old new-label]
				yes
			]

			; --- filter / scroll ---

			mark-filter: func [face nodes ancestors pred seen /local here n a] [
				foreach n nodes [
					here: append copy ancestors n/id
					if to-logic (pred n) [
						append face/filter-direct n/id
						foreach a here [
							unless select seen a [put seen a yes  append face/filter-ancestor a]
						]
					]
					mark-filter face n/children here :pred seen
				]
			]

			set-filter: func [face pred [string! function! none!] /scroll-to /local id] [
				unless permitted? face 'filter [exit]
				if function? :pred [
					face/ui/filter: 'predicate
					face/filter-direct: make block! 16
					face/filter-ancestor: make block! 16
					mark-filter face face/data copy [] :pred make map! 16
					foreach id face/filter-ancestor [put face/ui/expanded id yes]
					refresh face
					if scroll-to [scroll-to-first-filtered-leaf face]
					emit face 'filter-change reduce [pred  face/filter-direct]
					exit
				]
				filter face pred
				if scroll-to [scroll-to-first-filtered-leaf face]
			]

			request-filter: func [face /local prefill query] [
				unless permitted? face 'filter [exit]
				prefill: either string? face/ui/filter [face/ui/filter] [copy ""]
				query: prompt/text/prefill/win-title "Search" prefill "Tree Filter"
				if string? query [face/actors/set-filter/scroll-to face query]
				attempt [set-focus face]
			]

			find-next: func [face /local ids idx id] [
				unless permitted? face 'filter [exit]
				ids: face/filter-direct
				if empty? ids [exit]
				idx: any [attempt [index? find ids face/ui/focused] 0]
				idx: idx + 1
				if idx > length? ids [idx: 1]
				id: pick ids idx
				focus-node face id
				scroll-to-node face id
			]

			scroll-to-node: func [face id /local ids idx] [
				if empty? face/visible-rows [exit]
				ids: visible-ids face
				if idx: attempt [index? find ids id] [
					ensure-visible face idx
					redraw face
				]
			]

			scroll-to-first-filtered-leaf: func [face /local id node] [
				foreach id face/filter-direct [
					node: node-by-id face id
					if all [node  not tv-has-kids? node] [
						scroll-to-node face id
						exit
					]
				]
			]

			filter-walk: func [face nodes ancestors seen /local here n a] [
				foreach n nodes [
					here: append copy ancestors n/id
					if find (form n/text) face/ui/filter [
						append face/filter-direct n/id
						foreach a here [
							unless select seen a [put seen a yes  append face/filter-ancestor a]
						]
					]
					filter-walk face n/children here seen
				]
			]

			filter: func [face txt [string! none!] /local id] [
				face/ui/filter: txt
				face/filter-direct: make block! 16
				face/filter-ancestor: make block! 16
				unless none? txt [
					filter-walk face face/data copy [] make map! 16
					foreach id face/filter-ancestor [put face/ui/expanded id yes]
				]
				refresh face
				emit face 'filter-change reduce [txt  face/filter-direct]
			]

			expand-all: func [face /local n] [
				unless permitted? face 'expand-all [exit]
				expand-window-close face
				face/expand-queue: copy []
				face/expand-folders: 0
				face/expand-rows: length? face/visible-rows
				foreach n face/data [append face/expand-queue reduce [n 0]]
				expand-tick face
			]

			; Initial expansion without going through the async expand queue:
			; only nodes whose children are already in memory can show rows.
			mark-expanded: func [face nodes /local stack i n depth count item kids k] [
				stack: make block! length? nodes
				foreach n nodes [append/only stack reduce [n 0]]
				count: length? nodes
				i: 1
				while [i <= length? stack] [
					item: pick stack i
					i: i + 1
					n: item/1
					depth: item/2
					if all [not empty? n/children  depth < expand-depth] [
						kids: length? n/children
						if (count + kids) > expand-limit [break]
						put face/ui/expanded n/id yes
						count: count + kids
						foreach k n/children [append/only stack reduce [k depth + 1]]
					]
				]
			]

			collapse-all: func [face] [
				unless permitted? face 'expand-all [exit]
				cancel-expand face
				clear face/ui/expanded
				refresh face
				settle-collapsed face none
			]

			clear-selection: func [face] [
				clear face/ui/selected
				face/selected: none
				face/anchor-id: none
				redraw face
				emit face 'select-change reduce [copy []  'clear]
				emit face 'change reduce [face/selected]
			]

			dashed-time: func [] [
				replace/all to-string now/time ":" "-"
			]

			add-leaf: func [face /local id node new-node path parent-id parent siblings idx] [
				unless permitted? face 'add [exit]
				id: face/ui/focused
				if none? id [
					face/actors/add-node face none tv-node rejoin ["new-" dashed-time]
					exit
				]
				node: node-by-id face id
				if none? node [exit]
				path: node-path face/data id copy []
				parent-id: none
				siblings: face/data
				if all [path  1 < (length? path)] [
					parent-id: pick path ((length? path) - 1)
					parent: node-by-id face parent-id
					if parent [siblings: parent/children]
				]
				idx: node-index siblings id
				if none? idx [exit]
				new-node: either tv-has-kids? node [
					tv-node/lazy rejoin ["new-" dashed-time]
				] [
					tv-node rejoin ["new-" dashed-time]
				]
				face/actors/add-node/index face parent-id new-node (idx + 1)
			]

			add-leaf-only: func [face /local id node path parent-id parent siblings idx new-node] [
				unless permitted? face 'add [exit]
				id: face/ui/focused
				new-node: tv-node rejoin ["new-" dashed-time]
				if none? id [
					face/actors/add-node face none new-node
					exit
				]
				node: node-by-id face id
				if none? node [exit]
				either tv-has-kids? node [
					put face/ui/expanded id yes
					face/actors/add-node face id new-node
				] [
					path: node-path face/data id copy []
					parent-id: none
					siblings: face/data
					if all [path  1 < (length? path)] [
						parent-id: pick path ((length? path) - 1)
						parent: node-by-id face parent-id
						if parent [siblings: parent/children]
					]
					idx: node-index siblings id
					if idx [face/actors/add-node/index face parent-id new-node (idx + 1)]
				]
			]

			add-branch-only: func [face /local id path parent-id parent siblings idx new-node] [
				unless permitted? face 'add [exit]
				id: face/ui/focused
				new-node: tv-node/lazy rejoin ["new-" dashed-time]
				if none? id [
					face/actors/add-node face none new-node
					exit
				]
				if none? node-by-id face id [exit]
				path: node-path face/data id copy []
				parent-id: none
				siblings: face/data
				if all [path  1 < (length? path)] [
					parent-id: pick path ((length? path) - 1)
					parent: node-by-id face parent-id
					if parent [siblings: parent/children]
				]
				idx: node-index siblings id
				if idx [face/actors/add-node/index face parent-id new-node (idx + 1)]
			]

			convert-leaf-to-branch: func [face id /local node] [
				unless permitted? face 'convert [exit]
				node: node-by-id face id
				if any [none? node  tv-has-kids? node] [exit]
				if fs-path-of node [exit]          ; a file on disk stays a file
				node/lazy?: yes
				refresh face
				emit face 'change reduce [node]
			]

			show-help: func [face /local t] [
				t: copy {Select and navigate
Click a label to select; click the expand control to expand or collapse.
Ctrl+click toggles selection; Shift+click selects a range.
Arrow keys move focus; Home/End and Page Up/Down navigate.
Space selects; Enter activates.}
				if face/multi-select? [append t "^/Ctrl+A selects all visible, unlocked nodes."]
				if face/checkmark? [append t "^/With checkboxes on, Space ticks or unticks the focused row instead."]
				if face/eye-toggle? [
					append t "^/Eye toggles the row's own visibility."
					append t "^/A hidden branch dims its descendants without changing their own eye state."
				]
				if face/lock-toggle? [
					append t "^/Lock prevents selection, checking, and activation."
					append t "^/A locked branch passes the lock to its descendants."
				]
				if any [permitted? face 'add  permitted? face 'rename  permitted? face 'remove  permitted? face 'convert] [
					append t "^/^/Add, edit, and remove"
				]
				if permitted? face 'add [
					append t "^/Insert key adds a peer matching the focused item: a branch for a branch, a leaf for a leaf."
					append t "^/Menu **Add Leaf** adds a child leaf to a focused branch, or a peer after a focused leaf."
					append t "^/Menu **Add Branch** adds a peer branch after the focused item."
				]
				if permitted? face 'convert [append t "^/Menu **Convert Leaf to Branch** converts the focused leaf into an expandable branch."]
				if permitted? face 'rename [append t "^/F2 renames; Enter saves; Esc cancels."]
				if permitted? face 'remove [append t "^/Delete removes selected nodes, or the focused node when none are selected."]
				if permitted? face 'move [
					append t "^/^/Drag and drop"
					append t "^/Drop a node on a branch label to insert it as the branch’s first child."
					append t "^/Drop a branch on another branch’s caret to place it after that branch as a peer."
					append t "^/Drop a node on a leaf to reorder it before or after the leaf."
					append t "^/Drop below the rows to move it to the root. Branches cannot be dropped into their own descendants."
				]
				append t "^/^/Search and view"
				if permitted? face 'filter [append t "^/Alt+F3 opens search; F3 finds the next match; Shift+F3 clears search."]
				if permitted? face 'expand-all [append t "^/+/- expands or collapses all."]
				append t "^/Mouse wheel scrolls; Shift+wheel scrolls horizontally. Drag the scrollbars as needed."
				if permitted? face 'save [append t "^/Menu **Save** writes the tree as a Red data file (.red)."]
				if permitted? face 'refresh [append t "^/Menu **Refresh File List** (F5) re-reads loaded folders from disk."]
				if face/context-menu? [
					append t "^/Menu **Guide Lines > show/hide** toggles the tree connectors."
					append t "^/Right-click for menu actions."
				]
				prompt/no-wait/win-title t "Tree View Help"
			]

			guide-lines-show: func [face] [
				face/guide-lines?: yes
				redraw face
			]

			guide-lines-hide: func [face] [
				face/guide-lines?: no
				redraw face
			]

			save-tree: func [face /local f] [
				unless permitted? face 'save [exit]
				f: request-file/save/file/title/filter %tree-data.red "Save Tree As"
					["Red data files (*.red)" "*.red" "All files" "*.*"]
				if none? f [exit]
				unless suffix? f [f: to-file rejoin [f ".red"]]
				if error? try [save f tv-to-block face/data] [
					prompt/no-wait/win-title "Could not save the tree data file." "Save Tree"
				]
			]

			get-selected: func [face /details /local sel out id n] [
				"Selected text (none/string!/block!); with /details a block of [id text item-type]."
				sel: face/ui/selected
				if empty? sel [return either details [copy []] [none]]
				if details [
					out: make block! length? sel
					foreach id sel [
						n: node-by-id face id
						if n [
							append/only out reduce [
								n/id  copy n/text  either tv-has-kids? n ['branch] ['leaf]
							]
						]
					]
					return out
				]
				if 1 = length? sel [
					n: node-by-id face sel/1
					return either n [copy n/text] [none]
				]
				out: make block! length? sel
				foreach id sel [
					n: node-by-id face id
					if n [append out copy n/text]
				]
				out
			]

			get-checked: func [face /local out id n] [
				"Checked nodes as a block of [id text item-type]."
				out: make block! length? face/ui/checked
				foreach id face/ui/checked [
					n: node-by-id face id
					if n [
						append/only out reduce [
							n/id  copy n/text  either tv-has-kids? n ['branch] ['leaf]
						]
					]
				]
				out
			]

			init: func [face] [
				face/colors: make map! 8
				put face/colors 'text   0.0.0
				put face/colors 'sel    219.236.252
				put face/colors 'hover  235.242.250
				put face/colors 'guide  210.210.210
				put face/colors 'meta   120.120.120
				put face/colors 'disabled 160.160.160
				put face/colors 'focus  70.130.220
				put face/colors 'focus-bg 226.235.248
				put face/colors 'filter 200.60.40
				put face/colors 'error  200.0.0
				put face/colors 'scroll-track 240.240.240
				put face/colors 'scroll-thumb 192.192.192
				put face/colors 'scroll-thumb-active 160.160.160
				put face/colors 'border 180.180.180
				if face/density = 'compact [
					if face/row-height = 22 [face/row-height: 18]
				]
				face/meta-cols: make block! 0

				face/ui: make map! 4
				put face/ui 'expanded make map! 16
				put face/ui 'selected make block! 8
				put face/ui 'checked  make block! 8
				put face/ui 'focused  none
				put face/ui 'filter   none

				face/visible-rows: make block! 32
				face/parent-of:    make map! 32
				face/nodes-by-id:  make map! 32
				if face/rename-editor [
					face/renaming-id: none
					teardown-editor face face/rename-editor
				]
				face/renaming-id: none
				face/scroll-y:     0
				face/scroll-x:     0
				face/content-width: 0
				face/dragging:     none
				face/drag-source-id: none
				face/drag-start: none
				face/drag-active?: no
				face/drag-pointer: none
				face/drop-indicator: none
				face/error-flash-id: none
				face/error-flash-step: 0
				face/error-flash-on?: no
				face/expand-queue: none
				face/expand-folders: 0
				face/expand-rows: 0
				expand-window-close face
				sync-rate face
				face/hover-scroll: none
				face/drag-offset:  0
				face/hovered-id:   none
				face/anchor-id:    none
				face/selected:     none
				face/evt:          none
				face/type-buffer:  none
				face/filter-direct:   make block! 0
				face/filter-ancestor: make block! 0
				face/data: tv-normalize-data face/data
				build-perms face
				either face/context-menu? [
					if block? face/menu [face/menu: build-menu face face/menu]
				] [
					face/menu: none
				]
				if face/expand-on-load? [mark-expanded face face/data]
				; size-text only reports real pixels once the face is linked to a
				; window, so measure once more on the first tick after show
				face/width-cache: make map! 64
				face/measure-pending?: yes
				refresh face
				sync-rate face
			]

			on-down: func [face event /local h x y] [
				face/drag-source-id: none
				face/drag-start: none
				face/drag-active?: no
				face/drag-pointer: none
				face/drop-indicator: none
				sync-rate face
				attempt [set-focus face]
				x: event/offset/x
				y: event/offset/y
				; vertical scrollbar?
				if all [
					x >= scrollbar-x face
					x <= ((scrollbar-x face) + face/track-size)
					y <= (face/size/y - face/hbar-size)
				] [
					vbar-down face y
					exit
				]
				; horizontal scrollbar?
				if all [
					y >= scrollbar-y face
					y <= ((scrollbar-y face) + face/track-size)
					x <= (face/size/x - face/vbar-size)
				] [
					hbar-down face x
					exit
				]
				h: hit face event/offset
				if none? h [exit]
				switch h/4 [
					eye    [toggle-visible face h/1/id]
					lock   [toggle-lock face h/1/id]
					check  [unless h/5 [toggle-check face h/1/id]]
					caret  [toggle face h/1]
					label  [
						unless h/5 [
							tv-select face h/1 event
							if permitted? face 'move [
								face/drag-source-id: h/1/id
								face/drag-start: event/offset
								face/drag-pointer: event/offset
							]
						]
					]
				]
			]
            
			on-dbl-click: func [face event /local h] [
				h: hit face event/offset
				if any [none? h  h/4 <> 'label  h/5] [exit]
				activate face h/1/id 'dbl-click
			]

			on-over: func [face event /local h id hs dx dy drop] [
				if face/dragging = 'vbar [vbar-drag face event/offset/y  exit]
				if face/dragging = 'hbar [hbar-drag face event/offset/x  exit]
				if face/drag-source-id [
					unless face/drag-active? [
						dx: event/offset/x - face/drag-start/x
						dy: event/offset/y - face/drag-start/y
						if any [dx >= 4  dx <= -4  dy >= 4  dy <= -4] [face/drag-active?: yes]
					]
					if face/drag-active? [
						face/drag-pointer: event/offset
						drag-scroll face
						drop: drop-location face face/drag-source-id event/offset
						face/drop-indicator: either drop [reduce [drop/3 drop/4]] [none]
						id: drag-target-id face event/offset
						if id <> face/hovered-id [
							face/hovered-id: id
						]
						render face
						exit
					]
				]
				hs: scroll-hover face event/offset
				if hs <> face/hover-scroll [face/hover-scroll: hs  render face]
				h: hit face event/offset
				id: either h [h/1/id] [none]
				if id <> face/hovered-id [face/hovered-id: id  render face]
			]

			on-away: func [face event /local had-ghost p] [
				had-ghost: face/drag-active?
				if had-ghost [
					if p: attempt [event/offset] [if pair? p [face/drag-pointer: p]]
					face/hovered-id: none
					face/drop-indicator: none
					drag-scroll face
					render face
					exit
				]
				face/dragging: none
				face/hover-scroll: none
				face/drag-source-id: none
				face/drag-start: none
				face/drag-active?: no
				face/drag-pointer: none
				face/drop-indicator: none
				if any [face/hovered-id  had-ghost] [face/hovered-id: none  render face]
			]

			on-up: func [face event /local source active] [
				source: face/drag-source-id
				active: face/drag-active?
				face/dragging: none
				face/drag-source-id: none
				face/drag-start: none
				face/drag-active?: no
				face/drag-pointer: none
				face/drop-indicator: none
				sync-rate face
				if all [source active] [drop-node-at face source event/offset]
				if active [render face]
			]

			on-wheel: func [face event /local v] [
				if v: attempt [event/picked] [
					either attempt [event/shift?] [
						face/scroll-x: face/scroll-x - ((to-integer v) * 20)
					] [
						face/scroll-y: face/scroll-y - ((to-integer v) * face/row-height)
					]
					clamp-scroll face
					render face
				]
			]

			on-time: func [face event /local scroll-moved? sz] [
				if face/measure-pending? [
					; size-text reports character counts until the face is shown
					sz: attempt [size-text/with face "MMMMMMMMMMMMMMMMMMMM"]
					if all [sz  sz/x > 20] [
						face/measure-pending?: no
						clear face/width-cache
						refresh face
					]
				]
				scroll-moved?: drag-scroll face
				expand-tick face
				either face/error-flash-id [
					face/error-flash-step: face/error-flash-step + 1
					either face/error-flash-step >= 4 [
						face/error-flash-id: none
						face/error-flash-on?: no
					] [
						face/error-flash-on?: not face/error-flash-on?
					]
					render face
				][
					if scroll-moved? [render face]
				]
				sync-rate face
			]

			on-key: func [face event /local ids idx node p j page-size] [
				if face/renaming-id [exit]
				if all [event/ctrl?  any [event/key = #"a"  event/key = #"A"  event/key = #"^A"]] [face/actors/select-all face  exit]
				if all [event/key = #"="  attempt [event/shift?]] [face/actors/expand-all face  exit]
				if any [
					event/key = #"-"
					event/key = 'subtract
					all [event/key = #"_"  attempt [event/shift?]]
				] [face/actors/collapse-all face  exit]
				if any [event/key = #"+"  event/key = 'add] [face/actors/expand-all face  exit]
				if event/key = 'F1 [face/actors/show-help face  exit]
				if event/key = 'F5 [face/actors/refresh-file-list face  exit]
				if event/key = 'insert [face/actors/add-leaf face  exit]
				if empty? face/visible-rows [exit]
				ids: visible-ids face
				idx: any [attempt [index? find ids any [face/ui/focused first ids]] 1]
				node: node-by-id face ids/:idx
				if none? node [exit]
				if not char? event/key [face/type-buffer: none]

				switch/default event/key [
					up    [idx: max 1 (idx - 1)]
					down  [idx: min (length? ids) (idx + 1)]
					home  [idx: 1]
					end   [idx: length? ids]
					page-down [
						page-size: max 1 (to-integer ((face/size/y - face/hbar-size) / face/row-height))
						idx: min (length? ids) (idx + page-size)
					]
					page-up [
						page-size: max 1 (to-integer ((face/size/y - face/hbar-size) / face/row-height))
						idx: max 1 (idx - page-size)
					]
					left  [either ui-expanded? face node [
								collapse face node/id
								exit
							] [
								if p: select face/parent-of node/id [
									if j: attempt [index? find ids p/id] [
										tv-set-focus face p/id
										if face/selection-follows-focus? [tv-select face p none]
										ensure-visible face j
										redraw face
									]
								]
								exit
							]]
					right [either all [tv-has-kids? node  not ui-expanded? face node] [
								toggle face node
								exit
							] [
								if idx < length? ids [idx: idx + 1]
							]]
					#"^M" [tv-select face node event  activate face node/id 'enter  exit]
					#" "  [exit]
					#"^[" [either block? face/expand-queue [
								cancel-expand face  refresh face
							] [
								clear-selection face
							]  exit]
				F2     [face/actors/start-rename face face/ui/focused  exit]
				delete [face/actors/remove-selected-nodes face  exit]
				] [
					; type-ahead for any character key
					if char? event/key [
						face/type-buffer: append any [face/type-buffer copy ""] event/key
						face/actors/type-ahead face face/type-buffer
					]
					exit
				]

				tv-set-focus face ids/:idx
				if face/selection-follows-focus? [tv-select face node-by-id face ids/:idx none]
				ensure-visible face idx
				redraw face
			]

			on-key-down: func [face event /local ids idx node] [
				if face/renaming-id [exit]
				if event/key = 'f3 [
					either find event/flags 'alt [
						face/actors/request-filter face
					] [
						either find event/flags 'shift [
							face/actors/set-filter face none
						] [
							face/actors/find-next face
						]
					]
					exit
				]
				; Space (plain, Shift, Ctrl) is handled on key-down: modifiers
				; can suppress the `key` (char) event, so don't rely on on-key.
				; With checkboxes on, Space ticks the focused node instead.
				if event/key = #" " [
					if empty? face/visible-rows [exit]
					ids: visible-ids face
					idx: any [attempt [index? find ids any [face/ui/focused first ids]] 1]
					node: node-by-id face ids/:idx
					if none? node [exit]
					either face/checkmark? [
						toggle-check face node/id
					] [
						tv-select face node event
					]
				]
			]

			on-resize: func [face event] [refresh face]

			; --- overridable event hooks (payload in face/evt) ---
			; Hosts attach by setting e.g. `face/actors/on-expand: func [face event] [...]`.
			on-focus-change:  func [face event] []
			on-select-change: func [face event] []
			on-check-change:  func [face event] []
			on-expand:        func [face event] []
			on-collapse:      func [face event] []
			on-toggle:        func [face event] []
			on-activate:      func [face event] []
			on-node-add:      func [face event] []
			on-node-remove:   func [face event] []
			on-node-move:     func [face event] []
			on-rename-start:  func [face event] []
			on-rename-commit: func [face event] []
			on-rename-cancel: func [face event] []
			on-filter-change: func [face event] []
		]
	]
	init: [ self/actors/init self ]
]

; ============================================================================
; Small model self-test (no GUI needed)
; ============================================================================

tv-selftest: func [
	"Return a block of failed check names (empty = pass)."
	/local fails n ic bm bb bm2 bm3
] [
	fails: make block! 0
	n: tv-from-block ["a" "b" ["c" "d"]]
	unless 2 = length? n [append fails 'from-block]
	unless "c" = n/2/children/1/text [append fails 'nesting]
	unless tv-has-kids? n/2 [append fails 'has-kids]
	if tv-has-kids? n/1 [append fails 'leaf]
	unless empty? n/1/children [append fails 'leaf-children]
	ic: tv-from-block ["README.md" 'markdown "src" 'code ["main.red" 'document]]
	unless all [
		"README.md" = ic/1/text
		image? ic/1/icon
		image? ic/2/icon
		image? ic/2/children/1/icon
	] [append fails 'block-icons]
	bm: tv-from-block ["main.red" + "1.2 KB" 'folder-closed]
	unless all [
		"main.red" = bm/1/text
		"1.2 KB" = bm/1/meta
		image? bm/1/icon
	] [append fails 'block-badge]
	bb: tv-from-block ["branch" + "3 items" 'folder-open ["x"]]
	unless all [
		"3 items" = bb/1/meta
		image? bb/1/icon
		1 = length? bb/1/children
	] [append fails 'block-badge-branch]
	bm2: tv-from-block ["row" + ["10" "20"]]
	unless all [
		block? bm2/1/meta
		2 = length? bm2/1/meta
		"10" = bm2/1/meta/1
		"20" = bm2/1/meta/2
	] [append fails 'block-badge-multi]
	bm3: tv-from-block ["row" + ["10" "20"] ["child"]]
	unless all [
		2 = length? bm3/1/meta
		1 = length? bm3/1/children
	] [append fails 'block-badge-multi-branch]
	fails
]



