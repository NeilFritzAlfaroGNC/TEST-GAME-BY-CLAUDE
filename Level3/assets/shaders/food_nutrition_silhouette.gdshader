// ### PURPOSE: Draw the Level 3 GO/GLOW/GROW food-shaped gauge.
// ### EDIT: Select the bar scene for colors/size/outline; the UI script chooses its food texture and fill.
// ### This CanvasItem shader draws a food-shaped nutrition gauge. Shaders use // ### comments; plain ### is GDScript syntax.
shader_type canvas_item;
// ### Unshaded keeps the UI colors independent of scene lighting.
render_mode unshaded;
// ### Atlas source rectangle (UV origin and size); the bar script supplies the correct region for an AtlasTexture.
uniform vec4 source_uv_rect = vec4(0.0,0.0,1.0,1.0);
// ### Fill fraction: 0 is empty, 1 is full. The bar script updates this from nutrition percentage.
uniform float nutrition_fill : hint_range(0.0,1.0) = 0.4;
// ### Filled area color: red, green, blue and alpha. Runtime category colors can override this default.
uniform vec4 filled_color : source_color = vec4(0.96,0.78,0.26,1.0);
// ### Unfilled silhouette color; alpha controls transparency.
uniform vec4 empty_color : source_color = vec4(0.10,0.14,0.17,0.90);
// ### Border color used outside the solid food mask.
uniform vec4 outline_color : source_color = vec4(0.04,0.07,0.08,1.0);
// ### Opacity threshold deciding which source pixels count as solid food.
uniform float alpha_threshold : hint_range(0.01,0.9) = 0.15;
// ### Outline thickness measured relative to source texture pixels.
uniform float outline_width : hint_range(0.0,4.0) = 1.5;
// ### Helper: converts texture opacity into a solid/empty food mask without using source RGB colors.
float food_mask(vec2 uv, float source_alpha) {
 // ### Convert atlas texture coordinates to coordinates local to this food region.
 vec2 local_uv=(uv-source_uv_rect.xy)/source_uv_rect.zw;
 // ### Pixels outside the selected food region do not belong to this silhouette.
 if(local_uv.x<0.0 || local_uv.y<0.0 || local_uv.x>1.0 || local_uv.y>1.0){return 0.0;}
 // ### step returns 1 when source opacity meets the threshold, otherwise 0.
 return step(alpha_threshold,source_alpha);
// ### End of the food-mask helper.
}
// ### fragment runs for each drawn pixel and writes its final COLOR.
void fragment() {
 // ### Compute this pixel position relative to the food region.
 vec2 local_uv=(UV-source_uv_rect.xy)/source_uv_rect.zw;
 // ### Convert outline width to a UV sampling step using the source pixel size.
 vec2 step_size = TEXTURE_PIXEL_SIZE * outline_width;
 // ### Read the food opacity at this pixel; keep TEXTURE sampling here for renderer compatibility.
 float center = food_mask(UV,texture(TEXTURE,UV).a);
 // ### Start the outer mask with the central pixel opacity.
 float outer = center;
 // ### Expand the outline by sampling the neighbor to the right.
 outer=max(outer,food_mask(UV+vec2(step_size.x,0.0),texture(TEXTURE,UV+vec2(step_size.x,0.0)).a));
 // ### Expand the outline by sampling the neighbor to the left.
 outer=max(outer,food_mask(UV-vec2(step_size.x,0.0),texture(TEXTURE,UV-vec2(step_size.x,0.0)).a));
 // ### Expand the outline by sampling the neighbor below.
 outer=max(outer,food_mask(UV+vec2(0.0,step_size.y),texture(TEXTURE,UV+vec2(0.0,step_size.y)).a));
 // ### Expand the outline by sampling the neighbor above.
 outer=max(outer,food_mask(UV-vec2(0.0,step_size.y),texture(TEXTURE,UV-vec2(0.0,step_size.y)).a));
 // Only the food's alpha is used; original sprite colors are intentionally hidden.
 // ### Choose filled versus empty by height: texture Y grows downward, so this fills from the bottom.
 float filled = step(1.0-clamp(nutrition_fill,0.0,1.0),local_uv.y);
 // ### An entirely empty bar must contain no filled pixels.
 if(nutrition_fill<=0.0){filled=0.0;}
 // ### Choose the filled or empty color for the silhouette body.
 vec4 body=mix(empty_color,filled_color,filled);
 // ### Use the body color inside the food and the outline color at the expanded edge.
 COLOR=mix(outline_color,body,center);
 // ### Make pixels outside the expanded silhouette transparent.
 COLOR.a*=outer;
// ### End of per-pixel rendering.
}
