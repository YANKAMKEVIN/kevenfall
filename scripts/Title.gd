extends Control
## Écran titre.

var main: Main
var args := {}
var sky: ColorRect
var sky_mat: ShaderMaterial
var bg: TextureRect
var logo: Label
var sub: Label
var chap_titre: Label
## Textes des boutons (lus par les tests) et boutons eux-mêmes, dans l'ordre de `entries`.
var items: Array[Label] = []
var boutons: Array[BoutonAction] = []
var sel := 0
var menu_root: Control
var entries: Array = []
const MAIN_MENU := ["Nouvelle partie", "Chapitres", "Quitter"]
const MAIN_MENU_SAVE := ["Continuer", "Nouvelle partie", "Chapitres", "Quitter"]
const CHAPTERS := ["I · 1  Le village des Plumes", "I · 2  Le convoi", "I · 3  Le Pont de l'Oiseau", "II · 4  Le centre d'extraction", "II · 5  Les mines profondes", "II · 6  Le rêve de la Tortue", "II · 7  La Grande Foreuse", "III · 8  La mer de brume", "III · 9  Le dernier temple", "III · 10  La flotte d'Orsane", "III · 11  Le Rêve Commun", "Retour"]
## Mise en page de l'accueil (pixels de la vue, dont la hauteur vaut 720) : un seul gros bouton
## d'action centré à 73,5 % de la hauteur, au moins 240 × 52 dp même sur un téléphone couché de
## 360 dp de haut (1 pixel de la vue = 0,5 dp) ; les autres choix sont des boutons discrets
## de 44 dp de haut au moins, en dessous.
const PRINCIPAL := Vector2(500, 104)
const CENTRE_PRINCIPAL := 0.735
const DISCRET := Vector2(270, 90)
const CHAPITRE := Vector2(540, 88)
var t := 0.0
var next_flash := 2.0
var hint: Label
var ready_input := false

func _ready() -> void:
	size = get_viewport_rect().size
	get_viewport().size_changed.connect(_on_resize)
	sky = ColorRect.new(); sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky_mat = ShaderMaterial.new(); sky_mat.shader = load("res://shaders/sky.gdshader")
	sky.material = sky_mat; add_child(sky)
	var art := Game.tex("titre")
	if art:
		bg = TextureRect.new(); bg.texture = art
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(bg)
	var vignette := _vignette(); add_child(vignette)
	var rain := Rain.new(); rain.alpha = 0.25; add_child(rain)
	logo = Game.label("KEVENFALL", 120, Game.GOLD, Game.font_title, 0)
	logo.add_theme_constant_override("outline_size", 18)
	logo.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.12, 0.9))
	logo.add_theme_color_override("font_shadow_color", Color(0.37, 0.9, 1.0, 0.55))
	logo.add_theme_constant_override("shadow_offset_x", 0)
	logo.add_theme_constant_override("shadow_offset_y", 0)
	logo.add_theme_constant_override("shadow_outline_size", 34)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.set_anchors_preset(Control.PRESET_CENTER_TOP); logo.position = Vector2(-460, 70); logo.size = Vector2(920, 160)
	add_child(logo)
	sub = Game.label("L'Oiseau d'Orage  ·  La Tortue-Montagne", 30, Color(0.85, 0.92, 1.0), Game.font_title, 8)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.set_anchors_preset(Control.PRESET_CENTER_TOP); sub.position = Vector2(-460, 225); sub.size = Vector2(920, 40)
	add_child(sub)
	chap_titre = Game.label("Chapitres", 40, Game.GOLD, Game.font_title, 10)
	chap_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chap_titre.set_anchors_preset(Control.PRESET_CENTER_TOP); chap_titre.position = Vector2(-300, 22); chap_titre.size = Vector2(600, 56)
	chap_titre.visible = false
	add_child(chap_titre)
	menu_root = Control.new(); menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(menu_root)
	_set_menu(_main_menu())
	# Aide au clavier, discrète, en haut à gauche (inutile au doigt : tout se touche).
	hint = Game.label(Game.keys("↑ ↓ pour choisir  ·  Entrée pour valider"), 18, Color(0.85, 0.9, 1.0, 0.85), Game.font_body, 6)
	hint.position = Vector2(24, 18); hint.size = Vector2(600, 30)
	hint.visible = not TouchControls.voulues()
	add_child(hint)
	var ver := Game.label("Kevenfall · v" + Game.version(), 16, Color(0.85, 0.9, 1.0, 0.8), Game.font_body, 6)
	ver.set_anchors_preset(Control.PRESET_TOP_RIGHT); ver.position = Vector2(-220, 18); ver.size = Vector2(200, 26)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(ver)
	Game.music("music_explore", -6.0)
	Game.ambience(true)
	_refresh()
	await get_tree().create_timer(0.6).timeout
	ready_input = true

