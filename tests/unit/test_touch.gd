extends SceneCase
## Commandes au doigt : boutons dans l'écran, hors de l'encoche et de la barre d'accueil, sans se
## chevaucher, assez grands ; menus du titre au toucher ; retour d'Android.

const TC := preload("res://scripts/hud/TouchControls.gd")


## Rayon de chaque place utilisée par le jeu de boutons `jeu` (plus la place « titre » en pause).
func _places(jeu: String) -> Dictionary:
	var out := {}
	for a in TC.BOUTONS:
		if TC.BOUTONS[a][3] == jeu:
			out[TC.BOUTONS[a][2]] = TC.BOUTONS[a][0]
	if jeu == "jeu":
		out[TC.TITRE] = TC.R_PETIT
	return out


func _verifier(vue: Vector2, sure: Rect2, quoi: String) -> void:
	var pos := TC.disposition(vue, sure)
	for jeu in ["jeu", "menu"]:
		var places := _places(jeu)
		var cles := places.keys()
		for p in cles:
			var c: Vector2 = pos[p]
			var r: float = places[p]
			assert_true(c.x - r >= sure.position.x and c.y - r >= sure.position.y and c.x + r <= sure.end.x and c.y + r <= sure.end.y,
				"%s, %s : « %s » dans la zone sûre" % [quoi, jeu, p])
		for i in cles.size():
			for j in range(i + 1, cles.size()):
				var d: float = (pos[cles[i]] as Vector2).distance_to(pos[cles[j]])
				assert_true(d >= places[cles[i]] + places[cles[j]] + 4, "%s, %s : « %s » et « %s » ne se chevauchent pas" % [quoi, jeu, cles[i], cles[j]])


func test_disposition_ecran_entier() -> void:
	var vue := Vector2(1280, 720)
	_verifier(vue, Rect2(Vector2.ZERO, vue), "1280 × 720")


## iPhone couché (2556 × 1179 px) : encoche à gauche (59 px), barre d'accueil en bas (21 px),
## ramenés à la vue étirée en largeur (1561 × 720).
func test_disposition_iphone_paysage() -> void:
	var f := 720.0 / 1179.0
	var vue := Vector2(2556 * f, 720)
	var sure := Rect2(Vector2(59, 0) * f * 3, Vector2(2556 - 2 * 59 * 3, 1179 - 21 * 3) * f)
	_verifier(vue, sure, "iPhone paysage")


func test_zone_sure_absurde() -> void:
	var vue := Vector2(1280, 720)
	var pos := TC.disposition(vue, Rect2(5000, 5000, 10, 10))
	assert_true(Rect2(Vector2.ZERO, vue).has_point(pos["a"]), "zone sûre hors écran : on retombe sur l'écran entier")


## Cibles d'au moins 44 points : sur un téléphone de 375 points de haut, la vue de 720 est réduite
## d'un facteur 375/720, et le plus petit bouton (zone de toucher 1,12 × rayon) doit rester assez grand.
func test_cibles_assez_grandes() -> void:
	var k := 375.0 / 720.0
	assert_true(TC.R_PETIT * 1.12 * 2 * k >= 44, "plus petit bouton ≥ 44 pt (%.1f)" % (TC.R_PETIT * 1.12 * 2 * k))


func test_titre_au_toucher() -> void:
	var t := open("res://scripts/Title.gd")
	await frames(2)
	t.ready_input = true
	assert_true(t.peut_quitter(), "menu principal : le retour d'Android ferme l'appli")
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	t._tap(clic, t.entries.find("Chapitres"))
	assert_eq(t.entries, t.CHAPTERS, "toucher « Chapitres » ouvre la liste")
	assert_false(t.peut_quitter(), "liste des chapitres : le retour revient au menu")
	t._tap(clic, 1)
	assert_eq(main.last(), ["explore", {"level": "Convoi", "nosave": true}], "toucher un chapitre le lance")


## Combat au doigt : toucher « Attaque » ouvre le choix de la cible, toucher un ennemi le frappe.
func test_combat_au_toucher() -> void:
	var b := open("res://scripts/Battle.gd", {"encounter": "village"})
	Engine.time_scale = 6.0
	var ok := false
	for i in 1200:
		if b.state == "menu":
			ok = true
			break
		await frames(1)
	Engine.time_scale = 1.0
	assert_true(ok, "le menu d'action s'ouvre")
	if not ok:
		return
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	var attaque := -1
	for i in b.cmds.size():
		if b.cmds[i].id == "attack":
			attaque = i
	b._tap_cmd(clic, attaque)
	assert_eq(b.state, "target", "toucher « Attaque » : choix de la cible")
	assert_true(b.annulable(), "le bouton annuler apparaît pendant le choix de la cible")
	clic.position = Vector2(5, 5)
	b._unhandled_input(clic)
	assert_eq(b.state, "target", "toucher le ciel ne frappe personne")
	var cible: Dictionary = b.targets[b.targets.size() - 1]
	var pied: Vector2 = cible.actor.get_global_transform_with_canvas().origin
	clic.position = pied - Vector2(0, b._height(cible) * 0.5)
	assert_eq(b.cible_touchee(clic.position), b.targets.size() - 1, "le doigt sur un ennemi le désigne")
	b._unhandled_input(clic)
	assert_ne(b.state, "target", "toucher l'ennemi lance l'attaque")
