extends Node2D

@export var float_speed: float = 2.0
@export var float_amplitude: float = 2.0
@export var isUp:bool
var baseY: float = 0.0
var lastY: float = 0.0
var phaseOffset: float = 0.0
var time: float = 0.0

func _ready() -> void:
	time = (3.0*(PI/2)) if isUp else PI/2.0
	phaseOffset = 0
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
