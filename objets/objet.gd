extends Area2D
class_name Objet

@export var autocatch : bool = false
var catchable : bool = false
var body : CharacterBody2D = null

# Actions dans l'inventaire
var dragged : bool = false
var dropable : bool = false
var dropzone : Node2D
var startpos : Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.hide()
	pass # Replace with function body.

func get_sprite():
	return $Sprite2D

func toinventory() -> TextureRect:
	var sprite : Sprite2D = self.get_sprite()
	var textrect = TextureRect.new()
	textrect.texture = AtlasTexture.new()
	textrect.texture.atlas = sprite.texture.atlas
	textrect.texture.region = sprite.texture.region
	textrect.size_flags_horizontal = TextureRect.SizeFlags.SIZE_FILL
	textrect.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
	textrect.z_index = 10
	textrect.set_meta("name",self.name)
	
	var area2d : Area2D
	area2d = Area2D.new()
	area2d.position = Vector2(32,32) #TODO : calcul
	var collision : CollisionShape2D
	collision = CollisionShape2D.new()
	
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	
	collision.shape = shape
	area2d.add_child(collision)
	textrect.add_child(area2d)
	return textrect


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("take") and catchable and body != null:
		body.take(self)
		self.queue_free() #FIXME/TODO
	pass
	

func _on_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		catchable = true
		body = abody
		$Label.show()

func _on_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		catchable = false
		body = null
		$Label.hide()
