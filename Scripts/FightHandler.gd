extends Node2D
class_name FightHandler


var fightSystemHandle = [
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack1.gd",
	"BoxDialogue":"you felt regret of your action[speed,0.5]...[speed,0.04]yet you don't =)",
	"enemyToPlayDiag":["نخش في الجلد نخش"],
	"lang":"arabic"},
	
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack2.gd",
	"BoxDialogue":"there is some suspision about the way his face attached to his body",
	"enemyToPlayDiag":["يقطع ذا الوجه"],
	"lang":"arabic"},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack3.gd",
	"BoxDialogue":"you are trying to understand what he is trying to say",
	"enemyToPlayDiag":["اقول اجلوداك","يعني اجلوداك جلد"],
	"lang":"arabic"},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack4.gd",
	"BoxDialogue":"yep[wait,0.5] you still didn't understand what he is trying to say",
	"enemyToPlayDiag":["[func,ChangeBanderFace,bander face 4][func,ChangeBanderBody,84]تميس بلاستر"," [func,ChangeBanderFace,banderitax face 3][func,ChangeBanderBody,5]او بندر بلاستر"],
	"lang":"arabic"},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack5.gd",
	"BoxDialogue":"bander feels confident with his approach",
	"enemyToPlayDiag":["yep [wait,0.5] [func,ChangeBanderFace,bander face 4][func,ChangeBanderBody,82]he is dead"]},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack6.gd",
	"BoxDialogue":"you saw what you have done ?[wait,0.5]\nyou did a great job =)",
	"enemyToPlayDiag":["احم احم"]},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack7.gd",
	"BoxDialogue":"huh[speed,0.5]...[speed,0.06]that was unexpected",
	"enemyToPlayDiag":["[func,ChangeBanderFace,banderitax face 3]يا ابني","انت دائماً تتفلسف"]},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack8.gd",
	"BoxDialogue":"the potato tasted delicious thought =)",
	"enemyToPlayDiag":["رجعلي البطاطا الأكلتها"],
	"lang":"arabic"},
]
var fightSystemHandle2 = [
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack9.gd",
	"BoxDialogue":"COME ON WE THOUGHT WE GOT HIM",
	"enemyToPlayDiag":["نخش في الجلد نخش"],
	"lang":"arabic"},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack10.gd",
	"BoxDialogue":"ok[speed,0.5]...[speed,0.04]he got us there",
	"enemyToPlayDiag":["نخش في الجلد نخش2"],
	"lang":"arabic"},
	{"attack":"res://Scripts/Attacks/AttackTypes/Attack11.gd",
	"BoxDialogue":"COME ON WE THOUGHT WE GOT HIM",
	"enemyToPlayDiag":["نخش في الجلد نخش2"],
	"lang":"arabic"},
	]
var enemyDialogueToPlay = []
@export var enemy:Enemy

@export var camera:Camera2D

@export var blackBack:ColorRect

#region DebugMode
var undye = false
#endregion
#region customizeable

var turns = 0
static var nerf = false
var basedOfEnemyHealth = false # if false, you must make the enemy die on specific turn, else it's unbeatable
#endregion

static var waitAction = false #important to avoid race condition problem
@export var soul:Soul
@export var buttons:Array[Node2D]
@export var boxText:Node2D
@export var box:BoxHandler

#region healthManager
@export var healthBar:TextureProgressBar
@export var healthText:RichTextLabel
var health:int = 92
var maxHealth:int = 92
#endregion

#region EnemyManager
var isEnemyAttack:bool = false
var isMain:bool = false
var mainIndex:int = 0
#endregion

var firstAttackSpec:bool = false #I was stuck so I used hardcode method
var fighted = false
var mercyOption = false
var dialogueStart = true
static var checkPoint = true
var firstAttackCheckpoint = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PhoneControls.set_camera_limits(soul.get_node("GameCamera"),0, -10000000, 640, 480)
	HealSoul(0)
	blackBack.visible = true
	TweenUtils.tweenCustom(self,blackBack.color.a,0,0.3,TweenUtils.Ease.linear,func(val):
		blackBack.color.a = val)
	enemy.headSpr.texture = load("res://Sprites/BanderHead/banderitax face 3.png")
	Engine.max_fps = 60
	undye = false
	box.visible = false
	soul.visible = false
	GlobalSoundtrack.PlaySoundtrack("res://Sounds/BirdNoise.ogg")
	await get_tree().create_timer(1,false).timeout
	enemy.PlayDialogue(["سلام عليكم"],"arabic","")
	GlobalAudio.PlayOneShot("res://Sounds/BanderVoices/bander salam.ogg")
	#ForceStartAttack("res://Scripts/Attacks/AttackTypes/Attack11.gd")
	if (checkPoint):
		CheckPoint()
	pass # Replace with function body.
