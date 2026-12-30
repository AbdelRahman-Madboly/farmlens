import { continueRender, delayRender, staticFile } from "remotion";

const FONT_FACES = [
  { family: "Cairo", file: "fonts/Cairo-Regular.ttf", weight: "400" },
  { family: "Cairo", file: "fonts/Cairo-SemiBold.ttf", weight: "600" },
  { family: "Cairo", file: "fonts/Cairo-Bold.ttf", weight: "700" },
  { family: "Plus Jakarta Sans", file: "fonts/PlusJakartaSans-Regular.ttf", weight: "400" },
  { family: "Plus Jakarta Sans", file: "fonts/PlusJakartaSans-SemiBold.ttf", weight: "600" },
  { family: "Plus Jakarta Sans", file: "fonts/PlusJakartaSans-Bold.ttf", weight: "700" },
  { family: "JetBrains Mono", file: "fonts/JetBrainsMono-Regular.ttf", weight: "400" },
  { family: "JetBrains Mono", file: "fonts/JetBrainsMono-Bold.ttf", weight: "700" },
] as const;

let fontsInitialized = false;

export function initFarmLensFonts(): void {
  if (fontsInitialized || typeof document === "undefined") {
    return;
  }
  fontsInitialized = true;

  const handle = delayRender("Loading local Cairo, Plus Jakarta Sans & JetBrains Mono fonts");

  const style = document.createElement("style");
  style.textContent = FONT_FACES.map(
    (f) => `
      @font-face {
        font-family: '${f.family}';
        src: url('${staticFile(f.file)}') format('truetype');
        font-weight: ${f.weight};
        font-style: normal;
        font-display: block;
      }
    `
  ).join("\n");
  document.head.appendChild(style);

  Promise.all(
    FONT_FACES.map((f) => {
      const face = new FontFace(f.family, `url(${staticFile(f.file)})`, {
        weight: f.weight,
        style: "normal",
      });
      return face.load().then((loaded) => {
        document.fonts.add(loaded);
      });
    })
  )
    .then(() => document.fonts.ready)
    .then(() => continueRender(handle))
    .catch((err) => {
      console.error("Font load warning:", err);
      continueRender(handle);
    });
}
