import React from "react";
import {
  AbsoluteFill,
  Audio,
  Sequence,
  interpolate,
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
  KenBurns,
  ProceduralGrain,
  Vignette,
} from "../components/FilmStack";
import {
  AudioReactiveWaveform,
  FaultInjectionHUD,
  SpecularPhoneStage,
} from "../components/SetPieces";
import { getClip, manifest, secToFrames } from "../data/manifest";
import { theme } from "../theme";

const J_CUT_FRAMES = 12; // 0.40s smooth documentary overlap

export function getVideo2DurationFrames(): number {
  const s1 = getClip("v2_s1").durationFrames;
  const s2 = getClip("v2_peshoy").durationFrames;
  const s3 = getClip("v2_s3").durationFrames;
  const s4 = getClip("v2_s4").durationFrames;
  const stinger = secToFrames(manifest.stingerSec || 2.0);
  return Math.min(3600, s1 + s2 + s3 + s4 + stinger - 3 * J_CUT_FRAMES);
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

const V2Scene1: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fInsetStart = Math.round(durationInFrames * 0.62);
  const fInsetEnd = Math.round(durationInFrames * 0.85);

  return (
    <SceneWrapper accent={theme.colors.emerald} overlayMode={overlayMode} opaqueBg={false}>
      <SpeakerFrame
        clipId="v2_s1"
        title="محمود حاتم — افتتاحية الديمو وجولة العتاد"
        beatNote="العرض العملي لـ FarmLens v0.3.0 — نظام حافة 3.3 إلى 5 فولت أوفلاين 100%"
        mode="hero"
        overlayMode={overlayMode}
      />

      <div
        dir="rtl"
        style={{
          position: "absolute",
          top: theme.safeZone.y,
          left: theme.safeZone.x,
          right: theme.safeZone.x,
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
          zIndex: 35,
        }}
      >
        <Entrance delay={4}>
          <div
            style={{
              padding: "12px 24px",
              borderRadius: 16,
              backgroundColor: "rgba(5, 12, 9, 0.86)",
              border: `1px solid ${theme.colors.emeraldGlow}66`,
              fontFamily: theme.fonts.arabic,
              fontSize: 24,
              fontWeight: 700,
              color: theme.colors.text,
            }}
          >
            <BiDi mono>FarmLens v0.3.0</BiDi> — العرض العملي وحقن الأعطال
          </div>
        </Entrance>

        <div style={{ display: "flex", gap: 12 }}>
          {["100% Offline Hotspot", "3.3V–5V DC آمن", "CAD v004 PETG"].map(
            (tag, i) => (
              <Entrance key={tag} delay={10 + i * 5}>
                <div
                  style={{
                    padding: "10px 16px",
                    borderRadius: 999,
                    backgroundColor: "rgba(5, 12, 9, 0.84)",
                    border: `1px solid ${theme.colors.glassBorder}`,
                    fontFamily: theme.fonts.mono,
                    fontSize: 16,
                    color: theme.colors.emeraldGlow,
                  }}
                >
                  <BiDi mono>{tag}</BiDi>
                </div>
              </Entrance>
            )
          )}
        </div>
      </div>

      {frame >= fInsetStart && frame <= fInsetEnd ? (
        <div
          style={{
            position: "absolute",
            bottom: 145,
            left: theme.safeZone.x,
            width: 340,
            height: 220,
            borderRadius: 20,
            overflow: "hidden",
            backgroundColor: "rgba(247, 250, 248, 0.94)",
            border: `1.5px solid ${theme.colors.emeraldGlow}66`,
            boxShadow: "0 20px 50px rgba(0,0,0,0.65)",
            zIndex: 35,
          }}
        >
          <Sequence from={fInsetStart} durationInFrames={Math.max(1, fInsetEnd - fInsetStart)}>
            <KenBurns src="assets/hardware/project-enclosure-3d.png" scaleFrom={1.0} scaleTo={1.08} />
          </Sequence>
        </div>
      ) : null}

      <LowerThird
        name="محمود حاتم"
        role="العرض الحي للعتاد — Node + ESP32 + Mobile App"
        position="left"
        startFrame={8}
        durationFrames={Math.max(40, Math.round(durationInFrames * 0.6))}
      />

      <KineticCaption clipId="v2_s1" />
    </SceneWrapper>
  );
};

