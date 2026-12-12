extends PanelContainer

## Dictionnaire des objets dans l'inventaire
var workplace : Container

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	workplace = $CenterContainer/WorkPlace
	workplace.back_to_inventory.connect(backtoinventory.bind())
	workplace.new_in_inventory.connect(addtoinventory.bind())
	hideworkplace()

func showworkplace():
	workplace.show()
	
func hideworkplace():
	workplace.hide()
	
func addtoinventory(element : Objet):
	var inbag : InBag = element.toinventory()
	inbag.on_inbag_used.connect(use_inbag.bind())
	inbag.on_returned.connect(returnininventory.bind(),CONNECT_APPEND_SOURCE_OBJECT)
	%InventoryList.add_child(inbag)

## Démarre un déplacement de la position courante vers l'InventoryList
func backtoinventory(inbag : InBag, gpos : Vector2):
	#print(gpos, " in back")
	%InventoryList.add_child(inbag)
	#print ("to pos : ",inbag.position)
	inbag.moveback(gpos)

func returnininventory(inbag):
	%InventoryList.remove_child(inbag)
	%InventoryList.add_child(inbag)

func use_inbag(elt : InBag):
	elt.maxusage -= 1
	if elt.maxusage <= 0 :
		removefrominventory(elt)

func removefrominventory(elt : InBag):
	%InventoryList.remove_child(elt)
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
	var decale : Vector2 # FIXME : inutile
	if c is ScrollContainer :
		var scroll = c as ScrollContainer
		decale = Vector2(scroll.scroll_horizontal,scroll.scroll_vertical)
	return c.position + position_in_ui(c.get_parent())
	
signal in_inventaire(start : bool)
var inventairemode : bool = false
var inventaireselected : int = 0
func goto_inventaire(start : bool) -> bool:
	inventaireselected = 0
	if %InventoryList.get_child_count() == 0 :
		return false
	var inbag : InBag = %InventoryList.get_child(0)
	inventairemode = true
	Input.warp_mouse(position_in_ui(inbag) + inbag.size/2)
	inbag.showselect()
	in_inventaire.emit(true)
	return true

func selectinbag(idx : int):
	#print ("selected : ",idx)
	var inbag : InBag = %InventoryList.get_child(idx)
	inventairemode = true
	Input.warp_mouse(position_in_ui(inbag) + inbag.size/2)
	inbag.hideselect()
	if idx > 6 :
		%ScrollContainer.scroll_vertical += inbag.size.y
	elif idx * inbag.size.y < %ScrollContainer.scroll_vertical : # FIXME
		%ScrollContainer.scroll_vertical -= inbag.size.y
		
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

	if Input.is_action_just_pressed("cheat"):
		for i in ["baton", "plume", "hache", "fleur", "cle"]:
			var tscn = load("res://objets/"+i+".tscn")
			addtoinventory(tscn.instantiate())
		workplace.show()
