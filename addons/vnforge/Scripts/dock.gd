@tool
extends Control

var drop_indicator: Control = null
var current_drop_index: int = -1
var character_sheet_instance: Window = null
var original_margins: Dictionary = {}

const VISUAL_NOVEL_TEMPLATE = preload("res://addons/vnforge/template/VisualNovelScene.tscn")
const GENERATED_SCENES_PATH = "res://generated_scenes/"
const DIALOGUE_BLOCK_SCENE = preload("res://addons/vnforge/Scenes/DialogueBlock.tscn")
const CHOICE_BLOCK_SCENE    = preload("res://addons/vnforge/Scenes/ChoiceBlock.tscn")
const BACKGROUND_BLOCK_SCENE = preload("res://addons/vnforge/Scenes/BackgroundBlock.tscn")
const MUSIC_BLOCK_SCENE = preload("res://addons/vnforge/Scenes/MusicBlock.tscn")
const CHARACTER_BLOCK_SCENE = preload("res://addons/vnforge/Scenes/CharacterBlock.tscn")

@onready var event_sheet: VBoxContainer = $PanelContainer2/MainVBox/MainHSplit/CenterRightHSplit/EventSheetScroll/PanelContainer/EventSheetWrapper/EventSheetVBox
@onready var event_sheet_scroll: ScrollContainer = $PanelContainer2/MainVBox/MainHSplit/CenterRightHSplit/EventSheetScroll
@onready var generate_dialog: ConfirmationDialog = $GenerateDialog
@onready var scene_name_edit: LineEdit = generate_dialog.get_node("SceneNameEdit")
@onready var character_sheet_button: Button = $PanelContainer2/MainVBox/PanelContainer/Toolbar/CharacterSheetButton
@onready var character_sheet_scene: PackedScene = preload("res://addons/vnforge/Scenes/CharacterSheet.tscn")
@onready var music_btn: Button = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer3/MarginContainer/AddMusicButton
@onready var character_btn: Button = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer2/MarginContainer/CharacterButton


func _ready():
	setup_component_buttons()
	
	# Setup drag forwarding on the event sheet
	event_sheet.set_drag_forwarding(
		_get_drag_data,
		_can_drop_data,
		_drop_data
	)

func setup_component_buttons():
	var generate_btn = $PanelContainer2/MainVBox/PanelContainer/Toolbar/GenerateButton
	var dialogue_btn = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer/MarginContainer/GenerateDialogueButton
	var choice_btn    = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer/MarginContainer/GenerateChoiceButton
	var new_scene_btn = $PanelContainer2/MainVBox/PanelContainer/Toolbar/Newbutton
	var background_btn = $PanelContainer2/MainVBox/MainHSplit/PanelContainer/LeftPanel/ComponentTabs/ComponentsTab/VBoxContainer/HBoxContainer3/MarginContainer/AddBackgroundButton
	
	dialogue_btn.tooltip_text = "Add a dialogue box to the visual novel"
	choice_btn.tooltip_text    = "Add a choice"
	background_btn.tooltip_text = "Change background image"
	
	generate_btn.pressed.connect(_on_generate_button_pressed)
	new_scene_btn.pressed.connect(_on_new_scene_pressed)
	dialogue_btn.pressed.connect(_on_dialogue_button_pressed)
	choice_btn.pressed.connect(_on_choice_button_pressed)
	background_btn.pressed.connect(_on_background_button_pressed)
	character_sheet_button.pressed.connect(_on_character_sheet_pressed)
	music_btn.pressed.connect(_on_music_button_pressed)
	character_btn.pressed.connect(_on_character_button_pressed)

func _on_character_button_pressed():
	_add_block(CHARACTER_BLOCK_SCENE)
	
func _on_character_sheet_pressed():
	if character_sheet_instance == null or not is_instance_valid(character_sheet_instance):
		character_sheet_instance = character_sheet_scene.instantiate() as Window
		add_child(character_sheet_instance)
		character_sheet_instance.popup_centered()
	else:
		character_sheet_instance.popup_centered()
		character_sheet_instance.raise()
		
func _on_generate_button_pressed():
	scene_name_edit.text = "test_scene"  # default name
	generate_dialog.popup_centered()

func _on_music_button_pressed():
	_add_block(MUSIC_BLOCK_SCENE)
	
func _on_generate_dialog_confirmed():
	var scene_name = scene_name_edit.text.strip_edges()
	if scene_name.is_empty():
		scene_name = "test_scene"
	if not scene_name.ends_with(".tscn"):
		scene_name += ".tscn"
	
	var save_path = GENERATED_SCENES_PATH + scene_name
	
	if FileAccess.file_exists(save_path):
		var overwrite_dialog = ConfirmationDialog.new()
		overwrite_dialog.dialog_text = "Scene '" + scene_name + "' already exists. Overwrite?"
		overwrite_dialog.get_ok_button().text = "Overwrite"
		overwrite_dialog.get_cancel_button().text = "Cancel"
		overwrite_dialog.confirmed.connect(func(): _generate_scene(save_path))
		overwrite_dialog.canceled.connect(overwrite_dialog.queue_free)
		add_child(overwrite_dialog)
		overwrite_dialog.popup_centered()
	else:
		_generate_scene(save_path)