var dialogueStart2 = false

func CheckPoint():
	fightSystemHandle = fightSystemHandle2
	turns = 0
	mercyOption = false
	fighted = false
	firstAttackSpec = true
	att = true
	dialogueStart = false
	dialogueStart2 = true
	firstAttackCheckpoint = true
	checkPoint = true

@export var textDig:TextAdv

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if (isMain):
		if Input.is_action_just_pressed("ui_left"):
			MainChoices(-1)
		if Input.is_action_just_pressed("ui_right"):
			MainChoices(1)
		if Input.is_action_just_pressed("ActionAccept"):
			ActivateChoice()
		if Input.is_action_just_pressed("ActionCancel"):
			textDig.ForceFinish()
	ActProcess()
	ItemProcess()
	if (cooldownDamage > -0.2):
		cooldownDamage -= _delta
	pass

func SetTurn(shouldAttack):
	if !shouldAttack:
		isMain = true
		MainChoices(0)
		soul.FightEnd()
		if (!attackData.instantBoxMove):
			TweenUtils.tweenCustom(self,box.box_size,Vector2(590.97,155.1),0.3,TweenUtils.Ease.OutCirc,func(val):
				box.box_size = val)
			TweenUtils.tweenX(box,325.0,0.3,TweenUtils.Ease.OutCirc)
			TweenUtils.tweenY(box,307.0,0.3,TweenUtils.Ease.OutCirc)
		else:
			box.box_size = Vector2(590.97,155.1)
			box.position = Vector2(325,307)
		soul.visible = true
	else:
		boxText.visible = false
		pass
	isEnemyAttack = shouldAttack
var attackData
func StartAttacking(): # WARNING: if you want instant attack, use ForceStartAttack instead
	if (!attackData):
		print("no attack exist")
		EndDefense()
		textDig.startDialogue("[color=red]SYSTEM WARNING[color=white]: no attack applied",0.06)
		return
	attackData.StartAttack()
	pass
func ForceStartAttack(st:String):
	attackData = load(st).new() as Attacks
	attackData.fightHandler = self
	add_child(attackData)
	attackData.PrepareAttack()
	soul.ChangeSoulType(soul.SoulType.idle)
	soul.position = box.position
	if (!attackData.instantBoxMove):
		TweenUtils.tweenCustom(self,box.box_size,attackData.boxSize,0.3,TweenUtils.Ease.OutCirc,func(val):
			box.box_size = val)
	else:
		box.box_size = attackData.boxSize
	SetTurn(true)
	attackData.StartAttack()

func MainChoices(inc:int):
	mainIndex += inc
	OutBoundCheck(buttons)
	soul.position = buttons[mainIndex].position - Vector2(40,0)
	for i in range(buttons.size()):
		if i != mainIndex:
			buttons[i].texture = buttons[i].defaultButton
	buttons[mainIndex].texture = buttons[mainIndex].buttonChecked
	if (inc != 0):
		SqueakAudio()
	pass
var st = "res://Scripts/Attacks/AttackTypes/AttackTest.gd"
var att = false
func EnemyDialogueStart(): #always start when ending player turn
	if (turns == (fightSystemHandle.size()-1) && !checkPoint): # for demo only
		if fighted:
			CheckPoint()
			return
		else:
			SetTurn(false)
			boxText.visible = true
			textDig.startDialogue("[shake=50]THIS IS YOUR CHANCE",0.06,"res://Sounds/Dialogues/Text2.wav", 4)
			return
	if (fighted && att):
		turns += 1
	att = true
	attackData = load(fightSystemHandle[turns]["attack"]).new() as Attacks
	attackData.fightHandler = self
	add_child(attackData)
	attackData.PrepareAttack()
	soul.ChangeSoulType(soul.SoulType.idle)
	soul.position = box.position
	if (!attackData.instantBoxMove):
		TweenUtils.tweenCustom(self,box.box_size,attackData.boxSize,0.3,TweenUtils.Ease.OutCirc,func(val):
			box.box_size = val)
		TweenUtils.tweenX(box,attackData.boxPos.x,0.3,TweenUtils.Ease.OutCirc)
		TweenUtils.tweenY(box,attackData.boxPos.y,0.3,TweenUtils.Ease.OutCirc)
	else:
		box.box_size = attackData.boxSize
		box.position = attackData.boxPos
	SetTurn(true)
	if (fighted):
		enemyDialogueToPlay = fightSystemHandle[turns]["enemyToPlayDiag"]
		fighted = false
	enemy.PlayDialogue(enemyDialogueToPlay, fightSystemHandle[turns].get("lang", "english"))
	enemyDialogueToPlay = []
	#enemy.PlayDialogue("tames blaster")

