extends Control
const CHARACTERES = 'abcdefghijklmnopqrstuvwxyz1234567890'
const PRIVATE_KEY_SCORE = "bXSmz2h_Y0eE3kxv6W5yiQA9Azr31sR0GKO6h_XVtRNQ"
const PUBLIC_KEY_SCORE = "61c9dea38f40bb3d78ec94a0"
var private_url = str("http://dreamlo.com/lb/", PRIVATE_KEY_SCORE)
var public_url = str("http://dreamlo.com/lb/", PRIVATE_KEY_SCORE)
var req_add_score = HTTPRequest.new()
var req_get_ranking = HTTPRequest.new()
var returnValue = null

func _ready() -> void:
	init_request(req_add_score, "on_http_request_add_score_completed")
	init_request(req_get_ranking, "on_http_request_get_ranking_completed")

func init_request(request: HTTPRequest, methodName: String) -> void:
	add_child(request)
	request.set_pause_mode(Node.PAUSE_MODE_PROCESS)
	request.connect("request_completed", self, methodName)

func generate_code():
	var word: String = "";
	var n_char = len(CHARACTERES)
	for _i in range(10):
		word += CHARACTERES[randi()% n_char]
	return word

func add_score(name: String, score: int) -> void:
	req_add_score.request(str(private_url, "/add/", name, "_", generate_code(), "/", str(score)), [])

func get_ranking():
	req_get_ranking.request(str(public_url, "/json"), [])

func on_http_request_add_score_completed(result: int, response_code: int, headers: PoolStringArray, body: PoolByteArray) -> void:
	pass

func on_http_request_get_ranking_completed(result: int, response_code: int, headers: PoolStringArray, body: PoolByteArray) -> void:
	var data = JSON.parse(body.get_string_from_utf8())
	var ranking = data.result.dreamlo.leaderboard.entry
	returnValue = ranking
