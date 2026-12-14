extends CanvasLayer
## Efek koin: muncul dengan pop sambil berputar, bertahan sebentar,
## lalu terbang mengecil ke ikon koin di HUD dan menambah jumlah koin.
## Dipakai lewat popup_kuis.gd (dipanggil saat jawaban benar).

const TEX_KOIN := "res://aset/Props_KoinKuno_v2.png"
const TINGGI_POP := 130.0     # tinggi koin saat muncul (px)
const TINGGI_HUD := 48.0      # tinggi ikon koin di HUD (px), tujuan mengecil
const DURASI_POP := 0.35
const DURASI_TAHAN := 0.4
const DURASI_TERBANG := 0.6
const PUTARAN := 2            # jumlah putaran penuh selama efek

var _spr: Sprite2D
var _dasar := 1.0   # skala supaya tinggi koin = TINGGI_POP
var _besar := 0.0   # pengali ukuran (0 = tak terlihat, 1 = ukuran pop)
var _putar := 0.0   # sudut putaran; lebar koin = cos(sudut)


## posisi_awal = posisi tengah koin muncul (koordinat layar).
func mulai(posisi_awal: Vector2) -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS  # tetap jalan walau game di-pause

	var tex := UIUtil.potong(UIUtil.muat(TEX_KOIN))
	if tex == null:
		push_warning("Gambar koin tidak ditemukan: %s" % TEX_KOIN)
		GameState.tambah_koin()
		queue_free()
		return

	_dasar = TINGGI_POP / float(tex.get_size().y)
	_spr = Sprite2D.new()
	_spr.texture = tex
	_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art tetap tajam
	_spr.position = posisi_awal
	add_child(_spr)
	_terapkan()

	var tujuan := Vector2(60.0, 40.0)
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("posisi_ikon_koin"):
		tujuan = hud.posisi_ikon_koin()

	# Berputar terus selama efek
	var total: float = DURASI_POP + DURASI_TAHAN + DURASI_TERBANG
	var t_putar: Tween = create_tween()
	t_putar.tween_method(_set_putar, 0.0, TAU * PUTARAN, total) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Pop -> tahan -> terbang ke HUD sambil mengecil
	var t: Tween = create_tween()
	t.tween_method(_set_besar, 0.0, 1.0, DURASI_POP) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(DURASI_TAHAN)
	t.tween_property(_spr, "position", tujuan, DURASI_TERBANG) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.parallel().tween_method(_set_besar, 1.0, TINGGI_HUD / TINGGI_POP, DURASI_TERBANG) \
		.set_ease(Tween.EASE_IN)
	t.tween_callback(_sampai)


func _set_besar(nilai: float) -> void:
	_besar = nilai
	_terapkan()


func _set_putar(nilai: float) -> void:
	_putar = nilai
	_terapkan()


func _terapkan() -> void:
	# Lebar koin = cos(sudut) -> terlihat berputar/flip. Dijaga tidak persis 0
	# supaya transform sprite tidak jadi singular.
	var lebar: float = cos(_putar)
	if absf(lebar) < 0.02:
		lebar = 0.02
	var tinggi: float = maxf(_besar, 0.001)
	_spr.scale = Vector2(_dasar * tinggi * lebar, _dasar * tinggi)


func _sampai() -> void:
	GameState.tambah_koin()
	queue_free()