func EnemyDialogueEnd():
	if (dialogueStart):
		box.visible = true
		GlobalSoundtrack.stop()
		ForceStartAttack("res://Scripts/Attacks/AttackTypes/FirstAttack.gd")
		dialogueStart = false
		return
	if (dialogueStart2):
		enemy.anim.play("Idle")
		ChangeBanderFace("BanderMoon")
		box.visible = true
		GlobalSoundtrack.PlaySoundtrack("res://Soundtrack/deltarune megalovania.ogg")
		ForceStartAttack(fightSystemHandle[0]["attack"])
		dialogueStart2 = false
	if (mercyOption):
		SetTurn(false)
		boxText.visible = true
		textDig.startDialogue("[shake=50]THIS IS YOUR CHANCE",0.06,"res://Sounds/Dialogues/Text2.wav", 4)
		return
	if (!firstAttackSpec):
		attackData.queue_free()
		textDig.startDialogue(fightSystemHandle[turns]["BoxDialogue"],0.06,"res://Sounds/Dialogues/Text2.wav", 4)
		EndDefense(false)
		firstAttackSpec = true
		enemy.anim.play("Idle")
		GlobalSoundtrack.PlaySoundtrack("res://Soundtrack/deltarune megalovania.ogg")
	else:
		if (!firstAttackCheckpoint):
			StartAttacking()
		else:
			firstAttackCheckpoint = false

func RestForWar():
	mercyOption = true
	TweenUtils.tweenCustom(self,box.box_size,Vector2(590.97,155.1),0.3,TweenUtils.Ease.OutCirc,func(val):
		box.box_size = val)
	TweenUtils.tweenX(box,325.0,0.3,TweenUtils.Ease.OutCirc)
	TweenUtils.tweenY(box,307.0,0.3,TweenUtils.Ease.OutCirc)
	enemy.headSpr.texture = load("res://Sprites/BanderHead/bander face 6.png")
	enemy.PlayDialogue(["الكلية[wait,0.5]\nالكلية تعبت"], "arabic")
	GlobalSoundtrack.stop()
func HideAttackPanel():
	buttons[0].attackPanel.visible = false
func EndDefense(incTurn:bool = false):
	if (turns == (fightSystemHandle.size()-1)):
		RestForWar()
		return
	SetTurn(false)
	boxText.visible = true
	
	if (att):
		textDig.startDialogue(fightSystemHandle[turns]["BoxDialogue"],0.04,"res://Sounds/Dialogues/Text2.wav", 4)
	else:
		textDig.startDialogue("Bander is fighting you",0.04,"res://Sounds/Dialogues/Text2.wav", 4)
	if (turns == 1):
		firstAttackSpec = true
	if (incTurn):
		turns += 1

func CleanChoices():
	for i in range(buttons.size()):
		buttons[i].texture = buttons[i].defaultButton

func ActivateChoice():
	if (!buttons[mainIndex].Allowed()):
		return
	textDig.ForceFinish()
	buttons[mainIndex].waitAction = true
	buttons[mainIndex].Activate()
	isMain = false
	boxText.visible = false
	SelectAudioSound()

func OutBoundCheck(sizeArr:Array):
	if (mainIndex > sizeArr.size()-1):
		mainIndex = 0
	if (mainIndex < 0):
		mainIndex = sizeArr.size()-1
	pass

var pressedAct = false

func IsActed(tex):
	pressedAct = true
	ActActionType(tex)

func ActProcess():
	if !pressedAct || waitAction:
		waitAction = false
		return
	if (Input.is_action_just_pressed("ActionCancel")):
		textDig.ForceFinish()
	if (Input.is_action_just_pressed("ActionAccept") && textDig.finishedDial):
		if (BoxDialogueArrayCheck()):
			pressedAct = false

var pressedItem = false
func IsItemed(tex:ItemData):
	pressedItem = true
	ItemActionType(tex.itemName)

func ItemProcess():
	if !pressedItem || waitAction:
		waitAction = false
		return
	if (Input.is_action_just_pressed("ActionCancel")):
		textDig.ForceFinish()
	if (Input.is_action_just_pressed("ActionAccept") && textDig.finishedDial):
		if (BoxDialogueArrayCheck()):
			pressedItem = false

