extends Sprite2D

@onready var prompts = $"../MarginContainer/Prompts".get_children()
@onready var textbox = $"../.."

var index = 0
var cursorx_offset = 0

var selector_width = self.texture.get_width() * self.scale.x



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(selector_width)
	hide_selector()
	pass # Replace with function body.

func hide_selector():
	visible = false
	pass
	
func show_selector():
	index = -1
	move_selector(1)
	visible = true
	pass


func move_selector(direction):
	index = (index + direction) % prompts.size()
	if prompts[index].text != "":
		pass
	else:
		index = (index + direction) % prompts.size()


	#Collect font size and text width data for selector offset
	var current_opt = prompts[index]
	var font = current_opt.get_theme_font("font")
	var text_width = font.get_string_size(current_opt.text, current_opt.horizontal_alignment, -1, current_opt.get_theme_font_size("font_size"))


	#print("OptPosition: " + str(current_opt.global_position.x))
	#print("Selector Pre Pos: "+ str(global_position.x))
	# Position indicator to the right of the text
	global_position.x = current_opt.global_position.x + text_width.x + selector_width
	#print("Selector Post Pos: "+ str(global_position.x))
	#print("Txt Width: " + str(text_width.x))


	#print(text_width)




func get_current_selection():
	return(prompts[index].text)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if textbox.current_state == textbox.State.PROMPTING:
		if Input.is_action_just_pressed("Left"):
			move_selector(-1)
		if Input.is_action_just_pressed("Right"):
			move_selector(1)
	
