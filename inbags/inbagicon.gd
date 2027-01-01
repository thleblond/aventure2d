extends CenterContainer
class_name InBagIcon

var _label : Label
var maxusage : int 
var movingback : bool = false
# Mémorisation de la position du inbag avant le 1er _process
var movingfrom : Vector2 = Vector2.ZERO

enum ActionResult { NONE, CONSUME, INUSE}

signal on_returned
signal on_inbag_used

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_label = $LabelContainer/Label
	_label.hide()
	hideselect()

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

func get_texture():
	return $IconRect.texture

var dragging = false
var startpos : Vector2

func showselect():
	$SelectRect.show()
	
func hideselect():
	$SelectRect.hide()

func showicon():
	$IconRect.show()
	
func hideicon():
	$IconRect.hide()
	
func on_element_mouse_entered():  #elt non utilisé, mais pourrait...
	if not dragging : # TODO :check ?
		#print ("entered ", self)
		showselect()
		_label.show()

func on_element_mouse_exited():
	hideselect()
	_label.hide()

func start_dragging():
	# On masque l'objet (c'est ailleurs qu'on le détruira si utilisé
	hideselect()
	hide() # le _mouse_exit event se charge de masquer le Label et le SelectRect
	# TODO : traiter aussi le cas du joypad
	
	#On remplace par l'objet InBag correspondant
	var inbag : InBag = InBagFactory.get_inbag(self.get_meta("name"))
	inbag.createfrom(self)
	selected = false
	# Maintenant, ça dépend TODO
	Utils.find_level(self).addinbag(inbag,self.global_position) # FIXME on peut utiliser event.mouse_position
	
	# Après ça, c'est InBag qui est censé prendre le relais TODO check
	pass

var selected : bool = false
func on_gui_input(event : InputEvent):
	# On ignore les interactions si on est en moveback
	if movingback : return
	
	if event is InputEventMouseButton :
		var mouseevent : InputEventMouseButton = event as InputEventMouseButton
		if mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT :
			selected = true
		elif not mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT and selected :
			selected = false
			# On a relaché le drag, que faut-il faire ? TODO/FIXME
	elif event is InputEventMouseMotion and selected :
		start_dragging()
		
		# Après ça, c'est InBag qui est censé prendre le relais TODO check
		pass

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
			# On a relaché le drag, que faut-il faire ? TODO
			discard()
	elif event is InputEventJoypadMotion and dragging :
		var motionevent : InputEventJoypadMotion = event as InputEventJoypadMotion
		print(motionevent)
		if motionevent.axis == 0:
			joyspeed.x = motionevent.axis_value
		elif motionevent.axis == 1:
			joyspeed.y = motionevent.axis_value

func discard():
	assert(false, "FIXME : n'a plus sa place ici")
	self.position = startpos
	show()
	dragging = false
