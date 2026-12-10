#version 330
#extension GL_ARB_separate_shader_objects : require

// === Uniforms ===
#ifdef AFFECTED_BY_FOG_AND_LIGHT
#include <minecraft:fog.glsl>
#endif
#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>
#include <minecraft:oit.glsl>
#if !defined(AFFECTED_BY_FOG_AND_LIGHT) && !defined(OIT)
#include <minecraft:globals.glsl>
#endif
uniform sampler2D Sampler0;

#ifdef AFFECTED_BY_FOG_AND_LIGHT
layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;
#endif

layout(location = 2) in vec4 vertexColor;
layout(location = 3) in vec2 texCoord0;

#if !defined(AFFECTED_BY_FOG_AND_LIGHT) && !defined(OIT)
#include <color_util.glsl>
#include <hypixel_texture_sampling.glsl>
#include <text_shadow.glsl>
#include <ravengard_config.glsl>

#define IN_OUT in
#include <ravengard_text_io.glsl>
#endif

#ifndef OIT_ALPHA_ONLY
layout(location = 0) out vec4 fragColor;
#endif

#if !defined(AFFECTED_BY_FOG_AND_LIGHT) && !defined(OIT)
#include <ravengard_text_frag.glsl>
#endif

void main() {
#if !defined(AFFECTED_BY_FOG_AND_LIGHT) && !defined(OIT)
if (ProjMat[3].x == -1.0) {
    // GUI text: full custom Ravengard shading (shadows, minimap, spells, cooldowns, etc.)
    fragColor = shadeText();
    return;
}
#endif
    // === Vanilla world / see-through text ===
#ifdef IS_GRAYSCALE
    vec4 texColor = texture(Sampler0, texCoord0).rrrr;
#else
    vec4 texColor = texture(Sampler0, texCoord0);
#endif
    vec4 color = texColor * vertexColor * ColorModulator;
    if (color.a < 0.1) {
        discard;
    }

#ifdef OIT_ALPHA_ONLY
    executeAlphaOnlyPhase(gl_FragCoord.z, color.a);
#else
    #ifdef AFFECTED_BY_FOG_AND_LIGHT
    color = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
    #endif

    #ifdef OIT_ACCUMULATE
    color = sampleColorForAccumulation(color);
    #endif

    fragColor = color;
#endif
}
