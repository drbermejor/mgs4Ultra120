#pragma once

#include <array>
#include "patch_windows.h"

namespace mgs4::windows::steam142 {

// Steam build 26451734. Keep the September windows and route identities
// intact. A moved site must still match its complete instruction pattern.
struct Site {
    const Window* original;
    std::uint32_t rva;
};

inline constexpr Site sites[] = {
    {&kRenderSizeInit, 0x393cc},
    {&kResolutionSetter, 0x4bbc20},
    {&kProjectionSetter, 0xbfe10},
    {&kCameraBuilder, 0xa0620},
    {&kCinematicOwner, 0x4a69e0},
    {&kControllerSetter, 0x537fa0},
    {&kControllerCaller, 0x52ffd2},
    {&kControllerMask, 0x52ec17},
    {&kCameraPrimaryRoute, 0xa0df4},
    {&kCameraCinematicSourceRoute, 0xa05f4},
    {&kCameraFinalRebuildRoute, 0xc46c3},
    {&kReticleA, 0xa6fc0c},
    {&kReticleB, 0xa6fce7},
    {&kScaledExtent, 0x1145e0},
    {&kCompositorMirror, 0x9c033},
    {&kHudLayout, 0x30fb10},
    {&kHudPhysicalRect, 0xa46e0},
    {&kHudSemanticRect, 0x396bf0},
    {&kHudSolidNode, 0x2ffe70},
    {&kHudNodeDispatcher, 0x3020a0},
    {&kHudLayerTraversal, 0x302d00},
    {&kHudMapBuilder, 0x3a4290},
    {&kHudAuxSurfaceFactory, 0x397d50},
    {&kHudBriefingInit, 0xa99e90},
    {&kHudBriefingChild, 0xaa7b50},
    {&kHudRouteLayoutRoot, 0x30c639},
    {&kHudRouteSubtitle, 0x70ef3},
    {&kHudRouteMovie, 0x80787},
    {&kHudRouteTvMovie, 0xa6ce9e},
    {&kHudRouteCamouflage, 0x3b2a3e},
    {&kHudRouteItem, 0x3b68ca},
    {&kHudRouteDrebin, 0x3be019},
    {&kHudRouteNormalTraversal, 0x302e1a},
    {&kHudRouteMapInit, 0x3a1cf2},
    {&kHudRouteMapFrame, 0x39e994},
    {&kHudRouteCodec, 0x3c9c8a},
    {&kHudRouteBriefingChild, 0xa9a3f6},
    {&kHudMapDescriptor, 0x3a18b0},
    {&kHudMapCallback, 0x3942a0},
};

// The scale setter is absent in this build. Four consecutive getters read
// scaled H/W then base H/W. The scale getter and the configuration copy
// following them distinguish this sequence from a second quartet in .text.
inline constexpr std::uint8_t extent_bytes[] = {
    0x8b, 0x05, 0x00, 0x00, 0x00, 0x00, 0xc3, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc,
    0x8b, 0x05, 0x00, 0x00, 0x00, 0x00, 0xc3, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc,
    0x8b, 0x05, 0x00, 0x00, 0x00, 0x00, 0xc3, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc,
    0x8b, 0x05, 0x00, 0x00, 0x00, 0x00, 0xc3, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc,
    0xf3, 0x0f, 0x10, 0x05, 0x00, 0x00, 0x00, 0x00, 0xc3, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc, 0xcc,
    0x48, 0x81, 0xec, 0x28, 0x02, 0x00, 0x00, 0x45, 0x8b, 0xc8, 0x44, 0x8b, 0xc2, 0x8b, 0xd1, 0x48,
    0x8d, 0x4c, 0x24, 0x20, 0xe8, 0x00, 0x00, 0x00, 0x00, 0x48, 0x8d, 0x0d, 0x00, 0x00, 0x00, 0x00,
};
inline constexpr auto extent_mask = [] {
    std::array<std::uint8_t, sizeof(extent_bytes)> mask{};
    for (auto& byte : mask) byte = 1;
    for (const int offset : {2, 18, 34, 50, 68, 101, 108})
        for (int i = 0; i < 4; ++i) mask[offset + i] = 0;
    return mask;
}();

// Two indexed controller-table displacements changed. Keep them exact.
inline constexpr auto controller = [] {
    std::array<std::uint8_t, sizeof(kControllerMaskBytes)> bytes{};
    for (std::size_t i = 0; i < bytes.size(); ++i)
        bytes[i] = kControllerMaskBytes[i];
    bytes[73] = 0xb5;
    bytes[74] = 0x67;
    bytes[105] = 0x9f;
    bytes[106] = 0x67;
    return bytes;
}();

// Drebin now ends beside a different function. Include its first complete
// instruction to disambiguate the otherwise identical item preview tail.
inline constexpr auto drebin = [] {
    std::array<std::uint8_t, 92> bytes{};
    for (std::size_t i = 0; i < 87; ++i) bytes[i] = kHudRouteDrebinBytes[i];
    std::size_t pos = 87;
    for (const auto byte : {0x48, 0x89, 0x5c, 0x24, 0x08})
        bytes[pos++] = static_cast<std::uint8_t>(byte);
    return bytes;
}();
inline constexpr auto drebin_mask = [] {
    std::array<std::uint8_t, drebin.size()> mask{};
    for (std::size_t i = 0; i < mask.size(); ++i)
        mask[i] = i < 87 ? kHudRouteDrebinMask[i] : 1;
    return mask;
}();

inline Window select(const Window& original) {
    for (const auto& site : sites) {
        if (site.original != &original) continue;
        Window result = original;
        result.reference_rva = site.rva;
        if (&original == &kScaledExtent)
            return {"extent getters", site.rva, extent_bytes,
                    extent_mask.data(), sizeof(extent_bytes)};
        if (&original == &kControllerMask) result.bytes = controller.data();
        if (&original == &kHudRouteDrebin)
            return {original.name, site.rva, drebin.data(),
                    drebin_mask.data(), drebin.size()};
        return result;
    }
    return {};  // No separate weapon route on 1.4.2.
}

}  // namespace mgs4::windows::steam142
