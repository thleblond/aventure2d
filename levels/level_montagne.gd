extends Level

var workplace : WorkPlace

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
	workplace = $Camera2D/WorkPlace
	workplace.back_to_inventory.connect(backtoinventory.bind())
	workplace.new_in_inventory.connect(inbagtoinventory.bind())
	workplace.hide()
	
	refspritesol = $Sol0/Herbes
	$EntreeGrotte.hide()
	
func showworkplace():
	#workplace.position = _initial_workplace_position+get_viewport().get_camera_2d().position
	workplace.show()
	
func hideworkplace():
	workplace.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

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

func _on_timer_oiseau_timeout() -> void:
	# Toutes les X secondes, on ajoute un oiseau  aléatoirement
	if randf() < 0.9 :
		var tscn : Resource = load("res://decor/oiseau.tscn")
		var oiseau = tscn.instantiate()
		oiseau.cam = get_viewport().get_camera_2d()
		self.add_child(oiseau)
		
	for oiseau in get_children() :
		if oiseau is Oiseau :
			if oiseau.global_position.x > cam.get_screen_center_position().x + 1000 or \
			   oiseau.global_position.x < cam.get_screen_center_position().x - 1000 :
				oiseau.queue_free()

func _on_timer_milan_timeout() -> void:
	# Toutes les X secondes, on ajoute un oiseau  aléatoirement
	if randf() < 0.5 :
		var tscn : Resource = load("res://objets/milan.tscn")
		var milan = tscn.instantiate()
		self.add_child(milan)

func cheat():
	for i in ["baton", "plume", "hache", "fleur", "cle", "champignon", "loupe"]:
		var tscn = load("res://objets/"+i+".tscn")
		sac.objettoinventory(tscn.instantiate())
		
		workplace.show()
		var entree = Utils.find_node("EntreeGrotte",self)
		if entree != null :
			entree.position.x = 300
