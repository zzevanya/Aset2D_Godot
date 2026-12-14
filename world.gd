extends Node2D

const HUD := preload("res://hud.tscn")
const HASIL_AKHIR := preload("res://hasil_akhir.tscn")

func _ready() -> void:
	add_child(HUD.instantiate())

	GameState.mulai_level(get_tree().get_nodes_in_group("gulungan").size())
	GameState.semua_selesai.connect(_tampilkan_hasil_akhir)
	GameState.nyawa_habis.connect(_tampilkan_hasil_akhir)

func _tampilkan_hasil_akhir() -> void:
	# Dibungkus CanvasLayer supaya layar menempel di layar (tidak ikut kamera)
	var lapisan := CanvasLayer.new()
	lapisan.layer = 20
	lapisan.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(lapisan)

	var layar: Control = HASIL_AKHIR.instantiate()
	lapisan.add_child(layar)
	layar.tampil(GameState.hitung_nilai(), GameState.hitung_bintang())
