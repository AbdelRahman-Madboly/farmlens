import React from "react";
import { AbsoluteFill, Composition } from "remotion";
import { ClaimBadge } from "./components/CinemaUI";
import {
  BgMesh,
  Camera25D,
  Grade,
  ProceduralGrain,
  Vignette,
} from "./components/FilmStack";
import {
  MathProof0594AndPrism,
  Phase2Gauges,
  SpecularPhoneStage,
} from "./components/SetPieces";
import {
  Video1Scientific,
  getVideo1DurationFrames,
} from "./compositions/Video1Scientific";
import { Video2Demo, getVideo2DurationFrames } from "./compositions/Video2Demo";
import { FPS } from "./data/manifest";
import { initFarmLensFonts } from "./fonts";
import { theme } from "./theme";

initFarmLensFonts();

const StillWrapper: React.FC<{
  accent?: string;
  children: React.ReactNode;
}> = ({ accent = theme.colors.emerald, children }) => (
  <AbsoluteFill>
    <BgMesh accent={accent} />
    {children}
    <Grade tint={accent} strength={0.14} />
    <ProceduralGrain opacity={0.035} />
    <Vignette />
  </AbsoluteFill>
);

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Composition
        id="Video1Scientific"
        component={() => <Video1Scientific overlayMode={false} />}
        durationInFrames={getVideo1DurationFrames()}
        fps={FPS}
        width={1920}
        height={1080}
      />
      <Composition
        id="Video2Demo"
        component={() => <Video2Demo overlayMode={false} />}
        durationInFrames={getVideo2DurationFrames()}
        fps={FPS}
        width={1920}
        height={1080}
      />
      <Composition
        id="Video1Overlay"
        component={() => <Video1Scientific overlayMode={true} />}
        durationInFrames={getVideo1DurationFrames()}
        fps={FPS}
        width={1920}
        height={1080}
      />
      <Composition
        id="Video2Overlay"
        component={() => <Video2Demo overlayMode={true} />}
        durationInFrames={getVideo2DurationFrames()}
        fps={FPS}
        width={1920}
        height={1080}
      />

      {/* 4 Full-Resolution Centerpiece QA Stills (use --frame=200 for peak state) */}
      <Composition
        id="StillMathProof0594"
        durationInFrames={300}
        fps={FPS}
        width={1920}
        height={1080}
        component={() => (
          <StillWrapper accent={theme.colors.crimson}>
            <ClaimBadge kind="math" extra="تدقيق الكود" position="top-left" />
            <MathProof0594AndPrism prismStartFrame={9999} />
          </StillWrapper>
        )}
      />

      <Composition
        id="StillEvidencePrism"
        durationInFrames={300}
        fps={FPS}
        width={1920}
        height={1080}
        component={() => (
          <StillWrapper accent={theme.colors.emerald}>
            <ClaimBadge kind="math" extra="فصل الأدلة" position="top-left" />
            <MathProof0594AndPrism prismStartFrame={0} />
          </StillWrapper>
        )}
      />

      <Composition
        id="StillPhoneShowcase"
        durationInFrames={300}
        fps={FPS}
        width={1920}
        height={1080}
        component={() => (
          <StillWrapper accent={theme.colors.emerald}>
            <ClaimBadge kind="advisory" position="top-left" />
            <Camera25D zoomFrom={1} zoomTo={1}>
              <AbsoluteFill
                style={{
                  justifyContent: "center",
                  alignItems: "center",
                  flexDirection: "row",
                  gap: 36,
                }}
              >
                <SpecularPhoneStage
                  src="assets/framed/03_dashboard_healthy_ar_light.png"
                  rotateY={-12}
                  height={580}
                />
                <SpecularPhoneStage
                  src="assets/framed/04_dashboard_blight_alert_voiceover_ar_dark.png"
                  rotateY={0}
                  height={620}
                />
                <SpecularPhoneStage
                  src="assets/framed/05_dashboard_water_stress_en_light.png"
                  rotateY={12}
                  height={580}
                />
              </AbsoluteFill>
            </Camera25D>
          </StillWrapper>
        )}
      />

      <Composition
        id="StillPhase2Gauges"
        durationInFrames={300}
        fps={FPS}
        width={1920}
        height={1080}
        component={() => (
          <StillWrapper accent={theme.colors.amber}>
            <ClaimBadge kind="phase2" position="top-left" />
            <Phase2Gauges />
          </StillWrapper>
        )}
      />
    </>
  );
};
