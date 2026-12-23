extends Node3D
class_name HealthComponent

signal damaged
signal destroyed(attack:Attack)

@export var max_health := 20.0
@export var current_health_override := -1.0
@export var heal_rate := 0.0
@export var free_on_kill := true

var alive := true
var health : float
var healing_timer : Timer
var heal_cooldown_timer : Timer

func _ready() -> void:
	if current_health_override>0:
		health = current_health_override
	else:
		health = max_health
		
	if heal_rate > 0:
		heal_cooldown_timer = Timer.new()
		heal_cooldown_timer.one_shot = true
		heal_cooldown_timer.autostart = false
		heal_cooldown_timer.wait_time = 5.0
		healing_timer = Timer.new()
		heal_rate = heal_rate / 100
		healing_timer.wait_time = 0.01
		healing_timer.one_shot = false
		healing_timer.connect('timeout', _heal_over_time)
		add_child(healing_timer)

func update():
	if current_health_override>0:
		health = current_health_override
	else:
		health = max_health

func damage(attack: Attack):
	health = snappedf(health-attack.attack_damage,0.1)
	if attack.attack_damage > 0:
		damaged.emit(attack)
	if health <= 0.05 and alive:
		alive = false
		if free_on_kill:
			get_parent().queue_free()
		else:
			destroyed.emit(attack)
	

func _heal_over_time():
	if health < max_health:
		health += heal_rate

func heal(healing: Heal):
	health = clampf(health + healing.heal_amount, 0.0, max_health)
