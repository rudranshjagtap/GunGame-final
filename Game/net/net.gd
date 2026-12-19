# Net: the only file that knows HOW players connect.
#
# Right now it uses ENet (UDP, port 7777). On the same Wi-Fi players join with a
# 6-character lobby code. Over the internet they type an address instead, such as
# a playit.gg tunnel address "name.ply.gg:12345" (see PLAY_ONLINE.md).
# Everything else in the
# game talks to Godot's high-level multiplayer API (rpc, multiplayer.get_unique_id,
# peer_connected ...), which works the same over any transport.
# To move to Steam or a relay later, replace host() / join() / leave() and the
# lobby-code helpers below with the Steam versions. Nothing else should change.
extends Node

signal hosted                      # we are now the host
signal joined                      # we connected to a host
signal join_failed(reason: String) # could not connect
signal host_lost                   # the host closed the game or the network dropped

const PORT := 7777
const MAX_PLAYERS := 8
const JOIN_TIMEOUT := 6.0
const ONLINE_JOIN_TIMEOUT := 12.0   # tunnels and long distances need longer

# Lobby code alphabet: no 0/O or 1/I, so codes are easy to read out loud.
const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

var lobby_code := ""
var host_ip := ""
var offline := false               # training arena: no network, this PC runs everything
var join_address := ""             # what was typed, when joining by address (not by code)
var _join_timer: SceneTreeTimer


func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_failed)
	multiplayer.server_disconnected.connect(_on_server_gone)


func is_online() -> bool:
	return multiplayer.multiplayer_peer != null \
		and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)


func is_host() -> bool:
	return offline or (is_online() and multiplayer.is_server())


func my_id() -> int:
	return multiplayer.get_unique_id()


## Training arena: play alone against bots. Nothing is opened on the network;
## the offline peer makes this PC peer 1 and the host of its own match.
func start_offline() -> void:
	leave()
	offline = true


## Start hosting. Returns "" on success, or an error message.
func host() -> String:
	leave()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT, MAX_PLAYERS)
	if err != OK:
		return "Could not open port %d. Is another copy of the game already hosting?" % PORT
	multiplayer.multiplayer_peer = peer
	host_ip = get_lan_ip()
	lobby_code = code_from_ip(host_ip)
	hosted.emit()
	return ""


## Join using a 6-character lobby code, or an address: an IP or a domain name,
## with an optional port ("192.168.1.5", "name.ply.gg:12345", "1.2.3.4:7777").
## Returns "" if the attempt started; the result comes as joined / join_failed.
func join(code_or_address: String) -> String:
	leave()
	var target := parse_address(code_or_address)
	var ip := ""
	var port := PORT
	if target.is_empty():
		ip = ip_from_code(code_or_address)
		if ip == "":
			return "That code doesn't look right. Check it with your host."
	else:
		port = target.port
		ip = resolve(target.host)
		if ip == "":
			return "Couldn't find %s. Check the address with your host." % target.host
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, port)
	if err != OK:
		return "Could not start connecting to %s." % ip
	multiplayer.multiplayer_peer = peer
	host_ip = ip
	if target.is_empty():
		lobby_code = code_from_ip(ip)
	else:
		join_address = "%s:%d" % [target.host, port]
	var wait := JOIN_TIMEOUT if target.is_empty() else ONLINE_JOIN_TIMEOUT
	_join_timer = get_tree().create_timer(wait)
	_join_timer.timeout.connect(_on_join_timeout.bind(peer))
	return ""


## Splits a typed address into {host, port}. Returns {} when the text is a lobby
## code rather than an address (no dot and no colon).
func parse_address(text: String) -> Dictionary:
	text = text.strip_edges()
	for prefix in ["udp://", "http://", "https://"]:
		if text.to_lower().begins_with(prefix):
			text = text.substr(prefix.length())
	text = text.trim_suffix("/")
	if not ("." in text or ":" in text):
		return {}
	var host := text
	var port := PORT
	if text.begins_with("["):                      # [ipv6]:port
		var end := text.find("]")
		if end < 0:
			return {}
		host = text.substr(1, end - 1)
		var rest := text.substr(end + 1)
		if rest.begins_with(":") and rest.substr(1).is_valid_int():
			port = int(rest.substr(1))
	elif text.count(":") == 1:                     # host:port
		var bits := text.split(":")
		host = bits[0]
		if not bits[1].is_valid_int():
			return {}
		port = int(bits[1])
	if host == "" or port < 1 or port > 65535:
		return {}
	return {"host": host.to_lower(), "port": port}


