### SCRIPT PURPOSE: Draws a nutrition gauge inside a food silhouette while keeping the existing bar update/lock animation API.
### HOW TO EDIT: Edit Silhouette Size, colors, outline and alpha threshold in the bar scene. The shader fills the shape; level3_monster_nutrition_ui.gd chooses the food texture.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn, res://Level3/scenes/ui/food_silhouette_bar.tscn, res://Level3/scenes/ui/nutrition_bars.tscn, res://Level3/scenes/ui/student_nutrition_ui.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Run this script in the editor too, so Inspector/preview changes can update before Play. Editor guards below prevent gameplay work while editing.
@tool
### Inherit "res://Level3/scripts/ui/pixel_nutrition_bar.gd": this base supplies the node/resource behavior used by the script.
extends "res://Level3/scripts/ui/pixel_nutrition_bar.gd"
## Retains the nutrition/lock/tween API; draws a food-shaped gauge instead of metal.
### Inspector heading @export_group("Food Silhouette"). This organizes fields; it does not change their values or gameplay.
@export_group("Food Silhouette")
### food_texture: Food shape texture/AtlasTexture used as the gauge mask; the shader ignores its original RGB colors.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_texture: Texture2D:
 ### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
 set(value):
  ### Set food_texture to value.
  food_texture=value
  ### Request another _draw call so changed drawing values become visible.
  queue_redraw()
### silhouette_size: Food-gauge drawing size in pixels; keep the UI column sizes compatible.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var silhouette_size := Vector2(32,40)
### empty_color: Color of the unfilled food-gauge area.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var empty_color := Color(0.10,0.14,0.17,0.90)
### outline_color: Normal food-gauge outline color.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var outline_color := Color(0.04,0.07,0.08,1.0)
### warning_outline_color: Food-gauge outline color used for a warning state.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var warning_outline_color := Color(1.0,0.55,0.22,1.0)
### alpha_threshold: Minimum source alpha counted as solid silhouette; higher values discard fainter edge pixels.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.01,0.9,0.01) var alpha_threshold: float = 0.15
### outline_width: Outline thickness used by the silhouette shader.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,4.0,0.1) var outline_width: float = 1.5
### Runtime state _silhouette_material is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _silhouette_material: ShaderMaterial

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
 ### Local variable visual starts as the node at "Silhouette" (or null if absent).
 var visual := get_node_or_null("Silhouette") as TextureRect
 ### Only run the indented branch when visual != null. Comparisons/and/or below decide eligibility.
 if visual != null:
  ### Set _silhouette_material to visual.material.duplicate() as ShaderMaterial.
  _silhouette_material=visual.material.duplicate() as ShaderMaterial
  ### Set visual.material to _silhouette_material.
  visual.material=_silhouette_material
 ### Request another _draw call so changed drawing values become visible.
 queue_redraw()

### setup: Setup. Follow the statements below for the exact conditions and data changes.
### Inputs: color_value: Color,scale_value: int,invert_value: bool,animate_value: bool,duration_value: float. Callers supply these values; a value after = is the fallback when omitted.
func setup(color_value: Color,scale_value: int,invert_value: bool,animate_value: bool,duration_value: float) -> void:
 ### Run super.setup(color_value,scale_value,invert_value,animate_value,duration_value). Arguments supply this call inputs; see the named function definition for its detailed behavior.
 super.setup(color_value,scale_value,invert_value,animate_value,duration_value)
 ### Set custom_minimum_size to silhouette_size*maxi(1,scale_value).
 custom_minimum_size=silhouette_size*maxi(1,scale_value)
 ### Set size to custom_minimum_size.
 size=custom_minimum_size
 ### Request another _draw call so changed drawing values become visible.
 queue_redraw()

### _draw: Godot calls this to rebuild custom drawing. Change draw inputs, then call queue_redraw to request another draw.
func _draw() -> void:
 ### Local variable visual starts as the node at "Silhouette" (or null if absent).
 var visual := get_node_or_null("Silhouette") as TextureRect
 ### Only run the indented branch when visual==null:return. Comparisons/and/or below decide eligibility.
 if visual==null:return
 ### Set visual.texture to food_texture.
 visual.texture=food_texture
 ### Only run the indented branch when _silhouette_material==null:return. Comparisons/and/or below decide eligibility.
 if _silhouette_material==null:return
 ### Local variable uv_rect starts as Vector4(0,0,1,1).
 var uv_rect:=Vector4(0,0,1,1)
 ### Only run the indented branch when food_texture is AtlasTexture. Comparisons/and/or below decide eligibility.
 if food_texture is AtlasTexture:
  ### Local variable region starts as Rect2(Vector2.ZERO,food_texture.get_size()).
  var region:=Rect2(Vector2.ZERO,food_texture.get_size())
  ### Local variable atlas starts as food_texture.
  var atlas:Texture2D=food_texture
  ### Repeat while atlas is AtlasTexture remains true; the body must make progress or wait to avoid an endless loop.
  while atlas is AtlasTexture:
   ### Increase region.position by (atlas as AtlasTexture).region.position. position is parent-local; global_position uses the canvas/world coordinate space.
   region.position+=(atlas as AtlasTexture).region.position
   ### Set atlas to (atlas as AtlasTexture).atlas.
   atlas=(atlas as AtlasTexture).atlas
  ### Only run the indented branch when atlas!=null. Comparisons/and/or below decide eligibility.
  if atlas!=null:
   ### Local variable dimensions starts as atlas.get_size().
   var dimensions:=atlas.get_size()
   ### Set uv_rect to Vector4(region.position.x/dimensions.x,region.position.y/dimensions.y,region.size.x/dimensions.x,region.size.y/dimensions.y).
   uv_rect=Vector4(region.position.x/dimensions.x,region.position.y/dimensions.y,region.size.x/dimensions.x,region.size.y/dimensions.y)
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("source_uv_rect",uv_rect)
 _silhouette_material.set_shader_parameter("source_uv_rect",uv_rect)
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("nutrition_fill",clampf(displayed_value/maximum_value,0.0,1.0))
 _silhouette_material.set_shader_parameter("nutrition_fill",clampf(displayed_value/maximum_value,0.0,1.0))
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("filled_color",bar_color)
 _silhouette_material.set_shader_parameter("filled_color",bar_color)
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("empty_color",empty_color)
 _silhouette_material.set_shader_parameter("empty_color",empty_color)
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("outline_color",warning_outline_color if deficient else outline_color)
 _silhouette_material.set_shader_parameter("outline_color",warning_outline_color if deficient else outline_color)
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("alpha_threshold",alpha_threshold)
 _silhouette_material.set_shader_parameter("alpha_threshold",alpha_threshold)
 ### Send a uniform value to the shader material; shader names must match exactly. _silhouette_material.set_shader_parameter("outline_width",outline_width)
 _silhouette_material.set_shader_parameter("outline_width",outline_width)
