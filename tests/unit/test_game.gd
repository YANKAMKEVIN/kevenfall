extends TestCase
## Utilitaires de Game : aides manette, version, pause en arrière-plan.


func test_aides_clavier_et_manette() -> void:
	var was := Game.pad
	Game.pad = false
	assert_eq(Game.keys("Espace  sauter"), "Espace  sauter", "au clavier, l'aide reste en touches")
	Game.pad = true
	var aide := "← →  marcher     Espace  sauter     E  parler     Échap  pause"
	var attendu := "Croix ◄ ►  marcher     A  sauter     X  parler     Start  pause"
	assert_eq(Game.keys(aide), attendu, "à la manette, l'aide passe en boutons")
	assert_eq(Game.keys(aide), attendu, "même résultat une seconde fois (mémorisé)")
	assert_eq(Game.keys("Entrée pour continuer"), "A pour continuer", "« Entrée » devient « A »")
	Game.pad = was


func test_version() -> void:
	var v := Game.version()
	var parts := v.split(".")
	assert_eq(parts.size(), 3, "version au format majeur.mineur.correctif (%s)" % v)
	assert_true(Array(parts).all(func(x: String) -> bool: return x.is_valid_int()), "trois nombres")
	assert_ne(v, "0.0.0", "lue dans project.godot")


func test_pause_en_arriere_plan() -> void:
	var was := Game.bg_pause_enabled
	Game.bg_pause_enabled = true
	Game.set_background(true)
	assert_true(tree.paused, "fenêtre en arrière-plan : le jeu se met en pause")
	assert_true(AudioServer.is_bus_mute(0), "et se tait")
	Game.set_background(false)
	assert_false(tree.paused, "retour : le jeu reprend")
	assert_false(AudioServer.is_bus_mute(0), "le son revient")
	tree.paused = true  # une pause posée par quelqu'un d'autre
	Game.set_background(true)
	Game.set_background(false)
	assert_true(tree.paused, "une pause qui n'a pas été posée par l'arrière-plan n'est pas levée")
	tree.paused = false
	Game.bg_pause_enabled = was


func test_pas_de_pause_sans_fenetre() -> void:
	var was := Game.bg_pause_enabled
	Game.bg_pause_enabled = false
	Game.set_background(true)
	assert_false(tree.paused, "sans fenêtre (robot, tests), pas de pause")
	Game.bg_pause_enabled = was


func test_musique_relancee_pendant_un_fondu() -> void:
	# Bug corrigé : le fondu de sortie (music("")) arrêtait le lecteur à sa fin, même si une
	# nouvelle musique avait été lancée entre-temps (début de combat moins d'une seconde après).
	await tree.create_timer(0.3).timeout   # le vrai écran titre (lancé avec les tests) a choisi sa musique
	Game.music("music_explore")
	Game.music("")
	Game.music("music_battle", -6.0)
	await tree.create_timer(1.3).timeout
	assert_true(Game.music_player.playing, "la musique du combat joue toujours après le fondu")
	assert_true(Game.music_player.stream == Game._stream("music_battle", true), "c'est bien elle")
	Game.music("")
	await tree.create_timer(1.2).timeout
	assert_false(Game.music_player.playing, "un fondu seul arrête bien la musique")


func test_bruitage_quand_tout_est_occupe() -> void:
	for p in Game._sfx:
		p.stream = Game._stream("blip"); p.pitch_scale = 2.0; p.play()
	Game.sfx("confirm", -3.0)
	assert_eq(Game._sfx[0].pitch_scale, 1.0, "le lecteur repris joue à sa hauteur normale (pas celle du son d'avant)")
	assert_eq(Game._sfx[0].volume_db, -3.0, "et à son volume")
	for p in Game._sfx:
		p.stop(); p.pitch_scale = 1.0


## L'APK Android porte la même version que le jeu (nom affiché et numéro croissant pour les mises à jour).
func test_version_android() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg se lit")
	var v := Game.version()
	assert_eq(cfg.get_value("preset.0.options", "version/name"), v, "version/name = version du jeu")
	var p := v.split(".")
	assert_eq(cfg.get_value("preset.0.options", "version/code"), int(p[0]) * 10000 + int(p[1]) * 100 + int(p[2]), "version/code = majeur*10000 + mineur*100 + correctif")
	assert_eq(cfg.get_value("preset.0.options", "package/unique_name"), "dev.kevin.kevenfall", "identifiant du paquet stable (sinon pas de mise à jour par-dessus)")
