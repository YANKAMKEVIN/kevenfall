extends SceneCase
## Grille « top 10 » des jeux mobiles, vérifiée sur les vrais écrans : bouton principal de
## l'accueil (taille, place), touchers avant de jouer (2 au plus), premier geste en moins de
## 10 s, main fantôme visible puis disparue pour de bon, cibles d'au moins 44 dp, contraste du
## bouton d'action, fins de combat au doigt.
##
## Échelle : sur un téléphone couché, la vue fait 720 pixels de haut ; sur le plus petit
## (360 dp de haut), 1 pixel de la vue vaut donc 0,5 dp. Toutes les tailles sont mesurées
## avec ce facteur, le plus défavorable.

const DP := 360.0 / 720.0
const TITLE := "res://scripts/Title.gd"
const VILLAGE := "res://scripts/levels/Village.gd"


func _dp(r: Rect2) -> Vector2:
	return r.size * DP


func _clic() -> InputEventMouseButton:
	var c := InputEventMouseButton.new()
	c.button_index = MOUSE_BUTTON_LEFT
	c.pressed = true
	return c


func _titre() -> Node:
	var t := open(TITLE)
	await frames(3)
	t.ready_input = true
	return t


func test_accueil_un_seul_gros_bouton() -> void:
	var t := await _titre()
	var vue: Vector2 = (t as Control).get_viewport_rect().size
	var principaux: Array = t.boutons.filter(func(b: BoutonAction) -> bool: return b.principal)
	assert_eq(principaux.size(), 1, "un seul bouton principal")
	var b: BoutonAction = t.boutons[0]
	var r := b.get_global_rect()
	assert_true(b.principal, "le premier choix est le gros bouton")
	assert_eq(b.label.text, t.VERBE, "nouveau joueur : le verbe du jeu, « %s »" % t.VERBE)
	assert_true(_dp(r).x >= 240.0 and _dp(r).y >= 52.0, "au moins 240 × 52 dp (%s dp)" % _dp(r))
	assert_between(r.get_center().y / vue.y, 0.72, 0.79, "centré entre 72 et 79 % de la hauteur")
	assert_between(r.get_center().x / vue.x, 0.49, 0.51, "centré en largeur")
	for d: BoutonAction in t.boutons.slice(1):
		assert_false(d.principal, "« %s » est discret" % d.texte)
		assert_true(_dp(d.get_global_rect()).y >= 44.0, "« %s » : 44 dp de haut au moins" % d.texte)
		assert_true(d.get_global_rect().position.y >= r.end.y, "« %s » sous le gros bouton" % d.texte)
	# Une seule couleur d'action, lisible : lettres d'éclair sur ardoise de nuit, mesurées sur le
	# pixel le plus clair du vrai grain de la pierre.
	var texte: Color = b.label.get_theme_color("font_color")
	assert_eq(b.fond(), Pierre.NUIT, "pierre d'action : l'ardoise de nuit")
	assert_eq(texte, Game.GOLD, "lettres d'action : l'éclair")
	var clair: Color = Pierre.extremes(b.sorte())[0]
	assert_true(Vision.contraste(texte, clair) >= 4.5, "texte du bouton à 4,5:1 au moins (%.1f)" % Vision.contraste(texte, clair))
	for d: BoutonAction in t.boutons.slice(1):
		assert_ne(d.fond(), b.fond(), "« %s » n'a pas la pierre d'action" % d.texte)
	assert_true(b.label.get_theme_font_size("font_size") * DP >= 20.0, "texte du bouton d'au moins 20 sp")


func test_continuer_dit_ou_l_on_reprend() -> void:
	assert_true(Game.save_game("Mines"), "sauvegarde")
	var t := await _titre()
	var b: BoutonAction = t.boutons[0]
	assert_eq(b.texte, "Continuer", "avec une sauvegarde : « Continuer »")
	assert_eq(b.sous_texte, "Chapitre 5 · Les mines profondes", "et le chapitre où l'on reprend")


func test_chapitres_cibles_de_44_dp() -> void:
	var t := await _titre()
	t._toucher(t.entries.find("Chapitres"))
	await frames(3)
	var vue: Vector2 = (t as Control).get_viewport_rect().size
	assert_eq(t.boutons.size(), 12, "11 chapitres + Retour")
	for b: BoutonAction in t.boutons:
		var r := b.get_global_rect()
		assert_true(_dp(r).y >= 44.0 and _dp(r).x >= 44.0, "« %s » : 44 dp au moins (%s)" % [b.texte, _dp(r)])
		assert_true(Rect2(Vector2.ZERO, vue).encloses(r), "« %s » dans l'écran" % b.texte)


