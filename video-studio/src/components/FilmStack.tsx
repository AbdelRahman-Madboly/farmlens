import React from "react";
import {
  AbsoluteFill,
  Img,
  interpolate,
  spring,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { theme } from "../theme";

export const BgMesh: React.FC<{ accent?: string }> = ({
  accent = theme.colors.emerald,
}) => {
  const frame = useCurrentFrame();
  const d1 = Math.sin(frame / 60) * 55;
  const d2 = Math.cos(frame / 75) * 45;
  return (
    <AbsoluteFill style={{ background: theme.colors.bg, overflow: "hidden" }}>
      <div
        style={{
          position: "absolute",
          width: 1300,
          height: 1300,
          borderRadius: "50%",
          top: -500 + d2 * 0.4,
          left: -320 + d1,
          background: `radial-gradient(circle, ${accent}2e 0%, ${accent}12 35%, transparent 68%)`,
        }}
      />
      <div
        style={{
          position: "absolute",
          width: 1000,
          height: 1000,
          borderRadius: "50%",
          bottom: -440 - d1 * 0.3,
          right: -280 - d2,
          background: `radial-gradient(circle, ${theme.colors.bgSurface}66 0%, ${theme.colors.bgSurface}22 38%, transparent 70%)`,
        }}
      />
      {/* Subtle drifting technical coordinate dot grid (0.3x parallax layer) */}
      <AbsoluteFill
        style={{
          opacity: 0.065,
          backgroundImage:
            "radial-gradient(rgba(247,250,248,0.9) 1px, transparent 1px)",
          backgroundSize: "36px 36px",
          transform: `translate(${-frame * 0.25}px, ${-frame * 0.12}px)`,
        }}
      />
    </AbsoluteFill>
  );
};

export const Grade: React.FC<{ tint?: string; strength?: number }> = ({
  tint = theme.colors.bgSurface,
  strength = 0.16,
}) => (
  <AbsoluteFill style={{ pointerEvents: "none" }}>
    <AbsoluteFill
      style={{
        backgroundColor: tint,
        mixBlendMode: "soft-light",
        opacity: strength,
      }}
    />
    <AbsoluteFill
      style={{
        background:
          "linear-gradient(180deg, rgba(5,12,9,0.28) 0%, transparent 24%, transparent 72%, rgba(5,12,9,0.48) 100%)",
      }}
    />
  </AbsoluteFill>
);

export const ProceduralGrain: React.FC<{ opacity?: number }> = ({
  opacity = 0.03,
}) => {
  const frame = useCurrentFrame();
  // Lightweight procedural film grain without expensive per-frame feTurbulence CPU rasterization
  return (
    <AbsoluteFill
      style={{
        pointerEvents: "none",
        opacity,
        backgroundImage:
          "repeating-radial-gradient(circle at 0 0, transparent 0, rgba(247,250,248,0.35) 1px, transparent 2px)",
        backgroundSize: "6px 6px",
        backgroundPosition: `${(frame * 3) % 12}px ${(frame * 5) % 12}px`,
      }}
    />
  );
};

export const Vignette: React.FC = () => (
  <AbsoluteFill
    style={{
      pointerEvents: "none",
      background:
        "radial-gradient(ellipse at center, transparent 54%, rgba(3,8,6,0.45) 100%)",
    }}
  />
);

export const Camera25D: React.FC<{
  children: React.ReactNode;
  zoomFrom?: number;
  zoomTo?: number;
  rotateYFrom?: number;
  rotateYTo?: number;
}> = ({
  children,
  zoomFrom = 0.98,
  zoomTo = 1.04,
  rotateYFrom = -2.2,
  rotateYTo = 1.8,
}) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const progress = interpolate(frame, [0, Math.max(1, durationInFrames)], [0, 1], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const scale = interpolate(progress, [0, 1], [zoomFrom, zoomTo]);
  const rotY = interpolate(progress, [0, 1], [rotateYFrom, rotateYTo]);
  return (
    <AbsoluteFill style={{ perspective: 1400 }}>
      <AbsoluteFill
        style={{
          transform: `scale(${scale}) rotateY(${rotY}deg)`,
          transformStyle: "preserve-3d",
        }}
      >
        {children}
      </AbsoluteFill>
    </AbsoluteFill>
  );
};

export const KenBurns: React.FC<{
  src: string;
  scaleFrom?: number;
  scaleTo?: number;
  panX?: number;
  panY?: number;
  opacity?: number;
}> = ({
  src,
  scaleFrom = 1.0,
  scaleTo = 1.08,
  panX = -18,
  panY = -10,
  opacity = 1,
}) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const progress = interpolate(frame, [0, Math.max(1, durationInFrames)], [0, 1], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const scale = interpolate(progress, [0, 1], [scaleFrom, scaleTo]);
  const tx = interpolate(progress, [0, 1], [0, panX]);
  const ty = interpolate(progress, [0, 1], [0, panY]);

  return (
    <AbsoluteFill style={{ overflow: "hidden", opacity }}>
      <Img
        src={staticFile(src)}
        style={{
          width: "100%",
          height: "100%",
          objectFit: "cover",
          transform: `scale(${scale}) translate(${tx}px, ${ty}px)`,
        }}
      />
    </AbsoluteFill>
  );
};

export const Entrance: React.FC<{
  delay?: number;
  fromY?: number;
  children: React.ReactNode;
}> = ({ delay = 0, fromY = 36, children }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const p = spring({ frame: frame - delay, fps, config: theme.spring.smooth });
  return (
    <div
      style={{
        opacity: p,
        transform: `translateY(${interpolate(p, [0, 1], [fromY, 0])}px) scale(${interpolate(p, [0, 1], [0.95, 1])})`,
      }}
    >
      {children}
    </div>
  );
};

export const TabularCounter: React.FC<{
  from: number;
  to: number;
  startFrame: number;
  durationFrames?: number;
  decimals?: number;
  suffix?: string;
  prefix?: string;
}> = ({
  from,
  to,
  startFrame,
  durationFrames = 32,
  decimals = 2,
  suffix = "",
  prefix = "",
}) => {
  const frame = useCurrentFrame();
  const val = interpolate(
    frame,
    [startFrame, startFrame + Math.max(1, durationFrames)],
    [from, to],
    {
      easing: theme.ease.dramatic,
      extrapolateLeft: "clamp",
      extrapolateRight: "clamp",
    }
  );
  return (
    <span dir="ltr" style={{ fontVariantNumeric: "tabular-nums", unicodeBidi: "isolate" }}>
      {prefix}
      {val.toFixed(decimals)}
      {suffix}
    </span>
  );
};

export const BiDi: React.FC<{ children: React.ReactNode; mono?: boolean }> = ({
  children,
  mono = false,
}) => (
  <span
    dir="ltr"
    style={{
      unicodeBidi: "isolate",
      fontFamily: mono ? theme.fonts.mono : theme.fonts.latin,
    }}
  >
    {children}
  </span>
);
