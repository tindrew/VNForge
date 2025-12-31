# plugin.gd  
@tool  
extends EditorPlugin  
  
var main_control: Control  
var original_focus_mode: bool
  
func _enter_tree():  
	main_control = preload("res://addons/vnforge/Scenes/dock.tscn").instantiate()  
	EditorInterface.get_editor_main_screen().add_child(main_control)  
	main_control.hide()  
	CharacterManager.load()
	

	
func _make_visible(visible):
	if visible: # store current focus mode state and enable it
		original_focus_mode = EditorInterface.distraction_free_mode
		EditorInterface.distraction_free_mode = true
		main_control.show()
	else:
		# Restore original focus mode state  
		EditorInterface.distraction_free_mode = original_focus_mode  
		main_control.hide()
  
func _exit_tree():  
	if main_control:  
		main_control.queue_free()  
  
func _has_main_screen():  
	return true  
  
func _get_plugin_name():  
	return "VNForge"  
  
func _get_plugin_icon():  
	return EditorInterface.get_editor_theme().get_icon("Node", "EditorIcons")  
  
#func _make_visible(visible):  
	#if main_control:  
		#main_control.visible = visible
		
#Focus Mode Functions ---------------

#func enter_focus_mode():
	##Hide bottom panel (Output, Debugger, Animation etc)
	#var editor_main = get_editor_interface().get_base_control()
	#var bottom_panel_container = editor_main.find_child("@@bottom_panel", true, false)
	#if bottom_panel_container:
		#bottom_panel_container.visible = false
#
	#
#func show_normal_mode():
	## Show bottom panel again
	#var editor_main = get_editor_interface().get_base_control()
	#var bottom_panel_container = editor_main.find_child("@@bottom_panel", true, false)
	#if bottom_panel_container:
		#bottom_panel_container.visible = true
		
		
		
		
