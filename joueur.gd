extends CharacterBody2D


const SPEED = 100.0
const JUMP_VELOCITY = -300.0

var moving : bool = false

enum STAND {FACE, TORIGHT, TOLEFT, JUMP}
enum ACT {STOP, WALK, RUN, JUMP, CLIMB, DANCE}

var from : STAND = STAND.FACE
var changing : bool = false
var stoping : bool = false
var jumping : bool = false
var action : ACT = ACT.STOP

func _input(event : InputEvent):
	if event.is_action_pressed("debug"):
		print("from ",str(from))
		print("action ",str(action))
		print("changing ",changing)
		print("jumping ",jumping)
		print("stoping ",stoping)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		# Dans un premier temps, on s'arrête, puis on saute
		match action:
			ACT.STOP:
				if from == STAND.FACE :
					# C'est bon, on peut sauter
					change_position(STAND.JUMP)
		
		# Et d'abord on saute juste si on est arrêté
		
	if jumping:
		# Après l'animation, on est vraiment en train de sauter
		velocity.y = JUMP_VELOCITY
		action = ACT.JUMP
		jumping = false

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if moving :
		if direction:
			velocity.x = direction * SPEED
			if not %AnimatedSprite.is_playing():
				action = ACT.WALK
				%AnimatedSprite.play("walk")
				# FIXME : 
		else:
			# Passage à l'Arrêt
			if action == ACT.WALK:
				# Il faut finir le pas
				stoping = true
				pass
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

func change_position(to : STAND):
	if not changing :
		changing = true
		match from:
			STAND.FACE :
				match to:
					STAND.TORIGHT:
						%AnimatedSprite.flip_h = false
						%AnimatedSprite.play("turn")
						%AnimatedSprite.set_meta("to",to)
					STAND.TOLEFT:
						%AnimatedSprite.flip_h = true
						%AnimatedSprite.play("turn")
						%AnimatedSprite.set_meta("to",to)
					STAND.JUMP:
						%AnimatedSprite.flip_h = false
						%AnimatedSprite.play("jump")
						%AnimatedSprite.set_meta("to",to)
			STAND.TORIGHT:
				match to:
					STAND.TORIGHT:
						changing = false
						moving = true
					STAND.TOLEFT:
						%AnimatedSprite.flip_h = true
						%AnimatedSprite.play("turn")
					STAND.FACE :
						%AnimatedSprite.play_backwards("turn")
						%AnimatedSprite.set_meta("to",STAND.FACE)
					STAND.JUMP:
						%AnimatedSprite.play("turn")
						%AnimatedSprite.set_meta("to",STAND.FACE)
			STAND.TOLEFT:
				match to:
					STAND.TORIGHT:
						%AnimatedSprite.flip_h = false
						%AnimatedSprite.play("turn")
						%AnimatedSprite.set_meta("to",to)
					STAND.TOLEFT:
						changing = false
						moving = true
					STAND.FACE :
						%AnimatedSprite.play_backwards("turn")
						%AnimatedSprite.set_meta("to",STAND.FACE)
					STAND.JUMP :
						%AnimatedSprite.play_backwards("turn")
						%AnimatedSprite.set_meta("to",STAND.FACE)
			STAND.JUMP :
				match to:
					STAND.FACE :
						%AnimatedSprite.play_backwards("jump")
						%AnimatedSprite.set_meta("to",STAND.FACE)
				pass
	else:
		pass #TODO


func _on_animated_finished() -> void:
	changing = false
	var to =  %AnimatedSprite.get_meta("to")
	from = to
	match to:
		STAND.FACE:
			moving = false # TODO
			action = ACT.STOP
		STAND.JUMP:
			jumping = true
			moving = false # TODO
		_:
			moving = true # TODO


func _on_animated_looped() -> void:
	if stoping and %AnimatedSprite.animation == "walk":
		# On est en train de s'arrêter en marche, on a fini le pas
		%AnimatedSprite.stop()
		action = ACT.STOP
	pass # Replace with function body.
