extends VBoxContainer

@onready var tc: TabContainer = $TabContainer
@onready var label: Label = $Label

var _structure_slot = preload("res://menus/build_menu/structure_slot.tscn")

var _tabs:Dictionary[StructureData.StructureType, ScrollContainer]

func _ready() -> void:
	_build_build_menu()

func _build_build_menu()->void:
	var structure_datas = StructureRegistry.list_structures()
	for sd in structure_datas:
		var tab:ScrollContainer = _tabs.get(sd.type, null)
		if not tab:
			tab =_generate_tab(sd.type)
		var slot:StructureSlotUI = _structure_slot.instantiate()
		tab.get_child(0).add_child(slot)
		slot.setup(sd)
		slot.slot_clicked.connect(_on_slot_clicked)

func _generate_tab(type:StructureData.StructureType)->ScrollContainer:
	var sc := ScrollContainer.new()
	var gc := GridContainer.new()
	gc.columns = 6
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.add_child(gc)
	tc.add_child(sc)
	tc.set_tab_title(tc.get_tab_count()-1, StructureData.StructureType.keys()[type].capitalize())
	_tabs[type] = sc
	return sc

func _on_slot_clicked(structure_data:StructureData):
	var m = ""
	for ma in structure_data.material_requirements:
		m+= "%s %s, " % [ma.resource.name, ma.quantity]
	label.text = m
	GlobalInput.b_selected_structure.emit(structure_data)
