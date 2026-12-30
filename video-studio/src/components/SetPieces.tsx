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
import { useAudioData, visualizeAudio } from "@remotion/media-utils";
import { theme } from "../theme";
import { BiDi, Camera25D, Entrance } from "./FilmStack";

/**
 * SET-PIECE #1: Lab-to-Field Collapse (v1_s1, 0:17 -> 0:27)
 * 99.35% (Emerald) -> 15-frame hold -> physical fracture/drop to 31.4% (Crimson)
 */
export const LabToFieldCollapse: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps, durationInFrames } = useVideoConfig();

  // Proportional timing inside whatever length v1_s1 gives the collapse beat
  const climbEnd = Math.max(24, Math.round(durationInFrames * 0.28));
  const holdEnd = climbEnd + 14;
  const dropEnd = Math.max(holdEnd + 24, Math.round(durationInFrames * 0.62));

  const climb = interpolate(frame, [0, climbEnd], [0, 99.35], {
    easing: theme.ease.out,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const collapseProgress = interpolate(frame, [holdEnd, dropEnd], [0, 1], {
    easing: theme.ease.dramatic,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  const isCollapsed = frame >= holdEnd;
  const displayVal = isCollapsed
    ? interpolate(collapseProgress, [0, 1], [99.35, 31.4], {
        easing: theme.ease.dramatic,
        extrapolateLeft: "clamp",
        extrapolateRight: "clamp",
      })
    : climb;

  const fractureTilt = isCollapsed
    ? interpolate(collapseProgress, [0, 0.35, 1], [0, -4.5, 0], {
        easing: theme.ease.out,
        extrapolateLeft: "clamp",
        extrapolateRight: "clamp",
      })
    : 0;
  const fractureDropY = isCollapsed
    ? interpolate(collapseProgress, [0, 0.4, 1], [0, 16, 0], {
        easing: theme.ease.dramatic,
        extrapolateLeft: "clamp",
        extrapolateRight: "clamp",
      })
    : 0;

  const activeColor = isCollapsed
    ? theme.colors.crimsonGlow
    : theme.colors.emeraldGlow;

  const barWidthPct = Math.max(8, Math.min(100, displayVal));
  const deltaSpring = spring({
    frame: frame - (dropEnd - 10),
    fps,
    config: theme.spring.snappy,
  });
  const faoSpring = spring({
    frame: frame - 12,
    fps,
    config: theme.spring.snappy,
  });

  return (
    <Camera25D zoomFrom={0.99} zoomTo={1.04} rotateYFrom={1.5} rotateYTo={-1.5}>
      <AbsoluteFill
        style={{
          justifyContent: "center",
          alignItems: "flex-end",
          paddingRight: theme.safeZone.x + 24,
          paddingLeft: theme.safeZone.x,
        }}
      >
        <div
          dir="rtl"
          style={{
            display: "flex",
            flexDirection: "column",
            alignItems: "flex-start",
            gap: 22,
            maxWidth: 760,
            backgroundColor: "rgba(5, 12, 9, 0.72)",
            border: `1px solid ${theme.colors.glassBorder}`,
            borderRadius: 28,
            padding: "36px 44px",
            transform: `translateY(${fractureDropY}px) rotate(${fractureTilt}deg)`,
          }}
        >
          <div
            style={{
              fontFamily: theme.fonts.arabic,
              fontSize: 28,
              fontWeight: 700,
              color: theme.colors.textMuted,
            }}
          >
            {isCollapsed
              ? "انهيار الدقة في الحقل الحقيقي"
              : "دقة المختبر (بيانات معملية مثالية)"}
          </div>

          <div
            style={{
              display: "flex",
              alignItems: "baseline",
              gap: 28,
            }}
          >
            <span
              dir="ltr"
              style={{
                fontFamily: theme.fonts.latin,
                fontSize: 146,
                fontWeight: 700,
                lineHeight: 0.95,
                fontVariantNumeric: "tabular-nums",
                unicodeBidi: "isolate",
                color: activeColor,
                filter: `drop-shadow(0 0 24px ${activeColor}66)`,
              }}
            >
              {displayVal.toFixed(isCollapsed ? 1 : 2)}%
            </span>

            {isCollapsed ? (
              <div
                style={{
                  opacity: deltaSpring,
                  transform: `translateY(${interpolate(deltaSpring, [0, 1], [16, 0])}px)`,
                  padding: "10px 20px",
                  borderRadius: 14,
                  backgroundColor: "rgba(220, 38, 38, 0.18)",
                  border: `1px solid ${theme.colors.crimsonGlow}66`,
                  fontFamily: theme.fonts.mono,
                  fontSize: 30,
                  fontWeight: 700,
                  color: theme.colors.crimsonGlow,
                }}
              >
                <BiDi mono>-67.95%</BiDi>
              </div>
            ) : null}
          </div>

          {/* Animated comparison bar */}
          <div
            style={{
              width: "100%",
              height: 16,
              borderRadius: 999,
              backgroundColor: "rgba(247,250,248,0.10)",
              overflow: "hidden",
            }}
          >
            <div
              style={{
                width: `${barWidthPct}%`,
                height: "100%",
                borderRadius: 999,
                backgroundColor: activeColor,
                boxShadow: `0 0 16px ${activeColor}`,
              }}
            />
          </div>

          {/* Subtle FAO 40% crop-loss pill */}
          <div
            style={{
              opacity: faoSpring,
              transform: `translateY(${interpolate(faoSpring, [0, 1], [12, 0])}px)`,
              display: "inline-flex",
              alignItems: "center",
              gap: 12,
              padding: "10px 18px",
              borderRadius: 999,
              backgroundColor: "rgba(255,255,255,0.06)",
              border: `1px solid ${theme.colors.glassBorder}`,
              fontFamily: theme.fonts.arabic,
              fontSize: 22,
              color: theme.colors.text,
            }}
          >
            <span>خسائر المحاصيل عالميًا: حتى</span>
            <span style={{ color: theme.colors.amberGlow, fontWeight: 700 }}>
              <BiDi mono>40% (FAO)</BiDi>
            </span>
          </div>
        </div>
      </AbsoluteFill>
    </Camera25D>
  );
};

/**
 * SET-PIECE #2: Dead 50.0% Soil ECG Flatline (v1_s2_peshoy, 0:16 -> 0:32)
 */
export const ECGFlatlineMonitor: React.FC<{ disconnectFrame?: number }> = ({
  disconnectFrame = 78,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const width = 760;
  const height = 220;
  const midY = height / 2;
  const isDisconnected = frame >= disconnectFrame;

  const snapSpring = spring({
    frame: frame - disconnectFrame,
    fps,
    config: theme.spring.snappy,
  });

  const points: string[] = [];
  for (let x = 0; x <= width; x += 6) {
    const sampleFrame = frame - (width - x) * 0.35;
    let y = midY;
    if (sampleFrame < disconnectFrame) {
      y =
        midY +
        Math.sin(sampleFrame * 0.22) * 30 +
        Math.sin(sampleFrame * 0.55) * 11;
    } else {
      y = midY;
    }
    points.push(`${x},${y.toFixed(1)}`);
  }

  const activeColor = isDisconnected
    ? theme.colors.crimsonGlow
    : theme.colors.waterGlow;

  return (
    <Camera25D zoomFrom={0.98} zoomTo={1.03} rotateYFrom={-1.8} rotateYTo={1.2}>
      <AbsoluteFill
        style={{
          justifyContent: "center",
          alignItems: "center",
          paddingBottom: 60,
        }}
      >
        <div
          dir="rtl"
          style={{
            backgroundColor: "rgba(5, 12, 9, 0.84)",
            border: `1.5px solid ${activeColor}55`,
            borderRadius: 28,
            padding: "32px 42px",
            display: "flex",
            flexDirection: "column",
            gap: 18,
            width: 860,
            boxShadow: "0 30px 70px rgba(0,0,0,0.6)",
          }}
        >
          {/* Header row: Connector status */}
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "center",
            }}
          >
            <div
              style={{
                fontFamily: theme.fonts.arabic,
                fontSize: 26,
                fontWeight: 700,
                color: theme.colors.text,
              }}
            >
              إشارة حساس رطوبة التربة (النظام القديم)
            </div>

            <div
              style={{
                padding: "8px 18px",
                borderRadius: 999,
                backgroundColor: isDisconnected
                  ? "rgba(220, 38, 38, 0.2)"
                  : "rgba(2, 132, 199, 0.2)",
                border: `1px solid ${activeColor}`,
                fontFamily: theme.fonts.mono,
                fontSize: 18,
                fontWeight: 700,
                color: activeColor,
              }}
            >
              <BiDi mono>
                {isDisconnected ? "⚡ UNPLUGGED" : "● LIVE SIGNAL"}
              </BiDi>
            </div>
          </div>

          {/* Oscilloscope SVG */}
          <div
            style={{
              position: "relative",
              backgroundColor: "rgba(3, 8, 6, 0.75)",
              borderRadius: 18,
              border: "1px solid rgba(247,250,248,0.08)",
              padding: "12px 16px",
            }}
          >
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
                stroke={activeColor}
                strokeWidth={4.5}
                strokeLinecap="round"
                strokeLinejoin="round"
                points={points.join(" ")}
                style={{
                  filter: `drop-shadow(0 0 12px ${activeColor})`,
                }}
              />
            </svg>
          </div>

          {/* Flatline stamp */}
          <div
            style={{
              display: "flex",
              justifyContent: "space-between",
              alignItems: "center",
            }}
          >
            <div
              style={{
                fontFamily: theme.fonts.arabic,
                fontSize: 24,
                fontWeight: 700,
                color: isDisconnected
                  ? theme.colors.crimsonGlow
                  : theme.colors.textMuted,
                opacity: isDisconnected ? snapSpring : 0.7,
                transform: `translateY(${isDisconnected ? interpolate(snapSpring, [0, 1], [10, 0]) : 0}px)`,
              }}
            >
              {isDisconnected
                ? "قيمة وهمية مضللة — الحساس مفصول تمامًا!"
                : "قراءة رطوبة حية متغيرة..."}
            </div>

            <div
              dir="ltr"
              style={{
                fontFamily: theme.fonts.mono,
                fontSize: 48,
                fontWeight: 700,
                color: activeColor,
                fontVariantNumeric: "tabular-nums",
              }}
            >
              {isDisconnected
                ? "50.0%"
                : `${(42 + Math.sin(frame * 0.22) * 8).toFixed(1)}%`}
            </div>
          </div>
        </div>
      </AbsoluteFill>
    </Camera25D>
  );
};

/**
 * SET-PIECE #3: Live 0.594 -> 0.01 Coordinate Curve & Optical Prism (v1_s3, 0:00 -> 0:20)
 */
export const MathProof0594AndPrism: React.FC<{
  prismStartFrame?: number;
}> = ({ prismStartFrame = 360 }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const isPrismAct = frame >= prismStartFrame;

  // Act A: Coordinate Plot (0 .. prismStartFrame), reserving >= 16 frames hold at (99%, 0.594)
  const plotEnd = Math.max(60, Math.min(180, prismStartFrame - 20));
  const cVal = interpolate(frame, [14, plotEnd], [0, 0.99], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const rVal = 0.6 * cVal; // S = 0

  const plotW = 720;
  const plotH = 380;
  const padL = 68;
  const padB = 46;
  const padT = 24;
  const padR = 28;
  const innerW = plotW - padL - padR;
  const innerH = plotH - padT - padB;

  const toX = (c: number) => padL + c * innerW;
  const toY = (r: number) => padT + (1 - r) * innerH;

  const threshY = toY(0.5);
  const crossX = toX(0.833);
  const dotX = toX(cVal);
  const dotY = toY(rVal);
  const crossedThreshold = cVal >= 0.833;

  const alarmSpring = spring({
    frame: frame - plotEnd,
    fps,
    config: theme.spring.snappy,
  });

  // Act B: Optical Evidence Separation Prism (prismStartFrame .. end)
  const localPrism = Math.max(0, frame - prismStartFrame);
  const prismEnter = spring({
    frame: localPrism,
    fps,
    config: theme.spring.heavy,
  });
  const rollV = interpolate(localPrism, [16, 62], [0.594, 0.01], {
    easing: theme.ease.dramatic,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  const channels = [
    {
      tag: "V",
      title: "القلق البصري",
      sub: (
        <>
          <BiDi mono>{rollV.toFixed(rollV < 0.1 ? 2 : 3)}</BiDi> · خفض{" "}
          <BiDi mono>-98.3%</BiDi>
        </>
      ),
      color: theme.colors.emeraldGlow,
      delay: 10,
    },
    {
      tag: "W",
      title: "مياه الجذور",
      sub: "مجسين (سطحي + عميق) + عداد تدفق",
      color: theme.colors.waterGlow,
      delay: 16,
    },
    {
      tag: "Q",
      title: "جودة الدليل",
      sub: (
        <>
          حدة الصورة <BiDi mono>(Laplacian)</BiDi> + حداثة{" "}
          <BiDi mono>UTC</BiDi>
        </>
      ),
      color: theme.colors.amberGlow,
      delay: 22,
    },
    {
      tag: "A",
      title: "ثقة القرار",
      sub: "قرار إرشادي صادق للمزارع",
      color: theme.colors.text,
      delay: 28,
    },
  ];

  if (!isPrismAct) {
    return (
      <Camera25D zoomFrom={0.98} zoomTo={1.03} rotateYFrom={-1.5} rotateYTo={1.5}>
        <AbsoluteFill
          style={{
            justifyContent: "center",
            alignItems: "center",
            paddingBottom: 50,
          }}
        >
          <div
            dir="rtl"
            style={{
              backgroundColor: "rgba(5, 12, 9, 0.86)",
              border: `1px solid ${theme.colors.glassBorder}`,
              borderRadius: 28,
              padding: "30px 44px",
              display: "flex",
              flexDirection: "column",
              gap: 18,
              width: 920,
              boxShadow: "0 32px 72px rgba(0,0,0,0.65)",
            }}
          >
            {/* Equation Header */}
            <div
              style={{
                display: "flex",
                justifyContent: "space-between",
                alignItems: "center",
              }}
            >
              <div
                style={{
                  fontFamily: theme.fonts.arabic,
                  fontSize: 28,
                  fontWeight: 700,
                  color: theme.colors.text,
                }}
              >
                البرهان الرياضي: معادلة الدمج القديمة
              </div>
              <div
                style={{
                  padding: "8px 18px",
                  borderRadius: 12,
                  backgroundColor: "rgba(255,255,255,0.06)",
                  border: `1px solid ${theme.colors.glassBorder}`,
                  fontFamily: theme.fonts.mono,
                  fontSize: 22,
                  fontWeight: 700,
                  color: theme.colors.text,
                }}
              >
                <BiDi mono>R = 0.6c + 0.4S (S=0)</BiDi>
              </div>
            </div>

            {/* 2D Coordinate Plot */}
            <div style={{ display: "flex", alignItems: "center", gap: 32 }}>
              <svg width={plotW} height={plotH} viewBox={`0 0 ${plotW} ${plotH}`}>
                {/* False alarm shaded zone (y > 0.50, x > 0.833) */}
                {crossedThreshold ? (
                  <rect
                    x={crossX}
                    y={padT}
                    width={toX(1) - crossX}
                    height={threshY - padT}
                    fill="rgba(239, 68, 68, 0.16)"
                  />
                ) : null}

                {/* Axes */}
                <line
                  x1={padL}
                  y1={padT}
                  x2={padL}
                  y2={padT + innerH}
                  stroke="rgba(247,250,248,0.28)"
                  strokeWidth={2}
                />
                <line
                  x1={padL}
                  y1={padT + innerH}
                  x2={padL + innerW}
                  y2={padT + innerH}
                  stroke="rgba(247,250,248,0.28)"
                  strokeWidth={2}
                />

                {/* Threshold 0.50 */}
                <line
                  x1={padL}
                  y1={threshY}
                  x2={padL + innerW}
                  y2={threshY}
                  stroke={theme.colors.crimsonGlow}
                  strokeWidth={2.5}
                  strokeDasharray="10 8"
                />
                <text
                  x={padL + 14}
                  y={threshY - 12}
                  textAnchor="start"
                  direction="ltr"
                  fill={theme.colors.crimsonGlow}
                  fontSize="16"
                  fontWeight="700"
                  fontFamily={theme.fonts.mono}
                >
                  0.50 ALARM THRESHOLD
                </text>

                {/* Curve path y = 0.6c */}
                <line
                  x1={toX(0)}
                  y1={toY(0)}
                  x2={dotX}
                  y2={dotY}
                  stroke={
                    crossedThreshold
                      ? theme.colors.crimsonGlow
                      : theme.colors.waterGlow
                  }
                  strokeWidth={5}
                  strokeLinecap="round"
                  style={{
                    filter: crossedThreshold
                      ? `drop-shadow(0 0 10px ${theme.colors.crimsonGlow})`
                      : undefined,
                  }}
                />

                {/* Moving point */}
                <circle
                  cx={dotX}
                  cy={dotY}
                  r={9}
                  fill={
                    crossedThreshold
                      ? theme.colors.crimsonGlow
                      : theme.colors.waterGlow
                  }
                  stroke="#fff"
                  strokeWidth={2.5}
                />

                {/* Axis labels */}
                <text
                  x={padL - 12}
                  y={padT + 14}
                  textAnchor="end"
                  direction="ltr"
                  fill={theme.colors.textMuted}
                  fontSize="15"
                  fontFamily={theme.fonts.mono}
                >
                  1.0
                </text>
                <text
                  x={padL - 12}
                  y={padT + innerH}
                  textAnchor="end"
                  direction="ltr"
                  fill={theme.colors.textMuted}
                  fontSize="15"
                  fontFamily={theme.fonts.mono}
                >
                  0.0
                </text>
                <text
                  x={padL + innerW}
                  y={padT + innerH + 28}
                  textAnchor="end"
                  direction="ltr"
                  fill={theme.colors.textMuted}
                  fontSize="15"
                  fontFamily={theme.fonts.mono}
                >
                  100%
                </text>
              </svg>

              {/* Live Readout */}
              <div
                style={{
                  display: "flex",
                  flexDirection: "column",
                  gap: 16,
                  minWidth: 190,
                }}
              >
                <div
                  style={{
                    fontFamily: theme.fonts.arabic,
                    fontSize: 20,
                    color: theme.colors.textMuted,
                  }}
                >
                  درجة الخطر <BiDi mono>(R)</BiDi>
                </div>
                <div
                  dir="ltr"
                  style={{
                    fontFamily: theme.fonts.mono,
                    fontSize: 64,
                    fontWeight: 700,
                    color: crossedThreshold
                      ? theme.colors.crimsonGlow
                      : theme.colors.text,
                    fontVariantNumeric: "tabular-nums",
                  }}
                >
                  {rVal.toFixed(3)}
                </div>
                <div
                  style={{
                    fontFamily: theme.fonts.mono,
                    fontSize: 20,
                    color: theme.colors.textMuted,
                  }}
                >
                  <BiDi mono>c = {(cVal * 100).toFixed(0)}%</BiDi>
                </div>
              </div>
            </div>

            {cVal >= 0.985 ? (
              <div
                style={{
                  opacity: alarmSpring,
                  transform: `translateY(${interpolate(alarmSpring, [0, 1], [12, 0])}px)`,
                  padding: "12px 22px",
                  borderRadius: 14,
                  backgroundColor: "rgba(220, 38, 38, 0.2)",
                  border: `1px solid ${theme.colors.crimsonGlow}`,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 25,
                  fontWeight: 700,
                  color: theme.colors.crimsonGlow,
                  textAlign: "center",
                }}
              >
                إنذار مرض كاذب لنبتة سليمة{" "}
                <BiDi mono>99% (0.594 &gt; 0.50)</BiDi>!
              </div>
            ) : null}
          </div>
        </AbsoluteFill>
      </Camera25D>
    );
  }

  // Act B: Optical Evidence Separation Prism
  return (
    <Camera25D zoomFrom={0.99} zoomTo={1.04} rotateYFrom={1.5} rotateYTo={-1.2}>
      <AbsoluteFill
        style={{
          justifyContent: "center",
          alignItems: "center",
          paddingBottom: 40,
        }}
      >
        <div
          dir="rtl"
          style={{
            display: "flex",
            alignItems: "center",
            gap: 36,
            backgroundColor: "rgba(5, 12, 9, 0.84)",
            border: `1px solid ${theme.colors.glassBorder}`,
            borderRadius: 28,
            padding: "36px 48px",
            opacity: prismEnter,
            transform: `scale(${interpolate(prismEnter, [0, 1], [0.94, 1])})`,
          }}
        >
          {/* Incoming single merged beam */}
          <div
            style={{
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              gap: 12,
            }}
          >
            <div
              dir="ltr"
              style={{
                fontFamily: theme.fonts.mono,
                fontSize: 42,
                fontWeight: 700,
                color: theme.colors.crimsonGlow,
              }}
            >
              0.594
            </div>
            <div
              style={{
                width: 110,
                height: 6,
                borderRadius: 99,
                backgroundColor: theme.colors.crimsonGlow,
                boxShadow: `0 0 14px ${theme.colors.crimsonGlow}`,
              }}
            />
            <div
              style={{
                fontFamily: theme.fonts.arabic,
                fontSize: 18,
                color: theme.colors.textMuted,
              }}
            >
              رقم مدموج خادع
            </div>
          </div>

          {/* 2.5D Translucent Glass Prism */}
          <div
            style={{
              width: 150,
              height: 170,
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              justifyContent: "center",
              position: "relative",
            }}
          >
            <svg width={150} height={150} viewBox="0 0 150 150">
              <polygon
                points="75,14 140,132 10,132"
                fill="rgba(247, 250, 248, 0.08)"
                stroke="rgba(247, 250, 248, 0.45)"
                strokeWidth={2.5}
              />
            </svg>
            <div
              style={{
                fontFamily: theme.fonts.arabic,
                fontSize: 20,
                fontWeight: 700,
                color: theme.colors.emeraldGlow,
                marginTop: 4,
              }}
            >
              فصل الأدلة
            </div>
          </div>

          {/* 4 Refracted Parallel Channels */}
          <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
            {channels.map((ch) => {
              const s = spring({
                frame: localPrism - ch.delay,
                fps,
                config: theme.spring.snappy,
              });
              return (
                <div
                  key={ch.tag}
                  style={{
                    opacity: s,
                    transform: `translateX(${interpolate(s, [0, 1], [-24, 0])}px)`,
                    display: "flex",
                    alignItems: "center",
                    gap: 16,
                    padding: "12px 22px",
                    borderRadius: 16,
                    backgroundColor: "rgba(255,255,255,0.04)",
                    border: `1px solid ${ch.color}55`,
                    minWidth: 420,
                  }}
                >
                  <span
                    style={{
                      width: 38,
                      height: 38,
                      borderRadius: 10,
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "center",
                      backgroundColor: `${ch.color}22`,
                      color: ch.color,
                      fontFamily: theme.fonts.mono,
                      fontSize: 20,
                      fontWeight: 700,
                    }}
                  >
                    <BiDi mono>{ch.tag}</BiDi>
                  </span>
                  <div style={{ display: "flex", flexDirection: "column" }}>
                    <span
                      style={{
                        fontFamily: theme.fonts.arabic,
                        fontSize: 23,
                        fontWeight: 700,
                        color: theme.colors.text,
                      }}
                    >
                      {ch.title}
                    </span>
                    <span
                      style={{
                        fontFamily: theme.fonts.arabic,
                        fontSize: 18,
                        color: ch.color,
                        fontWeight: 600,
                      }}
                    >
                      {ch.sub}
                    </span>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </AbsoluteFill>
    </Camera25D>
  );
};

/**
 * SET-PIECE #4: Live Fault-Injection Telemetry HUD (v2_s3, Top-Right Corner)
 */
export const FaultInjectionHUD: React.FC<{
  mode: "blur" | "unplugged";
  position?: "top-left" | "top-right";
}> = ({ mode, position = "top-left" }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const enter = spring({ frame, fps, config: theme.spring.snappy });

  const isBlur = mode === "blur";
  const accent = isBlur ? theme.colors.amberGlow : theme.colors.crimsonGlow;

  return (
    <div
      dir="rtl"
      style={{
        position: "absolute",
        top: theme.safeZone.y + 10,
        left: position === "top-left" ? theme.safeZone.x : undefined,
        right: position === "top-right" ? theme.safeZone.x : undefined,
        width: 490,
        opacity: enter,
        transform: `translateY(${interpolate(enter, [0, 1], [-18, 0])}px) scale(${interpolate(enter, [0, 1], [0.94, 1])})`,
        backgroundColor: "rgba(5, 12, 9, 0.88)",
        border: `1.5px solid ${accent}88`,
        borderRadius: 20,
        padding: "20px 24px",
        display: "flex",
        flexDirection: "column",
        gap: 12,
        boxShadow: "0 20px 48px rgba(0,0,0,0.6)",
        zIndex: 45,
      }}
    >
      <div
        style={{
          fontFamily: theme.fonts.mono,
          fontSize: 16,
          fontWeight: 700,
          color: accent,
        }}
      >
        <BiDi mono>
          {isBlur
            ? "LIVE FAULT #1 · BLUR_DETECTED"
            : "LIVE FAULT #2 · PROBE_UNPLUGGED"}
        </BiDi>
      </div>

      {isBlur ? (
        <>
          <div
            style={{
              fontFamily: theme.fonts.mono,
              fontSize: 20,
              fontWeight: 700,
              color: theme.colors.text,
            }}
          >
            <BiDi mono>QUALITY GUARD: BLOCKED</BiDi>
          </div>
          <div
            style={{
              fontFamily: theme.fonts.arabic,
              fontSize: 22,
              fontWeight: 700,
              color: theme.colors.amberGlow,
            }}
          >
            امتناع عن التخمين — نظّف العدسة وأعد التصوير
          </div>
        </>
      ) : (
        <>
          <div
            style={{
              display: "flex",
              alignItems: "center",
              gap: 14,
              fontFamily: theme.fonts.arabic,
              fontSize: 22,
              fontWeight: 700,
            }}
          >
            <span
              style={{
                textDecoration: "line-through",
                color: theme.colors.crimsonGlow,
                fontFamily: theme.fonts.mono,
              }}
            >
              <BiDi mono>50%</BiDi>
            </span>
            <span style={{ color: theme.colors.amberGlow }}>
              <BiDi mono>W:</BiDi> غير متاح{" "}
              <BiDi mono>(UNAVAILABLE)</BiDi>
            </span>
          </div>
          <div
            style={{
              fontFamily: theme.fonts.arabic,
              fontSize: 20,
              fontWeight: 700,
              color: theme.colors.emeraldGlow,
            }}
          >
            <BiDi mono>V:</BiDi> الكاميرا مستمرة بشكل مستقل ✅
          </div>
        </>
      )}
    </div>
  );
};

const WaveformShell: React.FC<{ bars: number[] }> = ({ bars }) => (
  <Entrance delay={4} fromY={24}>
    <div
      dir="rtl"
      style={{
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        gap: 14,
        padding: "20px 32px",
        borderRadius: 22,
        backgroundColor: "rgba(5, 12, 9, 0.88)",
        border: `1.5px solid ${theme.colors.emeraldGlow}66`,
        boxShadow: "0 20px 56px rgba(0,0,0,0.6)",
      }}
    >
      <div
        dir="ltr"
        style={{
          display: "flex",
          alignItems: "center",
          gap: 6,
          height: 76,
        }}
      >
        {bars.map((amp, i) => {
          const h = Math.max(10, Math.min(74, Math.pow(Math.max(0.01, amp), 0.62) * 165));
          return (
            <div
              key={i}
              style={{
                width: 7,
                height: h,
                borderRadius: 999,
                background: `linear-gradient(180deg, ${theme.colors.emeraldGlow}, ${theme.colors.emerald})`,
                boxShadow: `0 0 10px ${theme.colors.emeraldGlow}77`,
              }}
            />
          );
        })}
      </div>
      <div
        style={{
          fontFamily: theme.fonts.arabic,
          fontSize: 22,
          fontWeight: 700,
          color: theme.colors.emeraldGlow,
        }}
      >
        <BiDi mono>Piper TTS</BiDi> · صوت عربي محلي بدون إنترنت
      </div>
    </div>
  </Entrance>
);

const LiveAudioWaveform: React.FC<{ audioSrc: string; barCount: number }> = ({
  audioSrc,
  barCount,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const audioData = useAudioData(staticFile(audioSrc));
  let bars: number[];
  if (audioData) {
    const raw = visualizeAudio({
      fps,
      frame,
      audioData,
      numberOfSamples: 32,
      smoothing: true,
    });
    // Mirror active vocal spectrum (bins 0..17) symmetrically around center
    const half = Math.max(8, Math.floor(barCount / 2));
    const vocal = raw.slice(0, half);
    bars = [...vocal.slice().reverse(), ...vocal];
  } else {
    bars = Array.from(
      { length: barCount },
      (_, i) => 0.16 + Math.abs(Math.sin(frame * 0.24 + i * 0.45)) * 0.48
    );
  }
  return <WaveformShell bars={bars} />;
};

/**
 * SET-PIECE #5: Real Audio-Reactive Piper TTS Waveform (v2_s4, 0:20 -> 0:31)
 */
export const AudioReactiveWaveform: React.FC<{
  audioSrc?: string;
  barCount?: number;
}> = ({ audioSrc, barCount = 36 }) => {
  const frame = useCurrentFrame();
  if (audioSrc) {
    return <LiveAudioWaveform audioSrc={audioSrc} barCount={barCount} />;
  }
  const fallbackBars = Array.from(
    { length: barCount },
    (_, i) => 0.16 + Math.abs(Math.sin(frame * 0.24 + i * 0.45)) * 0.48
  );
  return <WaveformShell bars={fallbackBars} />;
};

/**
 * 3D Specular Phone Stage for framed Flutter screenshots
 */
export const SpecularPhoneStage: React.FC<{
  src: string;
  rotateY?: number;
  delay?: number;
  height?: number;
}> = ({ src, rotateY = -10, delay = 0, height = 620 }) => {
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
      <Img src={staticFile(src)} style={{ height, width: "auto" }} />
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

/**
 * Quality & Freshness Laser Scanner (v1_s4_peshoy Beat 2)
 */
export const QualityGateScanner: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const scanY = interpolate(frame % 75, [0, 75], [0, 100], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const stamp = spring({
    frame: frame - 32,
    fps,
    config: theme.spring.snappy,
  });

  return (
    <Entrance delay={4}>
      <div
        dir="rtl"
        style={{
          backgroundColor: "rgba(5, 12, 9, 0.84)",
          border: `1px solid ${theme.colors.glassBorder}`,
          borderRadius: 24,
          padding: "32px 36px",
          display: "flex",
          flexDirection: "column",
          gap: 20,
          position: "relative",
          overflow: "hidden",
        }}
      >
        <div
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: `${scanY}%`,
            height: 2,
            backgroundColor: theme.colors.emeraldGlow,
            boxShadow: `0 0 14px ${theme.colors.emeraldGlow}`,
            opacity: 0.6,
          }}
        />
        <div
          style={{
            fontFamily: theme.fonts.arabic,
            fontSize: 28,
            fontWeight: 700,
            color: theme.colors.text,
          }}
        >
          بوابة جودة الدليل وفحص الحداثة
        </div>

        <div
          style={{
            fontFamily: theme.fonts.arabic,
            fontSize: 22,
            color: theme.colors.emeraldGlow,
            fontWeight: 600,
          }}
        >
          ✅ حدة الصورة <BiDi mono>(Laplacian)</BiDi> · ✅ حداثة الحساسات{" "}
          <BiDi mono>(UTC)</BiDi>
        </div>

        <div
          style={{
            opacity: stamp,
            transform: `scale(${interpolate(stamp, [0, 1], [0.92, 1])})`,
            padding: "14px 20px",
            borderRadius: 14,
            backgroundColor: "rgba(217, 119, 6, 0.16)",
            border: `1px solid ${theme.colors.amberGlow}88`,
            fontFamily: theme.fonts.arabic,
            fontSize: 24,
            fontWeight: 700,
            color: theme.colors.amberGlow,
          }}
        >
          ممنوع التخمين — <BiDi>Abstention Over Guessing</BiDi>
        </div>
      </div>
    </Entrance>
  );
};

/**
 * Phase 2 Prespecified Targets — Radial SVG Arc Gauges (v1_s5)
 */
export const Phase2Gauges: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const p1 = interpolate(frame, [10, 56], [0, 0.85], {
    easing: theme.ease.out,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const p2 = interpolate(frame, [20, 66], [0, 0.2], {
    easing: theme.ease.out,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const timelineSpring = spring({
    frame: frame - 36,
    fps,
    config: theme.spring.snappy,
  });

  const radius = 84;
  const circ = 2 * Math.PI * radius;

  const variants = ["A", "B", "C", "D", "D−"];

  return (
    <Camera25D zoomFrom={0.98} zoomTo={1.03} rotateYFrom={-1.5} rotateYTo={1.5}>
      <AbsoluteFill
        style={{
          justifyContent: "center",
          alignItems: "center",
          paddingBottom: 40,
        }}
      >
        <div
          dir="rtl"
          style={{
            backgroundColor: "rgba(5, 12, 9, 0.86)",
            border: `1px solid ${theme.colors.amberGlow}55`,
            borderRadius: 28,
            padding: "34px 48px",
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            gap: 28,
          }}
        >
          <div
            style={{
              fontFamily: theme.fonts.arabic,
              fontSize: 32,
              fontWeight: 700,
              color: theme.colors.amberGlow,
            }}
          >
            أهداف مستهدفة للتجربة الحقلية (لم تُقَس بعد)
          </div>

          <div style={{ display: "flex", gap: 64 }}>
            {/* Gauge 1: >= 85% */}
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                alignItems: "center",
                gap: 12,
              }}
            >
              <svg width={200} height={200} viewBox="0 0 200 200">
                <circle
                  cx={100}
                  cy={100}
                  r={radius}
                  fill="none"
                  stroke="rgba(247,250,248,0.12)"
                  strokeWidth={14}
                />
                <circle
                  cx={100}
                  cy={100}
                  r={radius}
                  fill="none"
                  stroke={theme.colors.amberGlow}
                  strokeWidth={14}
                  strokeLinecap="round"
                  strokeDasharray={circ}
                  strokeDashoffset={circ * (1 - p1)}
                  transform="rotate(-90 100 100)"
                />
                <text
                  x={100}
                  y={112}
                  textAnchor="middle"
                  direction="ltr"
                  unicodeBidi="bidi-override"
                  fill={theme.colors.text}
                  fontSize="38"
                  fontWeight="700"
                  fontFamily={theme.fonts.mono}
                >
                  ≥{Math.round(p1 * 100)}%
                </text>
              </svg>
              <div
                style={{
                  fontFamily: theme.fonts.arabic,
                  fontSize: 22,
                  fontWeight: 700,
                  color: theme.colors.text,
                }}
              >
                حساسية الكشف المستهدفة
              </div>
            </div>

            {/* Gauge 2: >= 20% */}
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                alignItems: "center",
                gap: 12,
              }}
            >
              <svg width={200} height={200} viewBox="0 0 200 200">
                <circle
                  cx={100}
                  cy={100}
                  r={radius}
                  fill="none"
                  stroke="rgba(247,250,248,0.12)"
                  strokeWidth={14}
                />
                <circle
                  cx={100}
                  cy={100}
                  r={radius}
                  fill="none"
                  stroke={theme.colors.amberGlow}
                  strokeWidth={14}
                  strokeLinecap="round"
                  strokeDasharray={circ}
                  strokeDashoffset={circ * (1 - p2)}
                  transform="rotate(-90 100 100)"
                />
                <text
                  x={100}
                  y={112}
                  textAnchor="middle"
                  direction="ltr"
                  unicodeBidi="bidi-override"
                  fill={theme.colors.text}
                  fontSize="38"
                  fontWeight="700"
                  fontFamily={theme.fonts.mono}
                >
                  ≥{Math.round(p2 * 100)}%
                </text>
              </svg>
              <div
                style={{
                  fontFamily: theme.fonts.arabic,
                  fontSize: 22,
                  fontWeight: 700,
                  color: theme.colors.text,
                }}
              >
                خفض الإنذارات الكاذبة
              </div>
            </div>
          </div>

          {/* 12-week 5-variant timeline */}
          <div
            style={{
              opacity: timelineSpring,
              transform: `translateY(${interpolate(timelineSpring, [0, 1], [16, 0])}px)`,
              display: "flex",
              alignItems: "center",
              gap: 14,
              padding: "12px 24px",
              borderRadius: 999,
              backgroundColor: "rgba(255,255,255,0.05)",
              border: `1px solid ${theme.colors.glassBorder}`,
            }}
          >
            <span
              style={{
                fontFamily: theme.fonts.arabic,
                fontSize: 20,
                color: theme.colors.textMuted,
              }}
            >
              بروتوكول <BiDi mono>12</BiDi> أسبوع · <BiDi mono>5</BiDi> نماذج:
            </span>
            {variants.map((v) => (
              <span
                key={v}
                style={{
                  padding: "4px 12px",
                  borderRadius: 8,
                  backgroundColor: "rgba(251, 191, 36, 0.16)",
                  color: theme.colors.amberGlow,
                  fontFamily: theme.fonts.mono,
                  fontSize: 18,
                  fontWeight: 700,
                }}
              >
                <BiDi mono>{v}</BiDi>
              </span>
            ))}
          </div>
        </div>
      </AbsoluteFill>
    </Camera25D>
  );
};
