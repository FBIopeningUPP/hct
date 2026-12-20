extends Node

signal furniture_bought(item: Dictionary)
signal room_upgraded(new_tier: int, tier_name: String)

const ROOM_TIERS: Array[Dictionary] = [
	{ "name": "Bedroom Desk", "desks": 1, "rent": 60, "cost": 0, "clout": 0},
	{ "name": "The Garage", "desks": 4, "rent": 250, "cost": 2000, "clout": 0},
	{ "name": "Office Floor", "desks": 8, "rent": 800, "cost": 10000, "clout": 150},
	{ "name": "The Loft", "desks": 14, "rent": 2000, "cost": 40000, "clout": 400},
	{ "name": "HQ + Event Hall", "desks": 24, "rent": 5000, "cost": 100000, "clout": 700},
]

const CATALOG: Array[Dictionary] = [
	{
		"id": "coffee_machine",
		"name": "Coffee Machine",
		"category": "Mood",
		"cost": 120,
		"desc": "Slow morale regen for tired gappies",
		"tex": "res://assets/environment/office_furniture/Coffee-Machine.png",
	},
	{
		"id": "extra_desk",
		"name": "Extra Desk",
		"category": "Productivity",
		"cost": 150,
		"desc": "+10% contract & task speed",
		"tex": "res://assets/environment/office_furniture/Desk.png"
	},
	{
		"id": "big_sofa",
		"name": "Big Sofa",
		"category": "Social",
		"cost": 220,
		"desc": "Gappes near each other get chit-chat buffs",
		"tex": "res://assets/environment/office_furniture/Big-Sofa.png",
	},
	{
		"id": "printer",
		"name": "Office Printer",
		"category": "Creativity",
		"cost": 300,
		"desc": "Chance of a 'good idea' popup during the week",
		"tex": "res://assets/environment/office_furniture/Printer.png",
	},
	{
		"id": "vending_machine",
		"name": "Vending Machine",
		"category": "Chaos",
		"cost": 450,
		"desc": "Big energy buffs, random chaos incidents",
		"tex": "res://assets/environment/office_furniture/Vending-Machine.png",
	},
	{
		"id": "boss_desk",
		"name": "Boss Deck",
		"category": "Productivity",
		"cost": 350,
		"desc": "+20% contract & task speed",
		"tex": "res://assets/environment/office_furniture/Boss-Desk.png",
	},
	{
		"id": "bookshelf",
		"name": "Tall Bookshelf",
		"category": "Creativity",
		"cost": 180,
		"desc": "Inspires gappes with reference docs",
		"tex": "res://assets/environment/office_furniture/Tall-Bookshelf.png",
	},
	{
		"id": "water_dispenser",
		"name": "Water Dispenser",
		"category": "Mood",
		"cost": 140,
		"desc": "Counters 'Hates Water' boosts morale",
		"tex": "res://assets/environment/office_furniture/Water-Dispenser.png",
	},
	{
		"id": "whiteboard",
		"name": "Whiteboard",
		"category": "Creativity",
		"cost": 160,
		"desc": "Unlocks extra Good Idea events",
		"tex": "res://assets/environment/office_furniture/Board.png",
	},
	{
		"id": "blackboard",
		"name": "BlackBoard",
		"category": "Creativity",
		"cost": 160,
		"desc": "Great for ysws BrainStorm",
		"tex": "res://assets/characters/villagers/props/blackboard.png",
	},
]

var owned_furniture: Array[Dictionary] = []

func buy_furniture(item: Dictionary) -> bool:
	var cost: int = item["cost"]
	if GameState.cash < cost:
		return false
	GameState.cash -= cost
	owned_furniture.append(item)
	furniture_bought.emit(item)
	return true

func can_upgrade_room() -> bool:
	var next_tier := ContractManager.room_tier + 1
	if next_tier >= ROOM_TIERS.size():
		return false
	var req := ROOM_TIERS[next_tier]
	return GameState.cash >= req["cost"] and GameState.clout >= req["clout"]

func upgrade_room() -> bool:
	if not can_upgrade_room():
		return false
	var next_tier := ContractManager.room_tier + 1
	var req := ROOM_TIERS[next_tier]
	GameState.cash -= req["cost"]
	ContractManager.room_tier = next_tier
	room_upgraded.emit(next_tier, req["name"])
	return true
