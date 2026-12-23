extends dialogs

#each dialog is formated in a way such as its a list of lists
#first item in the list is REQUIRED prerequisite events, if its not met, event cant trigger and focus on the next available triggerable event
#then followed by a list of until it terminates
#index, speaker, in position(which speaker are they), (dialog), emotion, trust_gain, next_dialog_index, audiofilepath, then if there are options ignore next dialog index even if it has a value, instead ["option1_text", trust_gain, next_dialog_index, "option2_text", trust_gain, next_dialog_index]

func _ready():
	locname = "adminbldg"
	# The resource-backed intro replaces the earlier two-line legacy test.
	event_priority = ["intro"]
