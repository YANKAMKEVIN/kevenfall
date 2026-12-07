extends PanelContainer
class_name BoutonAction
## Bouton du jeu, au doigt, à la souris et (via l'écran qui le possède) au clavier.
## Chaque bouton est une pierre gravée (matière : Pierre) :
## - principal : dalle d'ardoise de nuit, lettres d'éclair ; la seule couleur d'action ;
## - discret : pierre grise, lettres d'ardoise gravées.
## La sélection au clavier est marquée par une forme : une rainure d'éclair creusée le long du
## bord et deux encoches en chevron de part et d'autre du mot, jamais par la couleur seule.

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
var _marques: _Encoches
var _boite: StyleBoxTexture
var _boite_choisie: StyleBoxTexture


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
	_boite = Pierre.boite(sorte(), 30, 4)
	_boite_choisie = Pierre.boite(sorte() + "_choisi", 30, 4)
	add_theme_stylebox_override("panel", _boite)
	_marques = _Encoches.new()
	_marques.couleur = Pierre.ECLAIR if principal else Pierre.NUIT
	_marques.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_marques)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	label = Game.label(texte, int(get_meta("police", 24)), couleur_texte(), Game.font_title)
	_graver(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	if sous_texte != "":
		_sous = Game.label(sous_texte, 20, Pierre.CRAIE if principal else Pierre.NUIT, Game.font_bold)
		_sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_sous.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(_sous)
	gui_input.connect(_on_input)
	_peindre()


## Sorte de pierre (Pierre.boite) : ardoise de nuit pour le principal, pierre grise sinon.
func sorte() -> String:
	return "nuit" if principal else "gris"


## Couleur du fond de la pierre (tests : contraste du texte).
func fond() -> Color:
	return Pierre.fond(sorte())


func couleur_texte() -> Color:
	return Pierre.ECLAIR if principal else Pierre.NUIT


## La sélection est-elle marquée (rainure et encoches) ?
func marque() -> bool:
	return _marques != null and _marques.visible


## Lettres gravées : une arête de lumière sous la lettre, comme un creux taillé au ciseau.
func _graver(l: Label) -> void:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55) if principal else Color(Pierre.CRAIE, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2 if principal else 1)


func _on_input(ev: InputEvent) -> void:
	if TouchControls.tape(ev):
		accept_event()
		_touche_vu = true
		touche.emit()


func _peindre() -> void:
	if _boite == null:
		return
	add_theme_stylebox_override("panel", _boite_choisie if choisi else _boite)
	_marques.visible = choisi
	label.text = texte


## Deux encoches en chevron, taillées de part et d'autre du mot (pointes vers le mot).
class _Encoches extends Control:
	var couleur := Pierre.NUIT

	func _draw() -> void:
		var h := size.y * 0.5
		var k := minf(14.0, size.y * 0.2)
		for cote in [-1.0, 1.0]:
			var x := 4.0 if cote < 0 else size.x - 4.0
			var pointe := Vector2(x - cote * k, h)
			var pts := PackedVector2Array([Vector2(x, h - k), pointe, Vector2(x, h + k)])
			draw_polyline(pts, Color(0, 0, 0, 0.35), 5.0, true)
			draw_polyline(pts, couleur, 3.0, true)
