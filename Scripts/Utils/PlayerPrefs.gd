class_name PLayerPrefs

static var savePath:String = "user://save.cfg"

static func SetPref(key:String, value:Variant,section:String = "save"):
	var config := ConfigFile.new()
	var error = config.load(savePath)
	if error != OK && error != ERR_FILE_NOT_FOUND:
		push_warning("could not provide save for "+key)
	config.set_value(section, key, value)
	config.save(savePath)

static func GetPref(key:String, default:Variant = null,section:String = "save"):
	var config := ConfigFile.new()
	if config.load(savePath) != OK:
		return default

	var value = config.get_value(section, key, default)
	if default != null && typeof(value) != typeof(default):
		return default
	return value
	
