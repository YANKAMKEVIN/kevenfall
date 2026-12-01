extends TestCase
## Fin de combat (scripts/Praise.gd) : titres, phrase de performance, défaite, ordre d'arrivée.


func _stats(champs := {}) -> Dictionary:
	var s := {"duree": 72.0, "pv": 150, "pv_max": 184, "ko": 0, "combos": 0, "graine": 0}
	s.merge(champs, true)
	return s


func test_six_a_huit_titres_qui_varient() -> void:
	var tous := Praise.tous_les_titres()
	assert_between(tous.size(), 6, 8, "entre 6 et 8 titres de victoire")
	var vus := {}
	for g in 40:
		for p in [184, 120, 30]:
			vus[Praise.titre(_stats({"graine": g, "pv": p}))] = true
	assert_eq(vus.size(), tous.size(), "chaque titre finit par apparaître")
	for t: String in tous:
		assert_false(t.to_lower().contains("revanche"), "« Revanche » n'a pas sa place après une victoire")


func test_titre_suit_la_performance() -> void:
	assert_has(Praise.TITRES_PARFAITS, Praise.titre(_stats({"pv": 184})), "sans perte : un titre de grand jour")
	assert_has(Praise.TITRES_JUSTES, Praise.titre(_stats({"ko": 1})), "un héros à terre : un titre de justesse")
	assert_has(Praise.TITRES_JUSTES, Praise.titre(_stats({"pv": 20})), "presque plus de PV : de justesse")
	assert_has(Praise.TITRES_SOLIDES, Praise.titre(_stats({"pv": 100})), "entre les deux : victoire solide")


func test_phrase_nomme_la_performance() -> void:
	assert_eq(Praise.phrase(_stats({"pv": 184, "duree": 42.0})), "Sans une égratignure, en 42 s.", "parfait")
	assert_eq(Praise.phrase(_stats()), "Toute l'équipe debout, en 1 min 12 s, avec 82 % des PV.", "équipe debout")
	assert_eq(Praise.phrase(_stats({"ko": 1, "combos": 2})), "Un héros à terre, mais la victoire en 1 min 12 s.  2 attaques combinées.", "un héros à terre, deux combinées")
	assert_true(Praise.phrase(_stats({"ko": 2})).begins_with("2 héros à terre"), "deux héros à terre")
	assert_true(Praise.phrase(_stats({"combos": 1})).ends_with("Une attaque combinée."), "une seule combinée")


func test_defaite_dit_pourquoi() -> void:
	assert_eq(Praise.pourquoi("Golem fou", 0.4), "Toute l'équipe est à terre : Golem fou tient encore, à 40 % de ses PV.", "qui tient encore, à combien")
	assert_eq(Praise.pourquoi("", 0.0), "Toute l'équipe est à terre.", "sans ennemi connu")
	assert_eq(Praise.TITRE_DEFAITE, "Le rêve vacille...", "titre de défaite court")


func test_la_suite_en_dernier() -> void:
	var lignes := [["⚡  Foudre niveau 2", Color.WHITE], ["Le lien se renforce.", Color.WHITE], ["★  Onde de choc", Color.WHITE]]
	var o := Praise.ordre(lignes)
	assert_eq(o[0][0], "Le lien se renforce.", "le récit d'abord")
	assert_eq(o[1][0], "⚡  Foudre niveau 2", "puis les récompenses, dans leur ordre")
	assert_eq(o[2][0], "★  Onde de choc", "la dernière récompense en dernier")
	assert_eq(Praise.suite("pont"), "Prochain : la fin de l'acte I", "après le pont")
	assert_eq(Praise.suite("centre"), "Prochain chapitre : 5 · Les mines profondes", "après le centre : chapitre suivant")
	assert_eq(Praise.suite("village"), "Suite du chapitre 1 · Le village des Plumes", "reprise du chapitre")
	for enc: String in Story.AFTER_BATTLE:
		assert_ne(Praise.suite(enc), "", "%s : une suite annoncée" % enc)


func test_file_de_300_ms() -> void:
	assert_eq(Praise.delai(0, false), 0.0, "le titre tout de suite")
	assert_between(Praise.delai(3, false), 0.899, 0.901, "puis un élément toutes les 0,3 s")
	assert_eq(Praise.delai(5, true), 0.0, "mouvement réduit : tout d'un coup")
	assert_eq(Praise.duree(59.6), "1 min 00 s", "durée arrondie")
