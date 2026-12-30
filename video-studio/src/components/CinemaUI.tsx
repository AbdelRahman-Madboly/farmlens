import React from "react";
import {
  AbsoluteFill,
  Html5Video,
  Img,
  interpolate,
  spring,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { CAPTIONS, TONE_COLORS } from "../data/captions";
import { getClip } from "../data/manifest";
import { theme } from "../theme";
import { BiDi, KenBurns } from "./FilmStack";

export type ClaimKind =
  | "literature"
  | "math"
  | "hil"
  | "phase2"
  | "broll"
  | "field_concept"
  | "advisory";

const CLAIM_META: Record<ClaimKind, { label: string; color: string }> = {
  literature: { label: "دليل من الأدبيات", color: theme.colors.waterGlow },
  math: { label: "مثبت حسابياً وبرمجياً", color: theme.colors.emeraldGlow },
  hil: { label: "تحقق معملي HIL", color: theme.colors.emeraldGlow },
  phase2: {
    label: "أهداف المرحلة الثانية — لم تُقَس حقلياً",
    color: theme.colors.amberGlow,
  },
  broll: { label: "تصوير توضيحي", color: theme.colors.textMuted },
  field_concept: { label: "تصوّر ميداني للتثبيت", color: theme.colors.waterGlow },
  advisory: { label: "إرشادي فقط", color: theme.colors.amberGlow },
};

export const ClaimBadge: React.FC<{
  kind: ClaimKind;
  extra?: string;
  position?: "top-left" | "top-right";
  delay?: number;
}> = ({ kind, extra, position = "top-left", delay = 0 }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const enter = spring({ frame: frame - delay, fps, config: theme.spring.snappy });
  const meta = CLAIM_META[kind];

  return (
    <div
      dir="rtl"
      style={{
        position: "absolute",
        top: theme.safeZone.y,
        left: position === "top-left" ? theme.safeZone.x : undefined,
        right: position === "top-right" ? theme.safeZone.x : undefined,
        opacity: enter,
        transform: `translateY(${interpolate(enter, [0, 1], [-14, 0])}px) scale(${interpolate(enter, [0, 1], [0.94, 1])})`,
        display: "inline-flex",
        alignItems: "center",
        gap: 10,
        padding: "10px 18px",
        borderRadius: 999,
        backgroundColor: theme.colors.glassDark,
        border: `1px solid ${meta.color}55`,
        fontFamily: theme.fonts.arabic,
        fontSize: 19,
        fontWeight: 600,
        color: theme.colors.text,
        zIndex: 40,
      }}
    >
      <span
        style={{
          width: 9,
          height: 9,
          borderRadius: "50%",
          backgroundColor: meta.color,
          boxShadow: `0 0 8px ${meta.color}`,
          flexShrink: 0,
        }}
      />
      <span>{meta.label}</span>
      {extra ? (
        <span style={{ color: meta.color, fontWeight: 700 }}>· {extra}</span>
      ) : null}
    </div>
  );
};

export const LowerThird: React.FC<{
  name: string;
  role: string;
  position?: "left" | "right";
  startFrame?: number;
  durationFrames?: number;
}> = ({ name, role, position = "right", startFrame = 6, durationFrames = 135 }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const local = frame - startFrame;
  if (local < 0 || local > durationFrames) return null;

  const enter = spring({ frame: local, fps, config: theme.spring.snappy });
  const exit = interpolate(local, [durationFrames - 12, durationFrames], [1, 0], {
    easing: theme.ease.in,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const vis = Math.min(enter, exit);

  return (
    <div
      dir="rtl"
      style={{
        position: "absolute",
        bottom: 192,
        right: position === "right" ? theme.safeZone.x : undefined,
        left: position === "left" ? theme.safeZone.x : undefined,
        opacity: vis,
        transform: `translateX(${interpolate(vis, [0, 1], [position === "right" ? 32 : -32, 0])}px)`,
        display: "flex",
        alignItems: "center",
        gap: 16,
        padding: "14px 24px",
        borderRadius: 16,
        backgroundColor: theme.colors.glassDark,
        border: `1px solid ${theme.colors.glassBorder}`,
        zIndex: 35,
      }}
    >
      <div
        style={{
          width: 5,
          height: 48,
          borderRadius: 99,
          backgroundColor: theme.colors.emeraldGlow,
          boxShadow: `0 0 12px ${theme.colors.emeraldGlow}`,
        }}
      />
      <div style={{ display: "flex", flexDirection: "column", gap: 2 }}>
        <div
          style={{
            fontFamily: theme.fonts.arabic,
            fontSize: 28,
            fontWeight: 700,
            color: theme.colors.text,
            lineHeight: 1.2,
          }}
        >
          {name}
        </div>
        <div
          style={{
            fontFamily: theme.fonts.arabic,
            fontSize: 19,
            fontWeight: 600,
            color: theme.colors.textMuted,
          }}
        >
          {role}
        </div>
      </div>
    </div>
  );
};

function renderHighlightedLine(
  line: string,
  highlights?: Array<{ text: string; tone: keyof typeof TONE_COLORS }>
): React.ReactNode {
  // First split by Latin/number tokens so BiDi stays isolated, while applying semantic highlights
  if (!highlights || highlights.length === 0) {
    return formatBiDiTokens(line);
  }
  let parts: Array<{ text: string; color?: string }> = [{ text: line }];
  for (const h of highlights) {
    const next: Array<{ text: string; color?: string }> = [];
    for (const p of parts) {
      if (p.color || !p.text.includes(h.text)) {
        next.push(p);
        continue;
      }
      const split = p.text.split(h.text);
      split.forEach((chunk, idx) => {
        if (chunk) next.push({ text: chunk });
        if (idx < split.length - 1) {
          next.push({ text: h.text, color: TONE_COLORS[h.tone] });
        }
      });
    }
    parts = next;
  }
  return parts.map((p, i) =>
    p.color ? (
      <span key={i} style={{ color: p.color, fontWeight: 700 }}>
        {formatBiDiTokens(p.text)}
      </span>
    ) : (
      <React.Fragment key={i}>{formatBiDiTokens(p.text)}</React.Fragment>
    )
  );
}

function formatBiDiTokens(text: string): React.ReactNode {
  // Keep multi-word Latin/numeric phrases (e.g. "Piper TTS", "Raspberry Pi 4", "FarmLens v0.3.0") in a single LTR isolate
  const regex =
    /([A-Za-z0-9][A-Za-z0-9.%:/+\-≥]*(?:\s+[A-Za-z0-9][A-Za-z0-9.%:/+\-≥]*)*)/g;
  const tokens = text.split(regex);
  return tokens.map((tok, i) => {
    if (!tok) return null;
    if (/^[A-Za-z0-9]/.test(tok)) {
      return (
        <BiDi key={i} mono={/\d\.\d|%/.test(tok)}>
          {tok}
        </BiDi>
      );
    }
    return <React.Fragment key={i}>{tok}</React.Fragment>;
  });
}

export const KineticCaption: React.FC<{
  clipId: string;
  timeOffsetSec?: number;
}> = ({ clipId, timeOffsetSec = 0 }) => {
  const frame = useCurrentFrame();
  const { fps, durationInFrames } = useVideoConfig();
  const track = CAPTIONS[clipId];
  if (!track) return null;

  const actualDurSec = Math.max(0.5, durationInFrames / fps);
  const scaleRatio = track.refDurationSec / actualDurSec;
  const t = (frame / fps) * scaleRatio + timeOffsetSec;
  const active = track.segments.find((s) => t >= s.startSec && t <= s.endSec);
  if (!active) return null;

  const localFrame = Math.max(
    0,
    Math.round(((t - active.startSec) / scaleRatio) * fps)
  );
  const remFrames = Math.max(
    0,
    Math.round(((active.endSec - t) / scaleRatio) * fps)
  );
  const enter = spring({ frame: localFrame, fps, config: theme.spring.snappy });
  const exit = interpolate(remFrames, [0, 8], [0, 1], {
    easing: theme.ease.in,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const vis = Math.min(enter, exit);

  return (
    <div
      dir="rtl"
      style={{
        position: "absolute",
        bottom: theme.safeZone.y - 8,
        left: 0,
        right: 0,
        display: "flex",
        justifyContent: "center",
        pointerEvents: "none",
        zIndex: 50,
      }}
    >
      <div
        style={{
          opacity: vis,
          transform: `translateY(${interpolate(vis, [0, 1], [14, 0])}px)`,
          backgroundColor: "rgba(5, 12, 9, 0.84)",
          border: `1px solid ${theme.colors.glassBorder}`,
          borderRadius: 18,
          padding: "14px 30px",
          maxWidth: 1180,
          textAlign: "center",
          fontFamily: theme.fonts.arabic,
          fontSize: 35,
          fontWeight: 600,
          lineHeight: 1.38,
          color: theme.colors.text,
          boxShadow: "0 16px 40px rgba(0,0,0,0.45)",
        }}
      >
        <div>{renderHighlightedLine(active.line1, active.highlights)}</div>
        {active.line2 ? (
          <div>{renderHighlightedLine(active.line2, active.highlights)}</div>
        ) : null}
      </div>
    </div>
  );
};

export const DropInSlotCard: React.FC<{
  clipId: string;
  title: string;
  beatNote: string;
  targetFile: string;
  durationSec: number;
  compact?: boolean;
}> = ({ clipId, title, beatNote, targetFile, durationSec, compact = false }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const pulse = 0.65 + 0.35 * Math.sin(frame / 18);
  const enter = spring({ frame, fps, config: theme.spring.smooth });

  return (
    <AbsoluteFill
      style={{
        justifyContent: "center",
        alignItems: "center",
        padding: compact ? 12 : 64,
        opacity: enter,
      }}
    >
      <div
        dir="rtl"
        style={{
          width: "100%",
          height: "100%",
          borderRadius: compact ? 18 : 28,
          border: `2px dashed rgba(56, 189, 248, ${0.35 + pulse * 0.25})`,
          background:
            "linear-gradient(145deg, rgba(11, 61, 46, 0.42), rgba(5, 12, 9, 0.86))",
          display: "flex",
          flexDirection: "column",
          justifyContent: "center",
          alignItems: "center",
          gap: compact ? 8 : 20,
          padding: compact ? 14 : 44,
          textAlign: "center",
        }}
      >
        <div
          style={{
            display: "inline-flex",
            alignItems: "center",
            gap: 8,
            padding: compact ? "4px 12px" : "8px 18px",
            borderRadius: 999,
            backgroundColor: "rgba(56, 189, 248, 0.14)",
            border: `1px solid ${theme.colors.waterGlow}66`,
            fontFamily: theme.fonts.mono,
            fontSize: compact ? 12 : 18,
            color: theme.colors.waterGlow,
          }}
        >
          <span
            style={{
              width: 7,
              height: 7,
              borderRadius: "50%",
              backgroundColor: theme.colors.waterGlow,
              opacity: pulse,
            }}
          />
          <BiDi mono>DROP-IN · {clipId}</BiDi>
        </div>

        <div
          style={{
            fontFamily: theme.fonts.arabic,
            fontSize: compact ? 18 : 40,
            fontWeight: 700,
            color: theme.colors.text,
            lineHeight: 1.25,
          }}
        >
          {title}
        </div>

        <div
          style={{
            fontFamily: theme.fonts.arabic,
            fontSize: compact ? 14 : 25,
            color: theme.colors.textMuted,
            maxWidth: 760,
            lineHeight: 1.35,
          }}
        >
          {beatNote}
        </div>

        <div
          style={{
            display: "flex",
            gap: 12,
            flexWrap: "wrap",
            justifyContent: "center",
            fontFamily: theme.fonts.mono,
            fontSize: compact ? 11 : 17,
            color: theme.colors.emeraldGlow,
          }}
        >
          <BiDi mono>{targetFile}</BiDi>
          <span>·</span>
          <BiDi mono>{durationSec.toFixed(1)}s @ 30fps</BiDi>
        </div>
      </div>
    </AbsoluteFill>
  );
};

export const CinematicBrollLayer: React.FC<{
  brollId: string;
  title: string;
  beatNote: string;
  startFromSec?: number;
  dimOpacity?: number;
  overlayMode?: boolean;
}> = ({ brollId, title, beatNote, startFromSec = 0, dimOpacity = 0.28, overlayMode = false }) => {
  const clip = getClip(brollId);

  if (overlayMode) {
    return clip.exists ? (
      <AbsoluteFill
        style={{ backgroundColor: `rgba(5, 12, 9, ${dimOpacity})` }}
      />
    ) : null;
  }

  if (clip.exists) {
    return (
      <AbsoluteFill>
        <Html5Video
          src={staticFile(clip.file)}
          trimBefore={Math.round(startFromSec * 30)}
          muted
          style={{ width: "100%", height: "100%", objectFit: "cover" }}
        />
        <AbsoluteFill
          style={{ backgroundColor: `rgba(5, 12, 9, ${dimOpacity})` }}
        />
      </AbsoluteFill>
    );
  }

  // Automatic Ken Burns hardware fallback for broll_04 using official project image
  if (brollId === "broll_04_node_on_tree_field") {
    return (
      <AbsoluteFill>
        <KenBurns
          src="assets/hardware/project-node-field.jpg"
          scaleFrom={1.0}
          scaleTo={1.09}
          panX={-24}
          panY={-12}
        />
        <AbsoluteFill
          style={{ backgroundColor: `rgba(5, 12, 9, ${dimOpacity})` }}
        />
      </AbsoluteFill>
    );
  }

  return (
    <DropInSlotCard
      clipId={brollId}
      title={title}
      beatNote={beatNote}
      targetFile={clip.rawExpected || `media/raw/broll/${brollId}.mp4`}
      durationSec={clip.durationSec}
    />
  );
};

export const SpeakerFrame: React.FC<{
  clipId: string;
  title: string;
  beatNote: string;
  mode?: "hero" | "split-right" | "split-left" | "pip-bottom-right" | "pip-bottom-left" | "hidden-audio-only";
  focus?: "left" | "right" | "center";
  startFromSec?: number;
  volume?: number;
  overlayMode?: boolean;
}> = ({
  clipId,
  title,
  beatNote,
  mode = "hero",
  focus = "center",
  startFromSec = 0,
  volume = 1,
  overlayMode = false,
}) => {
  const frame = useCurrentFrame();
  const { durationInFrames, fps } = useVideoConfig();
  const clip = getClip(clipId);
  const enter = spring({ frame, fps, config: theme.spring.smooth });

  const pushIn = interpolate(frame, [0, Math.max(1, durationInFrames)], [1.0, 1.015], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  if (mode === "hidden-audio-only") {
    if (overlayMode || !clip.exists) return null;
    return (
      <Html5Video
        src={staticFile(clip.file)}
        trimBefore={Math.round(startFromSec * 30)}
        volume={volume}
        style={{ width: 1, height: 1, opacity: 0, position: "absolute" }}
      />
    );
  }

  const objPos =
    focus === "left" ? "18% 18%" : focus === "right" ? "82% 18%" : "50% 20%";

  const frameStyle: React.CSSProperties =
    mode === "pip-bottom-right"
      ? {
          position: "absolute",
          bottom: 145,
          right: theme.safeZone.x,
          width: 390,
          height: 230,
          borderRadius: 24,
          overflow: "hidden",
          border: `2px solid ${theme.colors.glassBorder}`,
          boxShadow: "0 24px 56px rgba(0,0,0,0.65)",
          zIndex: 25,
          opacity: enter,
          transform: `scale(${interpolate(enter, [0, 1], [0.88, 1])})`,
        }
      : mode === "pip-bottom-left"
      ? {
          position: "absolute",
          bottom: 145,
          left: theme.safeZone.x,
          width: 390,
          height: 230,
          borderRadius: 24,
          overflow: "hidden",
          border: `2px solid ${theme.colors.glassBorder}`,
          boxShadow: "0 24px 56px rgba(0,0,0,0.65)",
          zIndex: 25,
          opacity: enter,
          transform: `scale(${interpolate(enter, [0, 1], [0.88, 1])})`,
        }
      : mode === "split-right"
      ? {
          position: "absolute",
          top: 90,
          bottom: 130,
          right: theme.safeZone.x,
          width: "42%",
          borderRadius: 28,
          overflow: "hidden",
          border: `1px solid ${theme.colors.glassBorder}`,
          boxShadow: "0 28px 64px rgba(0,0,0,0.55)",
          zIndex: 15,
        }
      : mode === "split-left"
      ? {
          position: "absolute",
          top: 90,
          bottom: 130,
          left: theme.safeZone.x,
          width: "42%",
          borderRadius: 28,
          overflow: "hidden",
          border: `1px solid ${theme.colors.glassBorder}`,
          boxShadow: "0 28px 64px rgba(0,0,0,0.55)",
          zIndex: 15,
        }
      : {
          position: "absolute",
          inset: 0,
          overflow: "hidden",
          zIndex: 10,
        };

  if (overlayMode) {
    if (mode === "hero") return null;
    // Draw hollow frosted glass frame border cleanly over FFmpeg-composited video cutout
    return (
      <div
        style={{
          ...frameStyle,
          backgroundColor: "transparent",
          boxShadow: "none",
          border: `2px solid rgba(247, 250, 248, 0.22)`,
        }}
      />
    );
  }

  return (
    <div style={frameStyle}>
      {clip.exists ? (
        <Html5Video
          src={staticFile(clip.file)}
          trimBefore={Math.round(startFromSec * 30)}
          volume={volume}
          style={{
            width: "100%",
            height: "100%",
            objectFit: "cover",
            objectPosition: objPos,
            transformOrigin: "50% 10%",
            transform: `scale(${pushIn})`,
          }}
        />
      ) : (
        <DropInSlotCard
          clipId={clipId}
          title={title}
          beatNote={beatNote}
          targetFile={clip.rawExpected || `media/raw/${clipId}.mp4`}
          durationSec={clip.durationSec}
          compact={mode !== "hero"}
        />
      )}
    </div>
  );
};

export const BrandStinger: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const logoSpring = spring({ frame, fps, config: theme.spring.smooth });
  const titleSpring = spring({ frame: frame - 10, fps, config: theme.spring.snappy });
  const subSpring = spring({ frame: frame - 20, fps, config: theme.spring.snappy });
  const glowPulse = 0.75 + 0.25 * Math.sin(frame / 18);

  return (
    <AbsoluteFill
      style={{
        justifyContent: "center",
        alignItems: "center",
        flexDirection: "column",
        gap: 24,
        zIndex: 30,
      }}
    >
      <div
        style={{
          position: "relative",
          opacity: logoSpring,
          transform: `scale(${interpolate(logoSpring, [0, 1], [0.8, 1])})`,
        }}
      >
        <div
          style={{
            position: "absolute",
            inset: -44,
            borderRadius: "50%",
            background: `radial-gradient(circle, ${theme.colors.emeraldGlow}44, transparent 70%)`,
            opacity: glowPulse,
            filter: "blur(20px)",
          }}
        />
        <Img
          src={staticFile("assets/readme-icon.png")}
          style={{ width: 156, height: 156, borderRadius: 34, position: "relative" }}
        />
      </div>

      <div
        style={{
          opacity: titleSpring,
          transform: `translateY(${interpolate(titleSpring, [0, 1], [24, 0])}px)`,
          fontFamily: theme.fonts.latin,
          fontSize: 82,
          fontWeight: 700,
          letterSpacing: "-0.02em",
          color: theme.colors.text,
        }}
      >
        FarmLens
      </div>

      <div
        dir="rtl"
        style={{
          opacity: subSpring,
          transform: `translateY(${interpolate(subSpring, [0, 1], [20, 0])}px)`,
          fontFamily: theme.fonts.arabic,
          fontSize: 38,
          fontWeight: 700,
          color: theme.colors.emeraldGlow,
        }}
      >
        أربعة أدلة. قرار واحد صادق.
      </div>

      <div
        style={{
          opacity: subSpring,
          fontFamily: theme.fonts.mono,
          fontSize: 20,
          color: theme.colors.textMuted,
          letterSpacing: "0.06em",
        }}
      >
        EJ-KOSEN · Regeneron ISEF PLNT · Egyptian ISF
      </div>
    </AbsoluteFill>
  );
};