## IP address for a host name ("" if it can't be found). Prefers IPv4, which is
## what playit.gg and most home networks hand out.
func resolve(host: String) -> String:
	if host.is_valid_ip_address():
		return host
	var ip := IP.resolve_hostname(host, IP.TYPE_IPV4)
	if ip == "":
		ip = IP.resolve_hostname(host, IP.TYPE_ANY)
	return ip


func leave() -> void:
	_join_timer = null
	offline = false
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	lobby_code = ""
	join_address = ""


func _on_connected() -> void:
	_join_timer = null
	joined.emit()


func _on_failed() -> void:
	_join_timer = null
	var online := join_address != ""
	leave()
	join_failed.emit(_no_host_message(online, "Couldn't reach the host."))


func _on_join_timeout(peer: MultiplayerPeer) -> void:
	# Still trying to connect with this same peer after JOIN_TIMEOUT seconds.
	if multiplayer.multiplayer_peer == peer \
			and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING:
		var online := join_address != ""
		leave()
		join_failed.emit(_no_host_message(online, "No lobby found with that code."))


func _no_host_message(online: bool, lan_text: String) -> String:
	if online:
		return "No lobby at that address. Is the host's game and playit running?"
	return lan_text + " Is the host on the same Wi-Fi?"


func _on_server_gone() -> void:
	leave()
	host_lost.emit()


# ---------------------------------------------------------------- lobby codes
# A LAN code stores the last three numbers of the host's IP address
# (e.g. 192.168.[1.23]) in 5 letters, plus 1 check letter.
# The joiner fills in the first number from its own IP, since both are on the same network.

func code_from_ip(ip: String) -> String:
	var parts := ip.split(".")
	if parts.size() != 4:
		return "------"
	var n := (int(parts[1]) << 16) | (int(parts[2]) << 8) | int(parts[3])
	var vals: Array[int] = []
	for i in 5:
		vals.push_front(n & 31)
		n >>= 5
	vals.append(_check(vals))
	var s := ""
	for v in vals:
		s += ALPHABET[v]
	return s


func ip_from_code(text: String) -> String:
	text = text.strip_edges().to_upper()
	if text.is_valid_ip_address():
		return text
	text = text.replace("-", "").replace(" ", "")
	if text.length() != 6:
		return ""
	var vals: Array[int] = []
	for ch in text:
		var v := ALPHABET.find(ch)
		if v < 0:
			return ""
		vals.append(v)
	if _check(vals.slice(0, 5)) != vals[5]:
		return ""
	var n := 0
	for i in 5:
		n = (n << 5) | vals[i]
	var first := get_lan_ip().split(".")[0]
	return "%s.%d.%d.%d" % [first, (n >> 16) & 255, (n >> 8) & 255, n & 255]


func _check(vals: Array) -> int:
	var s := 7
	for i in vals.size():
		s += vals[i] * (i * 2 + 3)
	return s % 32


## Best guess at this PC's address on the home network.
func get_lan_ip() -> String:
	var best := ""
	var best_score := -1
	for addr in IP.get_local_addresses():
		if not addr.is_valid_ip_address() or ":" in addr:
			continue
		var score := -1
		if addr.begins_with("192.168.56."):
			score = 1          # VirtualBox adapter, rarely the real network
		elif addr.begins_with("192.168."):
			score = 4
		elif addr.begins_with("10."):
			score = 3
		elif addr.begins_with("172."):
			var second := int(addr.split(".")[1])
			if second >= 16 and second <= 31:
				score = 2      # often Hyper-V / WSL, but can be real
		if score > best_score:
			best_score = score
			best = addr
	return best if best != "" else "127.0.0.1"


## "K7Q4XM" -> "K7Q-4XM"
func pretty_code(code: String) -> String:
	if code.length() != 6:
		return code
	return code.substr(0, 3) + "-" + code.substr(3, 3)
