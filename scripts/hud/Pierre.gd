class_name Pierre
extends RefCounted
## Matière de l'interface : la pierre runique (« saga gravée dans la pierre »).
## Toutes les boîtes de l'interface (boutons, dialogue, panneaux de combat, pause, consignes)
## sont des dalles taillées : coins abattus au ciseau, biseau clair en haut et sombre en bas,
## grain de la pierre, un peu de mousse au pied des pierres levées. Une pierre « choisie »
## porte une rainure d'éclair gravée le long de son bord.
## Les textures sont calculées une seule fois (bruit déterministe, aucun hasard non semé) puis
## gardées en cache : rien n'est recalculé ni alloué pendant la partie.

## Palette de l'identité.
const NUIT := Color("1c2a44")     # ardoise de nuit : dalles sombres, lettres gravées
const ECLAIR := Color("f2d43d")   # l'éclair de l'Oiseau d'Orage : runes allumées, action
const GRIS := Color("8c96a3")     # pierre levée
const CRAIE := Color("e9e4d6")       # lettres claires, biseau éclairé
const MOUSSE := Color("6f8a4e")   # mousse légère au pied des pierres

const TAILLE := 96      # côté de la texture d'une dalle (pixels)
const BORD := 16        # marge du découpage en neuf : biseau, coins abattus, rainure
const PAN := 10.0       # coin abattu (pixels)
const RAINURE := 7.5    # distance de la rainure d'éclair au bord

## Couleur de fond de chaque sorte de dalle (avant grain).
const FONDS := {
	"nuit": Color("1c2a44"),
	"gris": Color("a3abb5"),   # GRIS éclairci vers CRAIE : lettres NUIT à 4,5:1 sur tout le grain
	"stele": Color("939da9"),  # la grande stèle de l'écran titre (GRIS à peine éclairci : sous-titre à 4,5:1)
	"ardoise": Color("2b3d5e"), # case taillée dans une dalle de nuit (commandes de combat)
}

static var _textures := {}
static var _grains := {}


## Fond d'une sorte (« nuit », « gris », avec ou sans « _choisi »).
static func fond(sorte: String) -> Color:
	return FONDS[sorte.trim_suffix("_choisi")]


## Dalle taillée en texture (cache). `sorte` : « nuit », « gris », « nuit_choisi », « gris_choisi ».
static func texture(sorte: String) -> ImageTexture:
	if not _textures.has(sorte):
		_textures[sorte] = ImageTexture.create_from_image(image(sorte))
	return _textures[sorte]


