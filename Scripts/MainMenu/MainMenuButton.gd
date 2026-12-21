extends Node2D
class_name MainMenuButton

@export var float_speed: float = 2.0
@export var float_amplitude: float = 2.0

var baseY: float = 0.0
var lastY: float = 0.0
var phaseOffset: float = 0.0
var time: float = 0.0

var hint:String = ""

var canAccept:bool = true
func _ready() -> void:
	phaseOffset = randf_range(-20.0, 20.0)
	baseY = position.y
	lastY = position.y

func setBaseY(newY: float) -> void:
	baseY = newY
	var waveOffset := sin((time * float_speed) + phaseOffset) * float_amplitude
	position.y = baseY + waveOffset
	lastY = position.y

func FloatingObject(delta, speed:float = 1, amplitude:float = 1):
	if not is_equal_approx(position.y, lastY):
		baseY += position.y - lastY

	time += delta
	var waveOffset := sin((time * speed) + phaseOffset) * amplitude
	position.y = baseY + waveOffset
	lastY = position.y

func _process(delta: float) -> void:
	FloatingObject(delta, float_speed, float_amplitude)

func ActiveButton():
	pass

func OverlappedButton():
	pass

func UnOverlappedButton():
	pass
