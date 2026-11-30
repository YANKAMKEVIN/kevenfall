extends SceneCase
## Boîte de dialogue (scripts/Dialogue.gd) et scène de fin de l'acte I (scripts/Ending.gd)
## ouvertes pour de vrai, et cohérence des répliques écrites dans les chapitres.


func _dialogue() -> Dialogue:
	var d := Dialogue.new()
	main.add_child(d)
	await frames(1)
	return d


func test_machine_a_ecrire_puis_ligne_suivante() -> void:
	var d := await _dialogue()
	var done := [false]
	d.finished.connect(func() -> void: done[0] = true)
	d.play([["gamin", "Première réplique, assez longue pour ne pas s'écrire d'un coup."], ["soldate", "Deuxième."]])
	await frames(2)
	assert_true(d.active and d.root.visible, "le dialogue s'affiche")
	assert_eq(d.name_lbl.text, "Le Gamin", "nom de qui parle")
	assert_true(d.typing, "le texte s'écrit petit à petit")
	assert_true(d.portrait.visible, "portrait peint du Gamin")
	tap(d, "interact")
	assert_false(d.typing, "un appui affiche toute la réplique d'un coup")
	assert_eq(d.idx, 0, "sans passer à la suivante")
	tap(d, "ui_accept")
	assert_eq(d.idx, 1, "l'appui suivant passe à la réplique suivante")
	assert_eq(d.name_lbl.text, "La Soldate", "nouveau nom")
	tap(d, "jump"); tap(d, "jump")   # Espace (A à la manette) avance aussi
	await seconds(0.3)
	assert_true(done[0], "après la dernière réplique, le dialogue se termine")
	assert_false(d.active, "il n'écoute plus les appuis")
	assert_false(d.root.visible, "et disparaît")


func test_narration_sans_nom_ni_portrait() -> void:
	var d := await _dialogue()
	d.play([["", "Éclat de rêve obtenu."], ["reve", "Un souvenir."]])
	await frames(2)
	assert_false(d.name_lbl.visible, "narration : pas de nom")
	assert_false(d.portrait.visible, "ni de portrait")
	tap(d, "interact"); tap(d, "interact")
	assert_eq(d.text_lbl.text, "[i]Un souvenir.[/i]", "les souvenirs de l'Oiseau sont en italique")
	assert_eq(d.name_lbl.text, "Souvenir de l'Oiseau", "avec leur titre")


func test_appuis_ignores_hors_dialogue() -> void:
	var d := await _dialogue()
	tap(d, "interact")
	assert_false(d.active, "sans dialogue, un appui ne fait rien")
	assert_eq(d.idx, 0, "et ne fait rien avancer")


## Toutes les répliques des chapitres sont dites par un personnage connu de la boîte de
## dialogue (sinon : réplique sans nom ni couleur, en silence).
func test_chaque_replique_a_un_personnage_connu() -> void:
	var re := RegEx.new()
	re.compile('\\[\\s*"([a-z_]*)"\\s*,\\s*"')
	var files: Array[String] = ["res://scripts/Ending.gd", "res://scripts/exploration/ExploreMotion.gd"]
	for f in DirAccess.get_files_at("res://scripts/levels"):
		if f.ends_with(".gd"):
			files.append("res://scripts/levels/" + f)
	var n := 0
	for p in files:
		for m in re.search_all(FileAccess.get_file_as_string(p)):
			n += 1
			assert_true(Dialogue.SPEAKERS.has(m.get_string(1)), "%s : personnage « %s » connu" % [p.get_file(), m.get_string(1)])
	assert_true(n > 200, "les répliques sont bien trouvées (%d)" % n)


## Chaque illustration nommée dans le code existe (Game.tex rendait sinon un vide silencieux).
func test_chaque_illustration_existe() -> void:
	var prefixes := {}
	for f in DirAccess.get_files_at("res://art"):
		if f.ends_with(".png"):
			prefixes[f.get_basename().split("_")[0]] = true
	var re := RegEx.new()
	re.compile('"([a-z][a-z0-9]*_[a-z0-9_]+)"')
	var dirs: Array[String] = ["res://scripts", "res://scripts/levels", "res://scripts/exploration", "res://scripts/battle"]
	var n := 0
	for dir in dirs:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			for m in re.search_all(FileAccess.get_file_as_string(dir + "/" + f)):
				var id := m.get_string(1)
				if not prefixes.has(id.split("_")[0]):
					continue
				n += 1
				assert_true(ResourceLoader.exists("res://art/%s.png" % id), "%s : illustration « %s » présente" % [f, id])
	assert_true(n > 50, "les illustrations sont bien trouvées (%d)" % n)


func test_portraits_des_personnages() -> void:
	for k: String in Dialogue.SPEAKERS:
		var p: String = Dialogue.SPEAKERS[k].portrait
		if p != "":
			assert_true(Game.tex(p) != null, "portrait de %s présent (%s)" % [k, p])


func test_fin_de_l_acte_un() -> void:
	Game.shards = 3
	var e := open("res://scripts/Ending.gd")
	Engine.time_scale = 6.0
	var gone := false
	for i in 1500:
		if e.dialogue.active:
			tap(e.dialogue, "interact")
		if i % 40 == 39:
			Input.action_press("ui_accept"); await frames(2); Input.action_release("ui_accept")
		if not main.calls.is_empty():
			gone = true
			break
		await frames(1)
	Engine.time_scale = 1.0
	assert_true(gone, "la fin de l'acte I se termine sur Entrée")
	assert_eq(main.last(), ["explore", {"level": "Centre"}], "et ouvre l'acte II (chapitre 4, sauvegardé)")
