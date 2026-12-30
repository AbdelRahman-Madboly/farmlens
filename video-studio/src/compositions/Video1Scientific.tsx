import React from "react";
import {
  AbsoluteFill,
  Audio,
  Sequence,
  spring,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import {
  BrandStinger,
  CinematicBrollLayer,
  ClaimBadge,
  KineticCaption,
  LowerThird,
  SpeakerFrame,
} from "../components/CinemaUI";
import {
  BgMesh,
  BiDi,
  Camera25D,
  Entrance,
  Grade,
  ProceduralGrain,
  Vignette,
} from "../components/FilmStack";
import {
  ECGFlatlineMonitor,
  LabToFieldCollapse,
  MathProof0594AndPrism,
  Phase2Gauges,
  QualityGateScanner,
  SpecularPhoneStage,
} from "../components/SetPieces";
import { getClip, manifest, secToFrames } from "../data/manifest";
import { theme } from "../theme";

const J_CUT_FRAMES = 12; // 0.40s smooth documentary overlap

export function getVideo1DurationFrames(): number {
  const s1 = getClip("v1_s1").durationFrames;
  const s2 = getClip("v1_s2_peshoy").durationFrames;
  const s3 = getClip("v1_s3").durationFrames;
  const s4 = getClip("v1_s4_peshoy").durationFrames;
  const s5 = getClip("v1_s5").durationFrames;
  const s6 = getClip("v1_s6_peshoy").durationFrames;
  const s7 = getClip("v1_s7").durationFrames;
  const stinger = secToFrames(manifest.stingerSec || 2.0);
  return Math.min(3600, s1 + s2 + s3 + s4 + s5 + s6 + s7 + stinger - 6 * J_CUT_FRAMES);
}

const SceneWrapper: React.FC<{
  accent?: string;
  overlayMode?: boolean;
  opaqueBg?: boolean;
  children: React.ReactNode;
}> = ({ accent = theme.colors.emerald, overlayMode = false, opaqueBg = true, children }) => (
  <AbsoluteFill style={{ backgroundColor: "transparent" }}>
    {!overlayMode || opaqueBg ? <BgMesh accent={accent} /> : null}
    {children}
    <Grade tint={accent} strength={overlayMode && !opaqueBg ? 0.08 : 0.14} />
    {!overlayMode || opaqueBg ? <ProceduralGrain opacity={0.03} /> : null}
    <Vignette />
  </AbsoluteFill>
);

const V1Scene1: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fSpeaker = Math.round(durationInFrames * 0.45);
  const fCollapse = Math.round(durationInFrames * 0.64);
  const sfxPreRoll = Math.max(0, Math.round((durationInFrames - fCollapse) * 0.30));

  return (
    <SceneWrapper accent={frame >= fCollapse + 24 ? theme.colors.crimson : theme.colors.emerald} overlayMode={overlayMode} opaqueBg={false}>
      <SpeakerFrame
        clipId="v1_s1"
        title="محمود حاتم — الهوك الإنساني وبداية القصة"
        beatNote="مزارع قدام ورقة دبلانة... دقة المعمل 99.35% بتنهار في الحقل لـ 31.4%!"
        mode={frame >= fSpeaker && frame < fCollapse ? "hero" : "hidden-audio-only"}
        focus="right"
        overlayMode={overlayMode}
      />

      {frame < fSpeaker ? (
        <>
          <CinematicBrollLayer
            brollId="broll_01_farmer_dilemma"
            title="حيرة المزارع أمام الورقة الذابلة"
            beatNote="لقطة سينمائية ذهبية لمزارع مصري يفحص ورقة طماطم"
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="broll" position="top-left" />
          <div
            dir="rtl"
            style={{
              position: "absolute",
              top: 140,
              right: theme.safeZone.x,
              display: "flex",
              flexDirection: "column",
              gap: 16,
              zIndex: 30,
            }}
          >
            <Entrance delay={12}>
              <div
                style={{
                  padding: "12px 24px",
                  borderRadius: 16,
                  backgroundColor: "rgba(5, 12, 9, 0.84)",
                  border: `1px solid ${theme.colors.waterGlow}55`,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 28,
                  fontWeight: 700,
                  color: theme.colors.waterGlow,
                }}
              >
                يروي زيادة ويهدر ميه؟ 💧
              </div>
            </Entrance>
            <Entrance delay={36}>
              <div
                style={{
                  padding: "12px 24px",
                  borderRadius: 16,
                  backgroundColor: "rgba(5, 12, 9, 0.84)",
                  border: `1px solid ${theme.colors.amberGlow}55`,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 28,
                  fontWeight: 700,
                  color: theme.colors.amberGlow,
                }}
              >
                ولا يرش مبيد غالي؟ 🧪
              </div>
            </Entrance>
          </div>
        </>
      ) : null}

      {frame >= fSpeaker && frame < fCollapse ? (
        <LowerThird
          name="محمود حاتم & بيشوي نسيم"
          role="معهد الكوزن المصري الياباني EJ-KOSEN · FarmLens"
          position="left"
          startFrame={fSpeaker + 4}
          durationFrames={Math.max(30, fCollapse - fSpeaker - 8)}
        />
      ) : null}

      {frame >= fCollapse ? (
        <Sequence from={fCollapse}>
          <CinematicBrollLayer
            brollId="broll_02_lab_to_field_collapse"
            title="انهيار دقة المختبر في الحقل"
            beatNote="تحوّل درامي من بيئة معملية معقمة إلى حقل طماطم حقيقي"
            dimOpacity={0.36}
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="literature" extra="Mohanty et al." position="top-left" />
          <ClaimBadge kind="broll" position="top-right" />
          <LabToFieldCollapse />
          {!overlayMode ? (
            <Sequence from={sfxPreRoll} durationInFrames={20}>
              <Audio src={staticFile("sfx/alarm_pulse.wav")} volume={0.55} />
            </Sequence>
          ) : null}
        </Sequence>
      ) : null}

      <KineticCaption clipId="v1_s1" />
    </SceneWrapper>
  );
};

