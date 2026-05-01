class_name Stopwatch

var start_time := 0.0
var elapsed_seconds: float:
	get:
		return Time.get_unix_time_from_system() - start_time


func start():
	start_time = Time.get_unix_time_from_system()


