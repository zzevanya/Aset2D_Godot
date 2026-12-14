extends Area2D

signal kuis_selesai(benar: bool)

const TEX_POPUP: PackedScene = preload("res://popup_kuis.tscn")

@export_group("Isi Kuis")
@export_multiline var pertanyaan: String = "Hewan apa yang dijuluki raja hutan?"
@export var pilihan: Array[String] = ["Harimau", "Singa", "Gajah", "Kuda"]
## Nomor jawaban benar, mulai dari 0 (0 = pilihan pertama).
@export_range(0, 9) var indeks_benar: int = 1
## Tidak dipakai lagi: sekarang jawaban pertama selalu final, dan salah mengurangi nyawa.
@export var harus_benar: bool = true

@export_group("Tampilan di Peta")
@export var lebar_di_peta: float = 110.0

@onready var gambar: Sprite2D = $Sprite2D

var sudah_dipakai: bool = false
var _roka: Node = null


func _ready() -> void:
	add_to_group("gulungan")

	var skala: float = lebar_di_peta / float(gambar.texture.get_width())
	gambar.scale = Vector2(skala, skala)
	body_entered.connect(_on_body_entered)

	# Melayang pelan
	var tween: Tween = create_tween().set_loops()
	tween.tween_property(gambar, "position:y", -6.0, 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(gambar, "position:y", 0.0, 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_body_entered(body: Node2D) -> void:
	if sudah_dipakai or not body.is_in_group("roka"):
		return
	sudah_dipakai = true
	_roka = body
	_mulai_kuis.call_deferred()


func _mulai_kuis() -> void:
	_roka.bisa_bergerak = false

	# Posisi & lebar gulungan di layar, supaya popup "keluar" dari gulungan ini
	var xf: Transform2D = gambar.get_global_transform_with_canvas()
	var lebar_layar: float = gambar.texture.get_width() * xf.get_scale().x
	gambar.visible = false

	var popup: Node = TEX_POPUP.instantiate()
	get_tree().current_scene.add_child(popup)
	popup.selesai.connect(_on_kuis_selesai)
	popup.mulai(pertanyaan, pilihan, indeks_benar, false, xf.origin, lebar_layar)


func _on_kuis_selesai(benar: bool) -> void:
	_roka.bisa_bergerak = true
	kuis_selesai.emit(benar)

	# Benar ATAU salah (termasuk waktu habis): gulungan selalu hilang dari peta
	# dan tetap terhitung sebagai progres yang selesai.
	sudah_dipakai = true
	GameState.catat_jawaban(benar)
	queue_free()