const V1Scene2: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { fps, durationInFrames } = useVideoConfig();
  const fFlatline = Math.round(durationInFrames * 0.50);
  const isFlatlinePart = frame >= fFlatline;
  const disconnectAt = Math.round((durationInFrames - fFlatline) * 0.25);

  const beamPulse = 0.7 + 0.3 * Math.sin(frame / 10);
  const leftEnter = spring({ frame, fps, config: theme.spring.smooth });

  return (
    <SceneWrapper accent={isFlatlinePart ? theme.colors.crimson : theme.colors.water} overlayMode={overlayMode} opaqueBg={false}>
      <SpeakerFrame
        clipId="v1_s2_peshoy"
        title="بيشوي نسيم — فشل الأنظمة القديمة (50% + دمج)"
        beatNote="ليه الأنظمة الذكية القديمة كانت بتفشل؟ قيمة وهمية 50% عند فصل الحساس"
        mode={isFlatlinePart ? "pip-bottom-left" : "split-left"}
        focus="left"
        overlayMode={overlayMode}
      />

      <ClaimBadge kind="math" extra="تدقيق الكود" position="top-left" />

      {!isFlatlinePart ? (
        <div
          dir="rtl"
          style={{
            position: "absolute",
            top: 110,
            right: theme.safeZone.x,
            width: "46%",
            bottom: 140,
            display: "flex",
            flexDirection: "column",
            justifyContent: "center",
            gap: 24,
            opacity: leftEnter,
            zIndex: 20,
          }}
        >
          <div
            style={{
              backgroundColor: "rgba(5, 12, 9, 0.86)",
              border: `1px solid ${theme.colors.crimsonGlow}55`,
              borderRadius: 26,
              padding: "30px 34px",
              display: "flex",
              flexDirection: "column",
              gap: 22,
            }}
          >
            <div
              style={{
                fontFamily: theme.fonts.arabic,
                fontSize: 30,
                fontWeight: 700,
                color: theme.colors.text,
              }}
            >
              خلط الإشارات في الأنظمة القديمة
            </div>

            <div style={{ display: "flex", alignItems: "center", gap: 14 }}>
              <div
                style={{
                  padding: "10px 16px",
                  borderRadius: 12,
                  backgroundColor: "rgba(34, 197, 94, 0.14)",
                  border: `1px solid ${theme.colors.emeraldGlow}55`,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 20,
                  color: theme.colors.emeraldGlow,
                }}
              >
                صورة الورقة
              </div>
              <span style={{ color: theme.colors.crimsonGlow, fontSize: 26 }}>+</span>
              <div
                style={{
                  padding: "10px 16px",
                  borderRadius: 12,
                  backgroundColor: "rgba(56, 189, 248, 0.14)",
                  border: `1px solid ${theme.colors.waterGlow}55`,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 20,
                  color: theme.colors.waterGlow,
                }}
              >
                حساس التربة
              </div>
              <span style={{ color: theme.colors.crimsonGlow, fontSize: 26 }}>→</span>
              <div
                style={{
                  padding: "10px 18px",
                  borderRadius: 12,
                  backgroundColor: "rgba(239, 68, 68, 0.2)",
                  border: `1px solid ${theme.colors.crimsonGlow}`,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 20,
                  fontWeight: 700,
                  color: theme.colors.crimsonGlow,
                  opacity: beamPulse,
                }}
              >
                إنذار كاذب!
              </div>
            </div>

            <div
              style={{
                padding: "12px 18px",
                borderRadius: 14,
                backgroundColor: "rgba(34, 197, 94, 0.12)",
                border: `1px solid ${theme.colors.emeraldGlow}44`,
                fontFamily: theme.fonts.arabic,
                fontSize: 22,
                fontWeight: 700,
                color: theme.colors.emeraldGlow,
              }}
            >
              الحقيقة: نبتة سليمة ولا يوجد إهلاك
            </div>
          </div>
        </div>
      ) : (
        <Sequence from={fFlatline}>
          <ECGFlatlineMonitor disconnectFrame={disconnectAt} />
          {!overlayMode ? (
            <Sequence from={Math.max(0, disconnectAt - 2)} durationInFrames={20}>
              <Audio src={staticFile("sfx/alarm_pulse.wav")} volume={0.6} />
            </Sequence>
          ) : null}
        </Sequence>
      )}

      <KineticCaption clipId="v1_s2_peshoy" />
    </SceneWrapper>
  );
};

