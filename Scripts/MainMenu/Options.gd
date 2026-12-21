extends Node2D
class_name Options

@export var mainmenuNode:MainMenu
@export var soul:Node2D
@export var options:Array[MainMenuButton]
@export var hintText:RichTextLabel

@export var upSpr:Sprite2D
@export var downSpr:Sprite2D

var isOption := false
var indexOption := 0
var scrollOffset := 0
var slot_y:Array[float] = []
var maxVisible = 4

var startPosition:float = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if options.size() > 0:
		startPosition = options[0].position.y
	var count = mini(maxVisible,options.size())
	for i in range(count):
		var val = startPosition + (70 * i)
		options[i].setBaseY(val)
		slot_y.append(val)
	UpdateVisibleWindow()
	pass # Replace with function body.

func _process(delta: float) -> void:
	if !isOption:
		return
	if Input.is_action_just_pressed("ui_up"):
		Change(-1)
	elif Input.is_action_just_pressed("ui_down"):
		Change(1)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _unhandled_input(event: InputEvent) -> void:
	if !isOption:
		return
	if event.is_action_pressed("ActionAccept") && options[indexOption].canAccept:
		get_viewport().set_input_as_handled()
		SelectAudioSound()
		options[indexOption].ActiveButton()
	if event.is_action_pressed("ActionCancel"):
		get_viewport().set_input_as_handled()
		mainmenuNode.BackToMainMenu()
		IsOptions(false)

func IsOptions(enter:bool):
	if enter:
		isOption = true
		mainmenuNode.isMain = false
		Change(0)
		TweenUtils.tweenY(self,0,0.3,TweenUtils.Ease.OutCirc)
	else:
		isOption = false
		TweenUtils.tweenY(self,-480,0.3,TweenUtils.Ease.InSine)

func Change(inc:int):
	indexOption = posmod(indexOption + inc,options.size())
	
	if indexOption < scrollOffset:
		scrollOffset = indexOption
	elif indexOption >= scrollOffset + maxVisible:
		scrollOffset = indexOption - maxVisible + 1
	
	UpdateVisibleWindow()
	
	soul.reparent(options[indexOption])
	soul.position = Vector2.ZERO
	if inc != 0:
		SqueakAudio()
	for i in range(options.size()):
		if i != indexOption:
			options[i].UnOverlappedButton()
	options[indexOption].OverlappedButton()
	hintText.text = options[indexOption].hint

func UpdateVisibleWindow():
	for i in range(options.size()):
		if i >= scrollOffset and i < scrollOffset + maxVisible:
			options[i].visible = true
			options[i].setBaseY(slot_y[i - scrollOffset])
		else:
			options[i].visible = false
	
	upSpr.visible = (scrollOffset > 0)
	downSpr.visible = scrollOffset + maxVisible < options.size()

func SqueakAudio():
	GlobalAudio.PlayOneShot("res://Sounds/Fight/Squeak.wav",3)

func SelectAudioSound():
	GlobalAudio.PlayOneShot("res://Sounds/Fight/select.wav",2)
