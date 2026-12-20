extends Node

signal board_updated
signal rent_resolved(paid: bool, amount: int, skipped_streak: int)

const RENT_BY_TIER: Array[int] = [60, 250, 800, 2000, 5000]

var available_contracts: Array[ContractData] = []
var room_tier: int = 0
var missed_rent_streak: int = 0
var _declined_penalty: int = 0

func _ready() -> void:
	GameState.week_ended.connect(_on_week_ended)
	_generate_week_one_board()

func _generate_week_one_board() -> void:
	available_contracts.clear()
	
	var bakery := ContractData.new()
	bakery.id = "w1_bakery"
	bakery.client_name = "Mrs. Maple's Bakery"
	bakery.client_type = ContractData.ClientType.SWEET
	bakery.title = "Fix our Broken Site"
	bakery.ask_text = "Our cupcake order button disappeared and everyone is calling my landline."
	bakery.client_message = "Sweetie, could you make the logo pop a tiny bit more too?"
	bakery.best_reply = 0
	bakery.pay = 80
	bakery.required_stat = ContractData.StatType.BUILD
	bakery.difficulty = 1
	available_contracts.append(bakery)
	available_contracts.append(_make_random_contract(1))
	board_updated.emit()
	
func refresh_monday_board() -> void:
	available_contracts.clear()
	var count := maxi(1, 3 - _declined_penalty)
	_declined_penalty = 0
	for i in count:
		available_contracts.append(_make_random_contract(GameState.org_level))
	board_updated.emit()
	
func decline_contract(contract: ContractData) -> void:
	available_contracts.erase(contract)
	_declined_penalty += 1
	board_updated.emit()

func complete_contract(contract: ContractData, final_pay: int, clout_delta: int) -> void:
	available_contracts.erase(contract)
	GameState.add_cash(final_pay)
	GameState.clout += clout_delta
	board_updated.emit()
	SfxManager.play_cash()
	for g in RosterManager.team:
		g.xp += 10
		if g.xp >= g.level * 50 and g.level < 4:
			g.level += 1
			InboxManager.add_message("Promotion!", "%s leveled up to %s!" % [g.gappy_name, g.get_title()])

func get_weekly_rent() -> int:
	return RENT_BY_TIER[clampi(room_tier, 0, RENT_BY_TIER.size() - 1)]

func _on_week_ended(_finished_week: int) -> void:
	var rent := get_weekly_rent()
	if GameState.cash >= rent:
		GameState.cash -= rent
		missed_rent_streak = 0
		rent_resolved.emit(true, rent, missed_rent_streak)
	else:
		missed_rent_streak += 1
		if missed_rent_streak >= 2:
			GameState.cash -= rent * 2
		rent_resolved.emit(false, rent, missed_rent_streak)
	refresh_monday_board()

func _make_random_contract(level: int) -> ContractData:
	var pool: Array[Dictionary] = [
		{
			"client": "Greg",
			"type": ContractData.ClientType.GREG,
			"title": "Crypto Wallet (URGENT)",
			"ask": "Need a web3 wallet by Friday. paying real cash this time.",
			"msg": "Bro can we add AI blockchain to the navbar",
			"best": 1,
			"pay": 120,
			"stat": ContractData.StatType.BUILD,
			"flag": "Red Flag: Says 'bro' a lot",
		},
		{
			"client": "Stealth Founder",
			"type": ContractData.ClientType.FOUNDER,
			"title": "Uber For Homework",
			"ask": "Rebuild our landing page before demo day",
			"msg": "Can you pivot the whole color scheme to neon",
			"best": 2,
			"pay": 160,
			"stat": ContractData.StatType.DESIGN,
			"flag": "Red flag: Scope Creep",
		},
		{
			"client": "Local Boba Shop",
			"type": ContractData.ClientType.SWEET,
			"title": "Discord Order Bot",
			"ask": "Teens keep ordering boba in #general. make a slack command",
			"msg": "Could the bot say have a sweet day at the end",
			"best": 0,
			"pay": 140,
			"stat": ContractData.StatType.BUILD,
			"flag": "",
		},
		{
			"client": "Vibe Agency",
			"type": ContractData.ClientType.FOUNDER,
			"title": "Make this go viral",
			"ask": "Launch a hype microsite with 48h turnaround",
			"msg": "Make it feel more web4, you know?",
			"best": 1,
			"pay": 220,
			"stat": ContractData.StatType.TALK,
			"flag": "Red flag: Buzzword overload",
		},
		{
			"client": "Greg (Again)",
			"type": ContractData.ClientType.GREG,
			"title": "NRF COffe loyalty App",
			"ask": "Bro my last crypto thing pivoted. need a minting button",
			"msg": "Bro can we make the mint button 3x bigger",
			"best": 1,
			"pay": 220,
			"stat": ContractData.StatType.BUILD,
			"flag": "Red flag: still says bro",
		},
		{
			"client": "Indie Zine",
			"type": ContractData.ClientType.SWEET,
			"title": "Retro Webring Page",
			"ask": "need a 90s style pixel webring for 12 teen artist",
			"msg": "Can we add a tiny spinning GIF in the footer?",
			"best": 1,
			"pay": 220,
			"stat": ContractData.StatType.DESIGN,
			"flag": "",
		},
		{
			"client": "Robotics Club",
			"type": ContractData.ClientType.SWEET,
			"title": "Match Timer Overlay",
			"ask": "Our gym scoreboard broke before regionals",
			"msg": "could the buzzer flash yellow at 10 seconds?",
			"best": 1,
			"pay": 220,
			"stat": ContractData.StatType.TALK,
			"flag": "Red flag: Buzzword overload",
		},
		{
			"client": "AI Wrapper CO",
			"type": ContractData.ClientType.FOUNDER,
			"title": "Landing Page ReDesign",
			"ask": "Make our SaaS look ilke we raised $10M",
			"msg": "Add 4 more testimonials from 'anonymus founders'.",
			"best": 1,
			"pay": 220,
			"stat": ContractData.StatType.TALK,
			"flag": "Red flag: Fake social proof",
		},
	]
	
	if RosterManager.team.size() >= 3 and level >= 3:
		pool.append({
			"client": "MegaCorp",
			"type": ContractData.ClientType.FOUNDER,
			"title": "Agency: Rebuild Dashboard",
			"ask": "Full Stack analytics portal. Needs a real team of 3+ Gappies",
			"msg": "Can we ship this before Q4 board meeting?",
			"best": 1,
			"pay": 3500,
			"stat": ContractData.StatType.BUILD,
			"flag": "Agency Contract (3+ Gappies)",
		})
		pool.append({
			"client": "State Hackathon",
			"type": ContractData.ClientType.SWEET,
			"title": "Agency: Event Portal",
			"ask": "Registration + Juding app for 500 students",
			"msg": "Could you add a live leaderboard too",
			"best": 0,
			"pay": 2500,
			"stat": ContractData.StatType.DESIGN,
			"flag": "Agency Contract (3+ Gappies)",
		})
	
	var pick: Dictionary = pool.pick_random()
	var c := ContractData.new()
	c.id = "c_%d_%d" % [Time.get_ticks_msec(), randi() % 1000]
	c.client_name = pick["client"]
	c.client_type = pick["type"]
	c.title = pick["title"]
	c.ask_text = pick["ask"]
	c.client_message = pick["msg"]
	c.best_reply = pick["best"]
	c.pay = int(pick["pay"] * (1 + (level - 1) * 0.4))
	c.required_stat = pick["stat"]
	c.difficulty = clampi(level, 1, 5)
	c.red_flag = pick["flag"]
	return c
