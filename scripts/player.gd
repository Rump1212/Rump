extends KinematicBody

const WALK_SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_FORCE = 5.5
const GRAVITY = 18.0
const MOUSE_SENSITIVITY = 0.0025

var velocity = Vector3.ZERO
var mouse_captured = false
var health = 100.0
var hunger = 100.0
var thirst = 100.0
var stamina = 100.0
var inventory = {"wood": 0, "stone": 0, "berries": 0}

onready var head = $Head
onready var camera = $Head/Camera
onready var interact_ray = $Head/Camera/InteractRay

func _ready():
    Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
    mouse_captured = true

func _input(event):
    if event is InputEventMouseMotion and mouse_captured:
        rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
        head.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
        head.rotation.x = clamp(head.rotation.x, deg2rad(-85), deg2rad(85))
    if event is InputEventKey and event.pressed and event.scancode == KEY_ESCAPE:
        mouse_captured = not mouse_captured
        Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if mouse_captured else Input.MOUSE_MODE_VISIBLE)
    if event.is_action_pressed("interact"):
        interact()

func _physics_process(delta):
    var input_dir = Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
    )
    var direction = (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    var speed = WALK_SPEED
    if Input.is_action_pressed("sprint") and stamina > 0.0 and input_dir.length() > 0.1:
        speed = SPRINT_SPEED
        stamina = max(0.0, stamina - 22.0 * delta)
    else:
        stamina = min(100.0, stamina + 14.0 * delta)
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = JUMP_FORCE
    velocity = move_and_slide(velocity, Vector3.UP)

func _process(delta):
    hunger = max(0.0, hunger - 0.12 * delta)
    thirst = max(0.0, thirst - 0.22 * delta)
    if hunger <= 0.0 or thirst <= 0.0:
        health = max(0.0, health - 2.0 * delta)

func interact():
    interact_ray.force_raycast_update()
    if interact_ray.is_colliding():
        var target = interact_ray.get_collider()
        if target and target.has_method("harvest"):
            var result = target.harvest()
            if result.size() > 0:
                inventory[result["item"]] = inventory.get(result["item"], 0) + result["amount"]

func get_status_text():
    return "HP: %d   Hunger: %d   Thirst: %d   Stamina: %d\nWood: %d   Stone: %d   Berries: %d\nWASD move | Shift sprint | Space jump | E gather | Esc mouse" % [
        int(health), int(hunger), int(thirst), int(stamina),
        inventory["wood"], inventory["stone"], inventory["berries"]
    ]
