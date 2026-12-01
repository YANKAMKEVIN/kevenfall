extends TestCase
## Premier geste guidé (scripts/Guide.gd) : règles pures, sans scène.


func _etat(champs := {}) -> Dictionary:
	var e := {"fait": false, "chapitre": "Village", "occupe": false, "pause": false,
		"marche": 0.0, "a_portee": false, "parle": false}
	e.merge(champs, true)
	return e


func test_d_abord_marcher() -> void:
	assert_eq(Guide.cible(_etat()), Guide.MARCHER, "au départ, la main désigne la flèche →")
	assert_eq(Guide.cible(_etat({"marche": Guide.PAS_MARCHE - 1.0})), Guide.MARCHER, "tant que le joueur n'a pas vraiment marché")


func test_puis_rien_puis_parler() -> void:
	assert_eq(Guide.cible(_etat({"marche": Guide.PAS_MARCHE})), Guide.AUCUNE, "après quelques pas, la main s'efface")
	assert_eq(Guide.cible(_etat({"marche": 300.0, "a_portee": true})), Guide.PARLER, "Mamé Sauge à portée : la main désigne l'action")
	assert_eq(Guide.cible(_etat({"marche": 0.0, "a_portee": true})), Guide.MARCHER, "une règle à la fois : marcher d'abord")


func test_jamais_pendant_une_scene() -> void:
	assert_eq(Guide.cible(_etat({"occupe": true})), Guide.AUCUNE, "pas pendant un dialogue, un carton ou une cinématique")
	assert_eq(Guide.cible(_etat({"pause": true})), Guide.AUCUNE, "pas en pause")


func test_fini_pour_de_bon() -> void:
	assert_true(Guide.termine(_etat({"parle": true})), "la conversation commencée : guidage fini")
	assert_eq(Guide.cible(_etat({"parle": true, "a_portee": true, "marche": 300.0})), Guide.AUCUNE, "et la main ne revient pas")
	assert_eq(Guide.cible(_etat({"fait": true})), Guide.AUCUNE, "déjà fait (sauvegarde) : aucune main")
	assert_true(Guide.termine(_etat({"chapitre": "Convoi"})), "seulement au chapitre 1")
	assert_false(Guide.termine(_etat()), "au départ, le guidage n'est pas fini")


func test_consignes() -> void:
	assert_eq(Guide.consigne(Guide.MARCHER, true), "Marche vers Mamé Sauge", "au doigt : pas de touche du clavier")
	assert_true(Guide.consigne(Guide.MARCHER, false).begins_with("→"), "au clavier : la touche")
	assert_true(Guide.consigne(Guide.PARLER, false).begins_with("E"), "parler : E au clavier")
	assert_eq(Guide.consigne(Guide.AUCUNE, true), "", "rien à dire sans cible")
	for c in [Guide.MARCHER, Guide.PARLER]:
		assert_true(Guide.consigne(c, true).length() <= 24, "consigne courte (« %s »)" % Guide.consigne(c, true))
