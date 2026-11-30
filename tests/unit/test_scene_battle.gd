extends SceneCase
## Les combats ouverts pour de vrai (scripts/Battle.gd) : chaque rencontre se met en place,
## le menu d'action et le choix de la cible répondent au clavier, et la victoire comme la
## défaite mènent au bon écran (Story.AFTER_BATTLE).

const BATTLE := "res://scripts/Battle.gd"


func _battle(enc: String) -> Node:
	var b := open(BATTLE, {"encounter": enc})
	Engine.time_scale = 6.0   # l'annonce du combat dure ~2 s
	for i in 600:
		if b.state != "intro":
			break
		await frames(1)
	return b


func _until_state(b: Node, st: String, limit := 900) -> bool:
	for i in limit:
		if b.state == st:
			return true
		await frames(1)
	return false


## Entrée « réelle » (les écrans de fin de combat lisent Input.is_action_just_pressed).
func _press_accept() -> void:
	Input.action_press("ui_accept")
	await frames(2)
	Input.action_release("ui_accept")
	await frames(1)


func _wait_goto(limit := 900) -> bool:
	var n: int = main.calls.size()
	for i in limit:
		if main.calls.size() > n:
			return true
		if i % 30 == 29:
			await _press_accept()
		await frames(1)
	return false



## Bug corrigé : le conseil du début de combat (au centre, en haut) cachait le nom et la vie
## du Spectre ancien et du Cauchemar Commun.
func test_le_conseil_ne_cache_aucun_ennemi() -> void:
	for enc: String in Story.AFTER_BATTLE:
		Game.reset()
		var b := await _battle(enc)
		await frames(2)
		assert_true(b.tip_box != null, "%s : un conseil est affiché" % enc)
		var tip := Rect2(b.tip_box.position, b.tip_box.size)
		for e in b.enemies:
			var box: Control = b.rows[e.id].box
			var w := 170.0
			for c in box.get_children():
				if c is Label:
					w = maxf(w, (c as Label).get_minimum_size().x)
			var r := Rect2(box.position, Vector2(w, 60))
			assert_false(tip.intersects(r), "%s : le conseil ne cache pas %s" % [enc, e.name])
			assert_true(Rect2(0, 0, 1280, 720).encloses(r), "%s : l'étiquette de %s est dans l'écran" % [enc, e.name])
		b.queue_free()
		await frames(2)
		Engine.time_scale = 1.0

func test_chaque_rencontre_se_met_en_place() -> void:
	for enc: String in Story.AFTER_BATTLE:
		Game.reset()
		var b := await _battle(enc)
		assert_ne(b.state, "intro", "%s : le combat commence après l'annonce" % enc)
		assert_true(b.heroes.size() >= 1 and b.heroes.size() <= 3, "%s : 1 à 3 héros (%d)" % [enc, b.heroes.size()])
		assert_true(b.enemies.size() >= 1, "%s : au moins un ennemi" % enc)
		for f in b.fighters:
			assert_true(f.alive and f.hp > 0, "%s : %s commence vivant" % [enc, f.id])
			assert_true(f.actor != null and f.actor.is_inside_tree(), "%s : %s est affiché" % [enc, f.id])
		assert_eq(b.encounter, enc, "%s : bonne rencontre" % enc)
		b.queue_free()
		await frames(2)
		Engine.time_scale = 1.0


func test_menu_cible_et_action() -> void:
	var b := await _battle("pont")
	assert_true(await _until_state(b, "menu"), "une jauge se remplit : le menu s'ouvre")
	assert_true(b.menu_panel.visible, "le menu est affiché")
	var n: int = b.cmds.size()
	assert_true(n >= 2, "plusieurs actions proposées (%d)" % n)
	b.cmd_i = 0; b._menu_refresh()
	tap(b, "ui_up")
	assert_eq(b.cmd_i, n - 1, "haut depuis la première action : la dernière")
	tap(b, "ui_down")
	assert_eq(b.cmd_i, 0, "bas : retour à la première")
	var first: Dictionary = b.cmds[0]
	assert_eq(first.id, "attack", "la première action est l'attaque")
	tap(b, "ui_accept")
	assert_eq(b.state, "target", "attaque : choix de la cible")
	tap(b, "ui_cancel")
	assert_eq(b.state, "menu", "Échap : retour au menu")
	tap(b, "ui_accept")
	var t0: int = b.tgt_i
	tap(b, "ui_right")
	if b.targets.size() > 1:
		assert_ne(b.tgt_i, t0, "→ change de cible")
	tap(b, "ui_accept")
	assert_ne(b.state, "target", "Entrée sur la cible : l'action part")


func test_victoire_mene_au_bon_ecran() -> void:
	for enc: String in Story.AFTER_BATTLE:
		Game.reset()
		var b := await _battle(enc)
		for f in b.enemies:
			b._kill(f)
		b._check_end()
		assert_eq(b.state, "end", "%s : plus d'ennemi, combat fini" % enc)
		assert_true(await _wait_goto(), "%s : Entrée après la victoire quitte le combat" % enc)
		var next: Dictionary = Story.AFTER_BATTLE[enc]
		if next.level == "ending":
			assert_eq(main.last()[0], "ending", "%s : scène de fin de l'acte I" % enc)
		else:
			assert_eq(main.last()[0], "explore", "%s : retour à l'exploration" % enc)
			assert_eq(main.last()[1].get("level", ""), next.level, "%s : vers %s" % [enc, next.level])
			assert_eq(main.last()[1].get("after_battle", false), next.resume, "%s : reprise du chapitre (%s)" % [enc, next.resume])
		if enc == "pont":
			assert_true(Game.flags.get("foudre2", false), "pont : la Foudre passe au niveau 2")
		b.queue_free()
		await frames(2)
		Engine.time_scale = 1.0


func test_defaite_relance_le_meme_combat() -> void:
	var b := await _battle("mines")
	for f in b.heroes:
		b._kill(f)
	b._check_end()
	assert_eq(b.state, "end", "plus de héros debout : combat fini")
	assert_true(await _wait_goto(), "Entrée après la défaite")
	assert_eq(main.last(), ["battle", {"encounter": "mines"}], "le même combat recommence")


func test_jauge_du_reve_commun_apres_son_titre() -> void:
	# Relu sur les captures : la jauge du Rêve Commun recouvrait la fin de son titre.
	Game.reset()
	Game.flags["niv3"] = true
	var b := await _battle("cauchemar")
	assert_true(b.commun_bar != null, "au niveau 3, la jauge du Rêve Commun est affichée")
	var fin_titre: float = b.commun_lbl.position.x + b.commun_lbl.get_minimum_size().x
	assert_true(b.commun_bar.position.x >= fin_titre, "elle commence après son titre (%d >= %d)" % [b.commun_bar.position.x, fin_titre])
	assert_true(b.commun_bar.position.x + b.commun_bar.size2.x <= 1280.0, "et tient dans l'écran")
	Engine.time_scale = 1.0
