class_name UIHelper
extends Node

@export var SimpleLabelSmall:PackedScene
@export var VMenuObj: PackedScene


func create_simple_label(text := "", text_size := Defs.label_font_size.MEDIUM):
	var label
	match text_size:
		Defs.label_font_size.SMALL:
			label = SimpleLabelSmall.instantiate()
		Defs.label_font_size.MEDIUM:
			label = SimpleLabelSmall.instantiate()
		Defs.label_font_size.BIG:
			label = SimpleLabelSmall.instantiate()
	if text != "": label.text = text
	return label

func create_vmenu(labels: Array, options := {}):
	# var size = options.get("font_size", "medium")
	var v_menu = VMenuObj.instantiate()
	v_menu.init(labels, options)
	return v_menu


#func create_backlog():
#	return BacklogObj.instantiate()
