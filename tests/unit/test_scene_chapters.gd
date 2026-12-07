extends SceneCase
## Les 11 chapitres ouverts pour de vrai (scripts/levels/) : chaque niveau se construit,
## le héros, la caméra et l'interface sont en place, l'aide est lisible, le joueur peut
## marcher, et la pause s'ouvre, se ferme et ramène au titre (clavier et manette).


## Ouvre un chapitre et le laisse vivre ; les dialogues d'ouverture sont passés.
func _chapter(level: String, args := {}) -> Node:
	var a := args.duplicate()
	a["level"] = level
	a["no_banner"] = true
	var ex := open("res://scripts/levels/%s.gd" % level, a)
	await frames(3)
	await _skip_dialogues(ex)
	return ex


## Passe les cartons et les dialogues d'ouverture comme un joueur pressé (Entrée), avec le
## temps du jeu accéléré pour les courtes attentes mises en scène.
func _skip_dialogues(ex: Node, limit := 600) -> void:
	Engine.time_scale = 6.0
	for i in limit:
		if ex.cards_on:
			tap(ex, "ui_accept")
		elif ex.dialogue.active:
			tap(ex.dialogue, "interact")
		elif not ex.busy:
			break
		await frames(2)
	Engine.time_scale = 1.0


func test_chaque_chapitre_se_construit() -> void:
	for c in Story.CHAPTERS:
		Game.reset()
		var ex := await _chapter(c.level)
		var lv: String = c.level
		assert_true(ex is Exploration, "%s est un chapitre d'exploration" % lv)
		assert_true(ex.player != null and ex.player.is_inside_tree(), "%s : le héros est là" % lv)
		assert_true(ex.cam != null and ex.cam.is_current(), "%s : la caméra suit le héros" % lv)
		assert_true(ex.hud != null and ex.dialogue != null, "%s : interface et dialogues construits" % lv)
		assert_ne(ex.hint_lbl.text.strip_edges(), "", "%s : l'aide du bas n'est pas vide" % lv)
		assert_true(ex.hint_lbl.text.contains("pause") or ex.hint_lbl.text.contains("Échap"), "%s : l'aide rappelle la pause (%s)" % [lv, ex.hint_lbl.text])
		assert_between(ex.player.position.x, 0.0, ex.level_w, "%s : le héros démarre dans le niveau" % lv)
		assert_true(ex.far != null, "%s : le décor lointain est peint" % lv)
		assert_false(ex.paused, "%s : pas en pause au départ" % lv)
		ex.queue_free()
		await frames(2)


func test_le_heros_marche_et_tombe_au_sol() -> void:
	var ex := await _chapter("Pont")
	var x0: float = ex.player.position.x
	Input.action_press("move_right")
	await seconds(0.5)
	Input.action_release("move_right")
	assert_true(ex.player.position.x > x0 + 60.0, "droite : le héros avance (%s -> %s)" % [x0, ex.player.position.x])
	assert_eq(ex.player.facing, 1, "il regarde à droite")
	await seconds(0.3)
	assert_true(ex.on_ground, "il reste au sol")
	assert_eq(ex.player.position.y, ex.GROUND_Y, "à la hauteur du sol")


func test_pause_clavier_et_retour_au_titre() -> void:
	var ex := await _chapter("Village")
	tap(ex, "pause")
	assert_true(ex.paused, "Échap : pause")
	assert_true(ex.pause_box.visible, "le panneau de pause est affiché")
	assert_has(ex.pause_box.get_meta("aide").text, "Échap : reprendre", "l'aide de la pause est au clavier")
	var x0: float = ex.player.position.x
	Input.action_press("move_right")
	await seconds(0.3)
	Input.action_release("move_right")
	assert_eq(ex.player.position.x, x0, "en pause, le héros ne bouge pas")
	tap(ex, "pause")
	assert_false(ex.paused, "Échap encore : reprise")
	assert_false(ex.pause_box.visible, "le panneau disparaît")
	tap(ex, "pause")
	key(ex, KEY_Q)
	assert_eq(main.last()[0], "title", "Q en pause : retour au titre")
	assert_false(ex.paused, "la pause est levée en quittant")


## Au doigt : le bouton « titre » de la pause envoie ui_cancel ; hors pause, ui_cancel ne quitte pas.
func test_pause_au_doigt_retour_au_titre() -> void:
	var ex := await _chapter("Mines")
	tap(ex, "ui_cancel")
	assert_ne(main.last()[0], "title", "hors pause, annuler ne quitte pas le chapitre")
	tap(ex, "pause")
	assert_true(ex.paused, "bouton pause : pause")
	tap(ex, "ui_cancel")
	assert_eq(main.last()[0], "title", "bouton titre en pause : retour au titre")
	assert_false(ex.paused, "la pause est levée en quittant")


