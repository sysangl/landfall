extends Director
## Generates the World[br]
## - Terrain[br]
## - Biomes[br]
class_name ThreadedWorldDirector


@export var height_scale: float = 10

@export var chunk_side_length: int = 100
var chunk_size: Vector2i

@export var subdivides: int = 20

## noise size = chunk_size ** noise_scale
@export var noise_scale: int = -1

var thread: Thread
var mutex: Mutex
var semaphore: Semaphore

var chunk_queue:Array[Vector2i]

func _ready() -> void:
	priority = 11
	chunk_size = Vector2i(chunk_side_length, chunk_side_length)

	mutex = Mutex.new()
	semaphore = Semaphore.new()
	thread = Thread.new()

func run()->void:
	print('Running terrain generator')
	# start sthread

func _terrain_generator():
	pass