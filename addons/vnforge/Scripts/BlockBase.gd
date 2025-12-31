#
#@tool
#extends MarginContainer
#
#@onready var expand_button: TextureButton = $VBoxContainer/PanelContainer/HBoxContainer/ExpandButton
#@onready var delete_button: TextureButton = $VBoxContainer/PanelContainer/HBoxContainer/DeleteButton
#@onready var text_edit: TextEdit = $VBoxContainer/MarginContainer/TextEdit
#@onready var line_edit: LineEdit = $VBoxContainer/MarginContainer/LineEdit
#func _ready():
	### Defer the connections until the node is fully in the scene and running
	#call_deferred("_setup_connections")
#
#func _setup_connections():
	#if not expand_button or not delete_button or not text_edit or not line_edit:
		#push_warning("Missing nodes in event block!")
		#return
	#
	### Connect with duplicate prevention
	#if not expand_button.is_connected("toggled", _on_expand_toggled):
		#expand_button.toggled.connect(_on_expand_toggled)
	#if not delete_button.is_connected("pressed", _on_delete_pressed):
		#delete_button.pressed.connect(_on_delete_pressed)
	#
	#print("Connections set up for block:", name)
#
#func _on_expand_toggled(pressed: bool):
	#text_edit.visible = pressed
	#var icon_name = "GuiTreeArrowDown" if pressed else "GuiTreeArrowRight"
	#expand_button.texture_normal = EditorInterface.get_editor_theme().get_icon(icon_name, "EditorIcons")
	#print("Expand toggled:", pressed)
#
#func _on_delete_pressed():
	#print("Delete pressed — removing block:", name)
	#queue_free()
	
	
	
@tool
extends MarginContainer

@onready var expand_button: TextureButton = $VBoxContainer/PanelContainer/HBoxContainer/ExpandButton
@onready var delete_button: TextureButton = $VBoxContainer/PanelContainer/HBoxContainer/DeleteButton

var text_edit: TextEdit = null
var line_edit: LineEdit = null
var editable_control: Control = null

func _ready():
	call_deferred("_setup_connections")

func _setup_connections():
	if not expand_button or not delete_button:
		push_error("Missing buttons in event block!")
		return
	
	# Safely find the editable controls — no error if one is missing
	text_edit = $VBoxContainer/MarginContainer.get_node_or_null("TextEdit") as TextEdit
	line_edit = $VBoxContainer/MarginContainer.get_node_or_null("LineEdit") as LineEdit
	
	# Pick whichever one exists
	if text_edit:
		editable_control = text_edit
	elif line_edit:
		editable_control = line_edit
	else:
		push_error("No TextEdit or LineEdit found in block!")
		return
	
	editable_control.visible = false  # Start collapsed
	
	# Connect buttons
	expand_button.toggled.connect(_on_expand_toggled)
	delete_button.pressed.connect(_on_delete_pressed)
	
	print("Connections set up for block:", name, "using", editable_control.get_class())

func _on_expand_toggled(pressed: bool):
	if editable_control:
		editable_control.visible = pressed
	
	var icon_name = "GuiTreeArrowDown" if pressed else "GuiTreeArrowRight"
	expand_button.texture_normal = EditorInterface.get_editor_theme().get_icon(icon_name, "EditorIcons")

func _on_delete_pressed():
	print("Delete pressed — removing block:", name)
	queue_free()
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
