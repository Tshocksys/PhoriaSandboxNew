extends "res://scripts/studio.gd"

func _ready() -> void:
	super._ready()
	call_deferred("_verify")

func _verify() -> void:
	frontend_active=false
	running=false
	presentation_settings.values.experimental_ui=false
	_update_layout()
	await get_tree().process_frame
	var registered:bool=tab_index.has("Network") and runtime!=null and drawn_ui.tab_buttons.has("Network")
	_open_named("Network")
	await get_tree().process_frame
	var page:Control=drawer_tabs.get_tab_control(tab_index.get("Network",0))
	var trees:Array[Node]=page.find_children("*","Tree",true,false)
	var classic:bool=registered and not trees.is_empty() and drawer_tabs.current_tab==tab_index.get("Network",-1)
	print("NETWORK_TAB classic registered=",registered," tree=",trees.size()," selected=",drawer_tabs.current_tab," expected=",tab_index.get("Network",-1)," ok=",classic)
	presentation_settings.values.experimental_ui=true
	_update_layout()
	await get_tree().process_frame
	_open_named("Network")
	await get_tree().process_frame
	var mounted:bool=drawn_ui.selected_catalog_tab=="Network" and drawn_ui.tab_buttons_catalog.has("Network") and is_instance_valid(drawn_ui.embedded_page)
	var experimental:bool=mounted and not drawn_ui.embedded_page.find_children("*","Tree",true,false).is_empty()
	print("NETWORK_TAB experimental highlighted catalog and mounted editor: ",experimental)
	_open_named("Spawn")
	await get_tree().process_frame
	var spawn:bool=drawn_ui.selected_catalog_tab=="Spawn"
	print("NETWORK_TAB existing Spawn route: ",spawn)
	get_tree().quit(0 if classic and experimental and spawn else 1)