const V1Scene3: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fPrism = Math.round(durationInFrames * 0.36);
  const fRoot = Math.round(durationInFrames * 0.68);
  const fAruco = Math.round(durationInFrames * 0.85);

  return (
    <SceneWrapper
      accent={frame < fPrism ? theme.colors.crimson : theme.colors.emerald}
      overlayMode={overlayMode}
      opaqueBg={frame < fRoot}
    >
      <SpeakerFrame
        clipId="v1_s3"
        title="محمود حاتم — البرهان الرياضي 0.594 → 0.01 وفصل الأدلة"
        beatNote="إثبات 0.594 بالرياضيات ثم منشور الأدلة الأربعة وعداد التدفق"
        mode={frame >= fAruco ? "split-right" : "hidden-audio-only"}
        focus="right"
        overlayMode={overlayMode}
      />

      {frame < fRoot ? (
        <>
          <ClaimBadge kind="math" extra="تدقيق الكود" position="top-left" />
          <MathProof0594AndPrism prismStartFrame={fPrism} />
          {!overlayMode ? (
            <Sequence from={fPrism + 18} durationInFrames={36}>
              <Audio src={staticFile("sfx/emerald_chime.wav")} volume={0.55} />
            </Sequence>
          ) : null}
        </>
      ) : null}

      {frame >= fRoot && frame < fAruco ? (
        <Sequence from={fRoot}>
          <CinematicBrollLayer
            brollId="broll_03_root_zone_cross_section"
            title="مقطع عرضي لمنطقة الجذور"
            beatNote="مجس سطحي + مجس عميق + عداد تدفق يحاسب على كل لتر"
            dimOpacity={0.24}
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="broll" position="top-left" />
          <div
            dir="rtl"
            style={{
              position: "absolute",
              top: 120,
              right: theme.safeZone.x,
              display: "flex",
              flexDirection: "column",
              gap: 14,
              zIndex: 30,
            }}
          >
            {["مجس سطحي (Root Shallow)", "مجس عميق (Root Deep)", "عداد تدفق — لتر فعلي"].map(
              (label, idx) => (
                <Entrance key={label} delay={idx * 6}>
                  <div
                    style={{
                      padding: "12px 22px",
                      borderRadius: 14,
                      backgroundColor: "rgba(5, 12, 9, 0.84)",
                      border: `1px solid ${theme.colors.waterGlow}66`,
                      fontFamily: theme.fonts.arabic,
                      fontSize: 24,
                      fontWeight: 700,
                      color: theme.colors.waterGlow,
                    }}
                  >
                    ● {label}
                  </div>
                </Entrance>
              )
            )}
          </div>
        </Sequence>
      ) : null}

      {frame >= fAruco ? (
        <div
          dir="rtl"
          style={{
            position: "absolute",
            top: 120,
            left: theme.safeZone.x,
            width: "46%",
            display: "flex",
            flexDirection: "column",
            gap: 20,
            zIndex: 25,
          }}
        >
          <Entrance delay={2}>
            <div
              style={{
                backgroundColor: "rgba(5, 12, 9, 0.88)",
                border: `1px solid ${theme.colors.emeraldGlow}55`,
                borderRadius: 24,
                padding: "28px 34px",
                display: "flex",
                flexDirection: "column",
                gap: 18,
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
                سجل حي للنبتة عبر علامة <BiDi mono>ArUco</BiDi>
              </div>
              <div
                style={{
                  display: "flex",
                  gap: 16,
                  fontFamily: theme.fonts.arabic,
                  fontSize: 22,
                  color: theme.colors.emeraldGlow,
                  fontWeight: 700,
                }}
              >
                <span>يوم 1</span>
                <span>←</span>
                <span>يوم 3</span>
                <span>←</span>
                <span>يوم 7</span>
              </div>
              <div style={{ display: "flex", gap: 14, flexWrap: "wrap" }}>
                <span
                  style={{
                    padding: "8px 18px",
                    borderRadius: 999,
                    backgroundColor: "rgba(34, 197, 94, 0.16)",
                    border: `1px solid ${theme.colors.emeraldGlow}`,
                    fontFamily: theme.fonts.arabic,
                    fontSize: 21,
                    fontWeight: 700,
                    color: theme.colors.emeraldGlow,
                  }}
                >
                  أوفلاين <BiDi mono>100%</BiDi>
                </span>
                <span
                  style={{
                    padding: "8px 18px",
                    borderRadius: 999,
                    backgroundColor: "rgba(56, 189, 248, 0.16)",
                    border: `1px solid ${theme.colors.waterGlow}`,
                    fontFamily: theme.fonts.mono,
                    fontSize: 21,
                    fontWeight: 700,
                    color: theme.colors.waterGlow,
                  }}
                >
                  <BiDi mono>$50 – $150</BiDi>
                </span>
              </div>
            </div>
          </Entrance>
        </div>
      ) : null}

      <KineticCaption clipId="v1_s3" />
    </SceneWrapper>
  );
};

const V1Scene4: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fGate = Math.round(durationInFrames * 0.18);
  const fPhone = Math.round(durationInFrames * 0.45);
  const fProbe = Math.round(durationInFrames * 0.74);

  return (
    <SceneWrapper accent={frame < fGate ? theme.colors.water : theme.colors.emerald} overlayMode={overlayMode} opaqueBg={false}>
      <SpeakerFrame
        clipId="v1_s4_peshoy"
        title="بيشوي نسيم — التشغيل المحلي ومنع التخمين"
        beatNote="ESP32 + Raspberry Pi · بوابة الجودة وتنظيف العدسة"
        mode={
          frame < fGate
            ? "hidden-audio-only"
            : frame < fPhone
            ? "split-left"
            : "pip-bottom-left"
        }
        focus="left"
        overlayMode={overlayMode}
      />

      {frame < fGate ? (
        <>
          <CinematicBrollLayer
            brollId="broll_04_node_on_tree_field"
            title="تثبيت العقدة في الحقل"
            beatNote="تصوّر ميداني للتثبيت على الجذع أو العمود"
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="field_concept" position="top-left" />
          <div
            dir="rtl"
            style={{
              position: "absolute",
              top: 120,
              right: theme.safeZone.x,
              padding: "16px 26px",
              borderRadius: 18,
              backgroundColor: "rgba(5, 12, 9, 0.86)",
              border: `1px solid ${theme.colors.waterGlow}55`,
              fontFamily: theme.fonts.mono,
              fontSize: 22,
              fontWeight: 700,
              color: theme.colors.text,
              zIndex: 30,
            }}
          >
            <BiDi mono>ESP32 ↔ Wi-Fi محلي ↔ Raspberry Pi 4</BiDi> · صفر إنترنت
          </div>
        </>
      ) : null}

      {frame >= fGate && frame < fPhone ? (
        <div
          style={{
            position: "absolute",
            top: 120,
            right: theme.safeZone.x,
            width: "46%",
            zIndex: 25,
          }}
        >
          <Sequence from={fGate}>
            <QualityGateScanner />
          </Sequence>
        </div>
      ) : null}

      {frame >= fPhone && frame < fProbe ? (
        <Sequence from={fPhone}>
          <Camera25D zoomFrom={0.98} zoomTo={1.03}>
            <AbsoluteFill
              style={{
                justifyContent: "center",
                alignItems: "center",
                flexDirection: "row",
                gap: 48,
                paddingBottom: 60,
              }}
            >
              <SpecularPhoneStage
                src="assets/framed/06_camera_live_hud_ar_light.png"
                rotateY={-10}
                height={580}
              />
              <Entrance delay={8}>
                <div
                  dir="rtl"
                  style={{
                    backgroundColor: "rgba(5, 12, 9, 0.88)",
                    border: `1.5px solid ${theme.colors.amberGlow}88`,
                    borderRadius: 22,
                    padding: "26px 34px",
                    maxWidth: 440,
                    display: "flex",
                    flexDirection: "column",
                    gap: 14,
                  }}
                >
                  <div
                    style={{
                      fontFamily: theme.fonts.arabic,
                      fontSize: 28,
                      fontWeight: 700,
                      color: theme.colors.amberGlow,
                    }}
                  >
                    ⚠️ نظّف العدسة وأعد التصوير
                  </div>
                  <div
                    style={{
                      fontFamily: theme.fonts.arabic,
                      fontSize: 22,
                      color: theme.colors.textMuted,
                    }}
                  >
                    بوابة الجودة تمنع أي تشخيص عشوائي عند تغبّش الصورة
                  </div>
                </div>
              </Entrance>
            </AbsoluteFill>
          </Camera25D>
        </Sequence>
      ) : null}

      {frame >= fProbe ? (
        <Sequence from={fProbe}>
          <AbsoluteFill
            style={{
              justifyContent: "center",
              alignItems: "center",
              paddingBottom: 70,
            }}
          >
            <Entrance delay={4}>
              <div
                dir="rtl"
                style={{
                  backgroundColor: "rgba(5, 12, 9, 0.88)",
                  border: `1.5px solid ${theme.colors.emeraldGlow}88`,
                  borderRadius: 26,
                  padding: "34px 48px",
                  display: "flex",
                  flexDirection: "column",
                  gap: 18,
                  maxWidth: 740,
                }}
              >
                <div
                  style={{
                    fontFamily: theme.fonts.arabic,
                    fontSize: 30,
                    fontWeight: 700,
                    color: theme.colors.amberGlow,
                  }}
                >
                  🔧 افحص توصيل حساس التربة
                </div>
                <div
                  style={{
                    fontFamily: theme.fonts.arabic,
                    fontSize: 26,
                    fontWeight: 700,
                    color: theme.colors.emeraldGlow,
                  }}
                >
                  ✅ نتيجة واضحة وسليمة — بدون أي تخمين
                </div>
              </div>
            </Entrance>
          </AbsoluteFill>
        </Sequence>
      ) : null}

      <KineticCaption clipId="v1_s4_peshoy" />
    </SceneWrapper>
  );
};

