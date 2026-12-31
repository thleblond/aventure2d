extends Level

func _init():
	super._init()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	refspritesol = $Sol0/Sable

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func has_saison() -> bool:
	return false

func process_saison():
	pass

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

func _on_timer_bateau_timeout() -> void:
	# Toutes les X secondes, on ajoute un oiseau  aléatoirement
	if randf() < 0.5 :
		var tscn : Resource = load("res://decor/bateau.tscn")
		var bateau = tscn.instantiate()
		bateau.cam = get_viewport().get_camera_2d()
		self.add_child(bateau)
		
	for bateau in get_children() :
		if bateau is Bateau :
			if bateau.global_position.x > cam.get_screen_center_position().x + 1000 or \
			   bateau.global_position.x < cam.get_screen_center_position().x - 1000 :
				bateau.queue_free()


func cheat():
	for i in ["baton", "plume",  "fleur", "cle"]:
		var tscn = load("res://objets/"+i+".tscn")
		ui.sac.objettoinventory(tscn.instantiate())
		
		ui.workplace.show()
		var entree = Utils.find_node("EntreeGrotte",self)
		if entree != null :
			entree.position.x = 300
