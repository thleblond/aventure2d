extends TextureRect
class_name InBag

var _area2d : Area2D

## Creation de toute la structure de l'objet en inventaire à partir de l'Objet ramassé
func create(from : Objet) ->void:
	var sprite : Sprite2D = from.get_sprite()
	
	self.texture = AtlasTexture.new()
	self.texture.atlas = sprite.texture.atlas
	self.texture.region = sprite.texture.region
	self.size_flags_horizontal = TextureRect.SizeFlags.SIZE_FILL
	self.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
	self.z_index = 10
	self.set_meta("name",name)
	
	_area2d = Area2D.new()
	_area2d.position = Vector2(32,32) #TODO : calcul ?
	var collision : CollisionShape2D
	collision = CollisionShape2D.new()
	
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	
	collision.shape = shape
	_area2d.add_child(collision)
	self.add_child(_area2d)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func get_area2d() :
	return _area2d

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
