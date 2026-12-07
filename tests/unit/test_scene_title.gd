extends SceneCase
## Écran titre (scripts/Title.gd) ouvert pour de vrai : menus, navigation au clavier et à
## la manette, « Continuer », « Nouvelle partie » et le menu « Chapitres ».

const TITLE := "res://scripts/Title.gd"


func _title() -> Node:
	var t := open(TITLE)
	await frames(2)
	t.ready_input = true   # l'écran ignore les appuis pendant 0,6 s (appui resté enfoncé)
	return t


func test_sans_sauvegarde_pas_de_continuer() -> void:
	var t := await _title()
	assert_eq(t.entries, t.MAIN_MENU, "menu sans sauvegarde")
	assert_eq(t.items.size(), 3, "trois entrées affichées")
	# Nouveau joueur : le gros bouton dit simplement le verbe du jeu, « Graver » (c'est l'entrée
	# « Nouvelle partie »).
	assert_eq(t.items[0].text, t.VERBE, "le gros bouton dit « %s » (%s)" % [t.VERBE, t.items[0].text])
	assert_true(t.boutons[0].choisi and t.boutons[0].marque(), "la sélection est marquée (rainure et encoches)")


func test_avec_sauvegarde_continuer_en_premier() -> void:
	Game.flags = {"communion1": "eveiller"}
	Game.shards = 2; Game.shards_taken = {"village_a": true, "village_b": true}
	assert_true(Game.save_game("Mines"), "sauvegarde écrite")
	Game.reset()
	var t := await _title()
	assert_eq(t.entries, t.MAIN_MENU_SAVE, "menu avec sauvegarde")
	assert_eq(t.entries[0], "Continuer", "« Continuer » en premier")
	tap(t, "ui_accept")
	assert_eq(main.last(), ["explore", {"level": "Mines"}], "Continuer reprend au chapitre sauvegardé")
	assert_eq(Game.shards, 2, "éclats rechargés")
	assert_eq(Game.flags.get("communion1", ""), "eveiller", "choix de communion rechargé")
	assert_false(t.ready_input, "un second appui ne relance pas une autre partie")


func test_sauvegarde_abimee_pas_de_continuer() -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string("{ pas du json")
	f.close()
	var t := await _title()
	assert_eq(t.entries, t.MAIN_MENU, "une sauvegarde illisible n'offre pas « Continuer »")


func test_navigation_haut_bas_boucle() -> void:
	var t := await _title()
	tap(t, "ui_down")
	assert_eq(t.sel, 1, "bas : deuxième entrée")
	tap(t, "ui_down"); tap(t, "ui_down")
	assert_eq(t.sel, 0, "après la dernière, retour à la première")
	tap(t, "ui_up")
	assert_eq(t.sel, 2, "haut depuis la première : la dernière")
	assert_true(t.boutons[2].marque(), "la sélection suit")
	assert_false(t.boutons[0].marque(), "l'ancienne sélection est démarquée")


func test_appuis_ignores_au_demarrage() -> void:
	var t := open(TITLE)
	await frames(2)
	assert_false(t.ready_input, "appuis ignorés au démarrage (touche encore enfoncée)")
	tap(t, "ui_accept")
	assert_true(main.calls.is_empty(), "un appui trop tôt ne lance rien")
	await seconds(0.8)
	assert_true(t.ready_input, "puis l'écran écoute")


func test_nouvelle_partie() -> void:
	Game.shards = 5; Game.flags = {"foudre2": true}
	var t := await _title()
	tap(t, "interact")   # E ou X à la manette valident aussi
	assert_eq(main.last(), ["explore", {"level": "Village", "nosave": false}], "nouvelle partie : chapitre 1, sauvegarde écrasée")
	assert_eq(Game.shards, 0, "partie remise à zéro")
	assert_true(Game.flags.is_empty(), "drapeaux remis à zéro")


func test_menu_chapitres_et_retour() -> void:
	var t := await _title()
	tap(t, "ui_down")   # Chapitres
	tap(t, "ui_accept")
	assert_eq(t.entries, t.CHAPTERS, "le menu Chapitres s'ouvre")
	assert_eq(t.items.size(), Story.CHAPTERS.size() + 1, "11 chapitres + Retour")
	tap(t, "ui_cancel")
	assert_eq(t.entries, t.MAIN_MENU, "Échap revient au menu principal")
	tap(t, "ui_down"); tap(t, "ui_accept")
	tap(t, "ui_up"); tap(t, "ui_accept")   # Retour (dernière entrée)
	assert_eq(t.entries, t.MAIN_MENU, "« Retour » revient au menu principal")


func test_chaque_chapitre_ouvre_le_bon_niveau() -> void:
	for i in Story.CHAPTERS.size():
		var t := await _title()
		tap(t, "ui_down"); tap(t, "ui_accept")
		for k in i:
			tap(t, "ui_down")
		tap(t, "ui_accept")
		var want: String = Story.CHAPTERS[i].level
		assert_eq(main.last(), ["explore", {"level": want, "nosave": true}], "chapitre %d -> %s, sans écraser la sauvegarde" % [i + 1, want])
		assert_true(t.entries[i].contains(Story.CHAPTERS[i].title), "l'entrée %d porte le titre « %s »" % [i + 1, Story.CHAPTERS[i].title])
		t.queue_free()
		await frames(1)


## Régression : le menu était placé en coordonnées absolues une fois l'écran ouvert et sortait
## par le haut de l'écran (titre sans aucune entrée visible).
func test_menus_visibles_dans_l_ecran() -> void:
	Game.save_game("Pont")
	var t := await _title()
	var vp: Vector2 = (t as Control).get_viewport_rect().size
	for menu in ["principal", "chapitres"]:
		if menu == "chapitres":
			t.sel = t.entries.find("Chapitres"); tap(t, "ui_accept")
		await frames(2)
		assert_eq(t.items.size(), t.entries.size(), "menu %s : une ligne par entrée" % menu)
		# Menu principal : sous le sous-titre et dans l'écran. Chapitres : deux colonnes de boutons
		# de 44 dp, qui prennent la place du logo (masqué) et restent dans l'écran.
		var top: float = t.boutons[0].get_global_rect().position.y
		assert_between(top, 265.0 if menu == "principal" else 0.0, vp.y - 100.0, "menu %s : haut du menu dans l'écran" % menu)
		for b: Control in t.boutons:
			var r: Rect2 = b.get_global_rect()
			assert_true(b.is_visible_in_tree(), "menu %s : « %s » visible" % [menu, b.label.text])
			assert_true(Rect2(Vector2.ZERO, vp).encloses(r), "menu %s : « %s » entièrement dans l'écran (%s)" % [menu, b.label.text, r])
		assert_eq(t.logo.visible, menu == "principal", "menu %s : logo affiché seulement sur l'accueil" % menu)
