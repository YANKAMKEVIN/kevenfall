extends Control
class_name Stele
## La stèle runique de l'écran titre : une pierre levée, au sommet arrondi, plantée au milieu
## du paysage peint. Le nom du jeu y est gravé, les boutons y sont des pierres serties.
## Comme sur les pierres runiques anciennes, une bande de runes court le long du bord, et un
## éclair est gravé au sommet.
## Mouvement signature, au repos : les runes gravées s'allument et s'éteignent lentement,
## comme sous un orage lointain (une seule boucle d'interpolation sur l'opacité d'un calque :
## rien n'est redessiné ni alloué à chaque image). Mouvement réduit : runes allumées, immobiles.
## Avec `mur = true`, la pierre devient un mur de dalles (liste des chapitres).
## Le dessin n'est refait que si la taille change.

const BANDE := Vector2(14.0, 38.0)   # bande de runes : de 14 à 38 pixels du bord
const PAS_RUNE := 27.0               # une rune tous les 27 pixels le long de la bande
const GRAINE := 1407                 # dessin fixe : même pierre à chaque lancement
## Quelques runes du futhark, en traits : x le long de la bande, y en travers (-1 en haut, 1 en bas).
const FUTHARK := [
	[[0, -1, 0, 1], [0, -0.2, 0.6, -0.8], [0, 0.25, 0.6, -0.35]],            # fehu
	[[0, -1, 0, 1], [0, -1, 0.6, -0.5], [0.6, -0.5, 0.6, 1]],                # uruz
	[[0, -1, 0, 1], [0, -0.5, 0.5, 0], [0.5, 0, 0, 0.5]],                   # thurisaz
	[[0, -1, 0, 1], [0, -1, 0.5, -0.5], [0.5, -0.5, 0, 0], [0, 0, 0.5, 1]],  # raido
	[[0, -1, 0, 1], [0, -0.2, -0.6, -0.9], [0, -0.2, 0.6, -0.9]],          # algiz
	[[0, -1, 0, 1], [0, -1, -0.6, -0.4], [0, -1, 0.6, -0.4]],              # tiwaz
	[[0, -1, 0, 1], [-0.5, -0.3, 0.5, 0.3]],                                # naudiz
	[[-0.4, -1, 0.4, -0.3], [0.4, -0.3, -0.4, 0.3], [-0.4, 0.3, 0.4, 1]],    # sowilo
	[[0, -1, 0, 1]],                                                         # isa
	[[0, -1, 0, 1], [0, -1, 0.5, -0.5], [0.5, -0.5, 0, 0], [0, 0, 0.5, 0.5], [0.5, 0.5, 0, 1]],  # berkanan
]

var mur := false:
	set(v):
		mur = v
		queue_redraw()
		if _runes:
			_gravure.queue_redraw(); _runes.queue_redraw()
## Hauteur du sommet arrondi (pixels), pour la stèle.
var couronne := 150.0
## Hauteur (dans la stèle) de l'éclair gravé entre le nom et les boutons, et de sa frise.
var embleme := 356.0
var _gravure: _Runes   # runes creusées (fixes)
var _runes: _Runes     # les mêmes, allumées d'éclair (calque animé)
var _respire: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_gravure = _calque(false)
	_runes = _calque(true)
	respirer()


func _calque(allume: bool) -> _Runes:
	var r := _Runes.new()
	r.pierre = self
	r.allume = allume
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(r)
	resized.connect(r.queue_redraw)
	return r