const V1Scene5: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fPhase2 = Math.round(durationInFrames * 0.62);

  return (
    <SceneWrapper
      accent={frame >= fPhase2 ? theme.colors.amber : theme.colors.emerald}
      overlayMode={overlayMode}
      opaqueBg={frame >= fPhase2}
    >
      <SpeakerFrame
        clipId="v1_s5"
        title="محمود حاتم — التطبيق الأوفلاين والصوت العربي"
        beatNote="تطبيق FarmLens بالعربي والإنجليزي + Piper TTS + أهداف المرحلة الثانية"
        mode={frame < fPhase2 ? "split-right" : "hidden-audio-only"}
        focus="right"
        overlayMode={overlayMode}
      />

      {frame < fPhase2 ? (
        <>
          <ClaimBadge kind="advisory" extra="Piper TTS" position="top-left" />
          <Camera25D zoomFrom={0.98} zoomTo={1.03}>
            <div
              style={{
                position: "absolute",
                top: 100,
                bottom: 130,
                left: theme.safeZone.x,
                width: "46%",
                display: "flex",
                justifyContent: "center",
                alignItems: "center",
                gap: 24,
              }}
            >
              <SpecularPhoneStage
                src="assets/framed/03_dashboard_healthy_ar_light.png"
                rotateY={-10}
                delay={0}
                height={520}
              />
              <SpecularPhoneStage
                src="assets/framed/04_dashboard_blight_alert_voiceover_ar_dark.png"
                rotateY={8}
                delay={6}
                height={540}
              />
            </div>
          </Camera25D>
        </>
      ) : null}

      {frame >= fPhase2 ? (
        <Sequence from={fPhase2}>
          <ClaimBadge kind="phase2" position="top-left" />
          <Phase2Gauges />
        </Sequence>
      ) : null}

      <KineticCaption clipId="v1_s5" />
    </SceneWrapper>
  );
};

