extends Node2D

# Ember Street — Playtest 04
# Original prototype. Essence weights and names are game-design placeholders,
# not canonical HWFWM rarity probabilities or a complete canon catalogue.

const W := 960.0
const H := 540.0
const ESSENCES := [
    {"name":"AQUA","rarity":"FIRST ORDER","weight":10,"color":Color("#55cfff"),"attribute":"Flow / Adaptation"},
    {"name":"PYROS","rarity":"FIRST ORDER","weight":10,"color":Color("#ff783b"),"attribute":"Transformation / Combustion"},
    {"name":"ANEMOS","rarity":"FIRST ORDER","weight":10,"color":Color("#b9f4d9"),"attribute":"Movement / Breath"},
    {"name":"TERRA","rarity":"FIRST ORDER","weight":10,"color":Color("#c49a67"),"attribute":"Formation / Stability"},
    {"name":"METALLUM","rarity":"FIRST ORDER","weight":10,"color":Color("#c5d7e8"),"attribute":"Structure / Refinement"},
    {"name":"VIRIDITAS","rarity":"FIRST ORDER","weight":10,"color":Color("#7ee06d"),"attribute":"Vitality / Growth"},
    {"name":"RUBEDO","rarity":"FIRST ORDER","weight":10,"color":Color("#e96b57"),"attribute":"Bestial Life / Instinct"},
    {"name":"ALBEDO","rarity":"FIRST ORDER","weight":10,"color":Color("#d5dfff"),"attribute":"Lunar / Receptive"},
    {"name":"NIGREDO","rarity":"FIRST ORDER","weight":10,"color":Color("#b38acb"),"attribute":"Decay / Decomposition"},
    {"name":"CITRINITAS","rarity":"FIRST ORDER","weight":10,"color":Color("#ffe27a"),"attribute":"Solar / Radiant"}
]
var state := "menu"
var intro_time := 0.0
var reveal_time := 0.0
var intro_phase := 0
var essence: Dictionary = {}
var player := Vector2(480, 330)
var facing := Vector2.RIGHT
var stamina := 100.0
var health := 100.0
var attack_time := 0.0
var dodge_time := 0.0
var shift_was_down := false
var attack_cooldown := 0.0
var enemy_pos := Vector2(690, 330)
var enemy_hp := 60.0
var enemy_state := "approach"
var enemy_windup := 0.0
var enemy_cooldown := 1.0
var hit_flash := 0.0
var animation_time := 0.0
var message := "A presence stirs in the street."
var message_time := 3.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    set_process(true)

func _process(delta: float) -> void:
    if state == "intro":
        intro_time += delta
        if intro_time < 8.0:
            intro_phase = 0
        elif intro_time < 9.0:
            intro_phase = 1
        elif intro_time < 11.2:
            intro_phase = 2
        else:
            state = "reveal"
            reveal_time = 0.0
            essence = _roll_essence()
        queue_redraw()
        return
    if state == "reveal":
        reveal_time += delta
        queue_redraw()
        return
    if state != "game":
        queue_redraw()
        return
    _update_game(delta)
    queue_redraw()

