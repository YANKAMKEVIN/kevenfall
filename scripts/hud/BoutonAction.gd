extends PanelContainer
class_name BoutonAction
## Bouton du jeu, au doigt, à la souris et (via l'écran qui le possède) au clavier.
## - principal : le gros bouton doré, la seule couleur d'action (texte encre sur or) ;
## - discret : fond de nuit, bord cyan pâle, texte blanc.
## La sélection au clavier est marquée par une forme (◆ de part et d'autre, bord épais),
## jamais par la couleur seule.

signal touche

var principal := false
var texte := ""
var sous_texte := ""
var choisi := false:
	set(v):
		choisi = v
		_peindre()
var label: Label
var _sous: Label
var _style: StyleBoxFlat


## Crée un bouton de taille minimale `taille` (pixels de la vue : 88 de haut = 44 dp au moins
## sur le plus petit téléphone couché, où la vue de 720 tient dans 360 dp).
static func creer(txt: String, est_principal: bool, taille: Vector2, police := 0, sous := "") -> BoutonAction:
	var b := BoutonAction.new()
	b.texte = txt
	b.principal = est_principal
	b.sous_texte = sous
	b.custom_minimum_size = taille
	b.set_meta("police", police if police > 0 else (40 if est_principal else 24))
	return b


## Centre le bouton en largeur, son centre à `fraction` de la hauteur : la zone du pouce
## (entre 72 et 79 % de la hauteur, comme le gros bouton de l'accueil).
func placer_au_pouce(fraction := 0.735) -> void:
	var t := custom_minimum_size
	anchor_left = 0.5; anchor_right = 0.5; anchor_top = fraction; anchor_bottom = fraction
	offset_left = -t.x / 2.0; offset_right = t.x / 2.0
	offset_top = -t.y / 2.0; offset_bottom = t.y / 2.0


## Le bouton a-t-il été touché depuis le dernier appel ? (pour les boucles d'attente des écrans)
var _touche_vu := false
func vient_d_etre_touche() -> bool:
	var v := _touche_vu
	_touche_vu = false
	return v


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_style = StyleBoxFlat.new()
	_style.set_corner_radius_all(18 if principal else 14)
	_style.content_margin_left = 18; _style.content_margin_right = 18
	_style.content_margin_top = 4; _style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", _style)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	label = Game.label(texte, int(get_meta("police", 24)), Game.INK if principal else Color.WHITE, Game.font_bold)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	if sous_texte != "":
		_sous = Game.label(sous_texte, 20, Game.INK if principal else Color(0.85, 0.9, 1.0), Game.font_body)
		_sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_sous.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(_sous)
	gui_input.connect(_on_input)
	_peindre()


func _on_input(ev: InputEvent) -> void:
	if TouchControls.tape(ev):
		accept_event()
		_touche_vu = true
		touche.emit()


func _peindre() -> void:
	if _style == null:
		return
	if principal:
		_style.bg_color = Game.GOLD
		_style.border_color = Color.WHITE if choisi else Game.GOLD.darkened(0.35)
		_style.shadow_color = Color(1.0, 0.83, 0.35, 0.45 if choisi else 0.25); _style.shadow_size = 18 if choisi else 8
	else:
		_style.bg_color = Color(0.04, 0.035, 0.1, 0.82)
		_style.border_color = Game.GOLD if choisi else Color(0.37, 0.9, 1.0, 0.45)
		_style.shadow_size = 0
	_style.set_border_width_all(4 if choisi else 2)
	label.text = ("◆  %s  ◆" % texte) if choisi else texte
	if not principal:
		label.add_theme_color_override("font_color", Game.GOLD if choisi else Color.WHITE)
