extends CharacterBody2D
class_name Perso

var hold : bool :
	set(value) :
		hold = value
	get():
		return hold

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
const RUNFACTOR = 4.0

var moving : bool = false

enum STAND {FACE, TORIGHT, TOLEFT, JUMP, JUMPRIGHT, JUMPLEFT}
enum ACT {STOP, WALK, RUN, JUMP, WALKJUMP, CLIMB, DANCE}

var from : STAND = STAND.FACE
var changing : bool = false
var changeto : STAND = STAND.FACE

var stoping : bool = false
var jumping : bool = false
var walkjumping : bool = false

var actionself : ACT = ACT.STOP
var actionto : ACT = ACT.STOP

## Signal indiquant que le personnage a pris un objet
signal taken
signal inventaire_keypad

func printstatus():
		print("from ",str(from))
		print("action ",str(actionself), " to ", actionto)
		print("moving ",moving)
		print("changing ",changing)
		print("jumping ",jumping)
		print("stoping ",stoping)
		if is_on_floor() : print("  on floor ")
		print ("-------------------------")

func _ready():
	playanim("default")

func _input(event : InputEvent):
	if event.is_action_pressed("debug"):
		printstatus()
	elif event.is_action_pressed("inventaire"):
		# C'est pas joli, mais on n'a pas réussi à catcher les inputs dans game
		inventaire_keypad.emit()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if changing :
		move_and_slide()
		return #FIXME : il faut peut-être traiter quand même l'aterrissage ?
		
	var direction : float
	if is_on_floor() and not hold:
		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		direction = Input.get_axis("left", "right")
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor() and not hold:
		#FIXME : check changing ?
		if moving and direction != 0 :
			change_action(ACT.WALKJUMP)
		else:
			# Dans un premier temps, on s'arrête, puis on saute
			change_action(ACT.JUMP)
		
	if jumping :
		# Après l'animation, on est vraiment en train de sauter
		velocity.y = JUMP_VELOCITY
		actionself = ACT.JUMP
		jumping = false
	elif walkjumping: #TODO : fusionner jumping et walkjumping
		# Après l'animation, on est vraiment en train de sauter
		velocity.y = JUMP_VELOCITY
		actionself = ACT.WALKJUMP
		moving = true
		walkjumping = false

	if moving : # WALK ? RUN ? WALKJUMP ?
		# On ne change d'allure que si n'est pas juste entrainé par l'élan du saut.
		if actionself == ACT.WALKJUMP :
			pass
		elif direction != 0 :
			if is_on_floor(): #FIXME : doublon avec test de début de func
				# On avance volontairement
				velocity.x = direction * SPEED
				if Input.is_action_pressed("run"):
					velocity.x *= RUNFACTOR
				if not %AnimatedSprite.is_playing():
					actionself = ACT.WALK
					playanim("walk" + animmodifier())
		else:
			# On ne s'arrête que si on est au sol
			if is_on_floor():
				# Passage à l'Arrêt
				if actionself == ACT.WALK  or  actionself == ACT.RUN:
					change_action(ACT.STOP)
				else:
					velocity.x = 0.0
					change_position(STAND.FACE)
					moving = false
					pass #velocity.x = move_toward(velocity.x, 0, SPEED)
	else :
		# il faut d'abord se tourner dans la bonne direction
		if direction < 0 :
			change_position(STAND.TOLEFT)
		elif direction > 0:
			change_position(STAND.TORIGHT)
	move_and_slide()
	if is_on_floor() :
		pass
		#printstatus()
	
	if is_on_floor() and actionself == ACT.JUMP :
		# On vient d'aterrir
		change_position(STAND.FACE)
	elif is_on_floor() and actionself == ACT.WALKJUMP :
		# On vient d'aterrir
		if from == STAND.JUMPRIGHT :
			change_position(STAND.TORIGHT) #FIXME
		elif from == STAND.JUMPLEFT :
			change_position(STAND.TOLEFT) #FIXME
		change_action(ACT.WALK)


func animmodifier() -> String:
	var modifier = ""
	if $AccrocheHaut.get_child_count() > 0 :
		modifier += "+acchaut"
	# TODO : autoriser les 2 modifiers
	elif $AccrocheBas.get_child_count() > 0 :
		modifier += "+accbas"
	return modifier

func realanim(animation : String) -> String :
	var real = animation.get_slice("+",0)+animmodifier()
	if not %AnimatedSprite.sprite_frames.has_animation(real):
		real = animation
	return real

func playanim(animation : StringName, forewards : bool = true):
	if forewards :
		%AnimatedSprite.play(realanim(animation))
	else:
		%AnimatedSprite.play_backwards(realanim(animation))

func playanim_backwards(animation : StringName) :
	playanim(animation,false)

