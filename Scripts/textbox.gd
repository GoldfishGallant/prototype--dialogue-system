extends CanvasLayer

const text_read_rate = 0.05
var tween: Tween

@onready var textbox_container = $TextboxContainer
@onready var start_symbol = $TextboxContainer/MarginContainer/StandardText/Start
@onready var end_symbol = $TextboxContainer/MarginContainer/StandardText/End
@onready var dialogue = $TextboxContainer/MarginContainer/StandardText/Text
@onready var prompt_containers = $TextboxContainer/MarginContainer/Prompts.get_children()
@onready var selector = $TextboxContainer/Selector


@onready var player = $"../Player"

signal choice_made

enum State {
	READY,
	READING,
	PROMPTING,
	FINISHED
}

var current_state = State.READY
var text_queue = []
var prompt_queue = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide_textbox()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	match current_state:
		State.READY:
			if !text_queue.is_empty():
				display_text()
			elif !prompt_queue.is_empty():
				display_prompt()
			else:
				hide_textbox()
				player.can_move=true
				InteractionManager.can_interact=true
		State.READING:
			player.can_move = false
			InteractionManager.can_interact=false
			if Input.is_action_just_pressed("ui_accept"):
				dialogue.visible_ratio = 1.0
				tween.kill()
				change_state(State.FINISHED)
		State.PROMPTING:
			if Input.is_action_just_pressed("ui_accept"):
				emit_signal("choice_made")
				change_state(State.READY)
			pass
				
		State.FINISHED:
			if Input.is_action_just_pressed("ui_accept"):
				change_state(State.READY)


func queue_text(next_text):
	text_queue.push_back(next_text)

func queue_prompt(next_prompt):
	prompt_queue.push_back(next_prompt)


func hide_textbox():
	start_symbol.text = ""
	end_symbol.text = ""
	dialogue.text = ""
	if current_state != State.PROMPTING:
		textbox_container.hide()

func show_textbox():
	if current_state != State.PROMPTING:
		start_symbol.text = "*"
		selector.hide_selector()
		for container in prompt_containers:
			container.text = ""
	textbox_container.show()


func clear_prompts():
	for prompt_container in prompt_containers:
		prompt_container.text = ""


func display_text():
	var next_text = text_queue.pop_front()
	dialogue.text = next_text
	dialogue.visible_ratio = 0.0
	change_state(State.READING)
	show_textbox() 
	tween = get_tree().create_tween()
	tween.tween_property(dialogue, "visible_ratio", 1, len(next_text) * text_read_rate)
	tween.connect("finished", on_tween_finished)
	
func display_prompt():
	change_state(State.PROMPTING)
	hide_textbox()
	
	#Extract options from the prompt data related to current dialogue key. 
	var options = []
	for prompt in prompt_queue[0]:
		options.append(prompt["Option"])
		
	#Fill On-Screen containers with above options
	for i in range(min(len(options), len(prompt_containers))):
		prompt_containers[i].text = options[i]
		
	show_textbox()
	selector.show_selector()



func get_selected_keys():
	var active_prompt = prompt_queue.pop_front()
	var selection = selector.get_current_selection()
	
	for option in active_prompt:
		if option["Option"] != selection:
			continue
		else:
			return option["NextKeys"]
			
	pass

func on_tween_finished():
	end_symbol.text = ""
	change_state(State.FINISHED)
	
func change_state(next_state):
	current_state = next_state
	match current_state:
		State.READY:
			pass
		State.READING:
			pass
		State.PROMPTING:
			pass
		State.FINISHED:
			pass
