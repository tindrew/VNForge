#@tool
#extends Window
#@onready var name_input: LineEdit = $MarginContainer/MainVBox/ScrollContainer/HBoxContainer/NameInput
#@onready var character_list: VBoxContainer = $MarginContainer/MainVBox/ScrollContainer/CharacterList
#var characters: Array[String] = []  # Just names for now
#
#func _ready():
	#load_characters()
	#refresh_list()
	#
	#close_requested.connect(queue_free)
#
#func _on_add_character_pressed():
	#var char_name = name_input.text.strip_edges()
	#if char_name.is_empty():
		#return
	#
	#if characters.has(char_name):
		#push_warning("Character '" + char_name + "' already exists!")
		#return
	#
	#characters.append(char_name)
	#name_input.text = ""
	#refresh_list()
	#save_characters()
#
#func refresh_list():
	## Clear existing entries
	#for child in character_list.get_children():
		#child.queue_free()
	#
	#for char_name in characters:
		#var entry = HBoxContainer.new()
		#entry.alignment = BoxContainer.ALIGNMENT_BEGIN
		#
		#var label = Label.new()
		#label.text = char_name
		#label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		#entry.add_child(label)
		#
		#var remove_btn = Button.new()
		#remove_btn.text = "Remove"
		#remove_btn.pressed.connect(_on_remove_character.bind(char_name))
		#entry.add_child(remove_btn)
		#
		#character_list.add_child(entry)
#
#func _on_remove_character(char_name: String):
	#characters.erase(char_name)
	#refresh_list()
	#save_characters()
#
## Simple persistence — saves to a file so characters persist between sessions
#func save_characters():
	#var file = FileAccess.open("user://vnforge_characters.save", FileAccess.WRITE)
	#if file:
		#file.store_var(characters)
		#file.close()
#
#func load_characters():
	#var file = FileAccess.open("user://vnforge_characters.save", FileAccess.READ)
	#if file:
		#characters = file.get_var()
		#file.close()
	#else:
		#characters = []


#@tool
#extends Window
#@onready var name_input: LineEdit = $MarginContainer/MainVBox/HBoxContainer/NameInput
#@onready var color_picker: ColorPickerButton = $MarginContainer/MainVBox/HBoxContainer/ColorPicker
#@onready var character_list: VBoxContainer = $MarginContainer/MainVBox/ScrollContainer/CharacterList
#
#var characters: Array[Dictionary] = []  # {"name": Sttring, "color": Color}
#
#func _ready():
	#close_requested.connect(queue_free)
	## save load only if singleton is ready
	#if CharacterManager and CharacterManager.has_method("load"):
		#CharacterManager.load()
	#refresh_list()
	#
	##close_requested.connect(queue_free)
#
#func _on_add_character_pressed():
	#var char_name = name_input.text.strip_edges()
	#if char_name.is_empty():
		#return
	#
	#if CharacterManager and CharacterManager.has_character("has_character") and CharacterManager.has_character(char_name):
		#push_warning("Character '" + char_name + "' already exists!")
		#return
	#
	#if CharacterManager and	CharacterManager.has_method("add_character"):
		#CharacterManager.add_character(char_name, color_picker.color)
		#
	#name_input.text = ""
	#refresh_list()
#
#func refresh_list():
	## Clear existing entries
	#for child in character_list.get_children():
		#child.queue_free()
	#
	#for char_data in CharacterManager.characters:
		#var entry = HBoxContainer.new()
		#
		### Color swatch
		#var swatch = ColorRect.new()
		#swatch.color = char_data.color
		#swatch.custom_minimum_size = Vector2(30, 30)
		#entry.add_child(swatch)
		#
		### Name Label
		#var label = Label.new()
		#label.text = char_data.name
		#label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		#entry.add_child(label)
		#
		#var remove_btn = Button.new()
		#remove_btn.text = "Remove"
		#remove_btn.pressed.connect(_on_remove_character.bind(char_data.name))
		#entry.add_child(remove_btn)
		#
		#character_list.add_child(entry)
#
#func _on_remove_character(char_name: String):
	#CharacterManager.remove_character(char_name)		
	#refresh_list()
	#
#func _exit_tree():
	#CharacterManager.save()

# Simple persistence — saves to a file so characters persist between sessions
#func save_characters():
	#var save_data = []
	#for c in characters:
		#save_data.append({
			#"name": c.name,
			#"color": c.color.to_html() # Save as hex string
		#})
		#
	#var file = FileAccess.open("user://vnforge_characters.save", FileAccess.WRITE)
	#if file: 
		#file.store_var(save_data)
		#file.close()

#func load_characters():
	#var file = FileAccess.open("user://vnforge_characters.save", FileAccess.READ)
	#if file:
		#var loaded = file.get_var()
		#characters = []
		#for data in loaded:
			#_CharacterManager.add_character(char_name, color_picker.color)
#
		#file.close()
	#else:
		#characters = []
		
@tool
extends Window

@onready var name_input: LineEdit = $MarginContainer/MainVBox/HBoxContainer/NameInput
@onready var color_picker: ColorPickerButton = $MarginContainer/MainVBox/HBoxContainer/ColorPicker
@onready var character_list: VBoxContainer = $MarginContainer/MainVBox/ScrollContainer/CharacterList

func _ready():
	close_requested.connect(queue_free)
	
	# Safe load
	if CharacterManager:
		CharacterManager.load()
	
	refresh_list()

func _on_add_character_pressed():
	var char_name = name_input.text.strip_edges()
	if char_name.is_empty():
		return
	
	if CharacterManager.has_character(char_name):
		push_warning("Character '" + char_name + "' already exists!")
		return
	
	CharacterManager.add_character(char_name, color_picker.color)
	name_input.text = ""
	refresh_list()

func refresh_list():
	for child in character_list.get_children():
		child.queue_free()
	
	for char_data in CharacterManager.characters:
		var entry = HBoxContainer.new()
		
		var swatch = ColorRect.new()
		swatch.color = char_data.color
		swatch.custom_minimum_size = Vector2(30, 30)
		entry.add_child(swatch)
		
		var label = Label.new()
		label.text = char_data.name
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.add_child(label)
		
		var remove_btn = Button.new()
		remove_btn.text = "Remove"
		remove_btn.pressed.connect(_on_remove_character.bind(char_data.name))
		entry.add_child(remove_btn)
		
		character_list.add_child(entry)

func _on_remove_character(char_name: String):
	CharacterManager.remove_character(char_name)
	refresh_list()

func _exit_tree():
	if CharacterManager:
		CharacterManager.save()
		
		
		
		