var pressedMercy = false
func IsMercy(tex:ItemData):
	pressedMercy = true
	MercyAction()

func MercyProcess():
	if !pressedMercy || waitAction:
		waitAction = false
		return
	if (Input.is_action_just_pressed("ActionCancel")):
		textDig.ForceFinish()
	if (Input.is_action_just_pressed("ActionAccept") && textDig.finishedDial):
		if (BoxDialogueArrayCheck()):
			pressedMercy = false

var indexDial = 0
var diagTemp:Array

func BattleDialogueEncounter(st:Array):
	if (st.is_empty()):
		EnemyDialogueStart()
		return
	indexDial = 0
	diagTemp = st
	boxText.visible = true
	textDig.startDialogue(diagTemp[indexDial],0.04, "res://Sounds/Dialogues/Text2.wav",4)
	soul.visible = false

func BoxDialogueArrayCheck():
	if (diagTemp.is_empty()):
		EnemyDialogueStart()
		return true
	if (diagTemp.size()-1 <= indexDial):
		EnemyDialogueStart()
		return true
	else:
		indexDial += 1
		textDig.startDialogue(diagTemp[indexDial],0.06, "res://Sounds/Dialogues/Text2.wav",4)
		return false

func BackToMain():
	isMain = true
	boxText.visible = true
	MainChoices(0)

func HealSoul(healValue:int):
	health = clamp(health+healValue,0,maxHealth)
	healthBar.value = health
	healthText.text = str(health) + "/" + str(maxHealth)
	if (healValue != 0):
		GlobalAudio.PlayOneShot("res://Sounds/Fight/Heal.wav",0)
	return true

var cooldownDamage = 0
var damageAudio:AudioStreamPlayer
func DamageSoul(damageValue:int,cooldownDam:float = 0.05):
	if (undye):
		return false
	if (cooldownDamage > 0.0):
		return false
	var damageVal = damageValue
	if (nerf):
		damageVal = max(damageVal/3,1)
	health = max(health-damageVal,0)
	healthBar.value = health
	healthText.text = str(health) + "/" + str(maxHealth)
	cooldownDamage = cooldownDam
	if (damageVal != 0):
		if (is_instance_valid(damageAudio) && damageAudio.playing): # avoid overlap audio damage
			damageAudio.stop()
		damageAudio = GlobalAudio.PlayOneShot("res://Sounds/Fight/Hurt.wav",-3)
	if (health <= 0):
		GameOver()
	return true

func GameOver():
	get_tree().paused = true
	var raw_pos: Vector2 = get_viewport().get_canvas_transform() * soul.global_position
	GameOverScript.heartPos = PhoneControls.to_game_screen_pos(raw_pos)
	GameOverScript.heartColor = soul.soulSprite.self_modulate
	GlobalSoundtrack.stop()
	await get_tree().create_timer(0.4, true).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")

func SqueakAudio():
	GlobalAudio.PlayOneShot("res://Sounds/Fight/Squeak.wav",3)
func SelectAudioSound():
	GlobalAudio.PlayOneShot("res://Sounds/Fight/select.wav",2)

# customizeable functions
func ActActionType(st:String):
	match (st):
		"check":
			BattleDialogueEncounter(["* ATK 99 DEF 99\n* he loves tames"])
			enemyDialogueToPlay = []
		_:
			pressedAct = false
			EnemyDialogueStart()
	pass

func ItemActionType(st:String):
	match (st):
		"Potato":
			HealSoul(54)
			BattleDialogueEncounter(["The potato healed you 54 HP[wait,0.5]\nyou made bander hungry"])
		"Chocolate\nCake":
			HealSoul(999)
			BattleDialogueEncounter(["You gained max HP[wait,0.5]\nyet you gained 1 KG"])
		"Curly Potato":
			HealSoul(70)
			BattleDialogueEncounter(["You gained 70 HP[wait,0.5]\n"])
		_:
			pressedItem = false
			EnemyDialogueStart()
	pass

func ChangeBanderFace(faceName):
	enemy.headSpr.texture = load("res://Sprites/BanderHead/"+faceName+".png")
func ChangeBanderBody(regionx = 5):
	var regionxx = int(regionx)
	(enemy.bodySpr as Sprite2D).region_rect.position.x = regionxx

func MercyAction():
	pressedMercy = false
	if (!mercyOption):
		ForceStartAttack(fightSystemHandle[turns]["attack"])
	else:
		SetTurn(false)
		boxText.visible = true
		textDig.startDialogue("[shake=50]THIS IS YOUR CHANCE",0.06,"res://Sounds/Dialogues/Text2.wav", 4)
	pass
