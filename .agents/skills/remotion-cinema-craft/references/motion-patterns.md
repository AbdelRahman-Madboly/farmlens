# Cinema Motion Patterns — Copy-Paste Remotion TSX Primitives

All snippets assume `import { theme } from "../theme";` and `remotion` hooks (`useCurrentFrame`, `useVideoConfig`, `interpolate`, `spring`, `AbsoluteFill`, `OffthreadVideo`, `Img`, `staticFile`).

---

## 1. Five-Layer Film Stack Primitives (`BgMesh`, `Grade`, `ProceduralGrain`, `Vignette`)

```tsx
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
          filter: "blur(90px)",
          background: `radial-gradient(circle, ${accent}2e, transparent 64%)`,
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
          filter: "blur(100px)",
          background: `radial-gradient(circle, ${theme.colors.bgSurface}66, transparent 68%)`,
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
  opacity = 0.035,
}) => {
  const frame = useCurrentFrame();
  const noise = `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='220' height='220'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2'/%3E%3C/filter%3E%3Crect width='220' height='220' filter='url(%23n)' opacity='0.55'/%3E%3C/svg%3E")`;
  return (
    <AbsoluteFill
      style={{
        pointerEvents: "none",
        backgroundImage: noise,
        backgroundSize: "220px",
        backgroundPosition: `${(frame * 11) % 220}px ${(frame * 17) % 220}px`,
        opacity,
        mixBlendMode: "overlay",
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
```

---

## 2. 2.5D Virtual Camera Wrapper (`Camera25D`)

Adds tactile cinema depth and slow dolly/tilt motion to any data graphic or phone stage.

```tsx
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
  const progress = interpolate(frame, [0, durationInFrames], [0, 1], {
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
```

---

## 3. Visual Metaphor: Live Soil ECG → `50.0%` Flatline (`v1_s2_peshoy`)

Replaces a boring red box with a living oscillating moisture trace that literally flatlines at `50.0%` the instant the cable disconnects.

```tsx
export const ECGFlatlineMonitor: React.FC<{ disconnectFrame: number }> = ({
  disconnectFrame,
}) => {
  const frame = useCurrentFrame();
  const width = 760;
  const height = 240;
  const midY = height / 2;
  const isDisconnected = frame >= disconnectFrame;

  // Build scrolling live SVG polyline: organic wave before disconnect, dead flatline after
  const points: string[] = [];
  for (let x = 0; x <= width; x += 6) {
    const sampleFrame = frame - (width - x) * 0.35;
    let y = midY;
    if (sampleFrame < disconnectFrame) {
      y =
        midY +
        Math.sin(sampleFrame * 0.22) * 28 +
        Math.sin(sampleFrame * 0.55) * 10;
    } else {
      y = midY; // Dead fake 50.0% flatline!
    }
    points.push(`${x},${y.toFixed(1)}`);
  }

  return (
    <svg width={width} height={height} viewBox={`0 0 ${width} ${height}`}>
      <line
        x1={0}
        y1={midY}
        x2={width}
        y2={midY}
        stroke="rgba(247,250,248,0.14)"
        strokeDasharray="8 8"
      />
      <polyline
        fill="none"
        stroke={isDisconnected ? theme.colors.crimsonGlow : theme.colors.waterGlow}
        strokeWidth={4.5}
        strokeLinecap="round"
        strokeLinejoin="round"
        points={points.join(" ")}
        style={{
          filter: isDisconnected
            ? `drop-shadow(0 0 14px ${theme.colors.crimsonGlow})`
            : `drop-shadow(0 0 10px ${theme.colors.waterGlow})`,
        }}
      />
    </svg>
  );
};
```

---

## 4. Real Audio-Reactive Waveform (`useAudioData` for Piper Arabic TTS in `v2_s4`)

Drives real emerald waveform bars from the actual audio track of `v2_s4.mp4`—never fake random sine bars.

```tsx
import { useAudioData, visualizeAudio } from "@remotion/media-utils";

export const AudioReactiveWaveform: React.FC<{
  audioSrc: string;
  barCount?: number;
}> = ({ audioSrc, barCount = 36 }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const audioData = useAudioData(audioSrc);

  const bars = audioData
    ? visualizeAudio({
        fps,
        frame,
        audioData,
        numberOfSamples: 64,
        smoothing: true,
      }).slice(0, barCount)
    : Array.from({ length: barCount }, (_, i) =>
        0.18 + Math.abs(Math.sin(frame * 0.24 + i * 0.45)) * 0.55
      );

  return (
    <div style={{ display: "flex", alignItems: "center", gap: 6, height: 84 }}>
      {bars.map((amp, i) => {
        const h = Math.max(10, Math.min(82, amp * 260));
        return (
          <div
            key={i}
            style={{
              width: 7,
              height: h,
              borderRadius: 999,
              background: `linear-gradient(180deg, ${theme.colors.emeraldGlow}, ${theme.colors.emerald})`,
              boxShadow: `0 0 12px ${theme.colors.emeraldGlow}88`,
            }}
          />
        );
      })}
    </div>
  );
};
```

---

## 5. 3D Phone Stage with Specular Light Sweep (`presentation/framed/*.png`)

```tsx
export const SpecularPhoneStage: React.FC<{
  src: string;
  rotateY?: number;
  delay?: number;
}> = ({ src, rotateY = -12, delay = 0 }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const enter = spring({ frame: frame - delay, fps, config: theme.spring.smooth });
  const floatY = Math.sin((frame - delay) / 26) * 8;
  const glintX = interpolate((frame - delay) % 120, [0, 50], [-140, 220], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  return (
    <div
      style={{
        position: "relative",
        opacity: enter,
        transform: `perspective(1200px) translateY(${interpolate(enter, [0, 1], [60, 0]) + floatY}px) rotateY(${rotateY}deg) scale(${interpolate(enter, [0, 1], [0.9, 1])})`,
        filter: "drop-shadow(0 36px 60px rgba(0,0,0,0.65))",
      }}
    >
      <Img src={staticFile(src)} style={{ height: 680, width: "auto" }} />
      {/* Subtle diagonal specular light sweep across glass */}
      <div
        style={{
          position: "absolute",
          inset: 0,
          overflow: "hidden",
          borderRadius: 48,
          pointerEvents: "none",
        }}
      >
        <div
          style={{
            position: "absolute",
            top: "-20%",
            left: `${glintX}%`,
            width: "35%",
            height: "140%",
            transform: "rotate(22deg)",
            background:
              "linear-gradient(90deg, transparent, rgba(255,255,255,0.16), transparent)",
          }}
        />
      </div>
    </div>
  );
};
```

---

## 6. Multi-Property Entrance + Tabular Counter + RTL Word Reveal

```tsx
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
}> = ({ from, to, startFrame, durationFrames = 32, decimals = 2, suffix = "" }) => {
  const frame = useCurrentFrame();
  const val = interpolate(frame, [startFrame, startFrame + durationFrames], [from, to], {
    easing: theme.ease.dramatic,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  return (
    <span dir="ltr" style={{ fontVariantNumeric: "tabular-nums", unicodeBidi: "isolate" }}>
      {val.toFixed(decimals)}
      {suffix}
    </span>
  );
};
```
