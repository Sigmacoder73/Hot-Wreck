class_name Screen
## Full screen. In a browser this hides the address bar, see web/fullscreen.js.

## "on", "off", "app" (nothing to hide, so no button is needed) or "help" (an iPhone, which only allows it from the home screen).
static func mode() -> String:
	if OS.has_feature("web"): var m = JavaScriptBridge.eval("window.hotWreckScreen ? hotWreckScreen.mode() : 'app'", true); return str(m)
	if OS.has_feature("mobile") or DisplayServer.get_name() == "headless": return "app"
	return "on" if DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN] else "off"
static func toggle() -> void:
	var now := mode()
	if now not in ["on", "off"]: return
	if OS.has_feature("web"): JavaScriptBridge.eval("hotWreckScreen.toggle()", true)
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if now == "off" else DisplayServer.WINDOW_MODE_WINDOWED)
