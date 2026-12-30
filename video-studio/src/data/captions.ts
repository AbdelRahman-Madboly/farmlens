import { theme } from "../theme";

export type HighlightTone = "crimson" | "emerald" | "water" | "amber";

export interface CaptionSegment {
  startSec: number;
  endSec: number;
  line1: string;
  line2?: string;
  highlights?: Array<{ text: string; tone: HighlightTone }>;
}

export interface ClipCaptionTrack {
  refDurationSec: number;
  segments: CaptionSegment[];
}

export const TONE_COLORS: Record<HighlightTone, string> = {
  crimson: theme.colors.crimsonGlow,
  emerald: theme.colors.emeraldGlow,
  water: theme.colors.waterGlow,
  amber: theme.colors.amberGlow,
};

export const CAPTIONS: Record<string, ClipCaptionTrack> = {
  v1_s1: {
    refDurationSec: 29.0,
    segments: [
      {
        startSec: 0.0,
        endSec: 8.0,
        line1: "تخيّل مزارع وقف قدام محصول الطماطم وشاف ورقة دبلانة:",
        line2: "يروي زيادة ويهدر ميه؟",
        highlights: [{ text: "يروي زيادة", tone: "water" }],
      },
      {
        startSec: 8.1,
        endSec: 13.4,
        line1: "أو يرش مبيد غالي؟",
        line2: "قرار واحد غلط ممكن يضيّع تعب موسم بالكامل",
        highlights: [{ text: "قرار واحد غلط", tone: "crimson" }],
      },
      {
        startSec: 13.5,
        endSec: 16.9,
        line1: "أنا محمود حاتم، ومعايا بيشوي نسيم — EJ-KOSEN",
        line2: "وده نظام FarmLens",
        highlights: [{ text: "FarmLens", tone: "emerald" }],
      },
      {
        startSec: 17.0,
        endSec: 20.2,
        line1: "عالميًا الآفات بتضيّع 40% من المحصول الزراعي",
        highlights: [{ text: "40%", tone: "amber" }],
      },
      {
        startSec: 20.3,
        endSec: 28.8,
        line1: "ودقة الذكاء الاصطناعي بتقل من 99% في المعامل",
        line2: "لحوالي 30% في الحقول — طب ليه الأنظمة دي بتفشل؟",
        highlights: [
          { text: "99%", tone: "emerald" },
          { text: "30%", tone: "crimson" },
        ],
      },
    ],
  },

  v1_s2_peshoy: {
    refDurationSec: 28.0,
    segments: [
      {
        startSec: 0.0,
        endSec: 6.0,
        line1: "ليه الأنظمة الذكية القديمة كانت بتفشل؟",
        line2: "لأنها كانت بتدمج قراءة الحساسات مع صورة النبات",
      },
      {
        startSec: 6.1,
        endSec: 14.2,
        line1: "وده كان بيظهر إنذار مرض كاذب أو إهلاك في التربة",
        line2: "لكن في الحقيقة مفيش لا مرض ولا إهلاك",
        highlights: [{ text: "إنذار مرض كاذب", tone: "crimson" }],
      },
      {
        startSec: 14.4,
        endSec: 22.8,
        line1: "تاني عيب: لما الحساسات تفصل، الجهاز كان بيستخدم",
        line2: "نتيجة وهمية لرطوبة التربة وهي 50%!",
        highlights: [{ text: "50%", tone: "crimson" }],
      },
      {
        startSec: 22.9,
        endSec: 28.0,
        line1: "فالرقم ده نتيجة مضللة ومفيش أصلًا قراءة للتربة",
        line2: "لأن الحساس بيكون مفصول",
        highlights: [{ text: "نتيجة مضللة", tone: "crimson" }],
      },
    ],
  },

  v1_s3: {
    refDurationSec: 24.8,
    segments: [
      {
        startSec: 0.0,
        endSec: 8.8,
        line1: "أثبتنا بالرياضيات: معادلة الدمج بتاخد نبتة سليمة 99%",
        line2: "وبتطلع إنها خطر — إنذار مرض كاذب بدون أي دليل!",
        highlights: [
          { text: "99%", tone: "emerald" },
          { text: "إنذار مرض كاذب", tone: "crimson" },
        ],
      },
      {
        startSec: 8.9,
        endSec: 14.4,
        line1: "فصل الأدلة — 4 أدلة: القلق البصري على الأمراض بس",
        line2: "وحالة مياه الجذور على عمقين مختلفين",
        highlights: [
          { text: "فصل الأدلة", tone: "emerald" },
          { text: "عمقين", tone: "water" },
        ],
      },
      {
        startSec: 14.5,
        endSec: 19.3,
        line1: "تالت حاجة جودة الدليل، رابع حاجة ثقة القرار",
        highlights: [{ text: "جودة الدليل", tone: "amber" }],
      },
      {
        startSec: 19.4,
        endSec: 24.8,
        line1: "طب السؤال: إزاي النظام ده بيشتغل في الحقل",
        line2: "وبنضمن إنه ما بيخمّنش؟",
      },
    ],
  },

  v1_s4_peshoy: {
    refDurationSec: 21.8,
    segments: [
      {
        startSec: 0.0,
        endSec: 4.3,
        line1: "النظام بتاعنا بيشتغل محليًا على",
        line2: "ESP32 و Raspberry Pi",
        highlights: [{ text: "محليًا", tone: "emerald" }],
      },
      {
        startSec: 4.4,
        endSec: 10.0,
        line1: "وما بيشتغلش غير لما يتأكد إن الصور واضحة",
        line2: "وحداثة الحساسات — وممنوع التخمين",
        highlights: [{ text: "ممنوع التخمين", tone: "amber" }],
      },
      {
        startSec: 10.1,
        endSec: 15.2,
        line1: "لو فيه أي عيب في الكاميرا",
        line2: "بيقول للمزارع يروح ينظف العدسة",
        highlights: [{ text: "ينظف العدسة", tone: "amber" }],
      },
      {
        startSec: 15.3,
        endSec: 21.8,
        line1: "ولو فيه عيب في الحساسات بيوجّهه",
        line2: "علشان يدي نتيجة واضحة وسليمة وما يخمنش",
        highlights: [{ text: "نتيجة واضحة وسليمة", tone: "emerald" }],
      },
    ],
  },

  v1_s5: {
    refDurationSec: 8.6,
    segments: [
      {
        startSec: 0.0,
        endSec: 4.5,
        line1: "وكمان بنينا تطبيق FarmLens بالعربي والإنجليزي",
        line2: "وبيشتغل أوفلاين بالكامل",
        highlights: [{ text: "أوفلاين بالكامل", tone: "emerald" }],
      },
      {
        startSec: 4.6,
        endSec: 8.6,
        line1: "وأهم حاجة: توجيه صوتي (Piper TTS) للفلاح البسيط",
        highlights: [{ text: "Piper TTS", tone: "emerald" }],
      },
    ],
  },

  v1_s6_peshoy: {
    refDurationSec: 7.4,
    segments: [
      {
        startSec: 0.0,
        endSec: 5.0,
        line1: "FarmLens بيقول للمزارع: إيه اللي شايفه،",
        line2: "وإيه اللي مش متأكد منه، وإيه الخطوة الجاية",
      },
      {
        startSec: 5.1,
        endSec: 7.4,
        line1: "أربع أدلة… وقرار واحد صادق",
        highlights: [{ text: "قرار واحد صادق", tone: "emerald" }],
      },
    ],
  },

  v1_s7: {
    refDurationSec: 4.7,
    segments: [
      {
        startSec: 0.0,
        endSec: 4.7,
        line1: "قرار واحد صادق… بيحمي المحصول، وبيحمي الميه،",
        line2: "وبيحفظ تعب المزارع.",
        highlights: [{ text: "قرار واحد صادق", tone: "emerald" }],
      },
    ],
  },

  v2_s1: {
    refDurationSec: 10.0,
    segments: [
      {
        startSec: 0.0,
        endSec: 6.0,
        line1: "FarmLens Offline Edge System",
        line2: "شغال على هوتسبوت الموبايل بدون أي إنترنت أو كلاود",
        highlights: [{ text: "Offline Edge", tone: "emerald" }],
      },
      {
        startSec: 6.1,
        endSec: 10.0,
        line1: "خلونا نبدأ بأول طبقة: عين النظام على المحصول",
      },
    ],
  },

  v2_peshoy: {
    refDurationSec: 28.5,
    segments: [
      {
        startSec: 0.0,
        endSec: 8.5,
        line1: "FarmLens بيعتمد على كاميرات بتراقب الأمراض الحيوية",
        line2: "على النبتة أو على ورقة النبات",
      },
      {
        startSec: 8.6,
        endSec: 15.5,
        line1: "الكاميرا بتشتغل عبر Raspberry Pi",
        line2: "وبتوصلنا على التطبيق المحلي مباشرة",
      },
      {
        startSec: 15.6,
        endSec: 28.5,
        line1: "مثبتة في أعلى مكان بالحقل على عمود أو شجرة",
        line2: "بتصوّر النبات وتبعت النتيجة فورًا على التطبيق",
        highlights: [{ text: "التطبيق", tone: "emerald" }],
      },
    ],
  },

  v2_s3: {
    refDurationSec: 31.2,
    segments: [
      {
        startSec: 0.0,
        endSec: 4.8,
        line1: "كاميرا مربوطة بـ Raspberry Pi تراقب الورقة",
        line2: "زائد ESP32 للتربة بيراقب...",
      },
      {
        startSec: 4.9,
        endSec: 12.2,
        line1: "الرطوبة والحرارة على عمقين، زائد عداد للتدفق",
        line2: "يقيس كمية الميه الداخلة من ماسورة الري",
        highlights: [
          { text: "عمقين", tone: "water" },
          { text: "عداد للتدفق", tone: "water" },
        ],
      },
      {
        startSec: 12.3,
        endSec: 17.0,
        line1: "كل ده زائد إزاي بنتصرف وقت العطل؟",
      },
      {
        startSec: 17.1,
        endSec: 22.8,
        line1: "لو حصل أي تغبيش على الكاميرا بنبعت تنبيه",
        line2: "إن لازم الكاميرا تتنظف فورًا",
        highlights: [{ text: "تتنظف", tone: "amber" }],
      },
      {
        startSec: 22.9,
        endSec: 31.2,
        line1: "ولو اتفصل سلك الحساس — مفيش 50% وهمية!",
        line2: "تنبيه بمشكلة الحساسات عشان الدليل يفضل موثوق وصحيح",
        highlights: [
          { text: "50%", tone: "crimson" },
          { text: "موثوق وصحيح", tone: "emerald" },
        ],
      },
    ],
  },

  v2_s4: {
    refDurationSec: 44.9,
    segments: [
      {
        startSec: 0.0,
        endSec: 7.0,
        line1: "وده تطبيق FarmLens Mobile: بمجرد فتح الهوتسبوت",
        line2: "بيتعرف على الـ Raspberry Pi بشكل تلقائي",
        highlights: [{ text: "تلقائي", tone: "emerald" }],
      },
      {
        startSec: 7.1,
        endSec: 14.0,
        line1: "واجهة كاملة بالعربي والإنجليزي، وضع نهاري وليلي،",
        line2: "وبث حي من الكاميرا بتاعة المزرعة",
      },
      {
        startSec: 14.1,
        endSec: 22.4,
        line1: "فحص فوري بالموبايل لصورة النبات",
        line2: "وبيديك أعلى 3 توقعات للموديل",
        highlights: [{ text: "فحص فوري", tone: "emerald" }],
      },
      {
        startSec: 22.5,
        endSec: 25.4,
        line1: "والأجمل إن فيه توجيه صوتي باللغة العربية — Offline",
        highlights: [{ text: "Offline", tone: "emerald" }],
      },
      {
        startSec: 25.5,
        endSec: 31.2,
        line1: "«تنبيه: لفحة متأخرة بنسبة 86% — يُنصح بفحص الأوراق»",
        line2: "[صوت Piper TTS العربي المحلي بدون إنترنت]",
        highlights: [{ text: "Piper TTS", tone: "emerald" }],
      },
      {
        startSec: 31.3,
        endSec: 39.8,
        line1: "والتطبيق دايمًا بيعرض علامة واضحة:",
        line2: "هل القراءة حقيقية أم مجرد محاكاة",
        highlights: [{ text: "حقيقية أم مجرد محاكاة", tone: "amber" }],
      },
      {
        startSec: 39.9,
        endSec: 44.9,
        line1: "وده FarmLens على أرض الواقع…",
        line2: "مستشار أمين في جيب كل مزارع.",
        highlights: [{ text: "مستشار أمين", tone: "emerald" }],
      },
    ],
  },
};
