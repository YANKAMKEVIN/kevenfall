class_name SceneCase
extends TestCase
## Base des tests de scènes : ouvre un vrai écran du jeu (titre, chapitre, combat, fin)
## sous un faux enchaîneur (tests/FakeMain.gd), le fait vivre quelques images, lui envoie
## des appuis, puis le referme. La sauvegarde utilisée est isolée de celle du joueur.

const FakeMainScript := preload("res://tests/FakeMain.gd")
const SAVE := "user://test_scenes_sauvegarde.json"

var main: Main
var screen: Node
var _old_path := ""
var _old_state := []


func before_each() -> void:
	_old_path = Game.save_path
	_old_state = [Game.shards, Game.shards_taken.duplicate(), Game.talked_soldate, Game.flags.duplicate(true), Game.guide_done]
	Game.save_path = SAVE
	Game.delete_save()
	Game.reset()
	main = FakeMainScript.new()
	tree.root.add_child(main)


func after_each() -> void:
	Engine.time_scale = 1.0   # un test accéléré qui échoue en route ne ralentit pas les suivants
	for a in ["ui_accept", "move_right", "move_left", "jump"]:
		Input.action_release(a)
	if is_instance_valid(main):
		main.queue_free()
	main = null
	screen = null
	await tree.process_frame
	Game.delete_save()
	Game.save_path = _old_path
	Game.shards = _old_state[0]; Game.shards_taken = _old_state[1]
	Game.talked_soldate = _old_state[2]; Game.flags = _old_state[3]; Game.guide_done = _old_state[4]


## Ouvre l'écran (script) avec ses arguments, comme Main.goto le ferait.
func open(path: String, args := {}) -> Node:
	var scr: GDScript = load(path)
	screen = scr.new()
	if "args" in screen:
		screen.args = args
	screen.main = main
	main.add_child(screen)
	return screen


func frames(n: int) -> void:
	for i in n:
		await tree.process_frame


## Images de physique : le déplacement, les invites et l'aide des chapitres vivent dans
## _physics_process (60 par seconde), alors que les images d'affichage défilent bien plus
## vite sans rendu.
func physics(n: int) -> void:
	for i in n:
		await tree.physics_frame


func seconds(s: float) -> void:
	await tree.create_timer(s).timeout


## Envoie un appui (puis son relâchement) directement à l'écran, sans passer par la file
## d'entrée globale (le vrai écran titre tourne aussi pendant les tests).
func tap(node: Node, action: String) -> void:
	var e := InputEventAction.new(); e.action = action; e.pressed = true
	node._unhandled_input(e)
	var r := InputEventAction.new(); r.action = action; r.pressed = false
	node._unhandled_input(r)


func key(node: Node, code: Key) -> void:
	var e := InputEventKey.new(); e.physical_keycode = code; e.keycode = code; e.pressed = true
	node._unhandled_input(e)


func pad_button(node: Node, button: JoyButton) -> void:
	var e := InputEventJoypadButton.new(); e.button_index = button; e.pressed = true
	node._unhandled_input(e)