func _generate_scene(save_path: String):
	var commands: Array = []
	
	var event_sheet = get_event_sheet()
	if not event_sheet:
		return
	
	# Ensure the generated_scenes folder exists
	var dir = DirAccess.open("res://")
	if dir.make_dir_recursive("res://generated_scenes") != OK:
		push_error("VNForge: Failed to create generated_scenes folder!")
		return
	
	# Collect commands from blocks
	for block in event_sheet.get_children():
		if not block is MarginContainer:
			continue
		
		var header_label = block.get_node_or_null("VBoxContainer/PanelContainer/HBoxContainer/Label") as Label
		if not header_label:
			continue
		
		var block_type = header_label.text.strip_edges()
		
		match block_type:
			"Background":
				var line_edit = block.find_child("LineEdit", true, false) as LineEdit
				if line_edit and not line_edit.text.is_empty():
					commands.append({
						"type": "background",
						"path": line_edit.text.strip_edges()
					})
			"Music":
				var line_edit = block.find_child("LineEdit", true, false) as LineEdit
				if line_edit and not line_edit.text.is_empty():
					commands.append({
						"type": "music",
						"path": line_edit.text.strip_edges()
				})
			
			"Sound":
				var line_edit = block.find_child("LineEdit", true, false) as LineEdit
				if line_edit and not line_edit.text.is_empty():
					commands.append({
						"type": "sound",
						"path": line_edit.text.strip_edges()
					})
			"Dialogue":
				var text_edit = block.find_child("TextEdit", true, false) as TextEdit
				if text_edit:
					var current_speaker: String = ""
					var lines = text_edit.text.split("\n")
					
					for line in lines:
						var trimmed = line.strip_edges()
						if trimmed.begins_with("#"):
							current_speaker = trimmed.substr(1).strip_edges()
						elif not trimmed.is_empty():
							var speaker_color = CharacterManager.get_color(current_speaker)
							commands.append({
								"type": "dialogue",
								"speaker": current_speaker,
								"text": trimmed,
								"color": speaker_color.to_html(false)
							})
						else:
							# Optional: add blank line for spacing
							var speaker_color = CharacterManager.get_color(current_speaker)

							commands.append({
								"type": "dialogue",
								"speaker": current_speaker,
								"text": "",
								"color": speaker_color.to_html(false)
							})
						
			
			"Choice":
				var line_edit = block.find_child("LineEdit", true, false) as LineEdit
				if line_edit:
					commands.append({
						"type": "dialogue",
						"text": "[Choice] " + line_edit.text.strip_edges()
				})
			"Character":
				var name_input = block.find_child("CharacterName", true, false) as LineEdit # first LineEdit = name
				var expr_input = block.find_child("Expression", true, false) as LineEdit # second lineedit
				var pos_option = block.find_child("PositionOption", true, false) as OptionButton
				
				if name_input and expr_input and pos_option:
					var char_name = name_input.text.strip_edges().to_lower()
					var expression = expr_input.text.strip_edges().to_lower()
					if expression.is_empty():
						expression = "normal"
					var position = ["left", "center","right"][pos_option.selected]
					
					commands.append({
						"type": "character",
						"name": char_name,
						"experession": expression,
						"position": position
					})
	
	if commands.is_empty():
		push_warning("No commands to generate!")
		return
	
	# Instance template
	var generated_scene_root = VISUAL_NOVEL_TEMPLATE.instantiate()
	var manager = generated_scene_root as Control
	manager.commands = commands
	
	# Set initial background
	var bg_node = generated_scene_root.find_child("Background", true, false) as TextureRect
	if bg_node:
		var bg_path: String = "res://addons/vnforge/template/assets/backgrounds/bg_uni.jpg"  # fallback
		for cmd in commands:
			if cmd.type == "background" and cmd.has("path") and not cmd.path.is_empty():
				bg_path = cmd.path
				break
		
		var tex = load(bg_path)
		if tex:
			bg_node.texture = tex
	
	# Save
	var packed_scene = PackedScene.new()
	packed_scene.pack(generated_scene_root)
	
	if ResourceSaver.save(packed_scene, save_path) != OK:
		push_error("Failed to save at " + save_path)
		return
	
	print("VNForge: Generated scene at " + save_path)
	EditorInterface.open_scene_from_path(save_path)
	
	## Force filesystem refresh so the new file/folder appears immediately
	EditorInterface.get_resource_filesystem().scan()

func _on_background_button_pressed():
	_add_block(BACKGROUND_BLOCK_SCENE)

func _on_new_scene_pressed():
	pass

func _on_dialogue_button_pressed():
	_add_block(DIALOGUE_BLOCK_SCENE)

func _on_choice_button_pressed():
	_add_block(CHOICE_BLOCK_SCENE)

	
func _add_block(block_scene: PackedScene):  
	if not event_sheet:  
		push_error("EventSheetVBox not found!")  
		return  
	  
	var block = block_scene.instantiate()  
	  
	# CRITICAL: Ensure block can receive drag events  
	block.mouse_filter = Control.MOUSE_FILTER_PASS  
	  
	# Also ensure all child controls don't block drag events  
	_setup_block_for_dragging(block)  
	  
	event_sheet.add_child(block)  
	