## Les runes respirent (boucle douce) ; en mouvement réduit, elles restent allumées.
func respirer() -> void:
	if _respire:
		_respire.kill()
	if Game.mouvement_reduit:
		_runes.modulate.a = 0.75
		return
	_runes.modulate.a = 0.25
	_respire = create_tween().set_loops()
	_respire.tween_property(_runes, "modulate:a", 0.95, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_respire.tween_property(_runes, "modulate:a", 0.25, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Un éclair dans le ciel ravive les runes un instant (appelé par l'écran titre).
func eclair(force: float) -> void:
	_runes.self_modulate = Color(1, 1, 1).lerp(Color(1.4, 1.4, 1.2), clampf(force, 0.0, 1.0))


## Contour de la pierre à `d` pixels vers l'intérieur. Lisse (bande, rainures) ou irrégulier
## (`brut` : le bord taillé de la pierre elle-même).
func contour(d: float, brut := false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = GRAINE
	var w := size.x * 0.5 - d
	var bas := size.y + 40.0
	if mur:
		var p := 22.0 - d * 0.4
		for q in [Vector2(d, bas), Vector2(d, d + p), Vector2(d + p, d), Vector2(size.x - d - p, d),
				Vector2(size.x - d, d + p), Vector2(size.x - d, bas)]:
			pts.append(q)
	else:
		var cy := couronne
		var ry := couronne - d
		pts.append(Vector2(size.x * 0.5 - w, bas))
		pts.append(Vector2(size.x * 0.5 - w, cy))
		var n := 28
		for i in range(1, n):
			var a := PI + PI * float(i) / n
			pts.append(Vector2(size.x * 0.5 + cos(a) * w, cy + sin(a) * ry))
		pts.append(Vector2(size.x * 0.5 + w, cy))
		pts.append(Vector2(size.x * 0.5 + w, bas))
	if brut:
		var fin := PackedVector2Array()
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var m := maxi(1, int(a.distance_to(b) / 18.0))
			var nrm := (b - a).orthogonal().normalized()
			for j in m:
				fin.append(a.lerp(b, float(j) / m) + nrm * rng.randf_range(-3.0, 3.0))
		fin.append(pts[pts.size() - 1])
		return fin
	return pts


func _draw() -> void:
	if size.x < 10.0:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = GRAINE
	var bord := contour(0.0, true)
	# ombre portée, la pierre, le grain
	var ombre := PackedVector2Array()
	for p in bord: ombre.append(p + Vector2(10, 12))
	draw_colored_polygon(ombre, Color(0.02, 0.03, 0.07, 0.55))
	var uv := PackedVector2Array()
	for p in bord: uv.append(p / float(Pierre.TAILLE))
	# le mur des chapitres est un peu plus sombre : ses dalles grises s'en détachent
	draw_colored_polygon(bord, Color(0.8, 0.82, 0.86) if mur else Color.WHITE, uv, Pierre.grain("stele"))
	# la lumière de l'orage tombe d'en haut : le pied de la pierre est dans l'ombre
	var ombre_pied := PackedColorArray()
	for p in bord: ombre_pied.append(Color(Pierre.NUIT, clampf((p.y / size.y - 0.35) * 0.45, 0.0, 0.3)))
	draw_polygon(bord, ombre_pied)
	# biseau : arête claire en haut et à gauche, sombre en bas et à droite
	for i in bord.size() - 1:
		var a: Vector2 = bord[i]
		var b: Vector2 = bord[i + 1]
		var nrm := (b - a).orthogonal().normalized()   # vers l'extérieur
		var eclaire := nrm.dot(Vector2(-0.55, -0.83)) > 0.0
		var dedans := -nrm * 3.0
		draw_line(a + dedans, b + dedans, Color(Pierre.CRAIE, 0.45) if eclaire else Color(Pierre.NUIT, 0.55), 4.0, true)
	draw_polyline(bord, Color(Pierre.NUIT, 0.9), 2.0, true)
	# bande de runes : deux rainures creusées
	for d in [BANDE.x, BANDE.y]:
		var r := contour(d)
		draw_polyline(r, Color(Pierre.NUIT, 0.75), 3.0, true)
		var clair := PackedVector2Array()
		for p in r: clair.append(p + Vector2(0, 1.5))
		draw_polyline(clair, Color(Pierre.CRAIE, 0.3), 1.0, true)
	if not mur:
		_frise()
	_ombre_des_bords()
	_fissures(rng)
	_mousse(rng)


## Frise de l'éclair : deux rainures horizontales qui vont de la bande au médaillon de l'éclair.
func _frise() -> void:
	var c := Vector2(size.x * 0.5, embleme)
	for dy in [-17.0, 17.0]:
		for cote in [-1.0, 1.0]:
			var a := c + Vector2(cote * 60.0, dy)
			var b := Vector2(size.x * 0.5 + cote * (size.x * 0.5 - BANDE.y), c.y + dy)
			draw_line(a, b, Color(Pierre.NUIT, 0.75), 3.0, true)
			draw_line(a + Vector2(0, 1.5), b + Vector2(0, 1.5), Color(Pierre.CRAIE, 0.3), 1.0, true)
	draw_arc(c, 60.0, 0.0, TAU, 48, Color(Pierre.NUIT, 0.75), 3.0, true)
	draw_arc(c + Vector2(0, 1.5), 60.0, 0.0, TAU, 48, Color(Pierre.CRAIE, 0.3), 1.0, true)


## La pierre s'assombrit vers ses bords (patine) : quelques contours de plus en plus sombres.
func _ombre_des_bords() -> void:
	for i in 5:
		var d := 2.0 + i * 3.0
		draw_polyline(contour(d), Color(Pierre.NUIT, 0.13 - i * 0.02), 4.0, true)


## Deux fissures fines, contre la bande de runes.
func _fissures(rng: RandomNumberGenerator) -> void:
	for k in 2:
		var p := Vector2(BANDE.y + 6.0 if k == 0 else size.x - BANDE.y - 30.0, size.y * (0.52 + 0.16 * k))
		var pts := PackedVector2Array([p])
		for i in 7:
			p += Vector2(rng.randf_range(-9, 9), rng.randf_range(6, 16))
			pts.append(p)
		draw_polyline(pts, Color(Pierre.NUIT, 0.45), 1.5, true)


## Mousse légère : au pied de la pierre et sur l'épaule gauche, jamais sur les lettres.
func _mousse(rng: RandomNumberGenerator) -> void:
	var touffes := [Vector2(BANDE.x, size.y - 30), Vector2(size.x - BANDE.x - 10, size.y - 60),
		Vector2(BANDE.x + 4, size.y * 0.55)]
	if not mur:
		touffes.append(Vector2(size.x * 0.5 - size.x * 0.34, couronne * 0.62))
	for c: Vector2 in touffes:
		for i in 40:
			var a := rng.randf() * TAU
			var r := 18.0 * sqrt(rng.randf())
			var p: Vector2 = c + Vector2(cos(a) * r * 1.3, sin(a) * r)
			var col := Pierre.MOUSSE.darkened(0.35).lerp(Color("9fb36a"), (1.0 - r / 18.0) * rng.randf_range(0.3, 1.0))
			col.a = rng.randf_range(0.5, 0.85)
			draw_circle(p, rng.randf_range(2.0, 4.5) * (1.2 - r / 30.0), col)


## Calque des runes allumées : les runes de la bande et l'éclair du sommet, en creux d'éclair.
## Son opacité seule est animée (Stele.respirer) ; il n'est redessiné qu'au changement de taille.
class _Runes extends Control:
	var pierre: Stele
	var allume := false   # faux : le creux sombre ; vrai : l'éclair dans le creux

	func _draw() -> void:
		if pierre == null or size.x < 10.0:
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = Stele.GRAINE + 1
		var milieu := pierre.contour((Stele.BANDE.x + Stele.BANDE.y) * 0.5)
		var reste := 0.0
		for i in milieu.size() - 1:
			var a: Vector2 = milieu[i]
			var b: Vector2 = milieu[i + 1]
			var long := a.distance_to(b)
			var t := (b - a) / maxf(long, 0.001)
			var s := reste
			while s < long:
				var p := a + t * s
				if p.y < pierre.size.y - 8.0:
					_rune(p, t, rng)
				s += Stele.PAS_RUNE
			reste = s - long
		if not pierre.mur:
			var c := Vector2(pierre.size.x * 0.5, pierre.embleme)
			_foudre(c, 46.0)
			# frise : deux runes de part et d'autre de l'éclair
			for cote in [-1.0, 1.0]:
				for k in 3:
					_rune(c + Vector2(cote * (80.0 + k * 30.0), 0), Vector2.RIGHT, rng)

	## Une rune du futhark, debout en travers de la bande (son haut vers l'extérieur).
	func _rune(p: Vector2, t: Vector2, rng: RandomNumberGenerator) -> void:
		var haut := -t.orthogonal()
		var h := 7.5
		var glyphe: Array = Stele.FUTHARK[rng.randi_range(0, Stele.FUTHARK.size() - 1)]
		for tr: Array in glyphe:
			_trait(p + t * tr[0] * h - haut * tr[1] * h, p + t * tr[2] * h - haut * tr[3] * h)

	func _trait(a: Vector2, b: Vector2) -> void:
		if allume:
			draw_line(a, b, Pierre.ECLAIR, 1.8, true)
		else:
			draw_line(a + Vector2(0, 1.2), b + Vector2(0, 1.2), Color(Pierre.CRAIE, 0.35), 2.0, true)
			draw_line(a, b, Color(Pierre.NUIT, 0.9), 3.5, true)

	## L'éclair de l'Oiseau d'Orage, gravé au sommet de la stèle.
	func _foudre(c: Vector2, k: float) -> void:
		var pts := PackedVector2Array([c + Vector2(0.25, -1.0) * k, c + Vector2(-0.45, 0.12) * k, c + Vector2(0.0, 0.12) * k,
			c + Vector2(-0.25, 1.0) * k, c + Vector2(0.45, -0.12) * k, c + Vector2(0.0, -0.12) * k])
		if allume:
			draw_colored_polygon(pts, Color(Pierre.ECLAIR, 0.9))
		else:
			var tour := pts.duplicate()
			tour.append(pts[0])
			draw_colored_polygon(pts, Color(Pierre.NUIT, 0.85))
			draw_polyline(tour, Color(Pierre.NUIT, 0.9), 5.0, true)
