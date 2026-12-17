extends RefCounted

# Two-language text. Scripts keep their original strings (English in most
# chapters, Chinese in the prologue and chapter three) and pass them through
# t() where they are shown; t() swaps in the other language when it is chosen.
# A string without a translation is shown as written.

const SETTINGS := "user://settings.cfg"
const TO_ZH: Dictionary = preload("res://scripts/lang_zh.gd").TEXT
const TO_EN: Dictionary = preload("res://scripts/lang_en.gd").TEXT

static var code := ""

static func current() -> String:
	if code.is_empty():
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS)
		code = "zh" if str(cfg.get_value("settings", "language", "en")) == "zh" else "en"
	return code

static func is_zh() -> bool:
	return current() == "zh"

static func use(next: String) -> void:
	code = "zh" if next == "zh" else "en"
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("settings", "language", code)
	var error := cfg.save(SETTINGS)
	if error != OK:
		push_warning("Could not save the language setting: %s" % error)

static func t(text: String) -> String:
	return (TO_ZH if is_zh() else TO_EN).get(text, text)

static func has_cjk(text: String) -> bool:
	for i in text.length():
		var point := text.unicode_at(i)
		if point >= 0x4E00 and point <= 0x9FFF:
			return true
	return false
