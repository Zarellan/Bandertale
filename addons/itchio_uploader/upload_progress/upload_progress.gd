@tool
extends ConfirmationDialog

var uploadPipe: Dictionary
@onready var output: Label = $VBoxContainer/Output
var done := false
var isError := false
var channel: String

func _process(_delta: float) -> void:
	if uploadPipe.is_empty() or done:
		if done and not visible:
			queue_free()
		return

	if not visible and OS.is_process_running(uploadPipe['pid']):
		queue_free()
		return

	var stdio: FileAccess = uploadPipe['stdio']
	if stdio and stdio.get_length() > 0:
		var chunk := stdio.get_buffer(stdio.get_length()).get_string_from_utf8()
		var lines := chunk.replace("\r", "\n").split("\n", false)
		if not lines.is_empty():
			output.text = lines[-1].strip_edges()

	var stderr: FileAccess = uploadPipe['stderr']
	if stderr and stderr.get_length() > 0:
		var err_text := stderr.get_buffer(stderr.get_length()).get_string_from_utf8()
		if not err_text.is_empty():
			if not $VBoxContainer.has_node("Error"):
				isError = true
				var errorLabel := Label.new()
				errorLabel.name = 'Error'
				errorLabel.add_theme_color_override("font_color", Color.DARK_RED)
				$VBoxContainer.add_child(errorLabel)
			$VBoxContainer/Error.text += err_text

	if not OS.is_process_running(uploadPipe['pid']):
		get_cancel_button().hide()
		done = true
		if not isError and itchStatus.uploadedGames.has(channel):
			var info: PackedStringArray = itchStatus.uploadedGames.get(channel)
			if info.size() > 1:
				info.set(1, Time.get_datetime_string_from_system())
			else:
				info.append(Time.get_datetime_string_from_system())

func _on_canceled() -> void:
	if not uploadPipe.is_empty() and OS.is_process_running(uploadPipe['pid']):
		OS.kill(uploadPipe['pid'])
	queue_free()
