extends SceneCase
## Identité « saga gravée dans la pierre » : la matière (Pierre), la stèle de l'écran titre (Stele),
## le lettrage embarqué, le verbe, les cibles au doigt et les contrastes mesurés sur le vrai grain.

const DP := 360.0 / 720.0   # 1 pixel de la vue = 0,5 dp sur le plus petit téléphone couché
const TITLE := "res://scripts/Title.gd"


func _titre() -> Node:
	var t := open(TITLE)
	await frames(3)
	t.ready_input = true
	return t


func test_textures_deterministes() -> void:
	for sorte in ["nuit", "gris", "nuit_choisi", "gris_choisi", "ardoise"]:
		assert_eq(Pierre.image(sorte).get_data(), Pierre.image(sorte).get_data(), "« %s » : même pierre à chaque lancement" % sorte)
	assert_true(Pierre.texture("nuit") == Pierre.texture("nuit"), "texture calculée une fois puis gardée")


func test_coins_tailles_et_rainure() -> void:
	var img := Pierre.image("gris")
	assert_eq(img.get_pixel(0, 0).a, 0.0, "coin abattu au ciseau, pas arrondi")
	assert_eq(img.get_pixel(Pierre.TAILLE / 2, Pierre.TAILLE / 2).a, 1.0, "pierre pleine au centre")
	var choisi := Pierre.image("gris_choisi")
	var y := int(Pierre.RAINURE)
	assert_eq(choisi.get_pixel(Pierre.TAILLE / 2, y), Pierre.ECLAIR, "rainure d'éclair gravée le long du bord")


## Contrastes mesurés sur le pixel le moins favorable du grain (4,5:1 pour le texte courant).
func test_contrastes_sur_le_grain() -> void:
	var nuit_clair: Color = Pierre.extremes("nuit")[0]
	for c: Color in [Pierre.CRAIE, Pierre.ECLAIR, Game.CYAN, Color.WHITE]:
		assert_true(Vision.contraste(c, nuit_clair) >= 4.5, "%s sur l'ardoise : %.1f:1" % [c.to_html(false), Vision.contraste(c, nuit_clair)])
	var ardoise_clair: Color = Pierre.extremes("ardoise")[0]
	for c: Color in [Color.WHITE, Game.GOLD]:
		assert_true(Vision.contraste(c, ardoise_clair) >= 4.5, "commande de combat %s : %.1f:1" % [c.to_html(false), Vision.contraste(c, ardoise_clair)])
	for sorte in ["gris", "stele"]:
		var sombre: Color = Pierre.extremes(sorte)[1]
		assert_true(Vision.contraste(Pierre.NUIT, sombre) >= 4.5, "lettres gravées sur « %s » : %.1f:1" % [sorte, Vision.contraste(Pierre.NUIT, sombre)])


func test_lettrage_embarque_avec_sa_licence() -> void:
	assert_eq(Game.font_title.base_font.resource_path, "res://fonts/UncialAntiqua-Regular.ttf", "titres en Uncial Antiqua")
	assert_eq(Game.font_body.base_font.resource_path, "res://fonts/AlegreyaSans-Medium.ttf", "textes longs en Alegreya Sans")
	for f in ["UncialAntiqua-OFL.txt", "AlegreyaSans-OFL.txt"]:
		assert_true(FileAccess.file_exists("res://fonts/" + f), "licence OFL embarquée : %s" % f)


func test_stele_objet_du_monde() -> void:
	var t := await _titre()
	var s: Stele = t.stele
	assert_true(s != null and s.visible, "l'écran titre est une stèle")
	assert_eq(s.mouse_filter, Control.MOUSE_FILTER_IGNORE, "la stèle ne capte pas le doigt")
	for c in s.get_children():
		assert_eq((c as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE, "ses runes non plus")
	var r := s.get_global_rect()
	var vue: Vector2 = (t as Control).get_viewport_rect().size
	assert_true(r.size.x < vue.x * 0.6, "une pierre levée, pas une affiche plein écran (%d px de large)" % r.size.x)
	for b: BoutonAction in t.boutons:
		var br := b.get_global_rect()
		assert_true(br.position.x >= r.position.x + Stele.BANDE.y and br.end.x <= r.end.x - Stele.BANDE.y,
			"« %s » serti dans la stèle, sans mordre sur la bande de runes" % b.texte)
	assert_true(t.logo.get_global_rect().position.x >= r.position.x, "le nom est gravé dans la pierre")
	t._toucher(t.entries.find("Chapitres"))
	await frames(2)
	assert_true(s.mur, "les chapitres : la stèle devient un mur de dalles")
	assert_true(Rect2(Vector2.ZERO, vue).encloses(t.chap_titre.get_global_rect()), "titre des chapitres dans l'écran")


func test_verbe_et_cibles() -> void:
	var t := await _titre()
	assert_eq(t.boutons[0].texte, t.VERBE, "le gros bouton dit le verbe du jeu")
	assert_ne(t.VERBE, "Jouer", "« Jouer » est remplacé")
	for b: BoutonAction in t.boutons:
		var r := b.get_global_rect()
		assert_true(r.size.y * DP >= 44.0 and r.size.x * DP >= 44.0, "« %s » : 44 dp au moins" % b.texte)
		assert_true(b.label.get_theme_font_size("font_size") * DP >= 12.0, "« %s » : texte de 12 sp au moins" % b.texte)


func test_selection_marquee_par_la_forme() -> void:
	var t := await _titre()
	tap(t, "ui_down")
	for i in t.boutons.size():
		var b: BoutonAction = t.boutons[i]
		assert_eq(b.marque(), i == t.sel, "« %s » : encoches seulement si choisi" % b.texte)
		var boite := b.get_theme_stylebox("panel") as StyleBoxTexture
		assert_eq(boite.texture == Pierre.texture(b.sorte() + "_choisi"), i == t.sel, "« %s » : rainure seulement si choisi" % b.texte)


func test_runes_au_repos_et_mouvement_reduit() -> void:
	var was := Game.mouvement_reduit
	Game.mouvement_reduit = true
	var t := await _titre()
	var a0: float = t.stele._runes.modulate.a
	await frames(20)
	assert_eq(t.stele._runes.modulate.a, a0, "mouvement réduit : les runes restent immobiles")
	Game.mouvement_reduit = was
	t.stele.respirer()
	var a1: float = t.stele._runes.modulate.a
	await seconds(0.5)
	assert_ne(t.stele._runes.modulate.a, a1, "au repos, les runes respirent")
	Game.mouvement_reduit = was
