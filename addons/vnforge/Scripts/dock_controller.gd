@tool
extends Control

var characters = ["Narration", "Hero", "Villain", "Sidekick", "John Wick", "Venitious Smaladorious"]

@onready var timeline_container = $MainVBox/ScrollContainer/TimelineContainer
@onready var timeline_btn = $MainVBox/PanelContainer/HBoxContainer/TimelineButton
@onready var dialogue_btn = $MainVBox/PanelContainer/HBoxContainer/DialogueButton
@onready var add_char_btn = $MainVBox/PanelContainer/HBoxContainer/AddCharButton
@onready var character_list = $MainSplit/CharacterSidebar/CharacterVBox/CharacterListScroll/CharacterList
@onready var new_char_panel = $MainSplit/CharacterSidebar/CharacterVBox/NewCharPanel
@onready var display_name_input = $MainSplit/CharacterSidebar/CharacterVBox/NewCharPanel/InputsVBox/DisplayNameInput
@onready var internal_name_input = $MainSplit/CharacterSidebar/CharacterVBox/NewCharPanel/InputsVBox/InternalNameInput
@onready var confirm_add_btn = $MainSplit/CharacterSidebar/CharacterVBox/NewCharPanel/InputsVBox/HBoxContainer/ConfirmAddButton
@onready var cancel_btn = $MainSplit/CharacterSidebar/CharacterVBox/NewCharPanel/InputsVBox/HBoxContainer/CancelButton

var selected_row: PanelContainer = null
var dragged_row: PanelContainer = null
var drop_indicator: PanelContainer = null
var original_modulate: Color
var drag_offset: Vector2 = Vector2.ZERO
var original_position: Vector2 = Vector2.ZERO

func _ready():
	
	timeline_btn.pressed.connect(_on_new_timeline)
	dialogue_btn.pressed.connect(_on_add_dialogue)
	dialogue_btn.disabled = true
	
	add_char_btn.pressed.connect(_on_add_character)

	add_char_btn.pressed.connect(show_new_character_panel)
	confirm_add_btn.pressed.connect(confirm_new_character)
	cancel_btn.pressed.connect(hide_new_character_panel)

func show_new_character_panel():
	new_char_panel.visible = true
	display_name_input.text = ""
	internal_name_input.text = ""
	display_name_input.grab_focus()
	
func hide_new_character_panel():
	new_char_panel.visible = false
	
func confirm_new_character():
	var display = display_name_input.text.strip_edges()
	var internal = internal_name_input.text.strip_edges()
	
	if display == "":
		display = "New Character"
		
	if internal == "":
		internal = display.to_lower().replace(" ", "_")
		
	var char_entry = create_character_entry(display, internal)
	character_list.add_child(char_entry)
	
	update_character_dropdowns()
	hide_new_character_panel()
	
func _on_new_timeline():
	print("New Timeline")
	for child in timeline_container.get_children():
		child.queue_free()
	dialogue_btn.disabled = false

	var placeholder = Label.new()
	placeholder.text = "Empty timeline ready!\nClick 'Add Dialogue' to start."
	placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	placeholder.add_theme_font_size_override("font_size", 20)
	placeholder.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	placeholder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	timeline_container.add_child(placeholder)

func _on_add_dialogue():
	print("Adding dialogue")

	# Remove placeholder if present
	if timeline_container.get_child_count() > 0 and timeline_container.get_child(0) is Label:
		timeline_container.get_child(0).queue_free()

	var row = PanelContainer.new()
	row.custom_minimum_size.y = 70
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.18, 0.22)
	style.set_border_width_all(1)
	style.border_color = Color(0.3, 0.3, 0.35)
	style.set_corner_radius_all(6)
	row.add_theme_stylebox_override("panel", style)
	
	var hbox = HBoxContainer.new()
	hbox.custom_minimum_size.y = 60
	hbox.add_theme_constant_override("separation", 20)
	row.add_child(hbox)

	# Character dropdown
	var char_dropdown = OptionButton.new()
	char_dropdown.custom_minimum_size.x = 150
	for char_name in characters:
		char_dropdown.add_item(char_name)
	char_dropdown.select(0)
	hbox.add_child(char_dropdown)

	# Main content
	var content_hbox = HBoxContainer.new()
	content_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(content_hbox)

	var type_label = Label.new()
	type_label.text = "[Dialogue]"
	type_label.custom_minimum_size.x = 100
	type_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	content_hbox.add_child(type_label)


	var text = LineEdit.new()
	text.placeholder_text = "Enter dialogue text here..."
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_hbox.add_child(text)

	# Sync dropdown ↔ speaker
	#char_dropdown.item_selected.connect(func(index):
		#speaker.text = characters[index]
	#)
	#speaker.text_changed.connect(func(new_text):
		#var index = characters.find(new_text)
		#if index != -1:
			#char_dropdown.select(index)
	#)

	# Delete button
	var delete_btn = Button.new()
	delete_btn.text = "X"
	delete_btn.custom_minimum_size = Vector2(40, 40)
	delete_btn.focus_mode = Control.FOCUS_NONE
	delete_btn.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	hbox.add_child(delete_btn)

	delete_btn.pressed.connect(func():
		if row == selected_row:
			selected_row = null
		row.queue_free()
	)

	# Selection
	row.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			select_row(row)
	)

	# Drag to reorder setup
	setup_drag(row)

	# Insert after selected or at end
	if selected_row != null and selected_row.get_parent() == timeline_container:
		var insert_index = selected_row.get_index() + 1
		timeline_container.add_child(row)
		timeline_container.move_child(row, insert_index)
	else:
		timeline_container.add_child(row)

	select_row(row)


