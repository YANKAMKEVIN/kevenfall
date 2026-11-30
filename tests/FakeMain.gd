extends Main
## Faux enchaîneur d'écrans pour les tests de scènes : il n'ouvre aucun écran lui-même,
## il note seulement les demandes de changement d'écran (goto) et ignore les éclairs.

var calls: Array = []   # [[écran, args], ...]


func _ready() -> void:
	pass


func goto(screen: String, args := {}) -> void:
	calls.append([screen, args])


func flash(_col: Color, _dur := 0.35) -> void:
	pass


func last() -> Array:
	return calls[-1] if not calls.is_empty() else ["", {}]
