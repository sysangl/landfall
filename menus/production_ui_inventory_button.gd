extends TextureButton

var resource_name:String
var resource_amount:int

func _ready() -> void:
	$Name.text = resource_name.capitalize()
	$Amount.text = str(resource_amount)

func update_amount(amount):
	resource_amount = amount
	$Amount.text = str(amount)
