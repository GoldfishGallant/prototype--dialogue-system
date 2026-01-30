extends Sprite2D

@onready var interaction_area: InteractionArea = $InteractionArea
@onready var textbox = $"../Textbox"

@export var ref_file: String = ""

@export var OBJ_Tree: String = ""
@export var dialogue_keys: Array = ["Default", ""]


var dialogue = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_area.interact = Callable(self, "_on_interact")


func _on_interact():
	var file = FileAccess.open("res://Assets/dialogue/wood_sign.json", FileAccess.READ) #FileAccess Object created
	var dialogue = JSON.parse_string(file.get_as_text()) #Parse the text of the file thru as JSON

	#CONDITIONAL CHECKS AGAINST PLAYER CHARACTER
	#for condition in conditionals:
	#	do something
	#	
	
	#Lookup dialogue in JSON file via keys
	for key in dialogue_keys:
		if key not in dialogue[OBJ_Tree]: #Check for matching dialogue keys under the index of the objects name
			continue
		else:
			for line in dialogue[OBJ_Tree][key]["Text"]: #Read and queue text indexed from the dialogue key
					textbox.queue_text(line)
			
			print("Looking for prompts at key: " + key)
			
			if "Prompts" in dialogue[OBJ_Tree][key]: #Check for prompts against this dialogue key
				
				print("PROMPTS FOUND")
				
				if textbox.prompt_queue.is_empty():
					var prompt_data = dialogue[OBJ_Tree][key]["Prompts"] #Store prompts from JSON as a var
					textbox.queue_prompt(prompt_data) 
					
					await(textbox.choice_made)
					
					dialogue_keys.append_array(textbox.get_selected_keys())
					
			
			print("Checking temporary status of key: " + key)
			#Check if a dialogue key is temporary or not. Remove it after the cycle if it is.
			var temporary = dialogue[OBJ_Tree][key]["Temporary"]
			if temporary == "True":
				print("Key Erased: ")
				dialogue_keys.erase(key)
			
			
			
			print("Looking for object changes at key: " + key)
			#Checks for complex object changes, switching to a new dialogue tree is most common.
			if "Object Changes" in dialogue[OBJ_Tree][key]:
				
				print("OBJECT CHANGES FOUND")
				
				dialogue_keys = ["Default"]
				
				var changes = dialogue[OBJ_Tree][key]["Object Changes"]
				OBJ_Tree = changes["NewTree"]
				dialogue_keys.append_array(changes["NewKeys"])
				
				print(OBJ_Tree)
				
			
			
	print("Finished Loop")
	print("Dialogue Keys: "+ str(dialogue_keys))
	
			
	#Just print it all

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
