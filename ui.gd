extends PanelContainer

## Dictionnaire des objets dans l'inventaire
var inventory : Dictionary

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func addtoinventory(element : Objet):
	var inbag : InBag = element.toinventory()
	inbag.on_inbag_used.connect(use_inbag.bind())
	
	%InventoryList.add_child(inbag)
	inventory.set(element.name,element)

func use_inbag(elt : InBag):
	elt.maxusage -= 1
	if elt.maxusage <= 0 :
		removefrominventory(elt)

func removefrominventory(elt : InBag):
	%InventoryList.remove_child(elt)
	inventory.erase(elt.name)
	print ("remove from inventory : ",elt.name)

var body
func _on_element_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = abody

func _on_element_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = null

func position_in_ui(c : Control) -> Vector2:
	if c == self : return Vector2.ZERO
	return c.position + position_in_ui(c.get_parent())
	
var inventairemode : bool = false
func goto_inventaire() -> bool:
		if %InventoryList.get_child_count() == 0 :
			return false
		var inbag : InBag = %InventoryList.get_child(0)
		inbag.showselect()
		inventairemode = true
		Input.warp_mouse(position_in_ui(inbag) + inbag.size/2)
		return true
		
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
