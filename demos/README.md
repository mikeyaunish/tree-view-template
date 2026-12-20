# Tree View demonstration programs

A series of standalone Red/View programs that show the tree-view widget's features, actors and options. Each program opens one window; the text above each tree explains what to try, and buttons call the public actors so the results are visible without typing code.

## Running

Run a demo from the project root (or from this folder; each demo changes to the project root first so `icons/` is found):

[source,text]
----
red-view demos/01-data-forms.red
----

`red.exe`, `red-debug.exe` or any Red with the View module works the same way. Keep `tree-view-template.red`, `tree-view-icons.red` and `icons/` together.

## The series

| File | What it demonstrates |
| --- | --- |
| `01-data-forms.red` | `data` forms: inline blocks, `tv-from-block`, single node map, block of node maps, data file, folder path, empty tree; `tv-node` refinements; `tv-has-kids?`, `tv-icon-key`, `tv-to-block`, `tv-selftest` |
| `02-icons-badges.red` | Node icons, the full icon pack, string and multi-column badges, `<u>` underline markup, `guide-lines?`, `branch-plus-minus?`, `density: 'compact`, `expand-on-load?` |
| `03-selection-focus.red` | Single/additive/range selection, select all/clear, `set-selected-ids`, focus vs selection, `selection-follows-focus?`, `multi-select?`, `get-selected` and `/details`, focus actors, type-ahead, scrolling, `scroll-to-node`, `expand-all`, `collapse-all` (default on-change action and selection/focus hooks) |
| `04-editing.red` | `add-node` (+ `/index`), `add-leaf`, `add-leaf-only`, `add-branch-only`, `convert-leaf-to-branch`, `remove-node`, `remove-selected-nodes`, `move-node` (+ `/index`), inline rename editor, `rename-node` validation and rename hooks |
| `05-drag-drop.red` | Drag-and-drop targets (branch label, branch caret, leaf upper/lower half, below rows), insertion indicator, ghost, auto-scroll while dragging, programmatic `move-node`, cycle rejection |
| `06-filter-search.red` | String and predicate `set-filter`, `set-filter/scroll-to`, `request-filter` (Alt+F3), `find-next` (F3), clearing (Shift+F3), `on-filter-change` payload and filter state |
| `07-checkboxes-actions.red` | `checkmark?`, `get-checked`, `check-all`/`uncheck-all`, branch check actors, Space ticking; `eye-toggle?` and `lock-toggle?`, initial `visible?`/`locked?` states, inherited locks, action column and hooks |
| `08-filesystem.red` | Folder path data, `tv-fs-node`, lazy expansion, folder icons, live add/rename/move/remove on disk, Refresh File List (F5), `confirm-delete?` on and off, `expand-all` status window, failed reads, `tv-fs-tree?`, Save omitted for filesystem trees |
| `09-menu-hooks-save.red` | Context menu contents (including Refresh File List on filesystem trees), `menu` facet override, `on-menu` / `do-menu` customization, every event hook in one log, `show-help`, `guide-lines-show/hide`, `tv-to-block`, `save-tree` dialog and file round-trip |
| `10-layout-colors-font.red` | Every layout facet (`pad` through `scroll-end-gap`), `font`, `colors` map and palette switching, `color` facet, custom font, compact density, combined compact + custom font |
| `11-capability-flags.red` | Every capability switch: defaults, `editable?`, `addable?`, `renamable?`, `removable?`, `movable?`, `convertible?`, `filterable?`, `expand-all?`, `context-menu?`, `activatable?`, `multi-select?` and `checkmark?` |

The default option tables and full API reference are in `docs/tree-view-template-documentation.adoc`. `tests/test-flags.red` is the flag-by-flag visual reference.

## Side effects

Only demo 08 changes data, and only inside `demos/sandbox-tree/`: it creates that folder with a few sample files if missing, then its buttons add, rename, move and delete entries there. Delete `demos/sandbox-tree/` to reset it; the demo recreates it next run. Demo 09 writes `demos/generated/demo-saved-tree.red` on startup and `demos/generated/demo-snapshot.red` when its custom menu item is picked. The other demos are read-only.

## Switching to other codepaths

Every demo ends with a `unless value? 'demo-smoke [...]` guard around `view/options`, so a harness can `do` a demo without opening a window, and the ending can be replaced with `view/no-wait`, `wait`, `unview/all` for automated GUI checks.
