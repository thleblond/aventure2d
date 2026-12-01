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
		#$Label.show()

func _on_element_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = null
		#$Label.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
