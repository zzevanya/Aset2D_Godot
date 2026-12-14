class_name UIUtil
extends RefCounted

const WARNA_TEKS := Color(0.2, 0.12, 0.05)

static func muat(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

## Memotong tepi transparan sebuah gambar supaya ukurannya pas dengan isinya.
static func potong(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	var area := img.get_used_rect()
	if area.size == Vector2i.ZERO or area.size == img.get_size():
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(area)
	return atlas

static func label(teks: String, ukuran: int, warna: Color = WARNA_TEKS) -> Label:
	var l := Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	return l
	
	
