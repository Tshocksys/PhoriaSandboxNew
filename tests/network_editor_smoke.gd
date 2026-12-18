extends SceneTree
const Profile = preload("res://scripts/network_profile.gd")
const Editor = preload("res://scripts/network_editor.gd")

class MockRuntime:
	extends RefCounted
	var supports := true
	var calls: Array = []
	func network_layers_support() -> bool:return supports
	func network_layers(id: int, weights: PackedFloat32Array) -> int:
		calls.append([id,weights])
		return 0
	func network_status(_id: int) -> PackedFloat32Array:return PackedFloat32Array([1,1,0.1,0.2,0,0,0,0,0,0,0,0])

class MockHost:
	extends Node
	var runtime=MockRuntime.new()
	var selected:=5
	var agents:Dictionary={5:{}}
	var status:String
	func _set_status(value: String) -> void:status=value

var checks:=0
var failures:Array[String]=[]
func check(ok: bool, description: String) -> void:
	checks+=1
	if not ok:failures.append(description)

func _initialize() -> void:call_deferred("_run")
func _run() -> void:
	var p:=Profile.default_profile()
	var weights:=Profile.compile(p)
	check(weights.size()==35,"default width")
	check(weights.count(1.0)==35,"identity default")
	p.states[1].children=[{"kind":"group","name":"Arms","weight":0.5,"children":[{"kind":"behavior","name":"L brace","lane":3,"weight":0.5},{"kind":"behavior","name":"R brace","lane":4,"weight":0.8}]}]
	weights=Profile.compile(p)
	check(is_equal_approx(weights[10],0.25),"nested weights")
	check(is_equal_approx(weights[11],0.4),"right independent")
	check(weights[9]==0.0 and weights[3]==1.0,"unselected lanes/state")
	check(Profile.compile(JSON.parse_string(JSON.stringify(p)))==weights,"JSON round trip")
	p.states[1].children[0].children[0].weight=2.0
	check(Profile.compile(p).is_empty(),"invalid weight rejected")
	p.states[1].children[0].children[0].weight=0.5
	p.states[1].children[0].children[0].lane=3.5
	check(Profile.compile(p).is_empty(),"fractional lane rejected")
	var host:=MockHost.new()
	root.add_child(host)
	var editor:=Editor.new()
	host.add_child(editor)
	editor.build(host)
	check(editor.tree.get_root()!=null,"editor created")
	editor._add_group()
	check(editor.path.size()==1 and editor._node_at(editor.path).kind=="group","add nested group")
	editor._add_behavior()
	check(editor.path.size()==2 and editor._node_at(editor.path).kind=="behavior","insert native behavior")
	editor.weight_edit.value=0.4
	check(is_equal_approx(editor._node_at(editor.path).weight,0.4),"weight editor")
	editor._remove()
	check(editor.path.size()==1 and editor._node_at(editor.path).children.is_empty(),"delete node")
	editor._apply()
	check(host.runtime.calls.size()==1 and host.runtime.calls[0][0]==5 and host.runtime.calls[0][1].size()==35,"selected actor apply")
	editor._reset()
	check(host.runtime.calls.size()==2 and host.runtime.calls[1][1].is_empty(),"reset payload")
	host.runtime.supports=false
	editor._poll()
	editor._apply()
	check(editor.apply_button.disabled and host.runtime.calls.size()==2,"old SDK no-op")
	if ClassDB.class_exists("DeliriumRuntime"):
		var rt=ClassDB.instantiate("DeliriumRuntime")
		check(rt.has_method("network_layers_support"),"native bridge registration")
		check(not rt.network_layers_support(),"existing SDK explicitly unsupported")
		check(rt.network_layers(0,PackedFloat32Array())<0,"invalid actor rejected")
	else:failures.append("native bridge not loaded")
	print("Network editor: ",checks," checks, ",failures.size()," failures")
	for f in failures:push_error(f)
	host.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
