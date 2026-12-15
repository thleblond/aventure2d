extends Node2D

@export var startnight : float
@export var stopnight : float
@export var midnight : float
@export var halfnight : float
@export var nightcolor : Color = Color(0.0,0.06,0.114)
@export var daycolor : Color = Color(1.0,1.0,0.8)

var _cam : Camera2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if midnight == 0 :
		midnight = (stopnight+startnight)/2
	if halfnight == 0 :
		halfnight = (stopnight-startnight)/2

func init_positions(a_start, a_stop, a_midnight, a_halfnight):
	startnight = a_start
	stopnight = a_stop
	halfnight = a_halfnight
	midnight = a_midnight

func changelight():
	if _cam == null :
		_cam = get_viewport().get_camera_2d()
	var campos = _cam.global_position
	if campos.x > startnight and campos.x < stopnight :
		var factor : float = (halfnight-abs(campos.x-midnight))/halfnight
		var fr : float =  1.0 - factor*(1.0-nightcolor.r)
		var fg : float =  1.0 - factor*(1.0-nightcolor.g)
		var fb : float =  1.0 - factor*(1.0-nightcolor.b)
		$CanvasJourNuit.color = Color(fr,fg,0.8*fb,1.0)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	changelight()
