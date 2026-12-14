extends Node2D

const HUD := preload("res://hud.tscn")
const POPUP_SKOR := preload("res://popup_skor.tscn")

var _skor: CanvasLayer

func _ready() -> void:
	add_child(HUD.instantiate())
	_skor = POPUP_SKOR.instantiate()
	add_child(_skor)

	GameState.mulai_level(get_tree().get_nodes_in_group("gulungan").size())
	GameState.semua_benar.connect(_on_semua_benar)
	GameState.nyawa_habis.connect(_on_nyawa_habis)

func _on_semua_benar() -> void:
	_skor.tampil(true, GameState.hitung_nilai(), GameState.hitung_bintang())

func _on_nyawa_habis() -> void:
	_skor.tampil(false, 0, 0)
