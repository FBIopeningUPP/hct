extends Node

signal ledger_updated
signal card_alert(tx: Dictionary)

enum Tier {BASIC, PLUS, BOSS}

const HCB_FEE_RATE: float = 0.07

var tier: Tier = Tier.BASIC
var accounts: Dictionary = {
	"ysws_fund": { "name": "YSWS Prize Fund", "balance": 0},
	"events_fund": {"name": "Events & Travel", "balance": 0},
}
var transactions: Array[Dictionary] = []
var pending_receipts: Array[Dictionary] = []

func _ready() -> void:
	GameState.day_passed.connect(_on_day_passed)

func transfer_to_account(account_id: String, amount: int) -> bool:
	if amount <= 0 or GameState.cash < amount or not accounts.has(account_id):
		return false
	GameState.cash -= amount
	var net := int(round(amount * (1 - HCB_FEE_RATE)))
	accounts[account_id]["balance"] += net
	_log_tx("HCB Transfer -> %s (-7%% fee)" % accounts[account_id]["name"], net, "Sponsor")
	ledger_updated.emit()
	return true

func withdraw_to_hq(account_id: String, amount: int) -> bool:
	if amount <= 0 or not accounts.has(account_id):
		return false
	if accounts[account_id]["balance"] < amount:
		return false
	accounts[account_id]["balance"] -= amount
	GameState.cash += amount
	_log_tx("HCB > HQ WALLET", amount, "Tools")
	ledger_updated.emit()
	return true

func approve_card_spend(tx: Dictionary, approve: bool) -> void:
	if approve:
		GameState.cash -= tx["amount"]
		_log_tx("%s - %s" % [tx["who"], tx["item"]], -tx["amount"], tx["category"])
		for g in RosterManager.team:
			g.morale = mini(100, g.morale + 5)
	else:
		for g in RosterManager.team:
			g.morale = maxi(0, g.morale - 5)
	ledger_updated.emit()

func _on_day_passed(_week: int, _day: int) -> void:
	if GameState.org_level < 2 or RosterManager.team.is_empty():
		return
	if randf() > 0.35:
		return
	
	var g: GappyData = RosterManager.team.pick_random()
	var suspicious := randf() < 0.3
	if suspicious:
		var tx = {
			"who": g.gappy_name,
			"item": "40 Engery Drinks",
			"amount": 140,
			"category": "Weird",
			"suspicious": true,
		}
		card_alert.emit(tx)
	else:
		var amt := randi_range(8, 25)
		GameState.cash -= amt
		_log_tx("%s - Snacks & Domains" % g.gappy_name, -amt, "Food")
		ledger_updated.emit()

func _log_tx(desc: String, amount: int, correct_tag: String) -> void:
	var entry := {
		"desc": desc,
		"amount": amount,
		"tag": correct_tag, 
		"tagged": false
	}
	transactions.push_front(entry)
	if transactions.size() > 30:
		transactions.pop_back()
	pending_receipts.append(entry)
