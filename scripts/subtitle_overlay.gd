extends Control
class_name SubtitleOverlay
## TikTok/Reels style word-by-word centered subtitle renderer.
## Renders crisp bold white text with a thick black outline and pop-in scale animation.

@onready var word_label: Label = $CenterAnchor/WordLabel
@onready var center_anchor: Control = $CenterAnchor

var _current_word: String = ""
var _pop_tween: Tween
var _label_settings: LabelSettings


func _ready() -> void:
	var bold_font := FontVariation.new()
	bold_font.base_font = ThemeDB.fallback_font
	bold_font.variation_embolden = 0.72

	_label_settings = LabelSettings.new()
	_label_settings.font = bold_font
	_label_settings.font_size = 86
	_label_settings.font_color = Color(1.0, 1.0, 1.0, 1.0)
	_label_settings.outline_size = 24
	_label_settings.outline_color = Color(0.04, 0.04, 0.06, 1.0)
	_label_settings.shadow_size = 10
	_label_settings.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	_label_settings.shadow_offset = Vector2(0.0, 6.0)

	word_label.label_settings = _label_settings
	word_label.text = ""


func show_word(word: String, accent: bool = false) -> void:
	if word == _current_word:
		return
	_current_word = word
	word_label.text = word

	if _label_settings != null:
		_label_settings.font_color = Color(1.0, 0.87, 0.30, 1.0) if accent else Color(1.0, 1.0, 1.0, 1.0)

	if word.is_empty():
		return

	# Reset pivot to center for punchy pop-in animation
	center_anchor.pivot_offset = center_anchor.size * 0.5
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	center_anchor.scale = Vector2(0.80, 0.80)
	_pop_tween = create_tween()
	_pop_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(center_anchor, "scale", Vector2(1.0, 1.0), 0.14)


func clear() -> void:
	show_word("", false)
