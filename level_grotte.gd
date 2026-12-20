extends Level

func _init():
	super._init()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	refspritesol = $Sol0/Terre

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func has_saison() -> bool:
	return false

func process_saison():
	pass

func _on_timer_luciole_timeout() -> void:
	# Toutes les X secondes, on ajoute un luciole  aléatoirement
	if randf() < 0.9 :
		var tscn : Resource = load("res://objets/luciole.tscn")
		var luciole = tscn.instantiate()
		self.add_child(luciole)

func cheat():
	for i in ["lanterne"]:
		var tscn = load("res://objets/"+i+".tscn")
		var inbagicon = ui.addtoinventory(tscn.instantiate())
		inbagicon.add_inbag_to_level.connect(addinbag.bind())
