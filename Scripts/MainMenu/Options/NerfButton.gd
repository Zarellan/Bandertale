extends MainMenuButton
class_name NerfButton

@export var text:RichTextLabel
func _ready() -> void:
	super._ready()
	hint = "Make the attacks 3 times weaker and some attacks will disappear on hit\nthis option is made for people who value their sanity."
	var isNerf = PLayerPrefs.GetPref("nerf",false)
	FightHandler.nerf = isNerf
	SetColor(isNerf)

func ActiveButton():
	var isNerf = !PLayerPrefs.GetPref("nerf",false)
	FightHandler.nerf = isNerf
	SetColor(isNerf)
	PLayerPrefs.SetPref("nerf",isNerf)

func SetColor(valid:bool):
	text.modulate = Color.YELLOW if valid else Color.WHITE
