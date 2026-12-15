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
