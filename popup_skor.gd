extends CanvasLayer

const TEX_PAPAN := "res://aset/ui/papan_nilai.png"
const TEX_BINTANG := "res://aset/ui/bintang.png"
const SCENE_MENU := "res://main_menu.tscn"
## Isi path level berikutnya kalau sudah ada. Kosong = tombol » nonaktif.
const SCENE_BERIKUTNYA := ""

# Koordinat dalam piksel gambar asli papan_nilai.png (578 x 432)
const UKURAN_PAPAN := Vector2(578, 432)
const AREA_BINTANG := Rect2(130, 85, 360, 70)
const AREA_JUDUL := Rect2(130, 158, 360, 36)
const AREA_NILAI := Rect2(130, 194, 360, 100)
const AREA_MENU := Rect2(190, 331, 57, 58)
const AREA_ULANG := Rect2(262, 331, 58, 58)
const AREA_LANJUT := Rect2(336, 331, 57, 58)

@onready var redup: ColorRect = $Redup
@onready var papan: TextureRect = $Papan
@onready var kotak_bintang: HBoxContainer = $Papan/Bintang
@onready var lbl_judul: Label = $Papan/LblJudul
@onready var lbl_nilai: Label = $Papan/LblNilai
@onready var btn_menu: TextureButton = $Papan/BtnMenu
@onready var btn_ulang: TextureButton = $Papan/BtnUlang
@onready var btn_lanjut: TextureButton = $Papan/BtnLanjut
@onready var bintang: Array[TextureRect] = [
	$Papan/Bintang/Bintang1, $Papan/Bintang/Bintang2, $Papan/Bintang/Bintang3]

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	redup.color = Color(0, 0, 0, 0.6)
	redup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if papan.texture == null:
		papan.texture = UIUtil.muat(TEX_PAPAN)
	papan.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	papan.stretch_mode = TextureRect.STRETCH_SCALE

	var tex_bintang := UIUtil.potong(UIUtil.muat(TEX_BINTANG))
	for b in bintang:
		if b.texture == null:
			b.texture = tex_bintang
		b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kotak_bintang.alignment = BoxContainer.ALIGNMENT_CENTER

	for l in [lbl_judul, lbl_nilai]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", UIUtil.WARNA_TEKS)

	_siapkan_tombol(btn_menu, _ke_menu)
	_siapkan_tombol(btn_ulang, _ulangi)
	_siapkan_tombol(btn_lanjut, _lanjut)

func tampil(menang: bool, nilai: int, jumlah_bintang: int) -> void:
	var skala := _susun()

	kotak_bintang.visible = menang
	for i in bintang.size():
		bintang[i].modulate = Color.WHITE if i < jumlah_bintang else Color(0.25, 0.2, 0.15, 0.55)

	if menang:
		lbl_judul.text = "NILAI"
		lbl_nilai.text = str(nilai)
		lbl_nilai.add_theme_font_size_override("font_size", int(64 * skala))
	else:
		lbl_judul.text = "NYAWA HABIS"
		lbl_nilai.text = "Coba lagi, ya!"
		lbl_nilai.add_theme_font_size_override("font_size", int(28 * skala))

	btn_lanjut.disabled = not (menang and SCENE_BERIKUTNYA != "")
	var sorot := btn_lanjut.get_node("Sorot") as ColorRect
	sorot.color = Color(0, 0, 0, 0.45) if btn_lanjut.disabled else Color(1, 1, 1, 0.0)

	visible = true
	get_tree().paused = true

func _susun() -> float:
	var ukuran := papan.texture.get_size() if papan.texture else UKURAN_PAPAN
	var layar := get_viewport().get_visible_rect().size
	var skala := minf(layar.x * 0.85 / ukuran.x, layar.y * 0.85 / ukuran.y)

	papan.size = ukuran * skala
	papan.position = (layar - papan.size) / 2.0

	_taruh(kotak_bintang, AREA_BINTANG, skala)
	_taruh(lbl_judul, AREA_JUDUL, skala)
	_taruh(lbl_nilai, AREA_NILAI, skala)
	_taruh(btn_menu, AREA_MENU, skala)
	_taruh(btn_ulang, AREA_ULANG, skala)
	_taruh(btn_lanjut, AREA_LANJUT, skala)

	lbl_judul.add_theme_font_size_override("font_size", int(26 * skala))
	kotak_bintang.add_theme_constant_override("separation", int(6 * skala))
	for b in bintang:
		b.custom_minimum_size = Vector2.ONE * 60.0 * skala
	return skala

func _taruh(c: Control, area: Rect2, skala: float) -> void:
	c.position = area.position * skala
	c.size = area.size * skala

func _siapkan_tombol(btn: TextureButton, aksi: Callable) -> void:
	btn.pressed.connect(aksi)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sorot := ColorRect.new()
	sorot.name = "Sorot"
	sorot.color = Color(1, 1, 1, 0.0)
	sorot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(sorot)
	sorot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	btn.mouse_entered.connect(_sorot.bind(btn, true))
	btn.mouse_exited.connect(_sorot.bind(btn, false))

func _sorot(btn: TextureButton, nyala: bool) -> void:
	if btn.disabled:
		return
	(btn.get_node("Sorot") as ColorRect).color = Color(1, 1, 1, 0.22 if nyala else 0.0)

func _ulangi() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _ke_menu() -> void:
	if not ResourceLoader.exists(SCENE_MENU):
		push_warning("main_menu.tscn belum ada.")
		return
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE_MENU)

func _lanjut() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE_BERIKUTNYA)