const V1Scene6: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const pillars = [
    { atRatio: 0.10, title: "إيه اللي شايفه", tag: "V / W" },
    { atRatio: 0.32, title: "إيه اللي مش متأكد منه", tag: "Q" },
    { atRatio: 0.54, title: "إيه الخطوة الجاية", tag: "A" },
  ];

  return (
    <SceneWrapper accent={theme.colors.emerald} overlayMode={overlayMode} opaqueBg={false}>
      <SpeakerFrame
        clipId="v1_s6_peshoy"
        title="بيشوي نسيم — أربع أدلة وقرار واحد"
        beatNote="إيه اللي شايفه، وإيه اللي مش متأكد منه، وإيه الخطوة الجاية"
        mode="hero"
        overlayMode={overlayMode}
      />

      <div
        dir="rtl"
        style={{
          position: "absolute",
          top: 96,
          left: theme.safeZone.x,
          right: theme.safeZone.x,
          display: "flex",
          justifyContent: "center",
          gap: 24,
          zIndex: 35,
        }}
      >
        {pillars.map((p) => {
          const start = Math.round(durationInFrames * p.atRatio);
          if (frame < start) return null;
          return (
            <Sequence key={p.tag} from={start} layout="none">
              <Entrance delay={0}>
                <div
                  style={{
                    padding: "16px 26px",
                    borderRadius: 18,
                    backgroundColor: "rgba(5, 12, 9, 0.88)",
                    border: `1px solid ${theme.colors.emeraldGlow}66`,
                    display: "flex",
                    alignItems: "center",
                    gap: 12,
                  }}
                >
                  <span
                    style={{
                      fontFamily: theme.fonts.mono,
                      fontSize: 20,
                      fontWeight: 700,
                      color: theme.colors.emeraldGlow,
                    }}
                  >
                    <BiDi mono>{p.tag}</BiDi>
                  </span>
                  <span
                    style={{
                      fontFamily: theme.fonts.arabic,
                      fontSize: 26,
                      fontWeight: 700,
                      color: theme.colors.text,
                    }}
                  >
                    {p.title}
                  </span>
                </div>
              </Entrance>
            </Sequence>
          );
        })}
      </div>

      <KineticCaption clipId="v1_s6_peshoy" />
    </SceneWrapper>
  );
};