func test_pause_a_la_manette() -> void:
	var ex := await _chapter("Convoi")
	var was := Game.pad
	Game.pad = true
	tap(ex, "pause")
	assert_true(ex.paused, "Start : pause")
	assert_has(ex.pause_box.get_meta("aide").text, "Start : reprendre", "l'aide de la pause montre les boutons")
	assert_has(ex.pause_box.get_meta("aide").text, "B : revenir", "et B pour revenir au titre")
	pad_button(ex, JOY_BUTTON_B)
	assert_eq(main.last()[0], "title", "B en pause : retour au titre")
	Game.pad = was


func test_pas_de_pause_pendant_un_dialogue() -> void:
	var ex := await _chapter("Pont")
	ex.say([["gamin", "Une réplique de test."]])
	await physics(3)
	tap(ex, "pause")
	assert_false(ex.paused, "Échap pendant un dialogue : pas de pause (le dialogue garde la main)")
	assert_false(ex.hint_box.visible, "l'aide du bas se cache sous le dialogue")
	await _skip_dialogues(ex)
	await physics(3)
	assert_true(ex.hint_box.visible, "elle revient après")


func test_pas_de_pause_pendant_une_cinematique() -> void:
	# Bug corrigé : Échap pendant une attente mise en scène ouvrait la pause, mais la
	# cinématique continuait derrière ; son dialogue s'affichait par-dessus « PAUSE » et
	# Échap ne refermait plus la pause tant que ce dialogue durait.
	var ex := await _chapter("Village")
	ex._finale()
	await physics(2)
	assert_true(ex.busy, "la cinématique de fin du chapitre a commencé")
	tap(ex, "pause")
	assert_false(ex.paused, "Échap pendant la cinématique : pas de pause")
	assert_false(ex.pause_box.visible, "ni de panneau")
	key(ex, KEY_Q)
	assert_eq(main.calls.size(), 0, "Q ne ramène pas au titre au milieu de la cinématique")


func test_pause_revient_quand_le_joueur_a_la_main() -> void:
	var ex := await _chapter("Pont")
	ex.say([["gamin", "Une réplique de test."]])
	await physics(3)
	await _skip_dialogues(ex)
	await physics(3)
	assert_false(ex.busy, "le joueur a de nouveau la main")
	tap(ex, "pause")
	assert_true(ex.paused, "la pause s'ouvre de nouveau")


func test_invite_pres_d_un_personnage() -> void:
	var ex := await _chapter("Village")
	var sauge: Node2D = ex.npcs["sauge"]
	ex.player.position.x = sauge.position.x - 60.0
	await physics(3)
	assert_true(ex.prompt.visible, "près de Mamé Sauge, l'invite apparaît")
	assert_eq(ex.prompt.text, "E · Parler", "invite au clavier")
	var was := Game.pad
	Game.pad = true
	await physics(3)
	assert_eq(ex.prompt.text, "X · Parler", "invite à la manette")
	Game.pad = was
	ex.player.position.x = sauge.position.x + 900.0
	await physics(3)
	assert_false(ex.prompt.visible, "loin de tout, pas d'invite")


func test_eclat_de_reve_ramasse_une_seule_fois() -> void:
	Game.talked_soldate = true   # sinon le sergent Brann barre le pont
	var ex := await _chapter("Pont")
	var sd: Dictionary = ex.cfg.shards[0]
	var n0 := Game.shards
	ex.player.position = sd.pos + Vector2(0, 50)
	await physics(3)
	assert_eq(Game.shards, n0 + 1, "l'éclat est ramassé")
	assert_true(Game.shards_taken.has(sd.id), "et noté")
	await _skip_dialogues(ex)
	ex.player.position = sd.pos + Vector2(0, 50)
	await physics(3)
	assert_eq(Game.shards, n0 + 1, "repasser dessus ne le compte pas deux fois")
	assert_has(ex.hud_shards.text, "%d / %d" % [n0 + 1, Game.SHARDS_TOTAL], "le compteur du haut suit")


func test_eclat_deja_pris_reste_cache() -> void:
	var cfg_shards: Array = (load("res://scripts/levels/Pont.gd").new() as Exploration)._config().shards
	Game.shards_taken = {cfg_shards[0].id: true}; Game.shards = 1
	var ex := await _chapter("Pont")
	assert_false(ex.shards_nodes[cfg_shards[0].id].visible, "un éclat déjà pris n'est plus affiché")
	assert_true(ex.shards_nodes[cfg_shards[1].id].visible, "les autres le sont")


func test_cartons_d_ouverture_passables() -> void:
	var ex := open("res://scripts/levels/Village.gd", {"level": "Village", "no_banner": true})
	await physics(3)
	assert_true(ex.cards_on, "le chapitre 1 s'ouvre sur des cartons de texte")
	tap(ex, "pause")
	assert_false(ex.paused, "pas de pause cachée sous les cartons")
	var t0 := Time.get_ticks_msec()
	for i in 3:
		tap(ex, "ui_accept")
		await physics(3)
	await seconds(1.4)   # fondu de sortie des cartons
	assert_false(ex.cards_on, "Entrée passe les trois cartons")
	assert_true(Time.get_ticks_msec() - t0 < 4000, "en moins de 4 s au lieu d'environ 12 s")
	assert_true(ex.dialogue.active, "le premier dialogue commence")


