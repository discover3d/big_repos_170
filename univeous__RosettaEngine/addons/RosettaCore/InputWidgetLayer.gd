extends CanvasLayer
@onready var calculator:CalculatorInputGridUI = $CalculatorInputGridUI

var input_result := ""

func get_calculator_password(password:String) -> bool:
	calculator.clear()
	calculator.show()
	calculator.max_digit = password.length()
	await calculator.digit_entered
	calculator.hide()
	input_result = calculator.value
	return calculator.value == password


func show_calculator(max_digit: int) -> void:
	calculator.clear()
	calculator.show()
	calculator.max_digit = max_digit
	await calculator.digit_entered
	calculator.hide()
	input_result = calculator.value
