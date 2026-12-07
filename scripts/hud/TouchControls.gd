extends CanvasLayer
class_name TouchControls
## Commandes au doigt (téléphone, tablette). Deux jeux de boutons aux mêmes places :
## - en exploration : flèches à gauche (marcher, se cacher), saut, Foudre et action à droite, pause en haut ;
## - dans les menus (fins d'acte, crédits) : croix de choix à gauche, valider et annuler à droite ;
## - à l'écran titre : rien, ses gros boutons se touchent directement ;
## - en combat : on touche directement les commandes et les cibles (« annuler » pendant le choix de la cible).
## Chaque bouton est un TouchScreenButton lié à une action du jeu (plusieurs doigts, glisser d'une
## flèche à l'autre). Les boutons restent hors de l'encoche, des coins arrondis et de la barre d'accueil.

const R_GRAND := 66.0
const R_MOYEN := 56.0
const R_PETIT := 50.0
const MARGE := 22.0

## Bouton : action -> [rayon, symbole, place, jeu ("jeu", "menu" ou "pause")].
const BOUTONS := {
	"move_left": [R_GRAND, "gauche", "gauche", "jeu"],
	"move_right": [R_GRAND, "droite", "droite", "jeu"],
	"crouch": [R_PETIT, "bas", "bas", "jeu"],
	"jump": [R_GRAND, "saut", "a", "jeu"],
	"zap": [R_MOYEN, "foudre", "b", "jeu"],
	"interact": [R_MOYEN, "action", "c", "jeu"],
	"pause": [R_PETIT, "pause", "pause", "jeu"],
	"ui_cancel": [R_MOYEN, "retour", "b", "menu"],
	"ui_left": [R_GRAND, "gauche", "gauche", "menu"],
	"ui_right": [R_GRAND, "droite", "droite", "menu"],
	"ui_up": [R_PETIT, "haut", "haut", "menu"],
	"ui_down": [R_PETIT, "bas", "bas", "menu"],
	"ui_accept": [R_GRAND, "valider", "a", "menu"],
}
## En pause d'exploration : seul un bouton « titre » s'ajoute (la pause se referme avec le bouton pause).
const TITRE := "titre"

var boutons := {}   # action -> TouchScreenButton
var titre: TouchScreenButton   # en pause : revenir au titre (action ui_cancel)
var main: Node
## Écran courant (Main.goto) : « explore » montre le jeu de boutons d'exploration, les autres celui des menus.
var ecran := "title":
	set(v):
		ecran = v
		_montrer()
var force := false   # --touch : visibles même sans écran tactile (tests, captures)
var _pause_vue := false
var _annulable := false


## Les commandes au doigt sont utiles : écran tactile, ou forcé par --touch.
static func voulues() -> bool:
	return DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args()


## Un toucher (ou un clic) : Godot émule le doigt en souris pour l'interface.
static func tape(ev: InputEvent) -> bool:
	return ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT


## Un appui bref sur `action`, comme une vraie touche (relâchée à l'image suivante).
static func appui(action: String) -> void:
	var a := InputEventAction.new()
	a.action = action
	a.pressed = true
	Input.parse_input_event(a)
	var r := InputEventAction.new()
	r.action = action
	r.pressed = false
	Input.call_deferred("parse_input_event", r)


## Centre de chaque place dans la vue de taille `vue`, en restant dans la zone sûre `sure`.
static func disposition(vue: Vector2, sure: Rect2) -> Dictionary:
	var z := sure.intersection(Rect2(Vector2.ZERO, vue))
	if z.size.x < 1 or z.size.y < 1:
		z = Rect2(Vector2.ZERO, vue)
	var g := z.position + Vector2(MARGE, z.size.y - MARGE)   # coin bas gauche
	var d := z.end - Vector2(MARGE, MARGE)                    # coin bas droit
	var pas := R_GRAND * 1.55
	var croix := g + Vector2(pas + R_GRAND, -pas * 0.92 - R_PETIT)
	var a := d - Vector2(R_GRAND, R_GRAND)
	var haut := z.position.y + 12 + R_PETIT
	return {
		"gauche": croix + Vector2(-pas, 0),
		"droite": croix + Vector2(pas, 0),
		"haut": croix + Vector2(0, -pas),
		"bas": croix + Vector2(0, pas * 0.92),
		"a": a,
		"b": a + Vector2(-R_GRAND - R_MOYEN - 26, R_GRAND - R_MOYEN),
		"c": a + Vector2(R_GRAND - R_MOYEN, -R_GRAND - R_MOYEN - 26),
		"pause": Vector2(z.get_center().x + R_PETIT + 14, haut),
		TITRE: Vector2(z.get_center().x - R_PETIT - 14, haut),
	}


