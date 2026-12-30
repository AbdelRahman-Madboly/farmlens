// src/theme.ts — Single Source of Truth for FarmLens Cinema Studio
// Never inline hex colors, font families, or spring configs in components.
import { Easing } from "remotion";

export const theme = {
  colors: {
    // 60% Deep Botanical Obsidian Base
    bg: "#091511",
    bgDeep: "#050C09",
    bgSurface: "#0B3D2E",
    glass: "rgba(11, 61, 46, 0.44)",
    glassDark: "rgba(7, 17, 14, 0.78)",
    glassBorder: "rgba(247, 250, 248, 0.14)",

    // Semantic Brand Accents (Max ONE hero glow per frame!)
    emerald: "#16A34A",
    emeraldGlow: "#22C55E",
    water: "#0284C7",
    waterGlow: "#38BDF8",
    amber: "#D97706",
    amberGlow: "#FBBF24",
    crimson: "#DC2626",
    crimsonGlow: "#EF4444",

    // Typography
    text: "#F7FAF8",
    textMuted: "rgba(247, 250, 248, 0.72)",
    textDim: "rgba(247, 250, 248, 0.46)",
  },

  fonts: {
    arabic: "'Cairo', sans-serif",
    latin: "'Plus Jakarta Sans', sans-serif",
    mono: "'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace",
  },

  // Easing curves — Linear interpolation is strictly FORBIDDEN
  ease: {
    out: Easing.bezier(0.16, 1, 0.3, 1),        // easeOutExpo: crisp entrances
    inOut: Easing.bezier(0.83, 0, 0.17, 1),    // easeInOutQuint: camera moves & sweeps
    in: Easing.bezier(0.7, 0, 0.84, 0),        // easeInExpo: snappy exits
    dramatic: Easing.bezier(0.22, 1, 0.36, 1), // hero number drops & prism splits
  },

  // Spring physics — tuned for documentary precision (no cartoonish wobble)
  spring: {
    snappy: { damping: 16, stiffness: 180, mass: 0.65 }, // word reveals, badges, ticks
    smooth: { damping: 20, stiffness: 110, mass: 0.95 }, // camera shifts, charts, phones
    heavy: { damping: 24, stiffness: 85, mass: 1.2 },    // dramatic prism/curve transitions
  },

  safeZone: {
    x: 72,
    y: 54,
  },
} as const;

export type FarmLensTheme = typeof theme;
