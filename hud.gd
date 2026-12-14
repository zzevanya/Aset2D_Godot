extends CanvasLayer

const TEX_NYAWA := "res://aset/ui/nyawa.png"
const TINGGI_IKON := 48.0

@onready var kotak: HBoxContainer = $Nyawa
@onready var slot: Array[TextureRect] = [$Nyawa/Nyawa1, $Nyawa/Nyawa2, $Nyawa/Nyawa3]

func _ready() -> void:
	layer = 10
	var tex := UIUtil.potong(UIUtil.muat(TEX_NYAWA))
	for s in slot:
		if s.texture == null:
			s.texture = tex
		s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var rasio := 1.0
		if s.texture:
			rasio = s.texture.get_size().x / s.texture.get_size().y
		s.custom_minimum_size = Vector2(TINGGI_IKON * rasio, TINGGI_IKON)

	kotak.add_theme_constant_override("separation", 8)
	kotak.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)

	GameState.nyawa_berubah.connect(_perbarui)
	_perbarui(GameState.nyawa)

func _perbarui(sisa: int) -> void:
	for i in slot.size():
		slot[i].modulate = Color.WHITE if i < sisa else Color(0.2, 0.2, 0.25, 0.55)