const V2Scene2: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fBroll = Math.round(durationInFrames * 0.55);
  const fPip = Math.round(durationInFrames * 0.78);

  return (
    <SceneWrapper accent={frame >= fBroll ? theme.colors.water : theme.colors.emerald} overlayMode={overlayMode} opaqueBg={false}>
      <SpeakerFrame
        clipId="v2_peshoy"
        title="بيشوي نسيم — الكاميرا في الحقل"
        beatNote="كاميرا مراقبة الأمراض + التثبيت على أعلى عمود أو شجرة في الحقل"
        mode={
          frame < fBroll
            ? "split-left"
            : frame >= fPip
            ? "pip-bottom-left"
            : "hidden-audio-only"
        }
        focus="left"
        overlayMode={overlayMode}
      />

      {frame < fBroll ? (
        <div
          dir="rtl"
          style={{
            position: "absolute",
            top: 120,
            right: theme.safeZone.x,
            width: "46%",
            zIndex: 25,
          }}
        >
          <Entrance delay={6}>
            <div
              style={{
                backgroundColor: "rgba(5, 12, 9, 0.88)",
                border: `1px solid ${theme.colors.emeraldGlow}55`,
                borderRadius: 24,
                padding: "30px 34px",
                display: "flex",
                flexDirection: "column",
                gap: 20,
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
                مسار الإشارة المحلي المباشر
              </div>
              <div
                dir="ltr"
                style={{
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "flex-end",
                  gap: 12,
                  flexWrap: "wrap",
                  fontFamily: theme.fonts.mono,
                  fontSize: 20,
                  fontWeight: 700,
                  color: theme.colors.emeraldGlow,
                }}
              >
                <span>Pi Camera</span>
                <span>→</span>
                <span>Raspberry Pi 4</span>
                <span>→</span>
                <span>Flutter App</span>
              </div>
              <div
                style={{
                  fontFamily: theme.fonts.arabic,
                  fontSize: 22,
                  color: theme.colors.textMuted,
                }}
              >
                نقل لاسلكي محلي مباشر بدون أي خوادم خارجية
              </div>
            </div>
          </Entrance>
        </div>
      ) : (
        <Sequence from={fBroll}>
          <CinematicBrollLayer
            brollId="broll_04_node_on_tree_field"
            title="التثبيت في الحقل على عمود أو شجرة"
            beatNote="تصوّر ميداني للتثبيت في أعلى نقطة بالمحصول"
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="field_concept" position="top-left" />
        </Sequence>
      )}

      <KineticCaption clipId="v2_peshoy" />
    </SceneWrapper>
  );
};

const V2Scene3: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const fCloseUp = Math.round(durationInFrames * 0.36);
  const fFault1 = Math.round(durationInFrames * 0.54);
  const fFault2 = Math.round(durationInFrames * 0.73);

  return (
    <SceneWrapper
      accent={
        frame >= fFault2
          ? theme.colors.crimson
          : frame >= fFault1
          ? theme.colors.amber
          : theme.colors.water
      }
      overlayMode={overlayMode}
      opaqueBg={false}
    >
      <SpeakerFrame
        clipId="v2_s3"
        title="محمود حاتم — الـ ESP32 وحقن الأعطال لايف"
        beatNote="تغطية العدسة (BLUR_DETECTED) ثم فصل حساس التربة (PROBE_UNPLUGGED)"
        mode={frame < fCloseUp ? "hidden-audio-only" : "hero"}
        overlayMode={overlayMode}
      />

      {frame < fCloseUp ? (
        <>
          <CinematicBrollLayer
            brollId="broll_03_root_zone_cross_section"
            title="مجسين على عمقين + عداد تدفق فعلي"
            beatNote="لقطة مقطعية لمنطقة الجذور"
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="broll" position="top-left" />
        </>
      ) : null}

      {frame >= fFault1 && frame < fFault2 ? (
        <Sequence from={fFault1}>
          <FaultInjectionHUD mode="blur" position="top-left" />
          {!overlayMode ? <Audio src={staticFile("sfx/alarm_pulse.wav")} volume={0.55} /> : null}
        </Sequence>
      ) : null}

      {frame >= fFault2 ? (
        <Sequence from={fFault2}>
          <FaultInjectionHUD mode="unplugged" position="top-left" />
          {!overlayMode ? <Audio src={staticFile("sfx/alarm_pulse.wav")} volume={0.6} /> : null}
        </Sequence>
      ) : null}

      <KineticCaption clipId="v2_s3" />
    </SceneWrapper>
  );
};

