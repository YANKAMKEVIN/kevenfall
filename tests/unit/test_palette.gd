extends TestCase
## Couleurs du jeu (jetons de Game et couleurs des écrans) : textes lisibles à 4,5:1 au moins,
## alpha composé sur le fond le plus défavorable, et couleurs qui portent une règle encore
## distinctes (ΔE ≥ 10) en protanopie, deutéranopie et tritanopie.

const NOIR_CARTON := Color(0.01, 0.01, 0.04)   # cartons et cartes de fin
## Décor le plus clair derrière un panneau semi-transparent (éclair, Rêve Commun, effondrement).
const DECOR_CLAIR := Color(0.85, 0.82, 0.95)


## Dalle d'ardoise de nuit (Pierre) d'opacité `alpha`, posée sur le décor le plus clair :
## mesurée sur le pixel le plus clair de son vrai grain (le cas le moins favorable aux lettres claires).
func _panneau(alpha: float) -> Color:
	return Vision.compose(Color(Pierre.extremes("nuit")[0], alpha), DECOR_CLAIR)


func _au_moins(fg: Color, fond: Color, quoi: String, seuil := 4.5) -> void:
	var c := Vision.contraste(Vision.compose(fg, fond), fond)
	assert_true(c >= seuil, "%s : contraste %.2f:1 (≥ %.1f)" % [quoi, c, seuil])


func test_bouton_principal() -> void:
	# Lettres d'éclair sur ardoise de nuit : la seule couleur d'action.
	_au_moins(Game.GOLD, _panneau(1.0), "bouton principal (éclair sur ardoise)", 7.0)
	_au_moins(Pierre.CRAIE, _panneau(1.0), "sous-texte du bouton principal (craie sur ardoise)", 7.0)
	_au_moins(Game.INK, Game.GOLD, "encre sur éclair (touches, invites)", 7.0)


func test_boutons_discrets() -> void:
	# Lettres d'ardoise gravées dans la pierre grise : mesurées sur son pixel le plus sombre.
	var fond: Color = Pierre.extremes("gris")[1]
	_au_moins(Pierre.NUIT, fond, "bouton discret (ardoise sur pierre grise)")


func test_textes_des_panneaux() -> void:
	_au_moins(Pierre.CRAIE, _panneau(1.0), "texte du dialogue")
	_au_moins(Pierre.CRAIE, _panneau(0.75), "aide du bas de l'exploration")
	_au_moins(Pierre.CRAIE, _panneau(0.9), "compteur d'éclats")
	_au_moins(Color(0.8, 0.88, 1.0), _panneau(0.95), "description d'une commande de combat")
	_au_moins(Color.WHITE, _panneau(0.85), "consigne de la main fantôme")
	_au_moins(Game.CYAN, _panneau(0.9), "points de Rêve")


func test_ecrans_de_fin() -> void:
	# Voile de fin de combat (0,78) posé sur le décor le plus clair.
	var voile := Vision.compose(Color(0.02, 0.02, 0.06, 0.78), DECOR_CLAIR)
	for c: Color in [Game.GOLD, Game.CYAN, Game.STONE, Color.WHITE, Color(0.85, 0.92, 1.0), Color(0.85, 0.88, 1.0), Color("9fb8ff"), Color("b9a6ff"), Color("c9b0ff")]:
		_au_moins(c, voile, "fin de combat : %s sur le voile" % c.to_html(false))
	for c: Color in [Game.GOLD, Game.CYAN, Color(0.9, 0.93, 1.0)]:
		_au_moins(c, NOIR_CARTON, "carton : %s" % c.to_html(false))


## Paires de couleurs qui portent une règle du jeu.
func _paires() -> Dictionary:
	return {
		"paratonnerre éteint / allumé": [Game.CYAN, Color(1.0, 0.85, 0.35)],
		"garde qui doute (?) / qui voit (!)": [Game.GOLD, Color("ff6b5e")],
		"Bercer / Éveiller": [Color("7fe8c8"), Color("ff9a6a")],
		"PV restants / PV perdus": [Color("6bea8c"), Color(1, 0.4, 0.3)],
		"jauge d'un héros / Rêve": [Game.GOLD, Game.CYAN],
	}


func test_daltonisme() -> void:
	var paires := _paires()
	for quoi: String in paires:
		var a: Color = paires[quoi][0]
		var b: Color = paires[quoi][1]
		for d in Vision.DEFICIENCES:
			var e := Vision.delta_e(Vision.simule(a, d), Vision.simule(b, d))
			assert_true(e >= 10.0, "%s en %s : ΔE %.1f (≥ 10)" % [quoi, d, e])


func test_outils_de_mesure() -> void:
	assert_between(Vision.contraste(Color.BLACK, Color.WHITE), 20.9, 21.1, "noir sur blanc : 21:1")
	assert_between(Vision.contraste(Color(0.5, 0.5, 0.5), Color(0.5, 0.5, 0.5)), 0.99, 1.01, "même couleur : 1:1")
	assert_eq(Vision.compose(Color(1, 1, 1, 0.0), Color.BLACK), Color.BLACK, "alpha nul : on voit le fond")
	assert_true(Vision.delta_e(Vision.simule(Color.RED, Vision.DEUTERANOPIE), Vision.simule(Color(0.55, 0.55, 0.0), Vision.DEUTERANOPIE)) < 25.0, "rouge et olive se rapprochent en deutéranopie")