func update_anim():
	var anim
	if not %AnimatedSprite.is_playing() :
		anim = realanim("default")
	else :
		anim = realanim(%AnimatedSprite.animation)
	
	var frame_current : int = %AnimatedSprite.frame
	if anim != %AnimatedSprite.animation :
		%AnimatedSprite.play(anim)
		%AnimatedSprite.frame = frame_current
	# FIXME : changer l''animation mais reprendre au même progress

func face_to_toright():
	%AnimatedSprite.set_meta("to",STAND.TORIGHT)
	flip(false)
	playanim("turn")
	
func toright_to_face():
	%AnimatedSprite.set_meta("to",STAND.FACE)
	playanim_backwards("turn") # backwards
	
func toright_to_jump():
	%AnimatedSprite.set_meta("to",STAND.JUMPRIGHT)
	playanim("walkjump")

func jump_to_toright():
	%AnimatedSprite.set_meta("to",STAND.TORIGHT)
	flip(false)
	playanim_backwards("walkjump")
	
func face_to_toleft():
	%AnimatedSprite.set_meta("to",STAND.TOLEFT)
	flip(true)
	playanim("turn"+animmodifier())
	
func toleft_to_face():
	%AnimatedSprite.set_meta("to",STAND.FACE)
	playanim_backwards("turn"+animmodifier())
	
func toleft_to_jump():
	%AnimatedSprite.set_meta("to",STAND.JUMPLEFT)
	playanim("walkjump")
	
func face_to_jump():
	%AnimatedSprite.set_meta("to",STAND.JUMP)
	flip(false)
	playanim("jump")

func jump_to_toleft():
	%AnimatedSprite.set_meta("to",STAND.TOLEFT)
	flip(true)
	playanim_backwards("walkjump")

func jump_to_face():
	%AnimatedSprite.set_meta("to",STAND.FACE)
	flip(false)
	playanim_backwards("jump")

func flip(versgauche : bool) :
	if %AnimatedSprite.flip_h != versgauche :
		# donc il y a changement de position
		for marker in [ $AccrocheHaut, $AccrocheBas ] :
			# On inverse la position du marker
			marker.position.x = -marker.position.x
			# On décale aussi les objets accrochés
			for child in marker.get_children() :
				child.position.x = -child.size().x
	%AnimatedSprite.flip_h = versgauche
	
var transitions : Dictionary = {
	STAND.FACE : {
		STAND.TORIGHT : "face_to_toright"
		,STAND.TOLEFT : "face_to_toleft"
		,STAND.JUMP : "face_to_jump"
	}
	,STAND.TORIGHT: {
		STAND.TORIGHT : ""
		,STAND.FACE : "toright_to_face"
		,STAND.TOLEFT : STAND.FACE
		,STAND.JUMP : STAND.FACE
		,STAND.JUMPRIGHT : "toright_to_jump"
	}
	,STAND.TOLEFT: {
		STAND.TORIGHT : STAND.FACE
		,STAND.FACE : "toleft_to_face"
		,STAND.TOLEFT : ""
		,STAND.JUMP : STAND.FACE
		,STAND.JUMPLEFT : "toleft_to_jump"
	}
	,STAND.JUMP: {
		STAND.TORIGHT : ""
		,STAND.FACE : "jump_to_face"
		,STAND.TOLEFT : ""
		,STAND.JUMP : ""
	}
	,STAND.JUMPRIGHT: {
		STAND.TORIGHT : "jump_to_toright"
	}
	,STAND.JUMPLEFT: {
		STAND.TOLEFT : "jump_to_toleft"
	}
}

func change_position(to : STAND):
	if changing:
		# on est déjà en train de changer de position, on laisse faire
		# jusqu'à ce que changing repasse plus tard à false
		return
	
	if to == from:
		# Pas de changement de position, on reste en l'état
		return
	
	if transitions.has(from) and transitions.get(from).has(to):
		# fonctionnement générique
		var fname = transitions.get(from).get(to)
		if fname == "":
			# pas d'action
			return
		
		var fn = Callable(self,fname)
		fn.call()
		changing = true
		
		###moving = true #FIXME ?!? quand passe-t-on en moving ? quand l'animation est finie
		
	else:
		#printstatus()
		changing = true 
		# FIXME : on ne doit jamais arriver là

# table des from : to : action (enum, funcname, Dictionary-TODO)
var movements : Dictionary = {
	ACT.STOP: {
		ACT.WALK : "walk"
		,ACT.JUMP : "move_jump"
	},
	ACT.WALK: {
		ACT.STOP : "move_stop"
		,ACT.JUMP : ACT.STOP
		,ACT.WALKJUMP : "move_walkjump"
	},
	ACT.WALKJUMP: {
		ACT.STOP : ""
		,ACT.WALK : ""
	},
	ACT.JUMP: {
		ACT.STOP : ""
		,ACT.JUMP : ""
	}
}

## Passage de WALK (ou RUN ?) à STOP
func move_stop():
	if not changing :
		change_position(STAND.FACE)
	elif moving :
		stoping = true # FIXME : ne marche que si une animation de changement de position est en cours
	pass

