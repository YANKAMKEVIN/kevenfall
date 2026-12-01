class_name Vision
extends RefCounted
## Outils de vérification des couleurs (repris de kevnoir, tests/support/vision.ts) :
## contraste WCAG, composition de l'alpha, simulation de daltonisme, écart ΔE (CIE76).

const PROTANOPIE := "protanopie"
const DEUTERANOPIE := "deutéranopie"
const TRITANOPIE := "tritanopie"
const DEFICIENCES: Array[String] = [PROTANOPIE, DEUTERANOPIE, TRITANOPIE]

## Matrices de Machado, Oliveira et Fernandes (2009), sévérité totale, en RVB linéaire.
const CVD := {
	PROTANOPIE: [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
	DEUTERANOPIE: [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.01182, 0.04294, 0.968881]],
	TRITANOPIE: [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.3039]],
}


static func lineaire(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


static func srgb(v: float) -> float:
	var c := clampf(v, 0.0, 1.0)
	return c * 12.92 if c <= 0.0031308 else 1.055 * pow(c, 1.0 / 2.4) - 0.055


static func luminance(c: Color) -> float:
	return 0.2126 * lineaire(c.r) + 0.7152 * lineaire(c.g) + 0.0722 * lineaire(c.b)


## Couleur `dessus` (avec son alpha) posée sur `dessous` (opaque).
static func compose(dessus: Color, dessous: Color) -> Color:
	var a := dessus.a
	return Color(dessus.r * a + dessous.r * (1.0 - a), dessus.g * a + dessous.g * (1.0 - a), dessus.b * a + dessous.b * (1.0 - a), 1.0)


## Rapport de contraste WCAG entre deux couleurs opaques (de 1 à 21).
static func contraste(a: Color, b: Color) -> float:
	var la := luminance(a)
	var lb := luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## La couleur telle que la perçoit une personne daltonienne.
static func simule(c: Color, d: String) -> Color:
	var m: Array = CVD[d]
	var lin := [lineaire(c.r), lineaire(c.g), lineaire(c.b)]
	var out := []
	for row: Array in m:
		out.append(srgb(row[0] * lin[0] + row[1] * lin[1] + row[2] * lin[2]))
	return Color(out[0], out[1], out[2])


static func lab(c: Color) -> Vector3:
	var r := lineaire(c.r)
	var g := lineaire(c.g)
	var b := lineaire(c.b)
	var xyz := [(0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047, 0.2126 * r + 0.7152 * g + 0.0722 * b, (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883]
	var f := []
	for t: float in xyz:
		f.append(pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0)
	return Vector3(116.0 * f[1] - 16.0, 500.0 * (f[0] - f[1]), 200.0 * (f[1] - f[2]))


## Écart de couleur perçu (ΔE CIE76) : en dessous de 10, deux couleurs se confondent facilement.
static func delta_e(a: Color, b: Color) -> float:
	return lab(a).distance_to(lab(b))