func _on_resize() -> void:
	size = get_viewport_rect().size

func _vignette() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0)); g.set_color(1, Color(0.01, 0.0, 0.05, 0.85))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.45); gt.fill_to = Vector2(1.15, 0.45); gt.width = 256; gt.height = 256
	var r := TextureRect.new(); r.texture = gt; r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## Texte affiché sur le bouton d'une entrée (l'entrée elle-même reste l'identifiant du choix).
func _texte(e: String, i: int) -> String:
	if i == 0 and e == "Nouvelle partie" and entries != CHAPTERS:
		return "Jouer"   # nouveau joueur : un seul gros bouton, un seul mot
	return e

## Sous-titre du bouton « Continuer » : le chapitre où l'on reprend.
func _sous_texte(e: String) -> String:
	if e != "Continuer":
		return ""
	var i := Story.chapter_index(str(Game.read_save().get("level", "")))
	return "" if i < 0 else "Chapitre %d · %s" % [i + 1, Story.CHAPTERS[i].title]

func _set_menu(list: Array) -> void:
	for b in boutons: b.queue_free()
	boutons.clear(); items.clear(); entries = list; sel = 0
	var chapitres := list == CHAPTERS
	logo.visible = not chapitres; sub.visible = not chapitres; chap_titre.visible = chapitres
	for i in list.size():
		var e: String = list[i]
		var b: BoutonAction
		if chapitres:
			b = BoutonAction.creer(e, false, CHAPITRE, 24)
		elif i == 0:
			b = BoutonAction.creer(_texte(e, i), true, PRINCIPAL, 40, _sous_texte(e))
		else:
			b = BoutonAction.creer(e, false, DISCRET, 24)
		b.touche.connect(_toucher.bind(i))
		menu_root.add_child(b)
		_placer(b, i, list.size(), chapitres)
		boutons.append(b); items.append(b.label)
	if is_inside_tree(): _refresh()

## Place le bouton `i` : ancré au centre horizontal et à une fraction de la hauteur, pour rester
## à la même place relative quelle que soit la forme de l'écran.
func _placer(b: BoutonAction, i: int, n: int, chapitres: bool) -> void:
	var taille: Vector2
	var centre: Vector2   # décalage du centre depuis l'ancre
	var ancre_y := CENTRE_PRINCIPAL
	if chapitres:
		# deux colonnes de six, sous le titre « Chapitres »
		taille = CHAPITRE
		var col := floori(i / 6.0)
		var ligne := i % 6
		ancre_y = 0.0
		centre = Vector2((col - 0.5) * (CHAPITRE.x + 24.0), 96.0 + CHAPITRE.y / 2.0 + ligne * (CHAPITRE.y + 10.0))
	elif i == 0:
		taille = PRINCIPAL
		centre = Vector2.ZERO
	else:
		taille = DISCRET
		var k := n - 1
		centre = Vector2((i - 1 - (k - 1) / 2.0) * (DISCRET.x + 20.0), PRINCIPAL.y / 2.0 + 12.0 + DISCRET.y / 2.0)
	b.anchor_left = 0.5; b.anchor_right = 0.5; b.anchor_top = ancre_y; b.anchor_bottom = ancre_y
	b.offset_left = centre.x - taille.x / 2.0; b.offset_right = centre.x + taille.x / 2.0
	b.offset_top = centre.y - taille.y / 2.0; b.offset_bottom = centre.y + taille.y / 2.0

