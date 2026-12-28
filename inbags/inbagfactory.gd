extends Node
class_name InBagFactory

@onready var inbagtscn : Resource = preload("res://inbags/inbag.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func get_inbag(type : String):
	var resname = "res://inbags/inbag_"+type.to_lower()+".tscn"
	var tscn : Resource
	if ResourceLoader.exists(resname):
		tscn = load(resname)
		return tscn.instantiate()
	else: 
		return inbagtscn.instantiate()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
