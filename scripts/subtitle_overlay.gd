extends Control
class_name SubtitleOverlay
## Reference-accurate TikTok/Reels centered bold white subtitle with crisp thick black outline.

@onready var word_label: Label = $CenterAnchor/WordLabel
@onready var center_anchor: Control = $CenterAnchor

var _current_word: String = ""
var _pop_tween: Tween
var _label_settings: LabelSettings


func _ready() -> void:
	var bold_font := FontVariation.new()
	bold_font.base_font = ThemeDB.fallback_font
	bold_font.variation_embolden = 0.85

	_label_settings = LabelSettings.new()
	_label_settings.font = bold_font
	_label_settings.font_size = 80
	_label_settings.font_color = Color(1.0, 1.0, 1.0, 1.0)
	_label_settings.outline_size = 24
	_label_settings.outline_color = Color(0.04, 0.03, 0.04, 1.0)
	_label_settings.shadow_size = 8
	_label_settings.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	_label_settings.shadow_offset = Vector2(0.0, 5.0)

	word_label.label_settings = _label_settings
	word_label.text = ""


func show_word(word: String, _accent: bool = false) -> void:
	if word == _current_word:
		return
	_current_word = word
	word_label.text = word
	if word.is_empty():
		return

	center_anchor.pivot_offset = center_anchor.size * 0.5
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	center_anchor.scale = Vector2(0.88, 0.88)
	_pop_tween = create_tween()
	_pop_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(center_anchor, "scale", Vector2(1.0, 1.0), 0.11)


func clear() -> void:
	show_word("", false)
