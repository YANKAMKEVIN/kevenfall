class_name Praise
extends RefCounted
## Fin de combat, sans scène : titres de victoire qui varient, phrase qui nomme la performance,
## raison d'une défaite, ordre d'arrivée des lignes (la prochaine récompense en dernier).
## Testé par tests/unit/test_praise.gd ; affiché par scripts/battle/EcranFin.gd.

## Titres de victoire, par palier de performance (sept en tout).
const TITRES_PARFAITS: Array[String] = ["SANS FAILLIR", "MAGISTRAL", "TRIOMPHE"]
const TITRES_SOLIDES: Array[String] = ["VICTOIRE", "L'ORAGE GRONDE"]
const TITRES_JUSTES: Array[String] = ["LE RÊVE TIENT BON", "DE JUSTESSE"]
const TITRE_DEFAITE := "Le rêve vacille..."
## Symboles qui ouvrent une ligne de récompense (pouvoir, Kevrê, attaque combinée…).
const SYMBOLES := "⚡◆★≋✦"
## Pas entre deux éléments de l'écran de fin (secondes).
const PAS := 0.3


static func tous_les_titres() -> Array[String]:
	var t: Array[String] = []
	t.append_array(TITRES_PARFAITS); t.append_array(TITRES_SOLIDES); t.append_array(TITRES_JUSTES)
	return t


## Part des PV de l'équipe qui reste (0 à 1).
static func part_pv(s: Dictionary) -> float:
	return clampf(float(s.get("pv", 0)) / maxf(1.0, float(s.get("pv_max", 1))), 0.0, 1.0)


## Titre de victoire : le palier dépend de la performance, la graine fait varier le mot.
static func titre(s: Dictionary) -> String:
	var ko := int(s.get("ko", 0))
	var p := part_pv(s)
	var liste := TITRES_SOLIDES
	if ko == 0 and p >= 0.75:
		liste = TITRES_PARFAITS
	elif ko > 0 or p < 0.35:
		liste = TITRES_JUSTES
	return liste[absi(int(s.get("graine", 0))) % liste.size()]


static func duree(secondes: float) -> String:
	var n := int(round(secondes))
	if n < 60:
		return "%d s" % n
	return "%d min %02d s" % [n / 60, n % 60]


## Une phrase qui nomme ce que l'équipe vient de faire.
static func phrase(s: Dictionary) -> String:
	var ko := int(s.get("ko", 0))
	var p := part_pv(s)
	var d := duree(float(s.get("duree", 0.0)))
	var out := ""
	if ko == 0 and p >= 0.999:
		out = "Sans une égratignure, en %s." % d
	elif ko == 0:
		out = "Toute l'équipe debout, en %s, avec %d %% des PV." % [d, int(round(p * 100.0))]
	else:
		out = "%d héros à terre, mais la victoire en %s." % [ko, d] if ko > 1 else "Un héros à terre, mais la victoire en %s." % d
	var c := int(s.get("combos", 0))
	if c == 1:
		out += "  Une attaque combinée."
	elif c > 1:
		out += "  %d attaques combinées." % c
	return out


## Pourquoi le combat est perdu : qui reste debout, et à quel point.
static func pourquoi(ennemi: String, part_pv_ennemi: float) -> String:
	if ennemi == "":
		return "Toute l'équipe est à terre."
	return "Toute l'équipe est à terre : %s tient encore, à %d %% de ses PV." % [ennemi, int(round(clampf(part_pv_ennemi, 0.0, 1.0) * 100.0))]


## Ce qui attend le joueur après la victoire : toujours affiché en dernier.
static func suite(rencontre: String) -> String:
	var next: Dictionary = Story.AFTER_BATTLE.get(rencontre, Story.AFTER_BATTLE["pont"])
	if next.level == "ending":
		return "Prochain : la fin de l'acte I"
	var i := Story.chapter_index(next.level)
	if i < 0:
		return ""
	var titre_ch: String = Story.CHAPTERS[i].title
	if next.resume:
		return "Suite du chapitre %d · %s" % [i + 1, titre_ch]
	return "Prochain chapitre : %d · %s" % [i + 1, titre_ch]


## Lignes de victoire [texte, couleur] : le récit d'abord, les récompenses (ligne ouverte par
## un symbole) ensuite, dans leur ordre d'origine.
static func ordre(lignes: Array) -> Array:
	var recit := []
	var gains := []
	for l: Array in lignes:
		var txt: String = l[0]
		if txt.length() > 0 and SYMBOLES.contains(txt.substr(0, 1)):
			gains.append(l)
		else:
			recit.append(l)
	return recit + gains


## Délai d'apparition du i-ième élément (nul en mouvement réduit).
static func delai(i: int, reduit: bool) -> float:
	return 0.0 if reduit else i * PAS
