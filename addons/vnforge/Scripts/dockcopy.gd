@tool  
extends Control  
  
func _ready():  
	setup_component_buttons()  
		# Print node hierarchy with paths  
	#print_tree()  
  
	# Print node hierarchy with visual tree structure  
	#print_tree_pretty()
  
func setup_component_buttons():  
	var components_vbox = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer  
	var dialogue_btn = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer/MarginContainer/DialogueButton
	var choice_btn = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer/MarginContainer/ChoiceButton
	  
	#dialogue_btn.set_theme_type_variation("FlatButton")  
	dialogue_btn.set_tooltip_text("Add a dialogue box to the visual novel")  
	dialogue_btn.pressed.connect(_on_text_box_pressed)  
	choice_btn.set_tooltip_text("Add a choice")
	choice_btn.pressed.connect(_on_choice_button_pressed)
	
	
	
  
func _on_text_box_pressed():  
	add_text_box_to_eventsheet()  
  
func add_text_box_to_eventsheet():  
	var event_sheet = $PanelContainer2/MainVBox/MainHSplit/CenterRightHSplit/EventSheetScroll/PanelContainer/MarginContainer/EventSheetVBox  
	  
	var vbox = VBoxContainer.new()  
	vbox.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	  
	# Header container with label and buttons  
	var header_panel = PanelContainer.new()  
	header_panel.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	  
	var header_style = StyleBoxFlat.new()  
	#header_style.set_bg_color(Color(0.24, 0.24, 0.24, 0.9))  
	header_style.set_bg_color(Color(0.789, 0.303, 0.239))
	header_style.set_corner_radius_all(10)
	#header_style.corner_radius_top_left = 10 
	#header_style.corner_radius_bottom_left = 10
	#header_style.content_margin_left = 82
 
	header_style.set_content_margin_all(8) 
	header_panel.add_theme_stylebox_override("panel", header_style)  
	  
	var header_hbox = HBoxContainer.new()  
	header_hbox.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	header_hbox.add_theme_constant_override("separation", 8)  
	  
	var label = Label.new()  
	label.text = "Dialogue"  
	header_hbox.add_child(label)  
	  
	# Add spacer to push buttons to the right  
	var spacer = Control.new()  
	spacer.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	header_hbox.add_child(spacer)  
	  
	# Expand/collapse button  
	var expand_button = TextureButton.new()  
	expand_button.set_toggle_mode(true)  
	expand_button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowRight", "EditorIcons"))  
	expand_button.set_texture_pressed(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowDown", "EditorIcons"))  
	expand_button.set_stretch_mode(TextureButton.STRETCH_KEEP_ASPECT_CENTERED)  
	expand_button.set_custom_minimum_size(Vector2(24, 24))  
	expand_button.set_h_size_flags(Control.SIZE_SHRINK_END)  
	expand_button.set_mouse_filter(Control.MOUSE_FILTER_STOP)  
	header_hbox.add_child(expand_button)  
	  
	# Delete button  
	var delete_button = TextureButton.new()  
	delete_button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("Remove", "EditorIcons"))  
	delete_button.set_stretch_mode(TextureButton.STRETCH_KEEP_CENTERED)  
	delete_button.set_custom_minimum_size(Vector2(16, 16))  
	delete_button.set_h_size_flags(Control.SIZE_SHRINK_END)  
	delete_button.set_mouse_filter(Control.MOUSE_FILTER_STOP)  
	header_hbox.add_child(delete_button)  
	  
	header_panel.add_child(header_hbox)  
	vbox.add_child(header_panel)  
	  
	# Text input area  
	var margin_container = MarginContainer.new()  
	margin_container.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	margin_container.add_theme_constant_override("margin_left", 10)  
	margin_container.add_theme_constant_override("margin_right", 10)  
	margin_container.add_theme_constant_override("margin_top", 5)  
	margin_container.add_theme_constant_override("margin_bottom", 5)  
	  
	var text_input = TextEdit.new()  
	text_input.placeholder_text = "Enter dialogue text..."  
	text_input.custom_minimum_size = Vector2(200, 400)  
	text_input.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	text_input.set_line_wrapping_mode(TextEdit.LINE_WRAPPING_BOUNDARY)  
	text_input.hide()  # Start hidden  
	  
	margin_container.add_child(text_input)  
	vbox.add_child(margin_container)  
	  
	# Store references for button functionality  
	expand_button.set_meta("text_input", text_input)  
	delete_button.set_meta("container", vbox)  
	  
	# Connect signals  
	if not expand_button.is_connected("toggled", _on_expand_button_toggled):  
		expand_button.connect("toggled", _on_expand_button_toggled.bind(expand_button))  
	  
	if not delete_button.is_connected("pressed", _on_delete_button_pressed):  
		delete_button.connect("pressed", _on_delete_button_pressed.bind(delete_button))  
	  
	event_sheet.add_child(vbox)  
  
