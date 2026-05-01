extends TextureButton

export var btn_name: String = "Iniciar"

func _ready() -> void:
	$label.text = btn_name

func _on_btn_carrot_pressed() -> void:
	$animation.play("bite")

func _on_btn_carrot_mouse_entered() -> void:
	if $animation.current_animation == "bite":
		return
	$animation.play("hover")

func _on_btn_carrot_mouse_exited() -> void:
	if $animation.current_animation == "bite":
		return
	$animation.play("RESET")