func _setup_block_for_dragging(block: MarginContainer):  
	# Recursively set mouse filters for all child controls  
	var stack = [block]  
	while stack.size() > 0:  
		var current = stack.pop_back()  
		if current is Control:  
			# Allow mouse events to pass through to parent for drag detection  
			current.mouse_filter = Control.MOUSE_FILTER_PASS  
		  
		for child in current.get_children():  
			stack.append(child)

# ================= Drag and Drop =================

func _get_drag_data(at_position: Vector2) -> Variant:
	var block = _get_block_under_mouse(at_position)
	if not block: 
		return null
		
	var preview = block.duplicate()
	preview.modulate.a = 0.6
	set_drag_preview(preview)
	
	return {"type": "event_block", "block": block}

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary or data.get("type") != "event_block":
		_hide_drop_indicator()
		return false
		
	var target_block = _get_block_under_mouse(at_position)
	if not target_block:
		_hide_drop_indicator()
		return false
		
	var insert_index = target_block.get_index()
	if at_position.y > target_block.size.y / 2:
		insert_index += 1
		
	_show_drop_indicator(insert_index)
	return true

func _drop_data(at_position: Vector2, data: Variant) -> void:
	_hide_drop_indicator()
	
	var dragged_block: MarginContainer = data.block
	var target_block = _get_block_under_mouse(at_position)
	if not target_block or target_block == dragged_block:
		return
	
	var insert_index = target_block.get_index()
	if at_position.y > target_block.size.y / 2:
		insert_index += 1
	
	event_sheet.move_child(dragged_block, insert_index)

func _get_block_under_mouse(at_position: Vector2) -> MarginContainer:
	var mouse_pos = get_viewport().get_mouse_position()
	
	for i in range(event_sheet.get_child_count() - 1, -1, -1):
		var child = event_sheet.get_child(i)
		if child is MarginContainer:
			var global_rect = child.get_global_rect()
			if global_rect.has_point(mouse_pos):
				return child
	return null

# ====================== DROP INDICATOR ======================
func _show_drop_indicator(index: int):  
	if current_drop_index == index:  
		return  
	  
	_hide_drop_indicator()  
	current_drop_index = index  
	  
	if drop_indicator == null:  
		drop_indicator = ColorRect.new()  
		drop_indicator.color = Color(0.2, 0.7, 1.0, 0.3)  # More transparent blue  
		drop_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE  
		drop_indicator.size = Vector2(0, 6)  # Taller space (was 20)  
		  
		# Add a prominent colored line in the center  
		var drop_line = ColorRect.new()  
		drop_line.color = Color(0.1, 0.5, 1.0, 0.8)  # Brighter blue line  
		drop_line.mouse_filter = Control.MOUSE_FILTER_IGNORE  
		drop_line.size = Vector2(event_sheet_scroll.size.x - 40, 4)  # 4px tall line  
		#drop_line.position = Vector2(20, 18)  # Centered in 40px zone  
		drop_indicator.add_child(drop_line)  
	  
	# Add spacing effect by temporarily adjusting neighboring blocks  
	_add_drop_spacing(index)  
	  
	# Insert the drop indicator at the correct position in event_sheet  
	if index >= event_sheet.get_child_count():  
		event_sheet.add_child(drop_indicator)  
	else:  
		event_sheet.add_child(drop_indicator)  
		event_sheet.move_child(drop_indicator, index)  
	  
	# Position the indicator  
	drop_indicator.position = Vector2(10, 0)  
	drop_indicator.size.x = event_sheet_scroll.size.x - 20

func _add_drop_spacing(index: int):  
	original_margins.clear()  
	for i in range(event_sheet.get_child_count()):  
		var child = event_sheet.get_child(i)  
		if child is MarginContainer:  
			# Store original margins before modifying  
			original_margins[child] = {  
				"margin_top": child.get_theme_constant("margin_top"),  
				"margin_bottom": child.get_theme_constant("margin_bottom")  
			}  
			  
			if i == index - 1:  
				child.add_theme_constant_override("margin_bottom", 4)  
			elif i == index:  
				child.add_theme_constant_override("margin_top", 4)  

func _hide_drop_indicator():  
	if drop_indicator:  
		drop_indicator.queue_free()  
		drop_indicator = null  
	  
	# Restore original margins instead of removing all overrides  
	for child in event_sheet.get_children():  
		if child is MarginContainer and child in original_margins:  
			var margins = original_margins[child]  
			child.add_theme_constant_override("margin_top", margins.margin_top)  
			child.add_theme_constant_override("margin_bottom", margins.margin_bottom)  
	  
	original_margins.clear()  
	current_drop_index = -1
	
# ====================== Helper ======================

func get_event_sheet() -> VBoxContainer:
	var sheet = find_child("EventSheetVBox", true, false)
	if not sheet:
		push_error("EventSheetVBox not found! Check node name and hierarchy.")
	return sheet
	
	
	
	
