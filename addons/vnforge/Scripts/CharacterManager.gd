@tool
extends Node

# Global character data
var characters: Array[Dictionary] = [] # { "name": String, "color": Color }

#Called from CharacterSheet when list changes
func add_character(name: String, color: Color = Color.WHITE):
	if not has_character(name):
		characters.append({"name": name, "color": color})
		
func remove_character(name: String):
	characters = characters.filter(func(c): return c.name != name)
	
func has_character(name: String) -> bool:
	return characters.any(func(c): return c.name == name)
	
func get_color(name: String) -> Color:
	for c in characters:
		if c.name == name:
			return c.color
	return Color.WHITE # Fallback
	
#Persistence
func save():
	var save_data = []
	for c in characters:
		save_data.append({"name": c.name, "color": c.color.to_html()})
		
	var file = FileAccess.open("user://vnforge_characters.save", FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		
func load():
	var file = FileAccess.open("user://vnforge_characters.save", FileAccess.READ)
	if file:
		var data = file.get_var()
		characters = []
		for entry in data:
			characters.append({
				"name": entry.name,
				"color": Color(entry.color)
			})
		
		
		
		
		
		
		
		
		
		
		
		
		
		