func _refresh() -> void:
	for i in boutons.size():
		boutons[i].choisi = i == sel

func _process(delta: float) -> void:
	t += delta
	logo.modulate = Color(1, 1, 1, 1).lerp(Color(1.2, 1.2, 1.3), 0.5 + 0.5 * sin(t * 2.0))
	next_flash -= delta
	var f: float = sky_mat.get_shader_parameter("flash") if sky_mat.get_shader_parameter("flash") != null else 0.0
	sky_mat.set_shader_parameter("flash", max(0.0, f - delta * 2.5))
	if bg: bg.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.6, 1.9), clampf(f, 0.0, 1.0) * 0.5)
	if next_flash <= 0.0:
		next_flash = randf_range(4.0, 9.0)
		sky_mat.set_shader_parameter("flash", 1.0)
		Game.sfx("thunder", -10.0, randf_range(0.85, 1.1))

## Sur téléphone et tablette, pas de « Quitter » (on quitte par le système, comme toute appli).
func _main_menu() -> Array:
	var m: Array = MAIN_MENU_SAVE if not Game.read_save().is_empty() else MAIN_MENU
	return m.filter(func(e: String) -> bool: return e != "Quitter") if OS.has_feature("mobile") else m

## Retour d'Android sur le menu principal : l'appli se ferme (ailleurs, le retour revient en arrière).
func peut_quitter() -> bool:
	return entries != CHAPTERS

## Au doigt (ou à la souris) : toucher un choix le sélectionne et le valide.
func _tap(ev: InputEvent, i: int) -> void:
	if TouchControls.tape(ev):
		_toucher(i)

func _toucher(i: int) -> void:
	if ready_input and i < items.size():
		sel = i; _refresh()
		Game.sfx("confirm", -4.0)
		_valider()

func _unhandled_input(e: InputEvent) -> void:
	if not ready_input: return
	var pas := 0
	if e.is_action_pressed("ui_down"): pas = 1
	elif e.is_action_pressed("ui_up"): pas = -1
	elif e.is_action_pressed("ui_right"): pas = 6 if entries == CHAPTERS else 1   # colonne voisine
	elif e.is_action_pressed("ui_left"): pas = -6 if entries == CHAPTERS else -1
	if pas != 0:
		sel = (sel + pas + items.size() * 6) % items.size(); Game.sfx("select", -6.0); _refresh()
	elif e.is_action_pressed("ui_cancel") and entries == CHAPTERS:
		Game.sfx("cancel", -6.0); _set_menu(_main_menu())
	elif e.is_action_pressed("ui_accept") or e.is_action_pressed("interact"):
		Game.sfx("confirm", -4.0)
		_valider()

func _valider() -> void:
	var choice: String = entries[sel]
	if choice == "Chapitres":
		_set_menu(CHAPTERS); return
	if choice == "Retour":
		_set_menu(_main_menu()); return
	if choice == "Quitter":
		get_tree().quit(); return
	if choice == "Continuer":
		var at := Game.load_game()
		if at != "":
			ready_input = false
			main.goto("explore", {"level": at}); return
	ready_input = false
	Game.reset()
	var lvl := "Village"
	if choice.begins_with("I · 2"): lvl = "Convoi"
	elif choice.begins_with("I · 3"): lvl = "Pont"
	elif choice.begins_with("II · 4"): lvl = "Centre"
	elif choice.begins_with("II · 5"): lvl = "Mines"
	elif choice.begins_with("II · 6"): lvl = "Reve"
	elif choice.begins_with("II · 7"): lvl = "Effondrement"
	elif choice.begins_with("III · 8"): lvl = "Brume"
	elif choice.begins_with("III · 9"): lvl = "Temple"
	elif choice.begins_with("III · 10"): lvl = "Flotte"
	elif choice.begins_with("III · 11"): lvl = "ReveCommun"
	# Nouvelle partie : on écrase la sauvegarde. Chapitres : simple rejeu, la sauvegarde
	# n'est réécrite qu'au chapitre suivant.
	main.goto("explore", {"level": lvl, "nosave": choice != "Nouvelle partie"})
