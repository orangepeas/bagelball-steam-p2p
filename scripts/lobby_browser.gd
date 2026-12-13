extends Control

@onready var lobbyScene = preload("res://scenes/lobby individual.tscn")
@onready var lobbyList = $PanelContainer/MarginContainer/VBoxContainer/ScrollContainer/LobbyList
@onready var joinPrivateLobbyID = $"Join Private Lobby/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/Lobby ID Input"
@onready var peer : SteamMultiplayerPeer = SteamMultiplayerPeer.new()

signal isHosting
signal hasJoined
signal playersUpdated

func _ready():
	for oldLobby in lobbyList.get_children():
		oldLobby.queue_free()
	reset_lobby_browser()

func request_lobby_list():
	Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	Steam.requestLobbyList()

func _on_refresh_lobby_pressed() -> void:
	request_lobby_list()

func _on_gamemode_options_item_selected(index: int) -> void:
	match index:
		0:  #1v1
			global.maxPlayers = 2
		1:  #2v2
			global.maxPlayers = 4
		2:  #custom
			global.maxPlayers = 32

func reset_lobby_browser():
	$"Create Lobby".hide()
	$"Join Private Lobby".hide()
	$"Lobby Menu V2".hide()
	enable_buttons()
	$PanelContainer.show()

func create_lobby_list(lobbies : Array):
	#prints("creating lobby list", global.lobbies)
	for oldLobby in lobbyList.get_children():
		oldLobby.queue_free()
	for lobby in lobbies:
		var lobbyDisplay = lobbyScene.instantiate()
		lobbyDisplay.lobbyId = lobby
		if Steam.getLobbyData(lobby,"gameHasStarted") == "true" or global.currentLobby == lobby:
			lobbyDisplay.find_child("JoinLobbyButton").disabled = true
		if Steam.getLobbyData(int(lobby), "name").is_empty():
			lobbyDisplay.find_child("LabelLobbyName").text = Steam.getLobbyData(lobby,"name") + str(lobby).right(5)
			lobbyDisplay.name = "Untitled_lobby" + str(lobby)
		else:
			lobbyDisplay.find_child("LabelLobbyName").text = Steam.getLobbyData(lobby,"name")
			lobbyDisplay.name = lobbyDisplay.find_child("LabelLobbyName").text
		lobbyDisplay.find_child("CurrentPlayerDisplay").text = str(Steam.getNumLobbyMembers(lobby)) + "/" + "idk"
		lobbyList.add_child(lobbyDisplay)

func hide_all_others(menuOptionWeWant : Control):
	for menuOption in get_tree().get_nodes_in_group("SettingsMenuOption"):
		if menuOption != menuOptionWeWant:
			menuOption.hide()
	menuOptionWeWant.show()

func _on_full_back_pressed() -> void:
	$"..".hide_all_others($"../Initial")

func _on_join_lobby_pressed() -> void:
	disable_buttons()
	$"Join Private Lobby".show()
	$"Join Private Lobby/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/Lobby ID Input".show()
	$"Join Private Lobby/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/Lobby ID Input".text = ""
	$"Join Private Lobby/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer2/Lobby ID label".show()

func _on_create_lobby_pressed() -> void:
	disable_buttons()
	$"Create Lobby".show()

func disable_buttons() -> void:
	for button in $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer.get_children():
		button.disabled = true

func enable_buttons() -> void:
	for button in $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer.get_children():
		button.disabled = false

func _on_start_server_pressed() -> void:
	$Server.start_server()

func _on_start_client_pressed() -> void:
	$Client._on_start_client_button_down()

func _on_lobby_menu_v_2_lobby_menu_back() -> void:
	enable_buttons()
	$PanelContainer.show()
	$"Lobby Menu V2".hide()


func _on_username_input_text_changed() -> void:
	var inputText = $"Create Lobby/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/Username Input"
	sanitise_username_input(inputText)

func _on_username_input_join_text_changed() -> void:
	var inputText = $"Join Private Lobby/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/Username Input"
	sanitise_username_input(inputText)
	
func _on_lobby_name_input_text_changed() -> void:
	var inputText = $"Create Lobby/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/Lobby Name Input"
	var caret = inputText.get_caret_column()
	var newText = inputText.text
	#var blah = inputText.text.right(1).to_ascii_buffer()
	if inputText.text.length() > 32:
		newText = inputText.text.left(-(inputText.text.length()-32)) ##removes last character
	if inputText.text.contains("\n"):
		newText = inputText.text.replace("\n","")
	inputText.text = newText
	inputText.set_caret_column(caret)

func sanitise_username_input(inputText):
	var caret = inputText.get_caret_column()
	var newText = inputText.text
	#var blah = inputText.text.right(1).to_ascii_buffer()
	if inputText.text.length() > 32:
		newText = inputText.text.left(-(inputText.text.length()-64)) ##removes last character
	if inputText.text.contains("\n"):
		newText = inputText.text.replace("\n","")
	inputText.text = newText
	inputText.set_caret_column(caret)

func _on_lobby_chat_update(_this_lobby_id: int, change_id: int, _making_change_id: int, chat_state: int) -> void:
	var changer_name: String = Steam.getFriendPersonaName(change_id)
	if chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_ENTERED:
		print("%s has joined the lobby." % changer_name)
	elif chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_LEFT:
		print("%s has left the lobby." % changer_name)
	elif chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_KICKED:
		print("%s has been kicked from the lobby." % changer_name)
	elif chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_BANNED:
		print("%s has been banned from the lobby." % changer_name)
	else:
		print("%s did... something." % changer_name)

func _on_join_private_lobby_button_pressed() -> void:
	global.players.clear()
	$Client.join_lobby(int(joinPrivateLobbyID.text))
