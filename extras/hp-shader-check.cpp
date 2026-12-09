// HarkinianPad CI debug check for the graphics shaders.
// Writes the post-processing library and two water-injected sample shaders (float4 and float3
// combiner output, laid out like the Fast3D Metal template) so CI can compile them with
// `xcrun metal`. Fails if the water injection does not recognise the template layout.
#include <cstdio>
#include <string>
#include "hp_gfx_shaders.h"

static std::string Sample(bool alpha) {
    const char* T = alpha ? "float4" : "float3";
    std::string s;
    s += "#include <metal_stdlib>\nusing namespace metal;\n";
    s += "struct FrameUniforms { int frameCount; float noiseScale; };\n";
    s += "struct DrawUniforms { int textureFiltering[6]; };\n";
    s += "struct FragOut { float4 color [[color(0)]]; };\n";
    s += "struct ProjectedVertex { float2 texCoord0; float2 texCoord1; float4 input1; float4 position [[position]]; };\n";
    s += "fragment FragOut fragmentShader(\n";
    s += "    ProjectedVertex in [[stage_in]],\n";
    s += "    constant FrameUniforms &frameUniforms [[buffer(0)]],\n";
    s += "    constant DrawUniforms &drawUniforms [[buffer(1)]]\n";
    s += "    , texture2d<float> uTex0 [[texture(0)]], sampler uTex0Smplr [[sampler(0)]]\n";
    s += "    , texture2d<float> uTex1 [[texture(1)]], sampler uTex1Smplr [[sampler(1)]]\n";
    s += ") {\n";
    s += "    float2 vTexCoordAdj0 = in.texCoord0;\n    float2 vTexCoordAdj1 = in.texCoord1;\n";
    s += "    float4 texVal0 = uTex0.sample(uTex0Smplr, vTexCoordAdj0);\n";
    s += "    float4 texVal1 = uTex1.sample(uTex1Smplr, vTexCoordAdj1);\n";
    s += std::string("    ") + T + " texel;\n";
    s += alpha ? "    texel = mix(texVal0, texVal1, 0.5) * in.input1;\n"
               : "    texel = mix(texVal0.xyz, texVal1.xyz, 0.5) * in.input1.xyz;\n";
    s += "    texel = clamp(texel, 0.0, 1.0);\n";
    s += alpha ? "    FragOut out;\n    out.color = texel;\n    return out;\n}\n"
               : "    FragOut out;\n    out.color = float4(texel, 1.0);\n    return out;\n}\n";
    return s;
}

static bool Write(const std::string& path, const std::string& text) {
    FILE* f = fopen(path.c_str(), "wb");
    if (!f) return false;
    fwrite(text.data(), 1, text.size(), f);
    fclose(f);
    return true;
}

int main(int argc, char** argv) {
    std::string dir = argc > 1 ? argv[1] : ".";
    if (!Write(dir + "/hp_postfx.metal", Fast::kHPPostFxMetalSource)) return 2;
    for (int alpha = 0; alpha < 2; alpha++) {
        std::string s = Sample(alpha != 0);
        if (!Fast::HPInjectWater(s)) {
            fprintf(stderr, "water injection failed (alpha=%d)\n", alpha);
            return 1;
        }
        if (!Write(dir + (alpha ? "/hp_water_rgba.metal" : "/hp_water_rgb.metal"), s)) return 2;
    }
    // Negative test: an unknown layout must be left untouched.
    std::string bad = "fragment FragOut fragmentShader() { }";
    if (Fast::HPInjectWater(bad) || bad != "fragment FragOut fragmentShader() { }") {
        fprintf(stderr, "water injection modified an unknown layout\n");
        return 1;
    }
    puts("HarkinianPad shader sources written");
    return 0;
}
