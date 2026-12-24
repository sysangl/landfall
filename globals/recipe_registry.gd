extends Node

var _recipes: Dictionary

func _ready() -> void:
	print('Registering Recipes ----------------------------------------')
	_load_recipes("res://data/recipes/")
	
func _load_recipes(path:String):
	var dir = DirAccess.open(path)
	if dir == null:
		push_error("Recipe directory: '%s' does not exist" % path)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = path.path_join(file_name)
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_recipes(full_path)
		elif file_name.ends_with('.tres') or file_name.ends_with('.res'):
			var recipe = load(full_path)
			if recipe is RecipeData:
				if recipe.id == &"":
					push_warning("Recipe at %s has no ID, skipping" % full_path)
				elif _recipes.has(recipe.id):
					push_warning("Duplicate recipe ID %s" % recipe.id)
				else:
					print("Registered %s" % recipe.id)
					_recipes[recipe.id] = recipe
		file_name  = dir.get_next()
	
	dir.list_dir_end()

func get_recipe(id:StringName)->RecipeData:
	return _recipes.get(id, null)
	
func list_recipes()->Array[RecipeData]:
	var result:Array[RecipeData] = []
	for sd in _recipes.values():
		result.append(sd)
	return result

func filter_recipes_by_input(recipes:Array[RecipeData], resources:Array[StringName])->Array[RecipeData]:
	return recipes.filter(recipe_contains_all_inputs.bind(resources))

func filter_recipes_by_output(recipes:Array[RecipeData],resource:StringName)->Array[RecipeData]:
	return recipes.filter(recipe_contains_all_outputs.bind(resource))

func any_recipe_contain_all_inputs(recipes:Array[RecipeData], resources:Array[StringName])->bool:
	return recipes.any(recipe_contains_all_inputs.bind(resources))

func recipe_contains_all_inputs(recipe:RecipeData, resources:Array[StringName])->bool:
	var recipe_inputs = []
	for ra in recipe.item_input:
		recipe_inputs.append(ra.resource.id)
	for r in resources:
		if r not in recipe_inputs:
			return false
	return true

func recipe_contains_all_outputs(recipe:RecipeData, resource:StringName)->bool:
	var recipe_outputs = []
	for ra in recipe.item_output:
		recipe_outputs.append(ra.resource.id)
	return resource in recipe_outputs
	
