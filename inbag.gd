extends TextureRect
class_name InBag

var _area2d : Area2D
var _label : Label
var maxusage : int 

signal on_inbag_used

## Creation de toute la structure de l'objet en inventaire à partir de l'Objet ramassé
func create(from : Objet) ->void:
	var sprite : Sprite2D = from.get_sprite()
	
	self.texture = AtlasTexture.new()
	self.texture.atlas = sprite.texture.atlas
	self.texture.region = sprite.texture.region
	self.size_flags_horizontal = TextureRect.SizeFlags.SIZE_FILL
	self.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
	self.z_index = 10
	self.set_meta("name",from.name)
	
	self.maxusage = from.maxusage
	
	_area2d = Area2D.new()
	_area2d.position = Vector2(32,32) #TODO : calcul ?
	_area2d.area_entered.connect(_on_area_entered.bind())
	_area2d.area_exited.connect(_on_area_exited.bind())
	
	var collision : CollisionShape2D
	collision = CollisionShape2D.new()
	
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	
	collision.shape = shape
	_area2d.add_child(collision)
	self.add_child(_area2d)
	
	_label = Label.new()
	_label.text = from.name
	self.add_child(_label)
	_label.hide()
	
	self.mouse_entered.connect(on_element_mouse_entered.bind())
	self.mouse_exited.connect(on_element_mouse_exited.bind())
	self.gui_input.connect(on_gui_input.bind())

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

var dragging = false
var startpos : Vector2

func on_element_mouse_entered():  #elt non utilisé, mais pourrait...
	#print ("entered ", self)
	_label.show()
	pass

func on_element_mouse_exited():
	_label.hide()
	#if not dragging :
		##print ("exited")
		#element = null

var droppable : bool = false
var dropzone : CollisionObject2D  # peut être un Area2D ou un Physics

func on_gui_input(event : InputEvent):
	if event is InputEventMouseButton :
		var mouseevent : InputEventMouseButton = event as InputEventMouseButton
		if mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT :
			dragging = true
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
	if area.is_in_group("action"):
		print ("in droppable -- ",area)
		# on est dans une zone de dépôt
		droppable = true
		dropzone = area # Ca peut être la porte par exemple, ou le bonhomme de neige
		pass # Replace with function body.

func _on_area_exited(area: Area2D) -> void:
	print ("out droppable ",area)
	droppable = false
	pass # Replace with function body.

func discard():
	self.position = startpos

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
