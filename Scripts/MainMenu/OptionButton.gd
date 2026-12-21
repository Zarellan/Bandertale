extends MainMenuButton
class_name OptionsButton


@export var options:Options
func _ready() -> void:
	super._ready()

func ActiveButton():
	options.IsOptions(true)
	TweenUtils.tweenY(options,0,0.3,TweenUtils.Ease.OutCirc)
