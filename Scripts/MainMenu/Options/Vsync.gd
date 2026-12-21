extends MainMenuButton
class_name Vsync

@export var text:RichTextLabel
func _ready() -> void:
	super._ready()
	hint = "Syncs frame rate to your monitor's refresh rate to prevent screen tearing.\nMay slightly increase input lag."
	var isVsync = PLayerPrefs.GetPref("vSync",true)
	SetVsync(isVsync)
	SetColor(isVsync)

func ActiveButton():
	var isVsync = !PLayerPrefs.GetPref("vSync",true)
	SetVsync(isVsync)
	SetColor(isVsync)
	PLayerPrefs.SetPref("vSync",isVsync)

func SetColor(valid:bool):
	text.modulate = Color.YELLOW if valid else Color.WHITE

func SetVsync(valid:bool):
	if (valid):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
