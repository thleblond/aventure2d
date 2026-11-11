extends CharacterBody2D


const SPEED = 100.0
const JUMP_VELOCITY = -300.0

var moving : bool = false

enum STAND {FACE, TORIGHT, TOLEFT, JUMP}
enum ACT {STOP, WALK, RUN, JUMP, CLIMB, DANCE}

var from : STAND = STAND.FACE
var changing : bool = false
var changeto : STAND = STAND.FACE

var stoping : bool = false
var jumping : bool = false

var action : ACT = ACT.STOP
var actionto : ACT = ACT.STOP

func printstatus():
		print("from ",str(from))
		print("action ",str(action), " to ", actionto)
		print("moving ",moving)
		print("changing ",changing)
		print("jumping ",jumping)
		print("stoping ",stoping)
		if is_on_floor() : print("  on floor ")
		print ("-------------------------")
	
func _input(event : InputEvent):
	if event.is_action_pressed("debug"):
		printstatus()


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		# Dans un premier temps, on s'arrête, puis on saute
		change_action(ACT.JUMP)
		#FIXME : check chinging ?
		
	if jumping:
		# Après l'animation, on est vraiment en train de sauter
		velocity.y = JUMP_VELOCITY
		action = ACT.JUMP
		jumping = false

	var direction : float
	if is_on_floor():
		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		direction = Input.get_axis("left", "right")
	
	if moving : # WALK ? RUN ?
		if direction:
			velocity.x = direction * SPEED
			if not %AnimatedSprite.is_playing():
				action = ACT.WALK
				%AnimatedSprite.play("walk")
		else:
			# Passage à l'Arrêt
			if action == ACT.WALK  or  action == ACT.RUN:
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
	
	if is_on_floor() and action == ACT.JUMP :
		# On vient d'aterrir
		change_position(STAND.FACE)

func face_to_toright():
	%AnimatedSprite.flip_h = false
	%AnimatedSprite.play("turn")
	%AnimatedSprite.set_meta("to",STAND.TORIGHT)
	
func toright_to_face():
	%AnimatedSprite.play_backwards("turn")
	%AnimatedSprite.set_meta("to",STAND.FACE)
	
func face_to_toleft():
	%AnimatedSprite.flip_h = true
	%AnimatedSprite.play("turn")
	%AnimatedSprite.set_meta("to",STAND.TOLEFT)
	
func toleft_to_face():
	%AnimatedSprite.play_backwards("turn")
	%AnimatedSprite.set_meta("to",STAND.FACE)
	
func face_to_jump():
	%AnimatedSprite.flip_h = false
	%AnimatedSprite.play("jump")
	%AnimatedSprite.set_meta("to",STAND.JUMP)

func jump_to_face():
	%AnimatedSprite.flip_h = false
	%AnimatedSprite.play_backwards("jump")
	%AnimatedSprite.set_meta("to",STAND.FACE)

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
	}
	,STAND.TOLEFT: {
		STAND.TORIGHT : STAND.FACE
		,STAND.FACE : "toleft_to_face"
		,STAND.TOLEFT : ""
		,STAND.JUMP : STAND.FACE
	}
	,STAND.JUMP: {
		STAND.TORIGHT : ""
		,STAND.FACE : "jump_to_face"
		,STAND.TOLEFT : ""
		,STAND.JUMP : ""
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
		changing = true
		match from:
			STAND.FACE :
				match to:
					_:
						pass
			STAND.TORIGHT:
				pass
				#match to:
					#STAND.TORIGHT:
						#changing = false
						#moving = true
					#STAND.JUMP:
						#%AnimatedSprite.play("turn")
						#%AnimatedSprite.set_meta("to",STAND.FACE)
			STAND.TOLEFT:
				pass
				#match to:
					#STAND.TORIGHT:
						#%AnimatedSprite.flip_h = false
						#%AnimatedSprite.play("turn")
						#%AnimatedSprite.set_meta("to",to)
					#STAND.TOLEFT:
						#changing = false
						#moving = true
					#STAND.JUMP :
						#%AnimatedSprite.play_backwards("turn")
						#%AnimatedSprite.set_meta("to",STAND.FACE)

# table des from : to : action (enum, funcname, Dictionary-TODO)
var movements : Dictionary = {
	ACT.WALK: {
		ACT.STOP : "move_stop"
		,ACT.JUMP : ACT.STOP
	},
	ACT.STOP: {
		ACT.WALK : "walk"
		,ACT.JUMP : "move_jump"
	},
	ACT.JUMP: {
		ACT.STOP : ""
		,ACT.JUMP : ""
	}
}

## Passage de WALK (ou RUN ?) à STOP
func move_stop():
	if moving :
		stoping = true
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
			

func change_action(to: ACT, inter: bool = false):
	if action == to:
		# On est toujours dans le même action, on laisse aller
		return
	
	if inter == false:
		# Ce n'est pas une action intermédiaire, on fixe l'action finale
		actionto = to # ici ?
	
	if movements.has(action) and movements.get(action).has(to):
		# fonctionnement générique
		var actname = movements.get(action).get(to)
		if actname is int :
			# il faut commencer par changer de position
			change_action(actname,true)
			return
		elif actname is String :
			if actname == "":
				# action vide définie, on considère qu'elle se fait automatiquement
				# FIXME
				action = actionto
				return
			var fn = Callable(self,actname)
			fn.call()
		else:
			# Il n'y a pas d'action de définie, on considère qu'elle se fait automatiquement
			# FIXME
			action = actionto
			pass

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
			action = ACT.STOP #FIXME : 
			velocity.x = 0.0 # FIXME
			moving = false
		_:
			moving = true # TODO


func _on_animated_looped() -> void:
	if stoping :
		if %AnimatedSprite.animation == "walk" or \
				%AnimatedSprite.animation == "run" :
			# On est en train de s'arrêter en marche, on a fini le pas
			%AnimatedSprite.stop()
			# On a fini par s'arrêter
			stoping = false
			action = ACT.STOP
			velocity.x = 0.0 # TODO : à mettre ailleurs ?
			change_action(actionto) # On relance l'action initiale (qui est peut-être la même que STOP ?)
		else:
			pass
	
