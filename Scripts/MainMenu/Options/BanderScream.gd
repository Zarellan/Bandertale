extends MainMenuButton
class_name BanderScream

@export var text:RichTextLabel
@export var keyToChange = ""
@export var defaultValue = false
func _ready() -> void:
	super._ready()
	hint = "the bander blaster will scream when it blast\nTurn it off if you have scream sensitivity"
	var valid = PLayerPrefs.GetPref(keyToChange,defaultValue)
	SetColor(valid)

func ActiveButton():
	var valid = !PLayerPrefs.GetPref(keyToChange,defaultValue)
	SetColor(valid)
	PLayerPrefs.SetPref(keyToChange,valid)

func SetColor(valid:bool):
	text.modulate = Color.YELLOW if valid else Color.WHITE
