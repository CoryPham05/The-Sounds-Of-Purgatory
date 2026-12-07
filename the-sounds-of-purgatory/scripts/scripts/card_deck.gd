class_name CardDeck
extends RefCounted

## Builds each level-up hand procedurally from the player's level, the cards
## they own, their HP, and how well they kept the beat since the last level.
##
## Steps for every hand:
##   1. Filter: drop cards above the player's level, at max stacks, or with
##      unmet requirements.
##   2. Roll a rarity for each slot. Higher level and better timing make
##      Rare and Legendary more likely.
##   3. Pick a card of that rarity, weighted by synergy with owned cards,
##      the player's timing (safety vs risk cards) and staleness.
##   4. Safety net: if HP is low, make sure one defensive card is offered.

## Base odds for Common, Uncommon, Rare, Legendary.
const BASE_RARITY_WEIGHTS: Array[float] = [70.0, 22.0, 7.0, 1.0]
## Each player level adds this much "luck" towards Rare and Legendary cards.
const LUCK_PER_LEVEL := 0.04
## Each shared tag with an owned card multiplies the weight by this.
const SYNERGY_MULT := 1.4
## Synergy can't push a single card's weight above this multiple.
const SYNERGY_CAP := 3.0
## Cards offered last hand but not picked are this much less likely.
const STALE_MULT := 0.5
## Below this HP fraction, one defense card is guaranteed.
const LOW_HP_THRESHOLD := 0.4

var pool: Array[CardData] = []
var rng := RandomNumberGenerator.new()
var _last_offered: Array[CardData] = []

## seed_value = 0 picks a random seed. Print `rng.seed` to replay a run.
func _init(cards: Array[CardData], seed_value: int = 0) -> void:
	pool = cards
	if seed_value == 0:
		rng.randomize()
	else:
		rng.seed = seed_value

## Loads every CardData resource in a folder, so new cards only need a .tres file.
static func load_cards_from_folder(path: String) -> Array[CardData]:
	var cards: Array[CardData] = []
	# list_directory also works in exported builds, where files are remapped
	for file in ResourceLoader.list_directory(path):
		if not file.ends_with(".tres"):
			continue
		var res := load(path.path_join(file))
		if res is CardData:
			cards.append(res)
	return cards

func generate_hand(level: int, hp_ratio: float, size: int = 3) -> Array[CardData]:
	var accuracy: float = PlayerStats.get_accuracy()
	var eligible: Array[CardData] = []
	for card in pool:
		if _is_eligible(card, level):
			eligible.append(card)

	var rarity_weights := _rarity_weights(level, accuracy)
	var hand: Array[CardData] = []

	for i in size:
		var rarity := rng.rand_weighted(rarity_weights)
		var choices := _cards_not_in_hand(eligible, hand, rarity)
		# Nothing of that rarity left: fall back to any eligible card
		if choices.is_empty():
			choices = _cards_not_in_hand(eligible, hand, -1)
		if choices.is_empty():
			break
		hand.append(_weighted_pick(choices, accuracy))

	# struggling player always sees one defensive option
	if hp_ratio < LOW_HP_THRESHOLD and not hand.is_empty() \
			and not hand.any(func(c: CardData): return "defense" in c.tags):
		var defense: Array[CardData] = []
		for card in _cards_not_in_hand(eligible, hand, -1):
			if "defense" in card.tags:
				defense.append(card)
		if not defense.is_empty():
			hand[hand.size() - 1] = _weighted_pick(defense, accuracy)

	_last_offered.assign(hand)
	return hand

func _is_eligible(card: CardData, level: int) -> bool:
	if card == null or level < card.min_level:
		return false
	if card.max_stacks > 0 and PlayerStats.get_stacks(card) >= card.max_stacks:
		return false
	for required in card.requires:
		if PlayerStats.get_stacks(required) <= 0:
			return false
	return true

func _rarity_weights(level: int, accuracy: float) -> PackedFloat32Array:
	# luck runs from about -0.5 (low level, missing every beat)
	# upwards as the player levels and hits more Perfects
	var luck := (level - 1) * LUCK_PER_LEVEL + (accuracy - 0.5)
	var weights := PackedFloat32Array(BASE_RARITY_WEIGHTS)
	weights[CardData.Rarity.UNCOMMON] *= maxf(0.5, 1.0 + luck)
	weights[CardData.Rarity.RARE] *= maxf(0.2, 1.0 + luck * 2.0)
	weights[CardData.Rarity.LEGENDARY] *= maxf(0.1, 1.0 + luck * 3.0)
	return weights

## rarity = -1 means any rarity.
func _cards_not_in_hand(cards: Array[CardData], hand: Array[CardData], rarity: int) -> Array[CardData]:
	var result: Array[CardData] = []
	for card in cards:
		if card in hand:
			continue
		if rarity >= 0 and card.rarity != rarity:
			continue
		result.append(card)
	return result

func _weighted_pick(cards: Array[CardData], accuracy: float) -> CardData:
	var weights := PackedFloat32Array()
	for card in cards:
		weights.append(_card_weight(card, accuracy))
	var index := rng.rand_weighted(weights)
	if index < 0:
		index = rng.randi_range(0, cards.size() - 1)
	return cards[index]

func _card_weight(card: CardData, accuracy: float) -> float:
	var w := maxf(card.weight, 0.01)

	# favor cards that share tags with what the player already owns
	var synergy := 1.0
	for tag in card.tags:
		if tag == "safety" or tag == "risk":
			continue
		for owned: CardData in PlayerStats.owned_cards:
			if tag in owned.tags:
				synergy *= SYNERGY_MULT
	w *= minf(synergy, SYNERGY_CAP)

	# struggling players see safety cards,
	# skilled players see high-risk, high-reward cards
	if "safety" in card.tags:
		w *= lerpf(2.5, 0.5, accuracy)
	if "risk" in card.tags:
		w *= lerpf(0.3, 2.5, accuracy)

	# passed-over cards are less likely to show up again right away
	if card in _last_offered:
		w *= STALE_MULT

	return w
