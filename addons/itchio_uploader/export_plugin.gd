@tool
extends EditorExportPlugin

var editorPlugin:EditorPlugin

const uploadPopup=preload("res://addons/itchio_uploader/upload_progress/upload_progress.tscn")

func _get_export_options(platform: EditorExportPlatform) -> Array[Dictionary]:
	return [
		{
			"option":{"name":"Itch.io/Upload to Itch.io","type":Variant.Type.TYPE_BOOL},
			"default_value":true,
		},
		{
			"option":{"name":"Itch.io/Channel","type":Variant.Type.TYPE_STRING},
			"default_value":platform.get_os_name().to_lower(),
		},
		{
			"option":{"name":"Itch.io/Version/Use Godot project version","type":Variant.Type.TYPE_BOOL},
			"default_value":false,
		},
		{
			"option":{"name":"Itch.io/Version/Version file","type":Variant.Type.TYPE_STRING,"hint":PROPERTY_HINT_FILE},
			"default_value":"",
		}
	]

func _get_name()->String:
	return "Itch.io Uploader"

func _export_end() -> void:
	if get_option("Itch.io/Upload to Itch.io") and ItchSettings.areSettingsComplete():
		uploadToButler()

func uploadToButler() -> void:
	var channel = get_option("Itch.io/Channel")
	var raw_path: String = get_export_preset().get_export_path()
	if not raw_path.begins_with("res://") and not raw_path.is_absolute_path():
		raw_path = "res://" + raw_path
	var full_export_path: String = ProjectSettings.globalize_path(raw_path).simplify_path()

	# Give Godot 1 tick to start writing/replacing an already-existing .exe
	await editorPlugin.get_tree().process_frame

	# Wait until .tmp is gone AND the overwritten .exe is unlocked for reading
	var tmp_path: String = full_export_path.get_basename() + ".tmp"
	for i in range(25):
		if not FileAccess.file_exists(tmp_path):
			var f := FileAccess.open(full_export_path, FileAccess.READ)
			if f != null and f.get_length() > 0:
				f.close()
				break
		await editorPlugin.get_tree().create_timer(0.2).timeout

	if not FileAccess.file_exists(full_export_path):
		push_error("Itch Uploader: Timed out waiting for " + full_export_path)
		return

	# Push the .exe file directly (not the folder) so itch.io serves a raw .exe instead of .zip
	var push_target_path: String = full_export_path
	if push_target_path.get_extension() not in ['zip', 'exe', 'apk']:
		push_target_path = push_target_path.get_base_dir()

	ItchSettings.loadSettingsFromFile()
	var args := [
		"push",
		push_target_path,
		ItchSettings.username + "/" + ItchSettings.gameName + ":" + channel,
		"--ignore",
		"*.tmp"
	]
	if get_option("Itch.io/Version/Use Godot project version"):
		args.append('--userversion')
		args.append(ProjectSettings.get_setting("application/config/version"))
	elif not get_option("Itch.io/Version/Version file").is_empty():
		args.append("--userversion-file")
		args.append(get_option("Itch.io/Version/Version file"))
	var uploadPipe = OS.execute_with_pipe(ItchSettings.butlerPath, args)
	if itchStatus.uploadedGames.has(channel):
		itchStatus.uploadedGames.get(channel).set(0, get_export_platform().get_os_name())
	else:
		var channelInfo = PackedStringArray()
		channelInfo.append(get_export_platform().get_os_name())
		itchStatus.uploadedGames.set(channel, channelInfo)
	var popup = uploadPopup.instantiate()
	popup.uploadPipe = uploadPipe
	popup.channel = channel
	editorPlugin.add_child(popup)
