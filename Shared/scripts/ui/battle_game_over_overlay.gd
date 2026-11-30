### SCRIPT PURPOSE: Connects a reusable game-over overlay to a battle-specific failure message and retry/map callbacks.
### HOW TO EDIT: Edit the overlay scene for appearance; show_result receives the message and the functions that buttons should call.
### USED BY: res://Shared/scenes/ui/battle_game_over_fallback.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CanvasLayer: this base supplies the node/resource behavior used by the script.
extends CanvasLayer
### show_result: Displays result. Follow the statements below for the exact conditions and data changes.
### Inputs: reason: String, retry_text: String, retry: Callable, return_to_menu: Callable = Callable(). Callers supply these values; a value after = is the fallback when omitted.
func show_result(reason: String, retry_text: String, retry: Callable, return_to_menu: Callable = Callable()) -> void:
 ### Set layer to 100.
 layer = 100
 ### Set process_mode to Node.PROCESS_MODE_ALWAYS.
 process_mode = Node.PROCESS_MODE_ALWAYS
 ### Set $GameOverCenter/Panel/VBox/Label2.text to reason.
 $GameOverCenter/Panel/VBox/Label2.text = reason
 ### Local variable button starts as the scene node $GameOverCenter/Panel/VBox/Button (% uses a scene-unique name; $ uses a node path).
 var button: Button = $GameOverCenter/Panel/VBox/Button
 ### Set button.text to retry_text.
 button.text = retry_text
 ### Connect this signal to its callback: button.pressed.connect(retry). The callback runs when the event is emitted, not at connection time.
 button.pressed.connect(retry)
 ### Local variable menu starts as the scene node $GameOverCenter/Panel/VBox/Button2 (% uses a scene-unique name; $ uses a node path).
 var menu: Button = $GameOverCenter/Panel/VBox/Button2
 ### Set menu.visible to return_to_menu.is_valid(). This controls display visibility; hidden nodes are not automatically removed.
 menu.visible = return_to_menu.is_valid()
 ### Only run the indented branch when return_to_menu.is_valid():menu.pressed.connect(return_to_menu). Comparisons/and/or below decide eligibility.
 if return_to_menu.is_valid():menu.pressed.connect(return_to_menu)
 ### Run button.grab_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
 button.grab_focus()
