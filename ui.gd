extends PanelContainer

## Dictionnaire des objets dans l'inventaire
var workplace : Container

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	workplace = $CenterContainer/WorkPlace
	workplace.back_to_inventory.connect(backtoinventory.bind())
	workplace.new_in_inventory.connect(inbagtoinventory.bind())
	reset()

func reset():
	hideworkplace()
	
func showworkplace():
	workplace.show()
	
func hideworkplace():
	workplace.hide()
	
func objettoinventory(element : Objet) -> InBagIcon:
	var inbagicon : InBagIcon = element.toinventory()
	inbagtoinventory(inbagicon)
	return inbagicon

func inbagtoinventory(inbagicon : InBagIcon) -> InBagIcon:
	inbagicon.on_inbag_used.connect(use_inbag.bind())
	inbagicon.on_returned.connect(returnininventory.bind()) #,CONNECT_APPEND_SOURCE_OBJECT)
	%InventoryList.add_child(inbagicon)
	return inbagicon

## Démarre un déplacement de la position courante vers l'InventoryList
func backtoinventory(inbag : InBag, gpos : Vector2):
	#print(gpos, " in back")
	#%InventoryList.add_child(inbag._inbagicon)
	#print ("to pos : ",inbag.position)
	inbag.moveback(gpos,%InventoryList)

func returnininventory(inbag):
	var inbagicon : InBagIcon = inbag._inbagicon
	inbagicon.show()
	inbag.queue_free()

func use_inbag(elt : InBagIcon):
	elt.maxusage -= 1
	if elt.maxusage <= 0 :
		removefrominventory(elt)

func removefrominventory(elt : InBagIcon):
	%InventoryList.remove_child(elt)
	print ("remove from inventory : ",elt.name)

var body
func _on_element_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = abody

func _on_element_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = null
	
signal in_inventaire(start : bool)
var inventairemode : bool = false
var inventaireselected : int = 0
func goto_inventaire(start : bool) -> bool:
	inventaireselected = 0
	if %InventoryList.get_child_count() == 0 :
		return false
	var inbagicon : InBagIcon = %InventoryList.get_child(0)
	inventairemode = true
	# TODO : Input.warp_mouse(position_in_ui(inbag) + inbag.size/2)
	inbagicon.showselect()
	in_inventaire.emit(true)
	return true

func selectinbag(idx : int):
	#print ("selected : ",idx)
	var inbagicon : InBagIcon = %InventoryList.get_child(idx)
	inventairemode = true
	#TODO : Input.warp_mouse(position_in_ui(inbagicon) + inbagicon.size/2)
	inbagicon.hideselect()
	if idx > 6 :
		%ScrollContainer.scroll_vertical += inbagicon.size.y
	elif idx * inbagicon.size.y < %ScrollContainer.scroll_vertical : # FIXME
		%ScrollContainer.scroll_vertical -= inbagicon.size.y
		
func _input(event : InputEvent):
	if Input.is_action_just_pressed("ui_down"):
		if inventaireselected+1 >= %InventoryList.get_child_count() :
			return
		inventaireselected += 1
		selectinbag(inventaireselected)
	elif Input.is_action_just_pressed("ui_up"):
		if inventaireselected == 0 : return
		inventaireselected -= 1
		selectinbag(inventaireselected)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#Gestion supplémentaire de l'affichage des inbags dans le scrollcontainer
	for inbag in %InventoryList.get_children():
		if inbag.movingback : return
		if not inbag.dragging and inbag.position.y - %ScrollContainer.scroll_vertical < 0 :
			inbag.hideicon()
		elif not inbag.dragging and inbag.position.y - %ScrollContainer.scroll_vertical > %ScrollContainer.size.y - inbag.size.y :
			inbag.hideicon()
		else:
			inbag.showicon()
