@tool
extends MarginContainer

@onready var delete_button: TextureButton = find_child("DeleteButton", true, false)

func _ready():
	if delete_button:
		delete_button.pressed.connect(_on_delete_pressed)

func _on_delete_pressed():
	queue_free()
