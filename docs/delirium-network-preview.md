# DeliriumNetwork tab – stage 1 preview

The highlighted Network tab is in the existing side tab catalog, in both
classic and outline UI. Pick one of the existing native states, add nested
layered containers and native behavior lanes, change weights, delete nodes,
save/load the profile in user://delirium-network.json, apply it to the
selected character, or reset that character's native layer policy.

Group weights multiply down the tree. Multiple references to the same
native lane use the greatest effective weight; omitted lanes compile to
zero. A 5×7 table is validated before being sent to the native SDK, and
each character has independent runtime weights. Invalid input never applies.
The current runtime state and arm weights can be inspected while the tab
is visible; polling is four times per second and no additional physics
tick is performed.

This is an authoring preview for existing native layer bindings, not a
complete PHX graph editor. Custom transition edges, arbitrary behavior
nodes and full Phoenix graph evaluation are still pending. Open Delirium++
must be rebuilt with nm_agent_network_layers before Apply is enabled.
Older SDKs explicitly report authoring-only mode, rather than pretending
to apply a graph. No external Morpheme assets were added.

Tests:
```sh
godot --headless --path . --script tests/network_editor_smoke.gd
godot --headless --path . tests/network_tab_smoke.tscn
```
