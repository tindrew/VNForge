@tool  # Allows preview in editor if you set test commands
extends Control

# ------------------------------------------------------------------
# Exported command list — VNForge will fill this when generating the scene
# ------------------------------------------------------------------
@export var commands: Array = [
	# Example test commands (remove or leave for testing)
	 {"type": "background", "path": "res://addons/vnforge/template/assets/backgrounds/bg_uni.jpg"},
	 {"type": "dialogue", "speaker": "Narrator", "text": "Welcome to your new visual novel!"},
	 {"type": "dialogue", "speaker": "John", "text": "This doesn't look like a visual novel to me."},
	 {"type": "dialogue", "speaker": "Narrator", "text": "Just wait for it, the novel of the Novel will return!!"},



	 #{"type": "choice", "options": ["Continue", "Skip"], "jumps": [3, 4]},
]
@export_storage var _commands_storage: Array

# ------------------------------------------------------------------
# Node references
# ------------------------------------------------------------------
@onready var background: TextureRect = $Background
@onready var dialogue_box: Control = $DialogueBox
@onready var choice_container: MarginContainer = $ChoiceContainer  # Adjust if your VBox is named differently
@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var sound_player: AudioStreamPlayer = $SoundPlayer
@onready var characters_container: Control = $CharactersContainer

# Runtime state
var current_index: int = 0
var waiting_for_choice: bool = false
# ------------------------------------------------------------------
# _ready — start the script
# ------------------------------------------------------------------
func _ready():
	# Hide choices at start
	choice_container.visible = false
	dialogue_box.visible = false 
	
	if commands.is_empty():
		push_warning("VNForge: No commands in VisualNovelManager. Add blocks in the editor or generate the scene.")
		return
		
	#Apply first background imediately
	for cmd in commands:
		if cmd.type == "background":
			var tex = load(cmd.path)
			if tex:
				background.texture = tex
			break
	
	execute_next_command()

# ------------------------------------------------------------------
# Input — advance on click or space/enter
# ------------------------------------------------------------------
func _unhandled_input(event):
	if waiting_for_choice:
		return  # Ignore clicks while choices are shown
	
	if event.is_action_pressed("ui_accept") || (event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed):
		execute_next_command()

# ------------------------------------------------------------------
# Main command executor
# ------------------------------------------------------------------
func execute_next_command():
	if current_index >= commands.size():
		print("VNForge: End of scene reached.")
		# Optional: change to next scene, show credits, etc.
		return
	
	var cmd: Dictionary = commands[current_index]
	
	match cmd.type:
		"background":
			var tex = load(cmd.path)
			if tex:
				background.texture = tex
			else:
				push_error("VNForge: Background not found: " + cmd.path)
		
		"dialogue":
			show_dialogue(
				cmd.get("speaker", ""),
				 cmd.text,
				cmd.get("color", "") #pass tthte saved hex color
				)
		
		"choice":
			show_choices(cmd.options, cmd.jumps)
			waiting_for_choice = true
			return  # Stop advancing until player picks
		
		"music":
			var stream = load(cmd.path)
			if stream:
				music_player.stream = stream
				music_player.play()
				
		"sound":
			var stream = load(cmd.path)
			if stream:
				sound_player.stream = stream
				sound_player.play()	
		
		"character":
			show_character(
				cmd.get("name", ""),
				cmd.get("expression", "normal",),
				cmd.get("position", "left")
				)
			
		_:
			push_warning("VNForge: Unknown command type: " + cmd.type)
	
	current_index += 1

## ------------------------------------------------------------------
## Show Character Sprites
## ------------------------------------------------------------------

			
func show_character(name: String, expression: String, position: String):
	if name.is_empty():
		return
		
	var char_id = name + "_" + expression # unique ID
	var sprite = characters_container.get_node_or_null(char_id)
	
	var path = "res://characters/%s/%s.png" % [name.to_lower(), expression.to_lower()]
	var tex = load(path)
	if not tex:
		push_warning("Portrait not found: " + path)
		return
		
	if not sprite: 
		sprite = TextureRect.new()
		sprite.name = char_id
		characters_container.add_child(sprite)
	
	sprite.texture = tex
	
	 ## TEMPORARY: Make it huge and centered so we KNOW it's loading
	#sprite.anchor_left = 0.1
	#sprite.anchor_right = 0.9
	#sprite.anchor_top = 0.1	
	#sprite.anchor_bottom = 0.9
	#sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	#
	
	# Simple Positioning 
	match position:
		"left":
			sprite.anchor_left = 0.05
			sprite.anchor_right = 0.35
		"center":
			sprite.anchor_left = 0.35
			sprite.anchor_right = 0.65
		
		"right":
			sprite.anchor_left = 0.65
			sprite.anchor_right = 0.95
			
	sprite.anchor_top = 0.4
	sprite.anchor_bottom = 1.0
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED





# ------------------------------------------------------------------
# Show dialogue
# ------------------------------------------------------------------
func show_dialogue(speaker: String, text: String, color_hex: String = ""):
	# Find nodes inside the instanced DialogueBox
	var speaker_label = dialogue_box.find_child("SpeakerLabel", true, false) as Label
	var dialogue_text = dialogue_box.find_child("DialogueText", true, false) as RichTextLabel
	
	if speaker_label:
		if speaker != "":
			speaker_label.text = speaker + ":"
			var char_color = Color.WHITE
			if color_hex != "":
				char_color = Color(color_hex)
				
			#Apply color from CharacterManager
			speaker_label.add_theme_color_override("font_color", char_color)
			speaker_label.visible = true
		else:
			speaker_label.text = ""
			speaker_label.visible = false
			
	if dialogue_text:
		dialogue_text.text = text
	
	dialogue_box.visible = true
	

# ------------------------------------------------------------------
# Show choices
# ------------------------------------------------------------------
func show_choices(options: Array, jumps: Array):
	# Clear previous buttons
	for child in choice_container.get_children():
		child.queue_free()
	
	for i in range(options.size()):
		var btn = Button.new()
		btn.text = options[i]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_on_choice_selected.bind(jumps[i]))
		choice_container.add_child(btn)
	
	choice_container.visible = true


# ------------------------------------------------------------------
# Player selected a choice
# ------------------------------------------------------------------
func _on_choice_selected(jump_index: int):
	choice_container.visible = false
	waiting_for_choice = false
	current_index = jump_index - 1  # -1 because we will increment next
	execute_next_command()

# ------------------------------------------------------------------
# Optional: clear everything for a new scene
# ------------------------------------------------------------------
func reset():
	current_index = 0
	waiting_for_choice = false
	choice_container.visible = false
	dialogue_box.visible = false
	for child in choice_container.get_children():
		child.queue_free()