func test_carte_de_fin_a_la_manette_et_au_doigt() -> void:
	var ex := await _chapter("Temple")
	var was := Game.pad
	Game.pad = true
	ex.end_card("FIN", "Sous-titre", ["Une ligne"], false)
	await physics(3)
	var texts: Array[String] = []
	for n in ex.find_children("*", "Label", true, false):
		texts.append((n as Label).text)
	# La carte de fin a désormais un gros bouton « Continuer » (choisi d'office) : A, Entrée ou
	# un toucher le valident, et aucune touche du clavier n'est écrite à la manette.
	assert_has(texts, "Continuer", "la carte de fin a un gros bouton « Continuer »")
	var choisis := ex.find_children("*", "BoutonAction", true, false).filter(func(b: Node) -> bool: return b.texte == "Continuer" and b.marque())
	assert_eq(choisis.size(), 1, "choisi d'office : rainure et encoches gravées")
	assert_false(texts.has("Entrée pour continuer"), "et plus « Entrée »")
	Game.pad = was


func test_tir_de_canon_au_bout_du_pont_renvoie_sans_lancer_orsane() -> void:
	# Bug corrigé : un tir qui touchait la Soldate dans l'image même où elle atteignait le
	# vaisseau amiral lançait à la fois le retour à l'abri et la rencontre avec Orsane.
	var ex := await _chapter("Flotte")
	ex.next_shot = 99.0
	ex.player.position = Vector2(3960.0, ex.GROUND_Y)
	ex.shots = [{"x": 3960.0, "t": 0.001, "done": false}]
	await physics(2)
	assert_false(ex.reached, "touchée : la rencontre avec Orsane n'est pas lancée")
	await seconds(0.7)
	assert_eq(ex.player.position.x, 3000.0, "retour au dernier abri")
	assert_false(ex.busy, "le joueur reprend la main")


func test_debris_au_bout_de_la_passerelle_renvoie_sans_lancer_le_noyau() -> void:
	var ex := await _chapter("Effondrement")
	ex.tess_done = true
	ex.next_debris = 99.0
	ex.player.position = Vector2(4070.0, ex.GROUND_Y)
	ex.debris = [{"x": 4070.0, "t": 0.001, "fallen": false}]
	await physics(2)
	assert_false(ex.reached, "touché : le Noyau ne se réveille pas")
	await seconds(0.7)
	assert_eq(ex.player.position.x, 3250.0, "retour au dernier passage sûr")


func test_les_cartes_d_un_choix_suivent_leur_texte() -> void:
	# Bug corrigé (relu sur les captures) : à 300 px fixes, la fin de la Berceuse (choix du
	# Serpent) et de l'Accord (dernier choix) débordait sous le bord de la carte. Les cartes
	# prennent maintenant la hauteur du plus long texte. (Sans rendu, les polices ne sont pas
	# mesurées comme à l'écran : on vérifie la règle de mise en page, l'effet se relit sur
	# les captures.)
	var court := "Un texte court."
	var long := "Chanter une dernière fois la vieille berceuse, mais sans mentir. Le Serpent replonge dans son rêve.\n\nNouveau Kevrê d'Ilo :\nBerceuse (soin de l'équipe, endort les jauges ennemies)."
	for texte in [court, long]:
		var ex := await _chapter("Temple")
		var opts := [{"title": "A", "col": Color.WHITE, "text": court}, {"title": "B", "col": Color.WHITE, "text": texte}]
		ex.busy = true
		ex.choose("Question ?", opts)
		await frames(3)
		var panels: Array = ex.find_children("*", "Panel", true, false).filter(func(p: Panel) -> bool: return not p.is_queued_for_deletion() and p.get_parent() is CanvasLayer and (p.get_parent() as CanvasLayer).layer == 55)
		assert_eq(panels.size(), 2, "deux cartes affichées")
		var h: float = panels[0].size.y
		assert_eq(panels[1].size.y, h, "les cartes ont la même hauteur")
		var text: Label = panels[1].get_child(1)
		var text_h := text.get_line_count() * (text.get_line_height() + text.get_theme_constant("line_spacing"))
		assert_true(h >= minf(400.0, 86.0 + text_h + 30.0), "la carte suit son texte (%d px pour %d px de texte)" % [h, text_h])
		assert_between(h, 300.0, 400.0, "entre 300 et 400 px")
		var hint: Label = panels[0].get_parent().get_children().filter(func(n: Node) -> bool: return n is Label).back()
		assert_true(hint.position.y >= panels[0].position.y + h, "l'aide passe sous les cartes")
		await physics(2)
		assert_false(ex.hint_box.visible, "l'aide du chapitre se cache sous le choix (elle restait visible en bas)")
		ex.queue_free()
		await frames(2)
