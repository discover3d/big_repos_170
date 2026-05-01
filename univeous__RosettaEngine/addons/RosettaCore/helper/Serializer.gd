class_name Serializer


enum FORMAT{Bin, Json}

static func to_dict(obj: Object) -> Dictionary:
	var dict: = {}
	for property in obj.get_property_list():
		if property.usage == PROPERTY_USAGE_SCRIPT_VARIABLE:
			if not obj[property.name] is Object:
				dict[property.name] = var_to_str(obj[property.name])
	
	return dict


static func save_dict(data:Dictionary, path:String, format: FORMAT):
	var file := FileAccess.open(path, FileAccess.WRITE)
	var err = file.get_error()
	if err != OK:
		push_error(err)
		return
	match format:
		FORMAT.Bin:
			file.store_var(data)
		FORMAT.Json:
			file.store_string(JSON.stringify(data, "\t"))


static func load_dict(path:String, format: FORMAT) -> Dictionary:
	var data = {}
	if !FileAccess.file_exists(path):
		push_error("%s not exist." % path)
		return {}
	
	var file = FileAccess.open(path, FileAccess.READ)
	var err = file.get_error()
	if err != OK:
		push_error(err)
		return {}

	var result
	match format:
		FORMAT.Json:
			result = JSON.parse_string(file.get_as_text())
		FORMAT.Bin:
			result = file.get_var()
	
	if not (result is Dictionary):
		return {}

	for key in result:
		data[key] = result[key]
	
	return data


static func save_obj(obj: Object, path: String, format: FORMAT):
	save_dict(to_dict(obj), path, format)


static func load_into_obj(path:String, format: FORMAT, target_obj: Object):
	var data = load_dict(path, format)
	for property in data:
		if property in target_obj:
#			var value = data[property]
#
#			if value is String:
#				var variant = str_to_var(value)
#				if typeof(target_obj[property]) == typeof(variant):
#					target_obj[property] = variant
#					continue
			
			target_obj[property] = str_to_var(data[property])
		else:
			push_error("%s not in %s." % [property, target_obj])