const V2Scene4AndStinger: React.FC<{ overlayMode?: boolean }> = ({ overlayMode = false }) => {
  const frame = useCurrentFrame();
  const s4Frames = getClip("v2_s4").durationFrames;
  const fPiper = secToFrames(25.2);
  const fProvenance = secToFrames(31.2);
  const fFinale = Math.round(s4Frames * 0.88);
  const piperDemoAudio = "media/processed/piper_demo_48k.wav";

  return (
    <SceneWrapper accent={theme.colors.emerald} overlayMode={overlayMode} opaqueBg={frame >= s4Frames}>
      <SpeakerFrame
        clipId="v2_s4"
        title="محمود حاتم — جولة تطبيق FarmLens v0.3.0 وصوت Piper TTS"
        beatNote="اكتشاف تلقائي · عربي/إنجليزي · تشغيل صوت Piper TTS بدون كلام لمدة 4-5 ثوانٍ"
        mode={frame < fPiper ? "split-right" : frame < fFinale ? "hero" : "hidden-audio-only"}
        focus="right"
        overlayMode={overlayMode}
      />

      {frame < fPiper ? (
        <Camera25D zoomFrom={0.98} zoomTo={1.03}>
          <div
            style={{
              position: "absolute",
              top: 90,
              bottom: 130,
              left: theme.safeZone.x,
              width: "46%",
              display: "flex",
              justifyContent: "center",
              alignItems: "center",
              gap: 24,
              zIndex: 20,
            }}
          >
            <SpecularPhoneStage
              src="assets/framed/03_dashboard_healthy_ar_light.png"
              rotateY={-10}
              height={520}
            />
            <SpecularPhoneStage
              src="assets/framed/09_log_detail_top3_ar_light.png"
              rotateY={8}
              delay={8}
              height={520}
            />
          </div>
        </Camera25D>
      ) : null}

      {frame >= fPiper && frame < fProvenance ? (
        <Sequence from={fPiper}>
          <div
            style={{
              position: "absolute",
              bottom: 204,
              left: 0,
              right: 0,
              display: "flex",
              justifyContent: "center",
              zIndex: 40,
            }}
          >
            <AudioReactiveWaveform audioSrc={piperDemoAudio} />
          </div>
        </Sequence>
      ) : null}

      {frame >= fProvenance && frame < fFinale ? (
        <ClaimBadge kind="advisory" extra="حقيقي / محاكاة" position="top-left" />
      ) : null}

      {frame >= fFinale && frame < s4Frames ? (
        <>
          <CinematicBrollLayer
            brollId="broll_05_farmer_relief_voiceover"
            title="ذكاء أمين في جيب كل مزارع"
            beatNote="لقطة ختامية ترتفع فوق صفوف الطماطم عند الغروب"
            overlayMode={overlayMode}
          />
          <ClaimBadge kind="broll" position="top-left" />
        </>
      ) : null}

      {frame < s4Frames ? <KineticCaption clipId="v2_s4" /> : null}

      {frame >= s4Frames ? (
        <Sequence from={s4Frames}>
          <BrandStinger />
          {!overlayMode ? <Audio src={staticFile("sfx/emerald_chime.wav")} volume={0.65} /> : null}
        </Sequence>
      ) : null}
    </SceneWrapper>
  );
};

export const Video2Demo: React.FC<{ overlayMode?: boolean }> = ({
  overlayMode = false,
}) => {
  const s1 = getClip("v2_s1").durationFrames;
  const s2 = getClip("v2_peshoy").durationFrames;
  const s3 = getClip("v2_s3").durationFrames;
  const s4 = getClip("v2_s4").durationFrames;
  const stinger = secToFrames(manifest.stingerSec || 2.0);

  const t1 = 0;
  const t2 = t1 + s1 - J_CUT_FRAMES;
  const t3 = t2 + s2 - J_CUT_FRAMES;
  const t4 = t3 + s3 - J_CUT_FRAMES;
  const total = Math.min(3600, t4 + s4 + stinger);

  const piperStart = t4 + secToFrames(25.2);
  const piperEnd = t4 + secToFrames(31.2);
  const musicSrc = manifest.musicBed || "sfx/ambient_bed_fallback.wav";

  return (
    <AbsoluteFill style={{ backgroundColor: overlayMode ? "transparent" : theme.colors.bg }}>
      {!overlayMode ? (
        <Audio
          src={staticFile(musicSrc)}
          loop
          volume={(f) => {
            if (f >= piperStart && f <= piperEnd) {
              return 0;
            }
            if (f >= piperStart - 10 && f < piperStart) {
              return interpolate(f, [piperStart - 10, piperStart], [0.08, 0], {
                extrapolateLeft: "clamp",
                extrapolateRight: "clamp",
              });
            }
            if (f > piperEnd && f <= piperEnd + 10) {
              return interpolate(f, [piperEnd, piperEnd + 10], [0, 0.08], {
                extrapolateLeft: "clamp",
                extrapolateRight: "clamp",
              });
            }
            if (f < 20 || f > total - stinger) return 0.2;
            return 0.08;
          }}
        />
      ) : null}

      <Sequence from={t1} durationInFrames={s1}>
        <V2Scene1 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t2} durationInFrames={s2}>
        <V2Scene2 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t3} durationInFrames={s3}>
        <V2Scene3 overlayMode={overlayMode} />
      </Sequence>
      <Sequence from={t4} durationInFrames={Math.max(1, total - t4)}>
        <V2Scene4AndStinger overlayMode={overlayMode} />
      </Sequence>
    </AbsoluteFill>
  );
};
