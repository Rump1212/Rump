extends StaticBody

export(String) var resource_type = "wood"
export(int) var resource_amount = 5
export(int) var hits_required = 3

var hits_left = 3

func _ready():
    hits_left = hits_required

func harvest():
    if hits_left <= 0:
        return {}
    hits_left -= 1
    if hits_left <= 0:
        var reward = {"item": resource_type, "amount": resource_amount}
        queue_free()
        return reward
    return {}
