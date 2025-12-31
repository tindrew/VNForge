@tool
extends EditorPlugin

var main_screen
var bottom_panel

func _enter_tree():
	main_screen = preload("res://addons/vnforge/vnforge_dock.tscn").instantiate()
	EditorInterface.get_editor_main_screen().add_child(main_screen)
	main_screen.visible = false
	
	
	# Cache the bottom panel, keep an eye out for bugs
	#var main_screen_node = get_editor_interface().get_editor_main_screen()
	#bottom_panel = main_screen_node.get_child(0).get_child(2)
	
	print("VNForge loaded with character dock!")
	

func _exit_tree():
	if main_screen:
		main_screen.queue_free()
	
	
	# Restore docks on exit
	show_normal_mode()

func _has_main_screen():
	return true

func _make_visible(visible):
	if main_screen:
		main_screen.visible = visible
	
	get_editor_interface().set_distraction_free_mode(visible)
		
		
func _get_plugin_name():
	return "VNForge"

func _get_plugin_icon():
	return get_editor_interface().get_base_control().get_theme_icon("Node", "EditorIcons")
	
#--------Focus Mode Functions -----

func enter_focus_mode():
	#Hide bottom panel (Output, Debugger, Animation etc)
	var editor_main = get_editor_interface().get_base_control()
	var bottom_panel_container = editor_main.find_child("@@bottom_panel", true, false)
	if bottom_panel_container:
		bottom_panel_container.visible = false

	
func show_normal_mode():
	# Show bottom panel again
	var editor_main = get_editor_interface().get_base_control()
	var bottom_panel_container = editor_main.find_child("@@bottom_panel", true, false)
	if bottom_panel_container:
		bottom_panel_container.visible = true
	
	
	
	
	
	
	
	
	
	
	
	