## Du lancement au premier geste : toucher « Jouer », le carton d'ouverture, une réplique,
## et la main fantôme désigne la flèche. Au plus 2 touchers, moins de 10 s.
func test_premier_geste_guide() -> void:
	Game.guide_done = false
	var touchers := 0
	var t := await _titre()
	t.boutons[0]._on_input(_clic()); touchers += 1
	assert_eq(main.last(), ["explore", {"level": "Village", "nosave": false}], "« Jouer » lance le chapitre 1")
	t.queue_free()
	Game.save_game("Village")   # la sauvegarde automatique du début de chapitre (Main.goto)
	var v := open(VILLAGE, {"level": "Village"})
	Engine.time_scale = 4.0
	var temps := 0.45   # fondu de l'écran titre (Main.goto)
	var essais := 0
	while (v.busy or v.guide == null or not v.guide.main_visible()) and essais < 3000:
		essais += 1
		await frames(1)
		temps += tree.root.get_process_delta_time()
		if v.dialogue.active and not v.dialogue.typing and v.dialogue.root.modulate.a >= 1.0:
			tap(v.dialogue, "interact"); touchers += 1
	Engine.time_scale = 1.0
	print("GRILLE premier geste : %.1f s après « Jouer », %d toucher(s)" % [temps, touchers])
	assert_false(v.busy, "le joueur a la main")
	assert_true(touchers <= 2, "au plus 2 touchers avant de jouer (%d)" % touchers)
	assert_true(temps < 10.0, "premier geste possible en moins de 10 s (%.1f s)" % temps)
	var g: GuideHand = v.guide
	assert_true(g != null and g.main_visible(), "la main fantôme est là")
	assert_eq(g.cible, Guide.MARCHER, "elle désigne la marche")
	for c in g.get_children():
		if c is Control:
			assert_eq(c.mouse_filter, Control.MOUSE_FILTER_IGNORE, "rien de la main ne capte le doigt (%s)" % c.get_class())
	# Le joueur marche : la main s'efface.
	Input.action_press("move_right")
	await physics(40)
	Input.action_release("move_right")
	await physics(2)
	assert_false(g.main_visible(), "après quelques pas, la main s'efface")
	# Mamé Sauge à portée : la main désigne l'action, puis disparaît quand on lui parle.
	v.player.position.x = 640.0
	await physics(3)
	assert_eq(g.cible, Guide.PARLER, "près de Mamé Sauge : parler")
	assert_true(g.main_visible(), "la main revient sur le bouton d'action")
	v._unhandled_input(_action("interact"))
	await physics(3)
	assert_false(g.main_visible(), "la conversation commence : la main disparaît")
	assert_true(Game.guide_done, "le guidage est fait")
	assert_eq(Game.read_save().get("guide_done"), true, "et noté dans la sauvegarde")
	assert_eq(Game.read_save().get("level"), "Village", "sans changer le chapitre sauvegardé")
	v.queue_free()
	await frames(2)
	var v2 := open(VILLAGE, {"level": "Village"})
	await frames(5)
	assert_true(v2.guide == null, "la main ne revient jamais")


func _action(a: String) -> InputEventAction:
	var e := InputEventAction.new(); e.action = a; e.pressed = true
	return e


func test_menu_de_combat_au_doigt() -> void:
	Game.flags = {"foudre2": true, "communion1": "bercer"}
	var b := open("res://scripts/Battle.gd", {"encounter": "pont", "tactile": true})
	Engine.time_scale = 6.0
	for i in 1500:
		if b.state == "menu": break
		await frames(1)
	Engine.time_scale = 1.0
	assert_eq(b.state, "menu", "le menu d'action s'ouvre")
	await frames(2)
	var vue: Vector2 = b.get_viewport_rect().size
	for c: Dictionary in b.cmds:
		var r: Rect2 = c.node.get_global_rect()
		assert_true(_dp(r).y >= 44.0 and _dp(r).x >= 44.0, "« %s » : 44 dp au moins (%s)" % [c.label, _dp(r)])
		assert_true(Rect2(Vector2.ZERO, vue).encloses(r), "« %s » dans l'écran" % c.label)


