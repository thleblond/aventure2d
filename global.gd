extends Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func find_node(nom : String, innode : Node2D):
	assert(innode != null, "innode ne peut être null")
	if innode.name == nom :
		return innode
	else :
		for child in innode.get_children() :
			if not child is Node2D : continue
			var found = find_node(nom, child)
			if found != null :
				return found
		return null

## Recherche le node racine Level auquel appartient le Node2D ou le Control
func find_level(canvas : CanvasItem) -> Level: #Node2D ou Control
	var parent = canvas.find_parent("Level*")
	return parent


var _options : Dictionary

## Vérifie que l'option est active via la présence du fichier user de même nom
func has_option(opt : String) -> bool:
	if not _options.has(opt):
		var file = FileAccess.open("user://"+opt, FileAccess.READ)
		_options[opt] = (file != null)
		if file != null : file.close()
	return _options[opt]

## Récupère dans un tableau toutes les valeurs contenues dans le fichier d'option 
func for_options(opt : String) -> Array[String] :
	if not has_option(opt): return []
	
	var result = Array()
	var file = FileAccess.open("user://" + opt, FileAccess.READ)
	if file != null :
		while file.get_position() < file.get_length() :
			var content : String = file.get_line().strip_edges()
			if content != "" :
				result.append(content.strip_edges())
	return result

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