func _update_game(delta: float) -> void:
    animation_time += delta
    attack_time = maxf(0.0, attack_time - delta)
    dodge_time = maxf(0.0, dodge_time - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    hit_flash = maxf(0.0, hit_flash - delta)
    message_time = maxf(0.0, message_time - delta)
    stamina = minf(100.0, stamina + 17.0 * delta)

    var move := Vector2(
        float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
        float(Input.is_action_pressed("move_down")) - float(Input.is_action_pressed("move_up"))
    )
    if move.length() > 1.0:
        move = move.normalized()
    if move.length() > 0.05:
        facing = move.normalized()
    var shift_down := Input.is_key_pressed(KEY_SHIFT)
    if shift_down and not shift_was_down and stamina >= 28.0 and dodge_time <= 0.0:
        stamina -= 28.0
        dodge_time = 0.22
    shift_was_down = shift_down
    if dodge_time > 0.0:
        player += facing * 440.0 * delta
    else:
        player += move * 170.0 * delta
    player.x = clampf(player.x, 70.0, 890.0)
    player.y = clampf(player.y, 85.0, 475.0)

    if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
        attack_time = 0.22
        attack_cooldown = 0.48
        if enemy_hp > 0.0 and player.distance_to(enemy_pos) < 105.0 and facing.dot((enemy_pos-player).normalized()) > 0.25:
            enemy_hp = maxf(0.0, enemy_hp - 22.0)
            message = "A clean hit. The creature recoils."
            message_time = 1.5
            if enemy_hp <= 0.0:
                message = "Threat defeated. Loot is ready to claim."
                message_time = 4.0

    if enemy_hp > 0.0:
        var to_player := player - enemy_pos
        var distance := to_player.length()
        if enemy_windup > 0.0:
            enemy_windup -= delta
            if enemy_windup <= 0.0:
                if distance < 88.0 and dodge_time <= 0.0:
                    health = maxf(0.0, health - 14.0)
                    hit_flash = 0.18
                    message = "You are struck. Create distance or dodge the tell."
                    message_time = 2.0
                enemy_cooldown = 1.15
                enemy_state = "approach"
        elif enemy_cooldown > 0.0:
            enemy_cooldown -= delta
        elif distance < 88.0:
            enemy_windup = 0.72
            enemy_state = "windup"
        else:
            enemy_pos += to_player.normalized() * 62.0 * delta
    if health <= 0.0:
        state = "defeat"

func _roll_essence() -> Dictionary:
    var total := 0
    for item in ESSENCES:
        total += int(item.weight)
    var roll := rng.randi_range(1, total)
    for item in ESSENCES:
        roll -= int(item.weight)
        if roll <= 0:
            return item
    return ESSENCES[0]

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _click()
    if event is InputEventKey and event.pressed and not event.echo:
        if state == "menu" and event.keycode in [KEY_ENTER, KEY_SPACE]:
            _start_intro()
        elif state == "reveal" and reveal_time > 2.2 and event.keycode in [KEY_ENTER, KEY_SPACE]:
            state = "game"
            message = "Essence bonded. Something has noticed you."
            message_time = 3.0
        elif state == "defeat" and event.keycode == KEY_R:
            _reset_game()

func _click() -> void:
    if state == "menu":
        _start_intro()
    elif state == "reveal" and reveal_time > 2.2:
        state = "game"
        message = "Essence bonded. Something has noticed you."
        message_time = 3.0
    elif state == "game" and enemy_hp <= 0.0 and player.distance_to(enemy_pos) < 115.0:
        message = "You claim a monster core and a handful of spirit coins."
        message_time = 3.0

func _start_intro() -> void:
    state = "intro"
    intro_time = 0.0
    intro_phase = 0

func _reset_game() -> void:
    state = "game"
    player = Vector2(480, 330)
    enemy_pos = Vector2(690, 330)
    enemy_hp = 60.0
    health = 100.0
    stamina = 100.0
    enemy_windup = 0.0
    enemy_cooldown = 1.0

func _draw() -> void:
    if state == "menu":
        _draw_menu()
    elif state == "intro":
        _draw_intro()
    elif state == "reveal":
        _draw_reveal()
    elif state == "game":
        _draw_game()
    elif state == "defeat":
        _draw_game()
        draw_rect(Rect2(0,0,W,H),Color(0,0,0,0.78))
        _center("YOU HAVE FALLEN",230,32,Color("#e8e8e8"))
        _center("Press R to try again",280,16,Color("#91b9a3"))

func _draw_menu() -> void:
    draw_rect(Rect2(0,0,W,H),Color("#030806"))
    for i in range(24):
        var y := 32.0 + i * 20.0
        draw_line(Vector2(40,y),Vector2(920,y),Color(0.12,0.5,0.25,0.10),1)
    _center("EMBER STREET",178,38,Color("#63ff8b"))
    _center("A WORLD HAS JUST AWAKENED",224,13,Color("#7fae8a"))
    _center("> SYSTEM INITIALISATION READY",330,17,Color("#45df75"))
    _center("PRESS ENTER OR CLICK TO BEGIN",390,14,Color("#b1d5b9"))
    _center("PLAYTEST 04  •  GODOT 4  •  ORIGINAL PROTOTYPE",490,10,Color("#52735b"))

func _draw_intro() -> void:
    draw_rect(Rect2(0,0,W,H),Color.BLACK)
    if intro_phase == 0:
        var speed := clampf(intro_time / 7.8,0.1,1.0)
        var lines := [
            "INITIALISING WORLD SERVICES...",
            "LOADING PLANETARY PARAMETERS",
            "MAGICAL DENSITY: UNKNOWN",
            "LOCAL ENVIRONMENT: EARTH",
            "AWAKENING PROTOCOL: ACTIVE",
            "SOUL SIGNATURE DETECTED",
            "ESTABLISHING SYSTEM CONNECTION..."
        ]
        var visible_count := int(intro_time * (1.5 + speed * 7.0))
        for i in range(13):
            var line := lines[i % lines.size()] if i < visible_count else ""
            if intro_time > 3.2 and i % 3 == 1:
                line = _glyph_line(i, int(intro_time*8.0))
            draw_string(ThemeDB.fallback_font,Vector2(54,70+i*27),line,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#55ff78"))
        draw_string(ThemeDB.fallback_font,Vector2(54,468),"PROCESS RATE: "+str(int(100+intro_time*240))+"%",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#36bd61"))
        draw_rect(Rect2(54,485,850,4),Color("#183b24"))
        draw_rect(Rect2(54,485,850.0*speed,4),Color("#4cff77"))
    elif intro_phase == 1:
        draw_rect(Rect2(0,0,W,H),Color.BLACK)
    else:
        var t := clampf((intro_time-9.0)/2.2,0.0,1.0)
        var center := Vector2(480,270)
        draw_circle(center,20+t*270,Color(0.8,0.94,1.0,0.08))
        draw_circle(center,10+t*110,Color(0.88,0.97,1.0,0.22))
        draw_circle(center,4+t*24,Color("#ffffff"))
        _center("A NEW LIGHT TAKES FORM",480,13,Color(0.75,0.9,1.0,t))

func _glyph_line(row: int, tick: int) -> String:
    var glyphs := ["⌖","⟁","⌬","⟟","⧖","⟊","⟒","⟟","⧫","⋔","⟡","⟐"]
    var out := ""
    for i in range(46):
        out += glyphs[(i*7+row*3+tick)%glyphs.size()]+" "
    return out

func _draw_reveal() -> void:
    draw_rect(Rect2(0,0,W,H),Color("#02050b"))
    var c: Color = essence.get("color",Color.WHITE)
    var materialise := clampf(reveal_time / 2.2,0.0,1.0)
    var ease := 1.0 - pow(1.0 - materialise,3.0)
    var pulse := (1.0 + sin(Time.get_ticks_msec() * 0.003) * 0.07) * ease
    for i in range(3):
        var radius := 145.0 - i * 32.0
        draw_arc(Vector2(480,190),radius,0.0,TAU,72,Color(c,0.12 + i * 0.07),1.5)
    # Floating essence motes orbit the awakening sigil.
    for i in range(18):
        var angle := float(i) * TAU / 18.0 + Time.get_ticks_msec() * 0.00025
        var radius := (62.0 + float(i % 3) * 13.0) * maxf(ease,0.08)
        draw_circle(Vector2(480,190) + Vector2(cos(angle),sin(angle)) * radius,2.0,c)
    # The Essence condenses into a suspended, faceted crystal.
    var center := Vector2(480,190)
    var tilt := sin(Time.get_ticks_msec() * 0.0007) * 0.08
    var crystal := PackedVector2Array([
        center + Vector2(0,-78) * pulse,
        center + Vector2(43, -27).rotated(tilt) * pulse,
        center + Vector2(34, 51).rotated(tilt) * pulse,
        center + Vector2(0, 69) * pulse,
        center + Vector2(-34, 51).rotated(tilt) * pulse,
        center + Vector2(-43, -27).rotated(tilt) * pulse
    ])
    draw_colored_polygon(crystal,c.darkened(0.48))
    draw_colored_polygon(PackedVector2Array([crystal[0],crystal[1],crystal[3],crystal[5]]),c)
    draw_colored_polygon(PackedVector2Array([crystal[1],crystal[2],crystal[3]]),c.lightened(0.28))
    draw_colored_polygon(PackedVector2Array([crystal[5],crystal[4],crystal[3]]),c.darkened(0.22))
    draw_polyline(crystal + PackedVector2Array([crystal[0]]),c.lightened(0.35),2.0,true)
    draw_line(center+Vector2(0,-46),center+Vector2(0,49),Color.WHITE,1.5)
    draw_line(center+Vector2(-18,-14),center+Vector2(16,22),Color(1,1,1,0.7),1.0)
    draw_circle(center,5.0,Color.WHITE)
    draw_rect(Rect2(135,285,690,155),Color(0.02,0.08,0.16,0.96))
    draw_rect(Rect2(135,285,690,155),c,false,2)
    _center("SYSTEM MESSAGE  /  BONDING COMPLETE",315,15,Color("#7fcaff"))
    _center("YOUR FIRST ORDER ESSENCE",345,12,Color("#b6d9ff"))
    _center(str(essence.get("name","UNKNOWN")),382,27,c)
    _center(str(essence.get("attribute","—")),410,13,Color("#d8e8f5"))
    _center("FIRST ORDER ESSENCE  •  CRYSTALLISED / BONDED",462,10,Color("#819bb5"))
    _center("PRESS ENTER OR CLICK TO CONTINUE" if reveal_time > 2.2 else "ESSENCE COALESCING...",505,12,Color("#8ac8ff"))

func _draw_game() -> void:
    draw_rect(Rect2(0,0,W,H),Color("#17231d"))
    # neighbourhood lots and sidewalks
    draw_rect(Rect2(0,0,W,115),Color("#26372a"))
    draw_rect(Rect2(0,420,W,120),Color("#26372a"))
    for x in [45,350,665]:
        _house(Vector2(x,12))
        _house(Vector2(x,425))
    draw_rect(Rect2(0,170,W,205),Color("#34373a"))
    draw_rect(Rect2(0,145,W,25),Color("#777267"))
    draw_rect(Rect2(0,375,W,25),Color("#777267"))
    for x in range(20,960,90):
        draw_rect(Rect2(x,269,42,3),Color("#b8ad88",0.6))
    # street details
    for x in [160,480,800]:
        draw_circle(Vector2(x,155),36,Color("#e4a74c",0.06))
        draw_line(Vector2(x,130),Vector2(x,165),Color("#282a29"),4)
        draw_circle(Vector2(x,128),5,Color("#ffd17c"))
    for i in range(18):
        var px := float((i*137+31)%930+15)
        var py := float((i*71+27)%400+75)
        draw_circle(Vector2(px,py),2.5,Color("#9b8d63",0.55))
    # corrupted crystal patch
    for i in range(7):
        var q := Vector2(840+i*9,205+(i%2)*8)
        draw_colored_polygon(PackedVector2Array([q,q+Vector2(5,-22-(i%3)*6),q+Vector2(13,0)]),Color("#9e4bd0"))
    # enemy and telegraph
    if enemy_hp > 0.0:
        if enemy_state == "windup":
            draw_circle(enemy_pos,54,Color("#ff5533",0.15))
            draw_arc(enemy_pos,48,0,TAU,36,Color("#ff6c48"),3)
        _draw_shade_stalker(enemy_pos)
        draw_rect(Rect2(enemy_pos.x-22,enemy_pos.y-30,44,5),Color("#171717"))
        draw_rect(Rect2(enemy_pos.x-22,enemy_pos.y-30,44*enemy_hp/60.0,5),Color("#d75b62"))
    else:
        draw_circle(enemy_pos,14,Color("#8e4aab",0.35))
    # player
    _draw_player_sprite(player)
    if attack_time > 0.0:
        draw_arc(player+facing*25,35,-1.2,1.2,20,Color("#fff0b0"),5)
    # HUD
    draw_rect(Rect2(16,14,240,66),Color(0.02,0.04,0.05,0.85))
    draw_string(ThemeDB.fallback_font,Vector2(28,35),"HEALTH",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#e6b1b1"))
    draw_rect(Rect2(92,25,145,9),Color("#422a2b"))
    draw_rect(Rect2(92,25,145*health/100.0,9),Color("#d95c65"))
    draw_string(ThemeDB.fallback_font,Vector2(28,58),"STAMINA",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#b4d9c3"))
    draw_rect(Rect2(92,48,145,9),Color("#263b31"))
    draw_rect(Rect2(92,48,145*stamina/100.0,9),Color("#67d99b"))
    draw_rect(Rect2(700,14,244,52),Color(0.02,0.04,0.05,0.85))
    draw_string(ThemeDB.fallback_font,Vector2(714,35),str(essence.get("name","ESSENCE")),HORIZONTAL_ALIGNMENT_LEFT,-1,12,essence.get("color",Color.WHITE))
    draw_string(ThemeDB.fallback_font,Vector2(714,54),"WASD MOVE  •  SPACE ATTACK  •  SHIFT DODGE",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#d5e4dc"))
    if message_time > 0.0:
        draw_rect(Rect2(170,465,620,42),Color(0.01,0.03,0.04,0.82))
        _center(message,491,12,Color("#e0f0e6"))
    if enemy_hp <= 0.0:
        _center("CLICK NEAR THE REMAINS TO CLAIM LOOT",438,11,Color("#f2d9a2"))


# Original pixel-silhouette sprites, designed to be replaced by authored atlas frames.
# The shade-stalker is an original encounter, not a named HWFWM canon creature.
func _draw_player_sprite(p: Vector2) -> void:
    var step := int(animation_time * 9.0) % 4
    var bob := [-1, 0, 1, 0][step] if facing.length() > 0.05 else 0
    var cloth := Color("#8fe5d4") if dodge_time <= 0.0 else Color("#d5ffff")
    if hit_flash > 0.0:
        cloth = Color("#ff5d5d")
    draw_rect(Rect2(p.x-7,p.y+7,14,3),Color("#080b09",0.6))
    draw_rect(Rect2(p.x-5,p.y+1+bob,4,7),Color("#344052"))
    draw_rect(Rect2(p.x+1,p.y+1-bob,4,7),Color("#344052"))
    draw_rect(Rect2(p.x-6,p.y+6+bob,5,3),Color("#292a32"))
    draw_rect(Rect2(p.x+1,p.y+6-bob,5,3),Color("#292a32"))
    draw_rect(Rect2(p.x-6,p.y-7+bob,12,12),cloth)
    draw_rect(Rect2(p.x-7,p.y-5+bob,3,7),Color("#263b4a"))
    draw_rect(Rect2(p.x+4,p.y-5+bob,3,7),Color("#263b4a"))
    draw_rect(Rect2(p.x-5,p.y-9+bob,10,3),Color("#bd9a58"))
    draw_rect(Rect2(p.x-4,p.y-15+bob,8,7),Color("#d6a77f"))
    draw_rect(Rect2(p.x-5,p.y-16+bob,10,4),Color("#302a32"))
    draw_rect(Rect2(p.x-4,p.y-18+bob,8,3),Color("#4b342b"))
    draw_rect(Rect2(p.x-6,p.y-12+bob,2,4),Color("#4b342b"))
    draw_rect(Rect2(p.x+2,p.y-12+bob,2,2),Color("#29232a"))
    draw_rect(Rect2(p.x+4,p.y-1+bob,3,4),Color("#79553a"))
    if attack_time > 0.0:
        draw_rect(Rect2(p.x+8,p.y-9,3,12),Color("#d7dce0"))
        draw_rect(Rect2(p.x+10,p.y-12,2,5),Color("#f3e6c4"))

func _draw_shade_stalker(p: Vector2) -> void:
    var bob := int(sin(animation_time * 7.0) * 1.5)
    draw_rect(Rect2(p.x-10,p.y+7,20,3),Color("#090c0a",0.55))
    draw_rect(Rect2(p.x-8,p.y-3+bob,16,11),Color("#292b38"))
    draw_rect(Rect2(p.x-10,p.y-1+bob,5,9),Color("#20232d"))
    draw_rect(Rect2(p.x+5,p.y-1+bob,5,9),Color("#20232d"))
    draw_rect(Rect2(p.x-7,p.y-10+bob,14,9),Color("#45475a"))
    draw_rect(Rect2(p.x-6,p.y-13+bob,12,6),Color("#252737"))
    draw_rect(Rect2(p.x-5,p.y-10+bob,10,6),Color("#b8b6a3"))
    draw_rect(Rect2(p.x-4,p.y-8+bob,2,2),Color("#ffb36a"))
    draw_rect(Rect2(p.x+2,p.y-8+bob,2,2),Color("#ffb36a"))
    draw_rect(Rect2(p.x-8,p.y+5+bob,5,4),Color("#171923"))
    draw_rect(Rect2(p.x+3,p.y+5-bob,5,4),Color("#171923"))
    if enemy_state == "windup":
        draw_arc(p,16,0.0,TAU,32,Color("#ff805b"),2.0)
        draw_circle(p+Vector2(0,-18),2,Color("#ff986a"))

func _house(pos: Vector2) -> void:
    draw_rect(Rect2(pos.x,pos.y,220,88),Color("#51483f"))
    draw_rect(Rect2(pos.x-8,pos.y+18,236,70),Color("#65574a"))
    draw_colored_polygon(PackedVector2Array([pos+Vector2(-12,18),pos+Vector2(110,-8),pos+Vector2(232,18)]),Color("#302f36"))
    for wx in [32,166]:
        draw_rect(Rect2(pos.x+wx,pos.y+38,22,24),Color("#f2bd70"))
    draw_rect(Rect2(pos.x+96,pos.y+48,28,40),Color("#29221f"))

func _center(text: String, y: float, size: int, color: Color) -> void:
    var font := ThemeDB.fallback_font
    var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
    draw_string(font,Vector2((W-width)/2.0,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