func _fin(enc: String, gagne: bool) -> Node:
	var b := open("res://scripts/Battle.gd", {"encounter": enc})
	Engine.time_scale = 6.0
	for i in 600:
		if b.state != "intro": break
		await frames(1)
	for f in (b.enemies if gagne else b.heroes):
		b._kill(f)
	b._check_end()
	for i in 900:
		if b.fin != null and b.fin.pret: break
		await frames(1)
	Engine.time_scale = 1.0
	return b


func test_victoire_au_doigt() -> void:
	var b := await _fin("village", true)
	var f: EcranFin = b.fin
	assert_true(f != null and f.pret, "l'écran de victoire est prêt")
	assert_has(Praise.tous_les_titres(), f.titre.text, "un des titres de victoire")
	assert_eq(f.bouton.texte, "Continuer", "après une victoire : « Continuer » (jamais « Revanche »)")
	assert_eq(f.lignes[f.lignes.size() - 1].text, Praise.suite("village"), "la suite en dernier")
	var r := f.bouton.get_global_rect()
	assert_true(_dp(r).x >= 240.0 and _dp(r).y >= 52.0, "gros bouton (%s dp)" % _dp(r))
	assert_between(r.get_center().y / b.get_viewport_rect().size.y, 0.72, 0.79, "dans la zone du pouce")
	f.bouton._on_input(_clic())
	await frames(3)
	assert_eq(main.last()[0], "explore", "un toucher quitte le combat")


func test_defaite_courte_et_relance_en_un_toucher() -> void:
	var b := await _fin("pont", false)
	var f: EcranFin = b.fin
	assert_eq(f.titre.text, Praise.TITRE_DEFAITE, "titre court")
	assert_true(f.lignes[0].text.begins_with("Toute l'équipe est à terre"), "dit pourquoi (%s)" % f.lignes[0].text)
	assert_eq(f.bouton.texte, "Réessayer", "relance en un toucher")
	f.bouton._on_input(_clic())
	await frames(3)
	assert_eq(main.last(), ["battle", {"encounter": "pont"}], "le même combat recommence")


func test_boutons_tactiles_44_dp() -> void:
	var tc := preload("res://scripts/hud/TouchControls.gd")
	assert_true(tc.R_PETIT * 1.12 * 2.0 * DP >= 44.0, "plus petit bouton du jeu ≥ 44 dp sur 360 dp de haut")


## Cartes de fin d'acte et de partie : un gros bouton dans la zone du pouce, qui répond au doigt.
func test_carte_de_fin_au_doigt() -> void:
	var ex := open("res://scripts/levels/Temple.gd", {"level": "Temple", "no_banner": true})
	await frames(3)
	var fini := [false]
	var carte := func() -> void:
		await ex.end_card("KEVENFALL", "Fin de l'acte II", ["Une ligne"], false)
		fini[0] = true
	carte.call()
	await seconds(1.7)
	var b: BoutonAction = null
	for n in ex.find_children("*", "PanelContainer", true, false):
		if n is BoutonAction: b = n
	assert_true(b != null, "la carte de fin a un gros bouton")
	if b == null:
		return
	var r := b.get_global_rect()
	assert_true(_dp(r).x >= 240.0 and _dp(r).y >= 52.0, "au moins 240 × 52 dp (%s)" % _dp(r))
	assert_between(r.get_center().y / ex.get_viewport_rect().size.y, 0.72, 0.79, "dans la zone du pouce")
	assert_false(fini[0], "la carte attend le joueur")
	b._on_input(_clic())
	await frames(3)
	assert_true(fini[0], "un toucher sur le bouton continue")


## Mamé Sauge a déjà parlé (partie reprise) : pas de main fantôme pour un geste déjà fait.
func test_pas_de_main_si_la_conversation_a_eu_lieu() -> void:
	Game.guide_done = false
	Game.flags = {"sauge_talk": true}
	var v := open(VILLAGE, {"level": "Village", "after_battle": true})
	await physics(10)
	await frames(30)
	assert_false(v.guide != null and v.guide.main_visible(), "aucune main")
	var w := open(VILLAGE, {"level": "Village"})
	Engine.time_scale = 6.0
	for i in 1200:
		if w.guide != null and not w.busy: break
		await frames(1)
	Engine.time_scale = 1.0
	await physics(3)
	assert_false(w.guide.main_visible(), "la main ne s'affiche pas")
	assert_true(Game.guide_done, "le guidage est noté comme fait")
