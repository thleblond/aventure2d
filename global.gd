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

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
