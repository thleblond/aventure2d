extends PanelContainer

## Dictionnaire des objets dans l'inventaire
var inventory : Dictionary

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func addtoinventory(element : Objet):
	var textrect = element.toinventory()
	textrect.gui_input.connect(on_element_gui_input.bind(),CONNECT_APPEND_SOURCE_OBJECT)
	textrect.mouse_entered.connect(on_element_mouse_entered.bind(),CONNECT_APPEND_SOURCE_OBJECT)
	textrect.mouse_exited.connect(on_element_mouse_exited.bind())
	var area2d : Area2D = textrect.get_child(0)
	area2d.area_entered.connect(_on_area_entered.bind())
	area2d.area_exited.connect(_on_area_exited.bind())
	%InventoryList.add_child(textrect)
	inventory.set(element.name,element)
	
func removefrominventory(element : TextureRect):
	%InventoryList.remove_child(element)
	inventory.erase(element.name)
	print ("remove from inventory : ",element.name)

## Dragging informations
var dragging : bool = false
var element : TextureRect = null
var startpos : Vector2
## Dropping information
var droppable : bool = false
var dropzone : Node2D

func on_element_gui_input(event : InputEvent, elt : TextureRect):
	if event is InputEventMouseButton :
		var mouseevent : InputEventMouseButton = event as InputEventMouseButton
		if mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT :
			dragging = true
			startpos = elt.position
			#print ("pressed ", elt)
			element = elt
		elif not mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT and dragging :
			dragging = false
			
			# On a relaché le drag, que faut-il faire ?
			if droppable :
				pass #FIXME/TODO
				var result = dropzone.action(element)
				if result :
					# On retire l'objet de l'inventaire
					removefrominventory(element)
					pass
				else:
					element.position = startpos
			else:
				element.position = startpos
			
	elif event is InputEventMouseMotion and dragging :
		var motionevent : InputEventMouseMotion = event as InputEventMouseMotion
		#print (motionevent.global_position, " versus ",element.global_position)
		
		# Maintenant, ça dépend 
		element.global_position += motionevent.screen_relative
		pass

func on_element_mouse_entered(_elt):  #elt non utilisé, mais pourrait...
	#print ("entered ", element)
	pass
	
func on_element_mouse_exited():
	if not dragging :
		print ("exited")
		element = null


var body
func _on_element_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = abody
		#$Label.show()

func _on_element_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		body = null
		#$Label.hide()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("action"):
		print ("in droppable -- ",area)
		# on est dans une zone de dépôt
		droppable = true
		dropzone = area # Ca peut être la porte par exemple, ou le bonhomme de neige
		pass # Replace with function body.

func _on_area_exited(area: Area2D) -> void:
	print ("out droppable")
	droppable = false
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
