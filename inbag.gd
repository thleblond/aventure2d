extends CenterContainer
class_name InBag

var _label : Label
var maxusage : int 

signal on_inbag_used

## Creation de toute la structure de l'objet en inventaire à partir de l'Objet ramassé
func create(from : Objet) ->void:
	var sprite : Sprite2D = from.get_sprite()
	
	$IconRect.texture = sprite.texture.duplicate()
	$IconRect.texture.region = sprite.texture.region
	#$IconRect.size_flags_horizontal = TextureRect.SizeFlags.SIZE_FILL
	#$IconRect.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
	z_index = 10
	set_meta("name",from.name)
	
	self.maxusage = from.maxusage
	
	if _label == null : _label = $LabelContainer/Label # car create peut être appelé avant le ready
	_label.text = from.name
	
	hideselect()
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_label = $LabelContainer/Label
	_label.hide()
	hideselect()
	print ($IconRect.texture)

var dragging = false
var startpos : Vector2

func showselect():
	$SelectRect.show()
	
func hideselect():
	$SelectRect.hide()
	
	
func on_element_mouse_entered():  #elt non utilisé, mais pourrait...
	if not dragging :
		#print ("entered ", self)
		showselect()
		_label.show()

func on_element_mouse_exited():
	if not dragging :
		hideselect()
		_label.hide()
		#print ("exited")
		#if not dragging :
			#element = null

var droppable : bool = false
var dropzone : CollisionObject2D  # peut être un Area2D ou un Physics

func on_gui_input(event : InputEvent):
	if event is InputEventMouseButton :
		var mouseevent : InputEventMouseButton = event as InputEventMouseButton
		if mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT :
			dragging = true
			_label.hide()
			hideselect()
			startpos = position
		elif not mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT and dragging :
			dragging = false
			# On a relaché le drag, que faut-il faire ?
			if droppable :
				call_action(dropzone)
			else:
				discard()
	elif event is InputEventMouseMotion and dragging :
		var motionevent : InputEventMouseMotion = event as InputEventMouseMotion
		#print (motionevent.global_position, " versus ",element.global_position)
		
		# Maintenant, ça dépend 
		self.global_position += motionevent.screen_relative
		pass

func call_action(objet : CollisionObject2D):
	var actionnable : CollisionObject2D = objet
	if actionnable.has_method("action") :
		if actionnable.action(self) :
			# On retire l'objet de l'inventaire
			discard()
			on_inbag_used.emit(self)
		else:
			discard()
	else :
		actionnable = objet.get_parent()
		if actionnable != null :
			call_action(actionnable)
		# else on va finir par sortir définitivement de la fonction

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("action") and dragging:
		print ("in droppable -- ",area)
		# on est dans une zone de dépôt
		droppable = true
		dropzone = area # Ca peut être la porte par exemple, ou le bonhomme de neige

func _on_area_exited(area: Area2D) -> void:
	print ("out droppable ",area)
	droppable = false

func discard():
	self.position = startpos

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