## Passage de STOP à JUMP
func move_jump():
	match from : # selon la position
		STAND.FACE :
			# C'est bon, on peut sauter
			change_position(STAND.JUMP)
		STAND.TOLEFT :
			change_position(STAND.FACE)
		STAND.TORIGHT :
			change_position(STAND.FACE)
			

## Passage de STOP à JUMP
func move_walkjump():
	match from : # selon la position
		STAND.FACE :
			# C'est bizarre
			pass #FIXME
		STAND.TOLEFT :
			change_position(STAND.JUMPLEFT)
		STAND.TORIGHT :
			change_position(STAND.JUMPRIGHT)
			

func take(objet : Area2D):
	print("took ",objet.name)
	taken.emit(objet)

func use(InBag):
	pass

## Interaction éventuelle avec l'objet InBag passé en paramètre
func action(inbag : InBag) -> InBag.ActionResult:
	if inbag.get_meta("name") == "Lanterne" :
		return accroche(inbag, $AccrocheHaut)
	else:
		return InBag.ActionResult.NONE

func accroche(inbag : InBag, point : Marker2D) -> InBag.ActionResult:
	if point.get_child_count() != 0 :
		return InBag.ActionResult.NONE
	else :
		inbag.get_parent().remove_child(inbag)
		inbag.position = Vector2(-inbag.size().x,0)
		point.add_child(inbag)
		update_anim()
		return InBag.ActionResult.INUSE

func decroche(point : Marker2D):
	var inbag = point.get_child(0)
	point.remove_child(inbag)
	# FIXME : on en fait quoi ? task #7
	inbag.discard()

## Déclenché par le signal de retrait du child d'un Marker2D
func _on_decroche(node: Node) -> void:
	assert(node is InBag,"On a décroché autre chose qu'un InBag")
	update_anim.call_deferred()

func porte(nominbag : String):
	for point in get_children():
		if point is Marker2D and point.get_child_count() != 0:
			var child = point.get_child(0)
			if child.get_meta("name") == nominbag :
				return true
	return false

func getinbag(nominbag, inchild : Node = null):
	for child in (self if (inchild == null) else inchild).get_children():
		if child is InBag and child.has_meta("name") and child.get_meta("name") == nominbag :
			return child
		var inbag = getinbag(nominbag,child)
		if inbag != null : return inbag
	return null

func change_action(to: ACT, inter: bool = false):
	if actionself == to:
		# On est toujours dans le même action, on laisse aller
		return
	
	if inter == false:
		# Ce n'est pas une action intermédiaire, on fixe l'action finale
		actionto = to # ici ?
	
	if movements.has(actionself) and movements.get(actionself).has(to):
		# fonctionnement générique
		var actname = movements.get(actionself).get(to)
		if actname is int :
			# il faut commencer par changer de position
			change_action(actname,true)
			return
		elif actname is String :
			if actname == "":
				# action vide définie, on considère qu'elle se fait automatiquement
				# FIXME
				actionself = actionto
				return
			var fn = Callable(self,actname)
			fn.call()
		else:
			# Il n'y a pas d'action de définie, on considère qu'elle se fait automatiquement
			# FIXME
			actionself = actionto

func _on_animated_finished() -> void:
	changing = false
	var to =  %AnimatedSprite.get_meta("to")
	from = to
	match to:
		STAND.FACE:
			moving = false
			jumping = false
			velocity.x = 0.0 # FIXME
			change_action(actionto)
		STAND.JUMP:
			jumping = true  # On peut déclencher au sens gravitationnel
			actionto = ACT.STOP #FIXME : 
			actionself = ACT.STOP #FIXME : 
			velocity.x = 0.0 # FIXME
			moving = false
		STAND.JUMPRIGHT , STAND.JUMPLEFT :
			walkjumping = true  # On peut déclencher au sens gravitationnel
			actionto = ACT.WALK #FIXME : 
			actionself = ACT.WALKJUMP #FIXME : 
			moving = true
		_:
			moving = true # TODO


func _on_animated_looped() -> void:
	if walkjumping:
		if %AnimatedSprite.animation == "walk" or \
				%AnimatedSprite.animation == "run" :
			# On est en train de faire un saut latéral, on a fini le pas
			%AnimatedSprite.stop()
			actionself = ACT.WALKJUMP
			change_action(actionto) # On relance l'action initiale (qui est peut-être la même que STOP ?)
		else:
			pass
		
	elif stoping :
		if %AnimatedSprite.animation == "walk" or \
				%AnimatedSprite.animation == "run" :
			# On est en train de s'arrêter en marche, on a fini le pas
			%AnimatedSprite.stop()
			# On a fini par s'arrêter
			stoping = false
			actionself = ACT.STOP
			velocity.x = 0.0 # TODO : à mettre ailleurs ?
			change_action(actionto) # On relance l'action initiale (qui est peut-être la même que STOP ?)
		else:
			pass
	