const V1Scene7AndStinger: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const s7Frames = getClip("v1_s7").durationFrames;
  const fHalf = Math.round(s7Frames * 0.48);

  return (
    <SceneWrapper accent={theme.colors.emerald} overlayMode={overlayMode} opaqueBg={frame >= s7Frames}>
      <SpeakerFrame
        clipId="v1_s7"
        title="محمود حاتم — الختام النهائي"
        beatNote="قرار واحد صادق… يحمي المحصول، يصون الميه، ويحفظ تعب المزارع"
        mode={frame < fHalf ? "hero" : "hidden-audio-only"}
        overlayMode={overlayMode}
      />

      {frame >= fHalf && frame < s7Frames ? (
        <>
          <CinematicBrollLayer
            brollId="broll_05_farmer_relief_voiceover"
            title="ابتسامة المزارع في الحقل عند الغروب"
            beatNote="كاميرا ترتفع فوق صفوف الطماطم عند الغروب"
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="broll" position="top-left" />
        </>
      ) : null}

      {frame < s7Frames ? <KineticCaption clipId="v1_s7" /> : null}

      {frame >= s7Frames ? (
        <Sequence from={s7Frames}>
          <BrandStinger />
          {!overlayMode ? (
            <Audio src={staticFile("sfx/emerald_chime.wav")} volume={0.65} />
          ) : null}
        </Sequence>
      ) : null}
    </SceneWrapper>
  );
};

