extends Resource
class_name RecipeData

@export var id:StringName = &""
@export var item_input:Array[ResourceAmount] = []
@export var fluid_input:Array[ResourceAmount] = []
@export var nonmaterial_input:Array[ResourceAmount] = []
@export var item_output:Array[ResourceAmount] = []
@export var fluid_output:Array[ResourceAmount] = []
@export var nonmaterial_output:Array[ResourceAmount] = []
@export var time_to_produce:float = 1.0
