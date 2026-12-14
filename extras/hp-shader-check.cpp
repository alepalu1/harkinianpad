// HarkinianPad CI debug check for the graphics shaders.
// Writes the post-processing library and two water-injected sample shaders (float4 and float3
// combiner output, laid out like the Fast3D Metal template) so CI can compile them with
// `xcrun metal`. Fails if the water injection does not recognise the template layout.
#include <cstdio>
#include <fstream>
#include <sstream>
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
    // Three-point filter with the mip/LOD switch, laid out like the Fast3D Metal template.
    {
        std::string t;
        t += "#include <metal_stdlib>\nusing namespace metal;\n";
        t += "#define TEX_OFFSET(tex, texSmplr, texCoord, off, texSize) tex.sample(texSmplr, texCoord - off / texSize)\n";
        t += "float4 filter3point(thread const texture2d<float> tex, thread const sampler texSmplr, thread const float2& texCoord, thread const float2& texSize) {\n";
        t += "    float2 offset = fract((texCoord * texSize) - float2(0.5));\n";
        t += "    offset -= float2(step(1.0, offset.x + offset.y));\n";
        t += "    float4 c0 = TEX_OFFSET(tex, texSmplr, texCoord, offset, texSize);\n";
        t += "    float4 c1 = TEX_OFFSET(tex, texSmplr, texCoord, float2(offset.x - sign(offset.x), offset.y), texSize);\n";
        t += "    float4 c2 = TEX_OFFSET(tex, texSmplr, texCoord, float2(offset.x, offset.y - sign(offset.y)), texSize);\n";
        t += "    return c0 + abs(offset.x) * (c1 - c0) + abs(offset.y) * (c2 - c0);\n}\n";
        t += "float4 hookTexture2D(thread const texture2d<float> tex, thread const sampler texSmplr, thread const float2& uv, thread const float2& texSize, thread const int filtering) {\n";
        t += "    if(filtering == 0) {\n        return filter3point(tex, texSmplr, uv, texSize);\n    }\n";
        t += "    return tex.sample(texSmplr, uv);\n}\n";
        t += "struct FragOut { float4 color [[color(0)]]; };\n";
        t += "struct V { float4 position [[position]]; float2 uv; };\n";
        t += "fragment FragOut fragmentShader(V in [[stage_in]], texture2d<float> uTex0 [[texture(0)]], sampler s0 [[sampler(0)]], constant int& f [[buffer(1)]]) {\n";
        t += "    float2 sz = float2(uTex0.get_width(), uTex0.get_height());\n";
        t += "    FragOut out;\n    out.color = hookTexture2D(uTex0, s0, in.uv, sz, f);\n    return out;\n}\n";
        if (!Fast::HPInjectMipLod(t) || t.find("hpFp") == std::string::npos) {
            fprintf(stderr, "three-point LOD injection failed\n");
            return 1;
        }
        if (!Write(dir + "/hp_threepoint_lod.metal", t)) return 2;
        // Same shader with the alpha-weighted (no halo) blend, as used by alpha shaders.
        if (!Fast::HPInjectPremulFilter(t) || t.find("hpRgb") == std::string::npos) {
            fprintf(stderr, "no-halo filter injection failed\n");
            return 1;
        }
        if (!Write(dir + "/hp_threepoint_premul.metal", t)) return 2;
    }
    // Fine alpha dither: the stock block is taken from the real Fast3D Metal template (2nd argument),
    // patched with HPInjectFineDither exactly like at runtime and wrapped in a minimal fragment, so the
    // Metal compiler checks the code that ships.
    if (argc > 2) {
        std::ifstream in(argv[2]);
        std::stringstream ss;
        ss << in.rdbuf();
        const std::string src = ss.str();
        const std::string open = "@if(o_alpha && o_noise)";
        const size_t a = src.find(open);
        const size_t b = a == std::string::npos ? a : src.find("@end", a);
        if (a == std::string::npos || b == std::string::npos) {
            fprintf(stderr, "alpha dither block not found in %s\n", argv[2]);
            return 1;
        }
        std::string body = src.substr(a + open.size(), b - a - open.size());
        if (!Fast::HPInjectFineDither(body) || body.find("hpBayer") == std::string::npos) {
            fprintf(stderr, "fine dither injection failed\n");
            return 1;
        }
        std::string t = "#include <metal_stdlib>\nusing namespace metal;\n";
        t += "struct FrameUniforms { int frameCount; float noiseScale; };\n";
        t += "float random(float3 value) {\n    float random = dot(sin(value), float3(12.9898, 78.233, 37.719));\n";
        t += "    return fract(sin(random) * 143758.5453);\n}\n";
        t += "struct V { float4 position [[position]]; float4 color; };\n";
        t += "fragment float4 fragmentShader(V in [[stage_in]], constant FrameUniforms& frameUniforms [[buffer(0)]]) {\n";
        t += "    float4 texel = in.color;\n" + body + "\n    return texel;\n}\n";
        if (!Write(dir + "/hp_alpha_dither.metal", t)) return 2;

        // The real template must contain the exact lines the runtime injections look for.
        if (src.find(Fast::kHPThreePointBlend) == std::string::npos) {
            fprintf(stderr, "three-point blend line not found in %s\n", argv[2]);
            return 1;
        }
        // Cut-out edge anti-aliasing: real edge block + function constant, compiled as a fragment.
        const std::string eopen = "@if(o_texture_edge && o_alpha)";
        const size_t ea = src.find(eopen);
        const size_t eb = ea == std::string::npos ? ea : src.find("@end", ea);
        if (ea == std::string::npos || eb == std::string::npos) {
            fprintf(stderr, "alpha edge block not found in %s\n", argv[2]);
            return 1;
        }
        std::string e = "#include <metal_stdlib>\nusing namespace metal;\n";
        e += "struct V { float4 position [[position]]; float4 color; };\n";
        e += "fragment float4 fragmentShader(V in [[stage_in]]) {\n    float4 texel = in.color;\n";
        e += src.substr(ea + eopen.size(), eb - ea - eopen.size()) + "\n    return texel;\n}\n";
        if (!Fast::HPInjectEdgeAA(e) || e.find("constant bool hpA2C = false;") == std::string::npos ||
            e.find("function_constant") != std::string::npos) {
            fprintf(stderr, "edge anti-aliasing injection failed\n");
            return 1;
        }
        if (!Write(dir + "/hp_alpha_edge.metal", e)) return 2;
        // The multisampled (alpha to coverage) build of the same shader.
        if (!Fast::HPEdgeAAVariant(e) || e.find("constant bool hpA2C = true;") == std::string::npos) {
            fprintf(stderr, "edge anti-aliasing variant failed\n");
            return 1;
        }
        if (!Write(dir + "/hp_alpha_edge_msaa.metal", e)) return 2;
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
