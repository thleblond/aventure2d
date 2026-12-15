extends Level

func _init():
	super._init()
	#TODO get window_width from property display/window/size/viewport_height
	saisons[0] = {"res" : "res://resources/sprites/decor0000.png", "neige" : false }
	saisons[1] = {"res" : "res://resources/sprites/decor0005.png", "neige" : true }
	saisons[5] = {"res" : "res://resources/sprites/decor0000.png", "neige" : false }
	# tableau des clés de saison, pour éviter le calcul à chaque _process
	saisonskeys =saisons.keys()
	saisonskeys.sort()
	saisonskeys.reverse()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	refspritesol = $Sol0/Herbes
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	pass

func has_saison() -> bool:
	return true

func process_saison():
	var posperso = int(joueur.position.x/window_width)
	saison_now = saisons[0]
	saison_next = saisons[0]
	
	for pos in saisonskeys:
		if posperso >= pos :
			saison_now = saisons[pos]
			break
	for pos in saisonskeys:
		if (posperso+1) >= pos :
			saison_next = saisons[pos]
			break
