extends MainMenuButton
class_name SoundTrackVolume

@export var text:RichTextLabel
var isOnVolume = false

func _ready() -> void:
	super._ready()
	hint = "The volume percentage of the soundtrack\nset the percentage by going to left or right"
	canAccept = false
	SetVolume(PLayerPrefs.GetPref("SoundtrackVolume",100))

func _process(delta: float) -> void:
	if !isOnVolume:
		return
	if !(Input.is_action_just_pressed("ui_left") || Input.is_action_just_pressed("ui_right")):
		return
	var volVal = PLayerPrefs.GetPref("SoundtrackVolume",100)
	if Input.is_action_just_pressed("ui_right"):
		volVal += 5
	elif Input.is_action_just_pressed("ui_left"):
		volVal -= 5
	GlobalAudio.PlayOneShot("res://Sounds/Fight/Squeak.wav",3)
	volVal = clampi(volVal,0,100)
	SetVolume(volVal)
	pass
func SetVolume(val):
	PLayerPrefs.SetPref("SoundtrackVolume",val)
	GlobalSoundtrack.SetVolumeMixer(val)
	text.text = "Soundtrack Volume: " + str(val)
func ActiveButton():
	pass

func OverlappedButton():
	isOnVolume = true
	pass
func UnOverlappedButton():
	isOnVolume = false
	pass
