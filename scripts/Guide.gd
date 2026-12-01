class_name Guide
extends RefCounted
## Premier geste guidé (chapitre 1), sans scène : ce que la main fantôme désigne selon l'état
## de la partie. Testé par tests/unit/test_guide.gd ; affiché par scripts/hud/GuideHand.gd.
##
## Une règle à la fois, apprise en jouant : d'abord marcher vers Mamé Sauge (flèche →),
## puis lui parler (bouton d'action) quand elle est à portée. Le guidage s'arrête dès que la
## conversation commence et ne revient jamais (Game.guide_done, sauvegardé).

const MARCHER := "move_right"
const PARLER := "interact"
const AUCUNE := ""

## Chapitre où le guidage a lieu.
const CHAPITRE := "Village"
## Distance à parcourir (pixels du monde) pour que le premier geste « marcher » compte.
const PAS_MARCHE := 120.0


## Ce que la main désigne. `etat` : fait (guidage déjà fait), chapitre, occupe (cinématique,
## dialogue, choix), pause, marche (distance parcourue depuis le départ), a_portee (Mamé Sauge
## assez proche pour lui parler), parle (conversation commencée).
static func cible(etat: Dictionary) -> String:
	if termine(etat):
		return AUCUNE
	if etat.get("occupe", false) or etat.get("pause", false):
		return AUCUNE
	if float(etat.get("marche", 0.0)) < PAS_MARCHE:
		return MARCHER
	if etat.get("a_portee", false):
		return PARLER
	return AUCUNE


## Le guidage est fini (ou n'a pas lieu ici) : la main disparaît pour de bon.
static func termine(etat: Dictionary) -> bool:
	return etat.get("fait", false) or etat.get("chapitre", "") != CHAPITRE or etat.get("parle", false)


## Texte court affiché sous la main : une règle, en jouant.
static func consigne(c: String, tactile: bool) -> String:
	match c:
		MARCHER:
			return "Marche vers Mamé Sauge" if tactile else "→  Marche vers Mamé Sauge"
		PARLER:
			return "Parle-lui" if tactile else "E  Parle-lui"
	return ""
