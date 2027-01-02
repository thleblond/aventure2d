extends MarginContainer
class_name UiSac

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func get_node_inventory_list() -> Container:
	return %InventoryList

## Ajoute un élément (Objet ou InBagIcon) dans l'inventory list, éventuellement non visible pour l'instant
func addtoinventory(element, visible : bool = true) -> void:
	if element is Objet :
		# il faut déjà le convertir en inbagicon
		var inbagicon : InBagIcon = element.as_inbagicon()
		%InventoryList.add_child(inbagicon)
	elif element is InBagIcon :
		%InventoryList.add_child(element)
	else:
		assert(false,"ajout d'un élément interdit dans le sac")

func use_inbag(elt : InBagIcon):
	elt.maxusage -= 1
	if elt.maxusage <= 0 :
		removefrominventory(elt)

func removefrominventory(elt : InBagIcon):
	%InventoryList.remove_child(elt)
	print ("remove from inventory : ",elt.name)


signal interact(start : bool)
var inventairemode : bool = false
var inbagiconidx : int = 0
## Appelé par le joueur (via un signal) lorsque l'on active la sélection du sac par bouton A
func select_sac() -> void:
	if inventairemode == false :
		# Cas où on n'est pas dans l'inventaire
		inbagiconidx = 0
		if %InventoryList.get_child_count() == 0 :
			return
		var inbagicon : InBagIcon = %InventoryList.get_child(0)
		inventairemode = true
		# TODO : Input.warp_mouse(position_in_ui(inbag) + inbag.size/2)
		inbagicon.showselect()
		interact.emit(true)
	else :
		# Cas où on est dans l'inventaire, et qu'on le quitte
		inventairemode = false
		var inbagicon : InBagIcon = %InventoryList.get_child(inbagiconidx)
		inbagicon.hideselect()
		# On prévient le joueur ou ... qu'on quitte l'inventaire (déblocage du joueur)
		interact.emit(false)

func deselectinbagicon(idx : int):
	#print ("deselect : ",idx)
	var inbagicon : InBagIcon = %InventoryList.get_child(idx)
	inbagicon.hideselect()
	
func selectinbagicon(idx : int):
	#print ("selected : ",idx)
	var inbagicon : InBagIcon = %InventoryList.get_child(idx)
	inventairemode = true
	inbagicon.showselect()
	if idx > 6 :
		%ScrollContainer.scroll_vertical += inbagicon.size.y
	elif idx * inbagicon.size.y < %ScrollContainer.scroll_vertical : # FIXME
		%ScrollContainer.scroll_vertical -= inbagicon.size.y
		
func _input(event : InputEvent):
	if not inventairemode :
		return
	if inventairemode and Input.is_action_just_pressed("ui_down"):
		if inbagiconidx+1 >= %InventoryList.get_child_count() :
			return
		deselectinbagicon(inbagiconidx)
		inbagiconidx += 1
		selectinbagicon(inbagiconidx)
	elif inventairemode and Input.is_action_just_pressed("ui_up"):
		if inbagiconidx == 0 :
			return
		deselectinbagicon(inbagiconidx)
		inbagiconidx -= 1
		selectinbagicon(inbagiconidx)

	elif event is InputEventJoypadMotion :
		var jmotion := event as InputEventJoypadMotion
		if jmotion.axis == JoyAxis.JOY_AXIS_LEFT_X  and \
		   jmotion.axis_value < -0.5 :
			# Vers la gauche
			#print(jmotion.axis," -- ",jmotion.axis_value)
			%InventoryList.get_child(inbagiconidx).start_dragging()
			inventairemode = false
			inbagiconidx = -1 # Si on le réutilise il y aura une erreur à traiter
			# FIXME Attention, si on refait A alors qu'on est en dragging
			
			# Après ça, c'est InBag qui est censé prendre le relais TODO check
			pass
		elif jmotion.axis == JoyAxis.JOY_AXIS_LEFT_X  and \
		   jmotion.axis_value > 0.5 :
			select_sac() # En fait, déselecte le sac
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#Gestion supplémentaire de l'affichage des inbags dans le scrollcontainer
	for inbagicon in %InventoryList.get_children():
		if inbagicon.movingback : return
		if not inbagicon.dragging and inbagicon.position.y - %ScrollContainer.scroll_vertical < 0 :
			inbagicon.hideicon()
		elif not inbagicon.dragging and inbagicon.position.y - %ScrollContainer.scroll_vertical > %ScrollContainer.size.y - inbagicon.size.y :
			inbagicon.hideicon()
		else:
			inbagicon.showicon()