func _on_expand_button_toggled(pressed: bool, button: TextureButton):  
	var text_input = button.get_meta("text_input")  
	  
	if not text_input:  
		print("No text_input found in button meta!")  
		return  
	  
	print("Toggling expand button, pressed: ", pressed, " text_input type: ", text_input.get_class())  
	if pressed:  
		text_input.show()  
		button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowDown", "EditorIcons"))  
	else:  
		text_input.hide()  
		button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowRight", "EditorIcons"))  
	  
	if pressed:  
		text_input.show()  
		button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowDown", "EditorIcons"))  
	else:  
		text_input.hide()  
		button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowRight", "EditorIcons"))  
  
func _on_delete_button_pressed(button: TextureButton):  
	var container = button.get_meta("container")  
	if container:  
		container.queue_free()
		
#---------------HANDLE CHOICES-----------------------#

func _on_choice_button_pressed():  
	add_choice_to_eventsheet()  
  
func add_choice_to_eventsheet():  
	var event_sheet = $PanelContainer2/MainVBox/MainHSplit/CenterRightHSplit/EventSheetScroll/PanelContainer/MarginContainer/EventSheetVBox  
	  
	var vbox = VBoxContainer.new()  
	vbox.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	  
	# Header container with label and buttons  
	var header_panel = PanelContainer.new()  
	header_panel.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	  
	var header_style = StyleBoxFlat.new()  
	#header_style.set_bg_color(Color(0.24, 0.24, 0.24, 0.9))  
	header_style.set_bg_color(Color(0.251, 0.49, 0.475))
	header_style.set_corner_radius_all(10)
	#header_style.corner_radius_top_left = 10 
	#header_style.corner_radius_bottom_left = 10
	#header_style.content_margin_left = 82
 
	header_style.set_content_margin_all(8) 
	header_panel.add_theme_stylebox_override("panel", header_style)  
	  
	var header_hbox = HBoxContainer.new()  
	header_hbox.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	header_hbox.add_theme_constant_override("separation", 8)  
	  
	var label = Label.new()  
	label.text = "Choice"  
	header_hbox.add_child(label)  
	  
	# Add spacer to push buttons to the right  
	var spacer = Control.new()  
	spacer.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	header_hbox.add_child(spacer)  
	  
	# Expand/collapse button  
	var expand_button = TextureButton.new()  
	expand_button.set_toggle_mode(true)  
	expand_button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowRight", "EditorIcons"))  
	expand_button.set_texture_pressed(EditorInterface.get_editor_theme().get_icon("GuiTreeArrowDown", "EditorIcons"))  
	expand_button.set_stretch_mode(TextureButton.STRETCH_KEEP_ASPECT_CENTERED)  
	expand_button.set_custom_minimum_size(Vector2(24, 24))  
	expand_button.set_h_size_flags(Control.SIZE_SHRINK_END)  
	expand_button.set_mouse_filter(Control.MOUSE_FILTER_STOP)  
	header_hbox.add_child(expand_button)  
	  
	# Delete button  
	var delete_button = TextureButton.new()  
	delete_button.set_texture_normal(EditorInterface.get_editor_theme().get_icon("Remove", "EditorIcons"))  
	delete_button.set_stretch_mode(TextureButton.STRETCH_KEEP_CENTERED)  
	delete_button.set_custom_minimum_size(Vector2(16, 16))  
	delete_button.set_h_size_flags(Control.SIZE_SHRINK_END)  
	delete_button.set_mouse_filter(Control.MOUSE_FILTER_STOP)  
	header_hbox.add_child(delete_button)  
	  
	header_panel.add_child(header_hbox)  
	vbox.add_child(header_panel)  
	  
	# Text input area  
	var margin_container = MarginContainer.new()  
	margin_container.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	margin_container.add_theme_constant_override("margin_left", 10)  
	margin_container.add_theme_constant_override("margin_right", 10)  
	margin_container.add_theme_constant_override("margin_top", 5)  
	margin_container.add_theme_constant_override("margin_bottom", 5)  
	  
	var text_input = TextEdit.new()  
	text_input.placeholder_text = "Enter choice..."  
	text_input.custom_minimum_size = Vector2(200, 60)  
	text_input.set_h_size_flags(Control.SIZE_EXPAND_FILL)  
	text_input.set_line_wrapping_mode(TextEdit.LINE_WRAPPING_BOUNDARY)  
	text_input.hide()  # Start hidden  
	  
	margin_container.add_child(text_input)  
	vbox.add_child(margin_container)  
	  
	# Store references for button functionality  
	expand_button.set_meta("text_input", text_input)  
	delete_button.set_meta("container", vbox)  
	  
	# Connect signals  
	if not expand_button.is_connected("toggled", _on_expand_button_toggled):  
		expand_button.connect("toggled", _on_expand_button_toggled.bind(expand_button))  
	  
	if not delete_button.is_connected("pressed", _on_delete_button_pressed):  
		delete_button.connect("pressed", _on_delete_button_pressed.bind(delete_button))  
	  
	event_sheet.add_child(vbox)  
  
