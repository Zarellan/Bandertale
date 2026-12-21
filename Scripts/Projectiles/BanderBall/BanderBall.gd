extends Area2D

var isTouching:bool = false
var fightHandler:FightHandler

var reachedPlatf:bool = false
var reachedDownBox:bool = false

var mov:Vector2
var gravit:bool = false
var gravPow:float = 0
var rotat:float = 0

var damageT = 32
var cooldown = 1
var isNerf = false
func _ready() -> void:
	fightHandler = get_tree().get_first_node_in_group("FightHandler")
	set_process(false)

var damaged = false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if isTouching:
		damaged = fightHandler.DamageSoul(damageT,cooldown)
		if damaged && isNerf:
			TweenUtils.tweenShake(fightHandler.camera,5,15,0.3,TweenUtils.Ease.OutCirc)
			queue_free()
	pass

func _physics_process(delta: float) -> void:
	position += mov * delta
	rotation_degrees += rotat * delta
	if (gravit):
		mov.y += gravPow * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Soul"):
		set_process(true)
		isTouching = true
	pass # Replace with function body.


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Soul"):
		set_process(false)
		isTouching = false
	pass # Replace with function body.