## Zone sûre de l'écran ramenée en pixels de la vue (tout l'écran hors appareil mobile).
func zone_sure() -> Rect2:
	var vue := get_viewport().get_visible_rect()
	if not OS.has_feature("mobile"):
		return vue
	var fen := Vector2(DisplayServer.window_get_size())
	if fen.x < 1 or fen.y < 1:
		return vue
	var s := Rect2(DisplayServer.get_display_safe_area())
	var f := vue.size / fen
	return Rect2(s.position * f, s.size * f)


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	force = "--touch" in OS.get_cmdline_user_args()
	for a in BOUTONS:
		boutons[a] = _bouton(a, BOUTONS[a][0], BOUTONS[a][1], a.begins_with("move_") or a in ["ui_left", "ui_right", "ui_up", "ui_down"])
	titre = _bouton("ui_cancel", R_PETIT, TITRE, false)
	titre.name = "titre"
	get_viewport().size_changed.connect(placer)
	placer()
	_montrer()


func _bouton(action: String, r: float, symbole: String, glisse: bool) -> TouchScreenButton:
	var b := TouchScreenButton.new()
	b.name = action
	b.action = action
	b.passby_press = glisse   # le pouce glisse d'une flèche à l'autre
	b.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS if force else TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
	b.texture_normal = _disque(r, 0.42)
	b.texture_pressed = _disque(r, 0.72)
	var forme := CircleShape2D.new()
	forme.radius = r * 1.12   # un peu plus large que le dessin : pas de tapotement perdu au bord
	b.shape = forme
	b.shape_centered = true
	var icone := _Icone.new()
	icone.symbole = symbole
	icone.r = r
	icone.position = Vector2(r, r)
	b.add_child(icone)
	add_child(b)
	return b


## La pause d'exploration s'ouvre ou se ferme : le bouton « titre » suit (simple lecture, aucune allocation).
func _process(_delta: float) -> void:
	var p := pause_ouverte()
	var a := annulable()
	if p != _pause_vue or a != _annulable:
		_pause_vue = p
		_annulable = a
		_montrer()


func _ecran() -> Node:
	return main.current if main and is_instance_valid(main.current) else null


func pause_ouverte() -> bool:
	var c := _ecran()
	return ecran == "explore" and c != null and "paused" in c and bool(c.paused)


## Combat : le menu et les cibles se touchent directement ; seul « annuler » reste, pendant le choix de la cible.
func annulable() -> bool:
	var c := _ecran()
	return ecran == "battle" and c != null and c.has_method("annulable") and c.annulable()


func _montrer() -> void:
	if boutons.is_empty():
		return
	var jeu := "jeu" if ecran == "explore" else "menu"
	# Titre et combat se touchent directement (gros boutons, commandes, cibles) : pas de croix
	# par-dessus ; en combat, seul « annuler » reste, pendant le choix de la cible.
	var direct := ecran == "battle" or ecran == "title"
	for a in boutons:
		boutons[a].visible = BOUTONS[a][3] == jeu and (not direct or (a == "ui_cancel" and _annulable))
	titre.visible = _pause_vue
	# L'aide au clavier du chapitre (« Espace sauter », « Échap pause »...) ne sert à rien au doigt,
	# et la croix la cacherait : l'objectif du chapitre, lui, reste affiché en haut.
	var c := _ecran()
	if ecran == "explore" and c != null and "aide_clavier" in c:
		c.aide_clavier = false


func placer() -> void:
	var pos := disposition(get_viewport().get_visible_rect().size, zone_sure())
	for a in boutons:
		var r: float = BOUTONS[a][0]
		boutons[a].position = pos[BOUTONS[a][2]] - Vector2(r, r)
	titre.position = pos[TITRE] - Vector2(R_PETIT, R_PETIT)