## Boîte de style d'une dalle, découpée en neuf (le grain se répète au centre, sans étirement).
## `opacite` < 1 : la dalle laisse deviner le décor (aides discrètes posées sur la partie).
static func boite(sorte: String, marge_h := 18.0, marge_v := 6.0, opacite := 1.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.modulate_color = Color(1, 1, 1, opacite)
	sb.texture = texture(sorte)
	sb.set_texture_margin_all(BORD)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.content_margin_left = marge_h; sb.content_margin_right = marge_h
	sb.content_margin_top = marge_v; sb.content_margin_bottom = marge_v
	return sb


## Grain seul, sans bord, qui se raccorde sur lui-même (pour les grandes pierres dessinées : la stèle).
static func grain(sorte: String) -> ImageTexture:
	if not _grains.has(sorte):
		var img := Image.create(TAILLE, TAILLE, false, Image.FORMAT_RGBA8)
		for y in TAILLE:
			for x in TAILLE:
				img.set_pixel(x, y, _grain(FONDS[sorte], x, y))
		_grains[sorte] = ImageTexture.create_from_image(img)
	return _grains[sorte]


## Image d'une dalle (publique pour les tests : contraste mesuré sur le vrai grain).
static func image(sorte: String) -> Image:
	var choisi := sorte.ends_with("_choisi")
	var base := fond(sorte)
	var mousse := sorte.begins_with("gris")
	var n := TAILLE
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var px := float(x) + 0.5
			var py := float(y) + 0.5
			var e := _distance_au_bord(px, py)
			if e <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var c := _grain(base, x, y)
			if mousse and n - py < 9.0 and _bruit(x >> 1, y >> 1, 7) > 0.55:
				c = c.lerp(MOUSSE, 0.55 + 0.3 * _bruit(x, y, 9))
			if e < 3.0:
				c = c.lightened(0.22) if _cote_eclaire(px, py) else c.darkened(0.42)
			if e < 1.2:
				c = c.darkened(0.55)
			if choisi:
				var g := absf(e - RAINURE)
				if g < 1.3:
					c = ECLAIR
				elif e > RAINURE and g < 2.4:
					c = c.darkened(0.45)   # ombre de la rainure : elle est creusée
			c.a = clampf(e, 0.0, 1.0)   # bord lissé sur un pixel
			img.set_pixel(x, y, c)
	return img


## Pixel le plus clair et le plus sombre du grain, là où l'on écrit (hors biseau et rainure).
static func extremes(sorte: String) -> Array[Color]:
	var img := image(sorte)
	var clair := Color.BLACK
	var sombre := Color.WHITE
	for y in range(BORD, TAILLE - BORD):
		for x in range(BORD, TAILLE - BORD):
			var c := img.get_pixel(x, y)
			if c.get_luminance() > clair.get_luminance(): clair = c
			if c.get_luminance() < sombre.get_luminance(): sombre = c
	return [clair, sombre]


## Distance d'un point au bord de la dalle, coins abattus compris (négative dehors).
static func _distance_au_bord(px: float, py: float) -> float:
	var n := float(TAILLE)
	var d := minf(minf(px, py), minf(n - px, n - py))
	var r := sqrt(0.5)
	d = minf(d, (px + py - PAN) * r)
	d = minf(d, ((n - px) + py - PAN) * r)
	d = minf(d, (px + (n - py) - PAN) * r)
	d = minf(d, ((n - px) + (n - py) - PAN) * r)
	return d


## Le biseau est éclairé en haut et à gauche (la lumière vient de l'éclair, en haut).
static func _cote_eclaire(px: float, py: float) -> bool:
	var n := float(TAILLE)
	return minf(px, py) <= minf(n - px, n - py)


## Grain de la pierre : bruit doux par cases de 6 pixels, raccordé sur la taille de la texture,
## plus un grain fin ; quelques strates horizontales.
static func _grain(base: Color, x: int, y: int) -> Color:
	var k := 6
	var m := TAILLE / k
	var gx := x / k
	var gy := y / k
	var fx := float(x % k) / k
	var fy := float(y % k) / k
	var a := _bruit(gx % m, gy % m, 1)
	var b := _bruit((gx + 1) % m, gy % m, 1)
	var c := _bruit(gx % m, (gy + 1) % m, 1)
	var d := _bruit((gx + 1) % m, (gy + 1) % m, 1)
	var doux := lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)
	var fin := _bruit(x, y, 3)
	var strate := 0.5 + 0.5 * sin(float(y) * 0.39 + 2.0 * sin(float(x) * 0.065))
	# plutôt vers le clair : le creux des lettres (NUIT) garde son contraste sur tout le grain
	var v := (doux - 0.35) * 0.2 + (fin - 0.5) * 0.06 + (strate - 0.5) * 0.04
	if base.get_luminance() < 0.3:
		v *= 0.45   # l'ardoise de nuit est plus lisse que la pierre grise
	return base.lightened(v) if v > 0.0 else base.darkened(-v * 0.4)


## Bruit déterministe dans [0, 1] (hachage entier).
static func _bruit(x: int, y: int, graine: int) -> float:
	var h := x * 374761393 + y * 668265263 + graine * 1442695041
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xffff) / 65535.0
