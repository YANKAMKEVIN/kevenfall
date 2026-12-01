extends CanvasLayer
class_name EcranFin
## Écran de fin de combat (victoire ou défaite) : voile sombre, titre qui rebondit, puis les
## lignes arrivent en file toutes les 0,3 s (Praise.delai, tout d'un coup en mouvement réduit),
## la prochaine étape en dernier, et un gros bouton d'action (un toucher, ou Entrée au clavier).
## Le texte vient de Praise (règles pures, testées) ; ce nœud ne fait que l'afficher.

## Bas de la zone de texte et centre du bouton (fractions de la hauteur de la vue) : le bouton
## tombe dans la zone du pouce, entre 72 et 79 % de la hauteur.
const CENTRE_BOUTON := 0.735
const BOUTON := Vector2(500, 104)

var bouton: BoutonAction
var titre: Label
var lignes: Array[Label] = []
var pret := false          # le bouton est là : un appui le valide
var _touche := false
var _box: VBoxContainer


## titre_txt : grand titre ; lignes_txt : [[texte, couleur, taille], ...] ; action : texte du bouton.
func construire(titre_txt: String, couleur: Color, taille_titre: int, lignes_txt: Array, action: String) -> void:
	layer = 40
	var dim := ColorRect.new(); dim.color = Color(0.02, 0.02, 0.06, 0.0); dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	create_tween().tween_property(dim, "color:a", 0.78, 0.5)
	_box = VBoxContainer.new()
	_box.anchor_left = 0.0; _box.anchor_right = 1.0; _box.anchor_top = 0.0; _box.anchor_bottom = CENTRE_BOUTON
	_box.offset_left = 60; _box.offset_right = -60; _box.offset_top = 30; _box.offset_bottom = -BOUTON.y / 2.0 - 18.0
	_box.alignment = BoxContainer.ALIGNMENT_END
	_box.add_theme_constant_override("separation", 8)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	titre = Game.label(titre_txt, taille_titre, couleur, Game.font_title, 16)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_color_override("font_shadow_color", Color(couleur.r, couleur.g, couleur.b, 0.45))
	titre.add_theme_constant_override("shadow_outline_size", 30)
	_box.add_child(titre)
	for l: Array in lignes_txt:
		var lb := Game.label(l[0], l[2], l[1], Game.font_bold, 8)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_box.add_child(lb); lignes.append(lb)
	bouton = BoutonAction.creer(action, true, BOUTON, 40)
	bouton.placer_au_pouce(CENTRE_BOUTON)
	bouton.touche.connect(_sur_touche)
	add_child(bouton)
	bouton.choisi = true
	_animer()


## Entrée en file : le titre rebondit, puis une ligne toutes les 0,3 s, le bouton en dernier.
func _animer() -> void:
	var reduit := Game.mouvement_reduit
	var items: Array[CanvasItem] = [titre]
	items.append_array(lignes)
	items.append(bouton)
	for i in items.size():
		var it := items[i]
		it.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(Praise.delai(i, reduit))
		tw.tween_property(it, "modulate:a", 1.0, 0.0 if reduit else 0.25)
	if not reduit:
		await get_tree().process_frame   # taille du titre connue après la mise en page
		titre.pivot_offset = titre.size / 2.0
		titre.scale = Vector2(1.3, 1.3)
		create_tween().tween_property(titre, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var reste := Praise.delai(items.size() - 1, reduit) + (0.0 if reduit else 0.25)
	if reste > 0.0:
		await get_tree().create_timer(reste).timeout
	pret = true


func _sur_touche() -> void:
	if pret:
		_touche = true


## Attend le bouton (un toucher) ou Entrée / E / A, une fois le bouton apparu.
func attendre() -> void:
	while true:
		await get_tree().process_frame
		if not pret:
			continue
		if _touche or Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("interact"):
			Game.sfx("confirm", -6.0)
			return
