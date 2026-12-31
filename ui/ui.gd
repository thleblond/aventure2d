extends PanelContainer

var sac : UiSac :
	get():
		return $Sac
	set(_val):
		assert(false,"set interdit sur sac")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset()

func reset() -> void :
	pass

func get_node_inventory_list() -> Container :
	return sac.get_node_inventory_list()

var body
func _on_element_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = abody

func _on_element_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = null
	