func select_row(row: PanelContainer):
	#deselect previous
	if selected_row != null:
		selected_row.modulate = Color(1, 1, 1)
		
	# Select new
	selected_row = row
	selected_row.modulate = Color(1.3, 1.1, 0.8) # light yellow highlight


func move_row(row: PanelContainer, direction: int):
	var current_index = row.get_index()
	var new_index = current_index + direction

	if new_index < 0 or new_index >= timeline_container.get_child_count():
		return  # Can't move beyond bounds

	timeline_container.move_child(row, new_index)

func setup_drag(row: PanelContainer):
	# Make row draggable
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_drag(row, event.position)
			else:
				end_drag()
			elif event is InputEventMouseMotion and dragged_row == row:
				update_drag(event.position)
		)

func start_drag(row: PanelContainer, grab_position: Vector2):
	dragged_row = row
	original_modulate = row.modulate
	row.modulate = Color(1.3, 1.3, 1.5)  # Lift effect
	
	# Calculate offset so row follows mouse exactly where grabbed
	drag_offset = grab_position
	original_position = row.position
	
	# Create drop indicator
	drop_indicator = PanelContainer.new()
	drop_indicator.custom_minimum_size.y = 4
	var ind_style = StyleBoxFlat.new()
	ind_style.bg_color = Color(0.2, 0.8, 1, 1)
	drop_indicator.add_theme_stylebox_override("panel", ind_style)
	timeline_container.add_child(drop_indicator)
	drop_indicator.visible = false

func update_drag(mouse_position: Vector2):
	if dragged_row == null:
		return
		
	#Follow Mouse with offset
	dragged_row.position = original_position + (get_global_mouse_position() - dragged_row.get_global_position() - drag_offset)

	var local_mouse = timeline_container.get_local_mouse_position()
	var closest_index = -1
	var closest_dist = INF

	for i in timeline_container.get_child_count():
		var child = timeline_container.get_child(i)
		if child == dragged_row or child == drop_indicator:
			continue
		var child_rect = child.get_rect()
		var center_y = child_rect.position.y + child_rect.size.y / 2
		var dist = abs(local_mouse.y - center_y)
		if dist < closest_dist:
			closest_dist = dist
			closest_index = i

	if closest_index != -1:
		var target_child = timeline_container.get_child(closest_index)
		var target_rect = target_child.get_rect()
		var indicator_y = target_rect.position.y
		if local_mouse.y > target_rect.position.y + target_rect.size.y / 2:
			indicator_y += target_rect.size.y
		drop_indicator.position = Vector2(0, indicator_y)
		drop_indicator.size.x = timeline_container.size.x
		drop_indicator.visible = true
	else:
		drop_indicator.visible = false

func end_drag():
	if dragged_row == null:
		return

# Find drop position and reorder
	if drop_indicator != null and drop_indicator.visible:
		var drop_y = drop_indicator.position.y
		var new_index = 0
		for i in timeline_container.get_child_count():
			var child = timeline_container.get_child(i)
			if child == dragged_row or child == drop_indicator:
				continue
			if child.position.y + child.size.y / 2 > drop_y:
				break
			new_index += 1

		timeline_container.move_child(dragged_row, new_index)

	# Reset visual
	dragged_row.modulate = original_modulate
	dragged_row.position = original_position
	
	if drop_indicator != null:
		drop_indicator.queue_free()
		drop_indicator = null
	dragged_row = null
	drag_offset = Vector2.ZERO
	
	#-----------------Character Window-------------------#
	
