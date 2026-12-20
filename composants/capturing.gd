extends Node
class_name Capturing

## Element (a priori le CollisionShape2D) qui est le centre de la boite de capture
@export var center : Node2D
## Nombre maximum d'élements actifs dans le contenant
@export_range(1,20) var max : int = 5

var contenu : Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func capture(elt : Node2D):
	if nb() < max :
		contenu.append(elt)
		elt.position = center.position
		elt.captured = true
		#FIXME : E 0:00:08:155   capturing.gd:20 @ capture(): Can't change this state while flushing queries. Use call_deferred() or set_deferred() to change monitoring state instead.
		self.get_parent().call_deferred("add_child",elt)
		tell_to_others(elt)

func tell_to_others(newelt):
	for elt in contenu :
		elt.newcapture(newelt)

func nb() -> int :
	return contenu.size()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
