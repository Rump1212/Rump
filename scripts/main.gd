extends Spatial

const RESOURCE_SCRIPT = preload("res://scripts/resource_node.gd")

onready var status_label = $HUD/Status
onready var world = $World
onready var player = $Player

var elapsed = 0.0

func _ready():
    randomize()
    _build_ground()
    _spawn_resources()

func _process(delta):
    elapsed += delta
    if is_instance_valid(player):
        status_label.text = "WASTELAND  |  DAY %d\n%s" % [int(elapsed / 300.0) + 1, player.get_status_text()]

func _build_ground():
    var mesh_instance = $World/Ground/GroundMesh
    var plane = PlaneMesh.new()
    plane.size = Vector2(180, 180)
    var material = SpatialMaterial.new()
    material.albedo_color = Color(0.20, 0.31, 0.17)
    material.roughness = 1.0
    plane.material = material
    mesh_instance.mesh = plane
    var collision = PlaneShape.new()
    $World/Ground/GroundCollision.shape = collision

func _spawn_resources():
    for i in range(24):
        var x = rand_range(-45, 45)
        var z = rand_range(-45, 45)
        if Vector2(x, z).length() < 7:
            x += 12
        _make_resource(Vector3(x, 0, z), "wood" if i % 3 != 0 else "berries", i % 3 != 0)

    for i in range(18):
        var x = rand_range(-45, 45)
        var z = rand_range(-45, 45)
        _make_resource(Vector3(x, 0, z), "stone", false)

func _make_resource(pos, kind, is_tree):
    var node = StaticBody.new()
    node.set_script(RESOURCE_SCRIPT)
    node.resource_type = kind
    node.resource_amount = 5 if kind != "berries" else 3
    node.hits_required = 3
    node.collision_layer = 1
    node.translation = pos
    world.add_child(node)

    var collision = CollisionShape.new()
    if is_tree:
        var shape = CylinderShape.new()
        shape.radius = 0.65
        shape.height = 4.0
        collision.shape = shape
        collision.translation = Vector3(0, 2, 0)
    elif kind == "stone":
        var shape = SphereShape.new()
        shape.radius = 1.0
        collision.shape = shape
        collision.translation = Vector3(0, 0.8, 0)
    else:
        var shape = SphereShape.new()
        shape.radius = 0.65
        collision.shape = shape
        collision.translation = Vector3(0, 0.65, 0)
    node.add_child(collision)

    if is_tree:
        var trunk = MeshInstance.new()
        var trunk_mesh = CylinderMesh.new()
        trunk_mesh.top_radius = 0.35
        trunk_mesh.bottom_radius = 0.5
        trunk_mesh.height = 4.0
        trunk_mesh.material = _material(Color(0.27, 0.15, 0.07))
        trunk.mesh = trunk_mesh
        trunk.translation = Vector3(0, 2, 0)
        node.add_child(trunk)

        var leaves = MeshInstance.new()
        var leaf_mesh = SphereMesh.new()
        leaf_mesh.radius = 1.8
        leaf_mesh.height = 3.6
        leaf_mesh.material = _material(Color(0.12, 0.32, 0.10))
        leaves.mesh = leaf_mesh
        leaves.translation = Vector3(0, 4.5, 0)
        node.add_child(leaves)
    elif kind == "stone":
        var rock = MeshInstance.new()
        var rock_mesh = SphereMesh.new()
        rock_mesh.radius = 1.0
        rock_mesh.height = 1.5
        rock_mesh.material = _material(Color(0.38, 0.40, 0.42))
        rock.mesh = rock_mesh
        rock.translation = Vector3(0, 0.8, 0)
        rock.scale = Vector3(1.2, 0.8, 1.0)
        node.add_child(rock)
    else:
        var bush = MeshInstance.new()
        var bush_mesh = SphereMesh.new()
        bush_mesh.radius = 0.7
        bush_mesh.height = 1.2
        bush_mesh.material = _material(Color(0.25, 0.42, 0.12))
        bush.mesh = bush_mesh
        bush.translation = Vector3(0, 0.7, 0)
        node.add_child(bush)

func _material(color):
    var material = SpatialMaterial.new()
    material.albedo_color = color
    material.roughness = 1.0
    return material