func _on_add_character():
	print("Adding new character")

	var char_entry = PanelContainer.new()
	char_entry.custom_minimum_size.y = 80

	var entry_style = StyleBoxFlat.new()
	entry_style.bg_color = Color(0.15, 0.15, 0.18)
	entry_style.set_border_width_all(1)
	entry_style.border_color = Color(0.3, 0.3, 0.35)
	entry_style.set_corner_radius_all(6)
	char_entry.add_theme_stylebox_override("panel", entry_style)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 15)
	hbox.custom_minimum_size.y = 70
	char_entry.add_child(hbox)

	# Placeholder icon (Godot icon)
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(64, 64)
	icon.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.texture = preload("res://icon.svg")
	hbox.add_child(icon)

	var name_vbox = VBoxContainer.new()
	name_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(name_vbox)

	var display_name = LineEdit.new()
	display_name.placeholder_text = "Display Name (e.g., Hero)"
	display_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_vbox.add_child(display_name)

	var internal_name = LineEdit.new()
	internal_name.placeholder_text = "Internal Name (e.g., hero)"
	internal_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_vbox.add_child(internal_name)

	# Delete button
	var delete_char_btn = Button.new()
	delete_char_btn.text = "X"
	delete_char_btn.custom_minimum_size.x = 40
	delete_char_btn.focus_mode = Control.FOCUS_NONE
	hbox.add_child(delete_char_btn)

	delete_char_btn.pressed.connect(func():
		char_entry.queue_free()
		update_character_dropdowns()
	)

	# Default names
	var count = character_list.get_child_count() + 1
	display_name.text = "Character " + str(count)
	internal_name.text = "character_" + str(count)

	character_list.add_child(char_entry)

	update_character_dropdowns()

func create_character_entry(display_name: String, internal_name: String) -> PanelContainer:
		var char_entry = PanelContainer.new()
		char_entry.custom_minimum_size.y = 80
		
		var entry_style = StyleBoxFlat.new()
		entry_style.bg_color = Color(0.15, 0.15, 0.18)
		entry_style.set_border_width_all(1)
		entry_style.border_color = Color(0.3, 0.3, 0.35)
		entry_style.set_corner_radius_all(6)
		char_entry.add_theme_stylebox_override("panel", entry_style)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 15)
		hbox.custom_minimum_size.y = 70
		char_entry.add_child(hbox)
		
		# Placeholder icon
		var icon = TextureRect.new()
		icon.custom_minimum_size = Vector2(64, 64)
		icon.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.texture = preload("res://icon.svg")
		hbox.add_child(icon)
		
		# Name fields (editable)
		var name_vbox = VBoxContainer.new()
		name_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(name_vbox)
		
		var display_edit = LineEdit.new()
		display_edit.text = display_name
		display_edit.placeholder_text = "Display Name"
		display_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_vbox.add_child(display_edit)
		
		var internal_edit = LineEdit.new()
		internal_edit.text = internal_name
		internal_edit.placeholder_text = "Internal Name"
		internal_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_vbox.add_child(internal_edit)
		
		# Live update dropdowns when names change
		display_edit.text_changed.connect(func(new_text):
			update_character_dropdowns()
		)
		internal_edit.text_changed.connect(func(new_text):
			update_character_dropdowns()
		)
		
		# Delete button
		var delete_btn = Button.new()
		delete_btn.text = "X"
		delete_btn.custom_minimum_size.x = 40
		delete_btn.focus_mode = Control.FOCUS_NONE
		delete_btn.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
		hbox.add_child(delete_btn)
		
		delete_btn.pressed.connect(func():
			char_entry.queue_free()
			update_character_dropdowns()
		)
		
		return char_entry
		
	
func update_characters_list():
	characters.clear()
	for child in character_list.get_children():
		if child.get_child_count() > 0:
			var display = child.get_child(0).get_child(1).get_child(0).text
			if display != "":
				characters.append(display)
	
	
func update_character_dropdowns():
	# Rebuild the characters array from current entries
	characters.clear()
	characters.append("Narration")  # Always have narration

	for entry in character_list.get_children():
		if entry.get_child_count() > 0:
			var display_field = entry.get_child(0).get_child(1).get_child(0)  # LineEdit for display name
			var name = display_field.text.strip_edges()
			if name != "":
				characters.append(name)
			else:
				characters.append("Unnamed Character")

	# Update every dialogue row's dropdown
	for row in timeline_container.get_children():
		if row.get_child_count() > 0:
			var row_hbox = row.get_child(0)
			if row_hbox.get_child_count() > 0:
				var dropdown = row_hbox.get_child(0)
				if dropdown is OptionButton:
					var selected_index = dropdown.selected
					var selected_text = dropdown.get_item_text(selected_index) if selected_index != -1 else "Narration"

					dropdown.clear()
					for char_name in characters:
						dropdown.add_item(char_name)

					# Try to re-select previous
					var new_index = characters.find(selected_text)
					if new_index != -1:
						dropdown.select(new_index)
					else:
						dropdown.select(0)
	
	
	
	
	
	
	
	
	
	
	
