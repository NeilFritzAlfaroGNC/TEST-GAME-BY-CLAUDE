// ### Clip only the preview image corners; the separate saved PreviewFrame draws the gold border.
shader_type canvas_item;
render_mode unshaded;
// ### Dimensions of the image Control in scene pixels (frame size minus its 3px inset on each side).
uniform vec2 box_size = vec2(130.0,81.0);
// ### Inner radius matches the outer 12px frame radius minus its 3px border.
uniform float corner_radius : hint_range(0.0,32.0) = 9.0;
// ### Use the image Control's drawn coordinates, not UV: Keep Aspect Covered crops the texture UVs.
// ### A UV-based corner mask can miss the left/right corners when the image is cropped.
varying vec2 image_position;
void vertex() {
 image_position = VERTEX;
}
void fragment() {
 // ### Rounded-rectangle signed distance: negative inside, positive outside the corner.
 vec2 q = abs(image_position - box_size * 0.5) - (box_size * 0.5 - vec2(corner_radius));
 float distance_to_edge = length(max(q,vec2(0.0))) + min(max(q.x,q.y),0.0) - corner_radius;
 // ### Keep the normal texture colors and fade only its edge alpha for a smooth rounded cutout.
 COLOR.a *= 1.0 - smoothstep(-0.6,0.6,distance_to_edge);
}
