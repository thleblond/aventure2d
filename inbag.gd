extends CenterContainer
class_name InBag

var _label : Label
var maxusage : int 
var movingback : bool = false
# Mémorisation de la position du inbag avant le 1er _process
var movingfrom : Vector2 = Vector2.ZERO

signal on_inbag_used
signal on_returned

enum ActionResult { NONE, CONSUME, INUSE}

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

var dragging = false
var startpos : Vector2

func showselect():
	$SelectRect.show()
	
func hideselect():
	$SelectRect.hide()

func showicon():
	$Area2D.input_pickable = true
	$IconRect.show()
	
func hideicon():
	$Area2D.input_pickable = false
	$IconRect.hide()
	
func on_element_mouse_entered():  #elt non utilisé, mais pourrait...
	if not dragging :
		#print ("entered ", self)
		showselect()
		_label.show()

func on_element_mouse_exited():
	if not dragging :
		hideselect()
		_label.hide()

var droppable : bool = false
var dropzone : CollisionObject2D  # peut être un Area2D ou un Physics

func on_gui_input(event : InputEvent):
	# On ignore les interactions si on est en moveback
	if movingback : return
	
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
		
		# Maintenant, ça dépend 
		self.global_position += motionevent.screen_relative

var joyspeed : Vector2
func _input(event : InputEvent) -> void :
	if event is InputEventJoypadButton :
		var padevent : InputEventJoypadButton = event as InputEventJoypadButton
		if $SelectRect.visible and \
				( padevent.button_index == JoyButton.JOY_BUTTON_LEFT_STICK or padevent.button_index == JoyButton.JOY_BUTTON_LEFT_SHOULDER ) \
				and padevent.pressed :
			dragging = true
			joyspeed = Vector2.ZERO
			_label.hide()
			hideselect()
			startpos = position
		elif dragging and not padevent.pressed and \
				(padevent.button_index == JoyButton.JOY_BUTTON_LEFT_STICK  or padevent.button_index == JoyButton.JOY_BUTTON_LEFT_SHOULDER ) :
			dragging = false
			# On a relaché le drag, que faut-il faire ?
			if droppable :
				call_action(dropzone)
			else:
				discard()
	elif event is InputEventJoypadMotion and dragging :
		var motionevent : InputEventJoypadMotion = event as InputEventJoypadMotion
		print(motionevent)
		if motionevent.axis == 0:
			joyspeed.x = motionevent.axis_value
		elif motionevent.axis == 1:
			joyspeed.y = motionevent.axis_value


func call_action(actionnable : Node):
	# Le actionnable est l'objet/??? avec qui on agit et qui gère les conséquences de l'interaction
	if actionnable.has_method("action") :
		match actionnable.action(self) :
			InBag.ActionResult.NONE :
				# Action sans résultat, retour dans l'inventaire
				discard()
			InBag.ActionResult.CONSUME :
				# On retire l'objet de l'inventaire FIXME
				on_inbag_used.emit(self)
				discard()
			InBag.ActionResult.INUSE :
				pass #FIXME ?
	else :
		# On vérifie si l'action n'est pas portée par le parent
		var parent = actionnable.get_parent()
		if parent != null :
			call_action(parent)
		# else on va finir par sortir définitivement de la fonction

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("action") and dragging and not droppable:
		print ("in droppable -- ",area)
		# on est dans une zone de dépôt
		droppable = true
		dropzone = area # Ca peut être la porte par exemple, ou le bonhomme de neige

func _on_area_exited(area: Area2D) -> void:
	#print ("out droppable ",area)
	if dropzone != null and dropzone is Area2D :
		# TODO : risque de conflit si on est déjà dans une dropzone body
		droppable = false
		dropzone = null

func discard():
	self.position = startpos

func moveback(from : Vector2):
	#print ("-pos=",position)
	global_position = from
	#print ("+pos=",position)
	movingfrom = position
	movingback = true
	firstmove = true
	#print("moveback from ",movingfrom, " to ",Vector2.ZERO)

const SPEED = 8.0*80

var firstmove : bool = true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if movingback :
		if firstmove :
			#print ("-pos=",position)
			position = movingfrom
			#print ("+pos=",position)
			firstmove = false
		
		var deplacement : float = SPEED * delta
		if position == Vector2.ZERO or deplacement > (position).length() : # distance par rapport à ZERO
			# On est arrivé
			movingback = false
			on_returned.emit()
		else :
			#print("--",position)
			position -= (position).normalized() * deplacement
			#print("++",position)
	
	elif dragging and joyspeed != Vector2.ZERO :
		self.global_position += joyspeed * 8 #TODO : constante

func _on_body_entered(body: Node2D) -> void:
	#print ("contact avec ", body)
	if body is Luciole :
		var luciole : Luciole = body as Luciole
		luciole.action(self)
	elif body is Perso and not droppable:
		droppable = true
		dropzone = body
	elif body.is_in_group("action") and not droppable :
		droppable = true
		dropzone = body

func _on_body_exited(body: Node2D) -> void:
	#print ("out of contact avec ", body)
	if dropzone != null and dropzone is PhysicsBody2D :
		droppable = false # TODO : risque de conflit si on est déjà dans une dropzone area
		dropzone = null

func capture(contenant : Node2D):
	$Capturing.capture(contenant) # TODO : pas joli, à refactorer
