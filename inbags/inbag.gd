extends Area2D
class_name InBag

var maxusage : int 
var movingback : bool = false
## Position du inbag avant le 1er _process (TODO : vérifier si encore utile)
var movingfrom : Vector2 = Vector2.ZERO
## Control dans lequel on va remettre l'icone
var movingto : BoxContainer 

enum ActionResult { NONE, CONSUME, INUSE}

# le inbagicon à partir de qui on a été créé
var inbagicon : InBagIcon

## émis lorsque le inbag réintègre le sac
signal on_returned
## émis lorsque le inbag est utilisé (wrokplace, accroche) -- est-ce utile ? TODO
signal on_inbag_used


## Creation de toute la structure de l'objet en inventaire à partir de l'Objet ramassé
func createfrom(from : InBagIcon) ->void:
	inbagicon = from
	var rect := from.get_rect()
	var texture = from.get_texture().duplicate()
	var sprite = $Sprite2D
	sprite.texture = texture
	var rect2 = sprite.get_rect()
	sprite.scale = rect.size / rect2.size
	#TODO : ménage dans ces variables et calculs inutiles
	
	# à la création à partir d'un InBagIcon, on se considère déjà en dragging
	dragging = true # TODO à déplacer plutôt par l'appelant
	z_index = 10 # TODO : chek ? modify ?
	set_meta("name",from.get_meta("name"))
	self.maxusage = from.maxusage
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.area_entered.connect(_on_area_entered.bind())
	self.area_exited.connect(_on_area_exited.bind())
	self.body_entered.connect(_on_body_entered.bind())
	self.body_exited.connect(_on_body_exited.bind())

## retourne la taille réelle du Sprite affiché
func size() -> Vector2 :
	var rect : Rect2 = $Sprite2D.get_rect()
	return rect.size

var dragging = false
	
func on_element_mouse_entered():  #elt non utilisé, mais pourrait...
	if not dragging : # TODO ? check
		print ("[inbag] mouse entered ", self)
		pass

func on_element_mouse_exited():
	if not dragging : # TODO ? check
		print ("[inbag] mouse exited ", self)
		pass

var dropzones : Array[CollisionObject2D]  # peuvent être un Area2D ou un Physics
var droppable : bool :
	get():
		return dropzones.size() > 0
	set(_value):
		assert(false,"droppable should not be set !!!")


var joyspeed : Vector2
func _input(event : InputEvent):
	# On ignore les interactions si on est en moveback
	if movingback : return
	
	if event is InputEventMouseButton :
		var mouseevent : InputEventMouseButton = event as InputEventMouseButton
		if not mouseevent.pressed and mouseevent.button_index == MOUSE_BUTTON_LEFT and dragging :
			dragging = false
			# On a relaché le drag, que faut-il faire ?
			if droppable :
				var resultaction = false
				for zone in dropzones :
					resultaction =  call_action(zone)
					if resultaction :
						# On a traité, on ne cherche pas une autre action
						break
				if resultaction == false:
					discard()
			else:
				discard()
		elif mouseevent.double_click :
			discard() #FIXME
			
	elif event is InputEventMouseMotion and dragging :
		var motionevent : InputEventMouseMotion = event as InputEventMouseMotion
		
		# Maintenant, ça dépend 
		self.position += motionevent.screen_relative
	elif event is InputEventJoypadMotion and dragging :
		var motionevent : InputEventJoypadMotion = event as InputEventJoypadMotion
		
		if motionevent.axis == JoyAxis.JOY_AXIS_LEFT_X:
			joyspeed.x = motionevent.axis_value
		elif motionevent.axis == JoyAxis.JOY_AXIS_LEFT_Y:
			joyspeed.y = motionevent.axis_value
		print(motionevent, " --> ",joyspeed)

		if abs(joyspeed.x) < 0.001 and abs(joyspeed.y) < 0.001 :
			# A priori, on se déplaçait avant avec le joypad et on ne bouge plus
			# Donc on arrête le drag...
			dragging = false
			# Et on drop si possible
			if droppable :
				for zone in dropzones :
					if call_action(zone): break
			# Ou bien on annule
			else:
				discard()

func call_action(actionnable : Node) -> bool:
	# Le actionnable est l'objet/??? avec qui on agit et qui gère les conséquences de l'interaction
	if actionnable.has_method("action") :
		match actionnable.action(self) :
			InBag.ActionResult.NONE :
				# Action sans résultat, retour dans l'inventaire
				# Il faut voir si une autre action est possible
				return false
			InBag.ActionResult.CONSUME :
				# On retire l'objet de l'inventaire FIXME
				inbagicon.on_inbag_used.emit(self)
				discard()
				return true
			InBag.ActionResult.INUSE :
				# Par défaut l'objet reste dans l'inventaire en tant que InBagIcon.
				#TODO : s'assurer du nettoyage de l'InBagIcon quand on détruit l'InBag
				pass #FIXME ?
				return true
	else :
		# On vérifie si l'action n'est pas portée par le parent
		var parent = actionnable.get_parent()
		if parent != null :
			return call_action(parent)
		# else on va finir par sortir définitivement de la fonction
	return false

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("action") and dragging :
		print ("in droppable -- ",area)
		# on est dans une zone de dépôt
		dropzones.append(area) # Ca peut être la porte par exemple, ou le bonhomme de neige

func _on_area_exited(area: Area2D) -> void:
	#print ("out droppable ",area)
	var idx = dropzones.find(area)
	if idx >= 0 :
		dropzones.remove_at(idx)

func discard():
	# On se détruit et on réactive le InBagIcon
	returnininventory()
	# C'est le returnininventory qui se charge de me détruire...
	#self.queue_free()
	
func moveback(from : Vector2,to : BoxContainer): #FIXME après le refacto de InBag
	#print ("-pos=",position)
	global_position = from
	#print ("+pos=",position)
	movingfrom = position
	movingto = to
	movingback = true
	
	firstmove = true
	#print("moveback from ",movingfrom, " to ",Vector2.ZERO)

func returnininventory():
	inbagicon.show()
	inbagicon.hideselect() # au cas où...
	#inbagicon.in_inventaire.emit(false) # TODO : appeler plutôt une méthode in inbagicon

	# il faut débloquer le joueur (via level.gd), cas d'utilisation du joypad
	on_returned.emit(self)

	self.queue_free()

const SPEED = 8.0*80

var firstmove : bool = true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if movingback :
		if firstmove : # Est-ce encore nécessaire ?
			#print ("-pos=",position)
			position = movingfrom #FIXME : movingfrom est un global....
			#print ("+pos=",position)
			firstmove = false
		
		var direction = (movingto.global_position + get_viewport().get_camera_2d().position - global_position)
		var deplacement : float = SPEED * delta
		
		if deplacement > (direction).length() : # distance par rapport à ZERO
			# On est arrivé
			movingback = false
			returnininventory()
		else :
			#print("--",position)
			position += direction.normalized() * deplacement
			#print("++",position)
	
	elif dragging and joyspeed != Vector2.ZERO :
		self.global_position += joyspeed*delta * 400 #TODO : constante

func _on_body_entered(body: Node2D) -> void:
	print ("contact avec ", body)
	if body is Perso :
		dropzones.append(body)
	elif body.is_in_group("action") :
		dropzones.append(body)

func _on_body_exited(body: Node2D) -> void:
	print ("out of contact avec ", body)
	var idx = dropzones.find(body)
	if idx >= 0 :
		dropzones.remove_at(idx)
