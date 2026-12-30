extends InBag

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()

func capture(contenant : Node2D):
	$Capturing.capture(contenant) # TODO : pas joli, à refactorer

func isfull():
	return $Capturing.isfull()

func fade(delta : float):
	for luciole in $Capturing.contenu :
		luciole.fade(delta)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	print ("contact lanterne avec ", body)
	if body is Luciole :
		var luciole : Luciole = body as Luciole
		luciole.action(self)
	else:
		super._on_body_entered(body)