export const Video1Scientific: React.FC<{ overlayMode?: boolean }> = ({
  overlayMode = false,
}) => {
  const s1 = getClip("v1_s1").durationFrames;
  const s2 = getClip("v1_s2_peshoy").durationFrames;
  const s3 = getClip("v1_s3").durationFrames;
  const s4 = getClip("v1_s4_peshoy").durationFrames;
  const s5 = getClip("v1_s5").durationFrames;
  const s6 = getClip("v1_s6_peshoy").durationFrames;
  const s7 = getClip("v1_s7").durationFrames;
  const stinger = secToFrames(manifest.stingerSec || 2.0);

  const t1 = 0;
  const t2 = t1 + s1 - J_CUT_FRAMES;
  const t3 = t2 + s2 - J_CUT_FRAMES;
  const t4 = t3 + s3 - J_CUT_FRAMES;
  const t5 = t4 + s4 - J_CUT_FRAMES;
  const t6 = t5 + s5 - J_CUT_FRAMES;
  const t7 = t6 + s6 - J_CUT_FRAMES;
  const total = Math.min(3600, t7 + s7 + stinger);

  const musicSrc = manifest.musicBed || "sfx/ambient_bed_fallback.wav";

  return (
    <AbsoluteFill style={{ backgroundColor: overlayMode ? "transparent" : theme.colors.bg }}>
      {!overlayMode ? (
        <Audio
          src={staticFile(musicSrc)}
          loop
          volume={(f) => {
            if (f < 20 || f > total - stinger) return 0.2;
            return 0.08;
          }}
        />
      ) : null}

      <Sequence from={t1} durationInFrames={s1}>
        <V1Scene1 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t2} durationInFrames={s2}>
        <V1Scene2 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t3} durationInFrames={s3}>
        <V1Scene3 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t4} durationInFrames={s4}>
        <V1Scene4 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t5} durationInFrames={s5}>
        <V1Scene5 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t6} durationInFrames={s6}>
        <V1Scene6 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t7} durationInFrames={Math.max(1, total - t7)}>
        <V1Scene7AndStinger overlayMode={overlayMode} />
      </Sequence>
    </AbsoluteFill>
  );
};
