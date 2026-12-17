class_name ContractData
extends Resource

enum ClientType {SWEET, FOUNDER, GREG}
enum StatType {BUILD, DESIGN, TALK, CARE}

@export var id: String = ""
@export var client_name: String = ""
@export var client_type: ClientType = ClientType.SWEET
@export var title: String = ""
@export var ask_text: String = ""
@export var client_message: String = ""
@export var best_reply: int = 0
@export var pay: int = 0
@export var required_stat: StatType = StatType.BUILD
@export var difficulty: int = 1
@export var red_flag: String = ""
