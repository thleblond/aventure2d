extends PanelContainer

## Dictionnaire des objets dans l'inventaire
var workplace : Container

var sac : UiSac :
	get():
		return $Sac
	set(_val):
		assert(false,"set interdit sur sac")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	workplace = $CenterContainer/WorkPlace
	reset()

func reset():
	hideworkplace()
	
func showworkplace():
	workplace.show()
	
func hideworkplace():
	workplace.hide()
	

var body
func _on_element_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = abody

func _on_element_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = null
	