## Galet d'ardoise (Pierre) : grain de la pierre, biseau éclairé en haut à gauche et ombré en
## bas à droite ; appuyé (`a` fort), une rainure d'éclair s'allume sur son pourtour.
## Opacité `a` : le galet laisse deviner la partie derrière lui. Calculé une fois par bouton.
static func _disque(r: float, a: float) -> ImageTexture:
	var n := int(ceil(r * 2))
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c := Vector2(r, r)
	var grain := Pierre.grain("nuit").get_image()
	var appuye := a > 0.6
	for y in n:
		for x in n:
			var v := Vector2(x + 0.5, y + 0.5) - c
			var t := v.length() / r
			var alpha := clampf((1.0 - t) * r, 0.0, 1.0)   # bord lissé sur un pixel
			var col := grain.get_pixel(x % Pierre.TAILLE, y % Pierre.TAILLE)
			var op := a + 0.2
			if t > 0.86:
				var lumiere := -v.normalized().dot(Vector2(0.55, 0.83))   # lumière d'en haut à gauche
				col = col.lerp(Pierre.CRAIE, 0.45 * lumiere) if lumiere > 0.0 else col.darkened(-0.6 * lumiere)
				op = 0.9
			if appuye and absf(t - 0.78) < 0.045:
				col = Pierre.ECLAIR; op = 1.0
			col.a = alpha * clampf(op, 0.0, 1.0)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


## Symbole d'un bouton, dessiné (aucune police nécessaire).
class _Icone extends Node2D:
	var symbole := ""
	var r := 40.0

	func _draw() -> void:
		var k := r * 0.36
		var c := Pierre.CRAIE
		match symbole:
			"gauche", "droite", "haut", "bas":
				var dir := {"gauche": Vector2.LEFT, "droite": Vector2.RIGHT, "haut": Vector2.UP, "bas": Vector2.DOWN}[symbole] as Vector2
				var n := dir.orthogonal()
				draw_colored_polygon(PackedVector2Array([dir * k, -dir * k * 0.6 + n * k, -dir * k * 0.6 - n * k]), c)
			"saut":
				draw_colored_polygon(PackedVector2Array([Vector2(0, -k * 1.1), Vector2(k, 0), Vector2(-k, 0)]), c)
				draw_rect(Rect2(-k * 0.35, 0, k * 0.7, k * 0.9), c)
			"foudre":
				draw_colored_polygon(PackedVector2Array([Vector2(k * 0.3, -k * 1.1), Vector2(-k * 0.55, k * 0.15), Vector2(-k * 0.05, k * 0.15), Vector2(-k * 0.3, k * 1.1), Vector2(k * 0.55, -k * 0.15), Vector2(k * 0.05, -k * 0.15)]), Game.GOLD)
			"action":
				draw_arc(Vector2.ZERO, k * 0.85, 0, TAU, 28, c, k * 0.28, true)
				draw_circle(Vector2.ZERO, k * 0.25, c)
			"valider":
				draw_polyline(PackedVector2Array([Vector2(-k * 0.8, 0), Vector2(-k * 0.2, k * 0.6), Vector2(k * 0.9, -k * 0.6)]), c, k * 0.3, true)
			"retour":
				draw_line(Vector2(-k * 0.7, -k * 0.7), Vector2(k * 0.7, k * 0.7), c, k * 0.3, true)
				draw_line(Vector2(k * 0.7, -k * 0.7), Vector2(-k * 0.7, k * 0.7), c, k * 0.3, true)
			"pause":
				draw_rect(Rect2(-k * 0.7, -k * 0.8, k * 0.45, k * 1.6), c)
				draw_rect(Rect2(k * 0.25, -k * 0.8, k * 0.45, k * 1.6), c)
			TouchControls.TITRE:
				draw_colored_polygon(PackedVector2Array([Vector2(0, -k), Vector2(k, 0), Vector2(-k, 0)]), c)
				draw_rect(Rect2(-k * 0.65, 0, k * 1.3, k * 0.85), c)
