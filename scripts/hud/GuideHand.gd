extends CanvasLayer
class_name GuideHand
## Main fantôme du premier geste (chapitre 1) : elle désigne le bouton à toucher (ou la touche
## du clavier), la cible reste éclairée et le reste de l'écran s'assombrit. Ce que la main désigne
## vient de Guide.cible (règles pures, testées) ; ce nœud ne fait que lire l'état et dessiner.
## Rien ici ne capte le doigt ni la souris : on touche « à travers » la main et le voile.
## Aucune allocation par image : l'état est un dictionnaire réutilisé, le dessin n'est refait
## que si la cible change.

const TROU := 92.0          # rayon de la zone éclairée autour d'un bouton

var ex: Node                # le chapitre (Exploration)
var depart_x := 0.0
var cible := Guide.AUCUNE   # ce que la main désigne en ce moment
var tactile := false
var _etat := {"fait": false, "chapitre": Guide.CHAPITRE, "occupe": false, "pause": false,
	"marche": 0.0, "a_portee": false, "parle": false}
var _voile: _Voile
var _main: _Main
var _touche: Label
var _consigne: Label
var _t := 0.0


func _ready() -> void:
	layer = 95   # au-dessus des boutons tactiles (90), sous le fondu des écrans (100)
	process_mode = Node.PROCESS_MODE_PAUSABLE
	# Au doigt seulement si les boutons tactiles sont là (sinon : la touche du clavier, dessinée).
	tactile = TouchControls.voulues() and ex != null and ex.main != null and ex.main.get_node_or_null("TouchControls") != null
	depart_x = ex.player.position.x if ex and ex.player else 0.0
	_voile = _Voile.new(); add_child(_voile)
	_touche = Game.label("", 40, Game.INK, Game.font_bold)
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.96, 0.93, 0.85); sb.set_corner_radius_all(14)
	sb.border_color = Game.GOLD; sb.set_border_width_all(4)
	_touche.add_theme_stylebox_override("normal", sb)
	_touche.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _touche.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_touche.size = Vector2(96, 96); _touche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_touche)
	_consigne = Game.label("", 26, Color.WHITE, Game.font_bold, 8)
	var cb := StyleBoxFlat.new(); cb.bg_color = Color(0.03, 0.03, 0.08, 0.85); cb.set_corner_radius_all(12)
	cb.content_margin_left = 18; cb.content_margin_right = 18; cb.content_margin_top = 6; cb.content_margin_bottom = 8
	_consigne.add_theme_stylebox_override("normal", cb)
	_consigne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_consigne)
	_main = _Main.new(); add_child(_main)
	_montrer(Guide.AUCUNE)


## La main est-elle à l'écran ?
func main_visible() -> bool:
	return _main.visible


func _physics_process(delta: float) -> void:
	_t += delta
	if ex == null or not is_instance_valid(ex) or ex.player == null:
		return
	var occupe: bool = ex.busy or ex.dialogue.active or ex.choice_active or ex.cards_on
	# La conversation a commencé (la main la désignait), ou a déjà eu lieu : le geste est fait.
	if (cible == Guide.PARLER and occupe) or Game.flags.get("sauge_talk", false):
		_etat["parle"] = true
	_etat["fait"] = Game.guide_done
	_etat["occupe"] = occupe
	_etat["pause"] = ex.paused
	_etat["marche"] = maxf(float(_etat["marche"]), absf(ex.player.position.x - depart_x))
	_etat["a_portee"] = not occupe and ex._nearest_npc() == "sauge"
	if Guide.termine(_etat):
		if not Game.guide_done:
			Game.finish_guide()
		_montrer(Guide.AUCUNE)
		set_physics_process(false)
		return
	var c := Guide.cible(_etat)
	if c != cible:
		_montrer(c)
	if cible != Guide.AUCUNE:
		# geste de toucher : la main appuie puis se relève (aucune allocation)
		var k := 0.5 + 0.5 * sin(_t * 5.0)
		_main.position = _main.base + Vector2(10.0, 12.0) * k
		_main.scale = Vector2.ONE * (1.0 - 0.06 * (1.0 - k))


## Centre de la cible à l'écran et rayon éclairé : le bouton tactile, sinon la touche dessinée.
func _centre(c: String) -> Vector2:
	var vue := get_viewport().get_visible_rect().size
	var tc: Node = ex.main.get_node_or_null("TouchControls") if tactile else null
	if tc and tc.boutons.has(c):
		var b: TouchScreenButton = tc.boutons[c]
		var r: float = TouchControls.BOUTONS[c][0]
		return b.position + Vector2(r, r)
	return Vector2(vue.x * 0.5, vue.y * 0.70)


func _montrer(c: String) -> void:
	cible = c
	var on := c != Guide.AUCUNE
	_main.visible = on
	_voile.visible = on
	_consigne.visible = on
	_touche.visible = on and not tactile
	if not on:
		return
	var p := _centre(c)
	_voile.centre = p
	_voile.rayon = TROU
	_voile.queue_redraw()
	_touche.text = "→" if c == Guide.MARCHER else "E"
	_touche.position = p - _touche.size / 2.0
	_main.base = p + Vector2(18, 22)
	_main.position = _main.base
	_consigne.text = Guide.consigne(c, tactile)
	_consigne.reset_size()
	var vue := get_viewport().get_visible_rect().size
	var w := _consigne.get_minimum_size().x
	var x := clampf(p.x - w / 2.0, 16.0, vue.x - w - 16.0)
	_consigne.position = Vector2(x, p.y - TROU - 64.0)


## Voile sombre avec un trou rond autour de la cible (un anneau très large, sans shader).
class _Voile extends Node2D:
	var centre := Vector2.ZERO
	var rayon := 90.0

	func _draw() -> void:
		var d := get_viewport_rect().size.length() * 2.0
		draw_arc(centre, rayon + d / 2.0, 0.0, TAU, 96, Color(0.01, 0.0, 0.05, 0.5), d, true)
		draw_arc(centre, rayon, 0.0, TAU, 64, Color(1.0, 0.83, 0.35, 0.9), 5.0, true)


## Main fantôme vectorielle : l'index pointe vers le haut à gauche, sur la cible (bout en 0, 0).
class _Main extends Node2D:
	var base := Vector2.ZERO

	func _ready() -> void:
		rotation = -0.45

	func _draw() -> void:
		var peau := Color(1, 1, 1, 0.96)
		var contour := Color(0.05, 0.03, 0.12, 0.95)
		var doigt := Rect2(Vector2(-11, 0), Vector2(22, 62))
		var paume := Rect2(Vector2(-14, 44), Vector2(58, 60))
		for passe in 2:
			var c := contour if passe == 0 else peau
			var g := 4.0 if passe == 0 else 0.0
			draw_rect(doigt.grow(g), c)
			draw_circle(Vector2(0, 0), 11.0 + g, c)
			draw_rect(paume.grow(g), c)
			draw_circle(paume.position + Vector2(29, 60), 29.0 + g, c)
			for i in 3:
				draw_circle(Vector2(20 + 12 * i, 44), 9.0 + g, c)
