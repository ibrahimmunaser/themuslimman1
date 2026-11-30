"use client";

import { useState, useEffect, useCallback, useRef, useId } from "react";
import Link from "next/link";
import { useSearchParams, useRouter } from "next/navigation";
import { clsx } from "clsx";
import { ImageLightbox } from "@/components/ui/image-lightbox";
import { Maximize2, ChevronDown } from "lucide-react";
import {
  Video,
  BookOpen,
  FileText,
  BarChart2,
  Map,
  Image as ImageIcon,
  Layers,
  HelpCircle,
  Layers2,
  Clock,
  Lock,
} from "lucide-react";
import NextImage from "next/image";
import { LazyVideoPlayer } from "./lazy-video-player";
import { LazyListenOnTheGo } from "./lazy-listen-on-the-go";
import { TextViewer } from "./text-viewer";
import { FactsViewer } from "./facts-viewer";
import { LazyMindmapViewer } from "./lazy-mindmap-viewer";
import { SlidesViewer } from "./slides-viewer";
import { QuizViewer, type QuizDraft } from "./quiz-viewer";
import { FlashcardsViewer, LEVELS } from "./flashcards-viewer";
import type { Part, FlashcardLevel } from "@/lib/types";
import { courseHasMindmaps, isRtlLang, type CourseLang } from "@/lib/course-lang";
import { loc, locf } from "@/lib/loc";
import { t } from "@/lib/ui-strings";
import { trackAssetOpened } from "@/app/actions/progress";
import { trackEvent } from "@/lib/analytics";

// ─── Types ────────────────────────────────────────────────────────────────────

type UserPlan = "essentials" | "complete";

export type ModeId = "watch" | "read" | "study" | "slides" | "mindmap" | "infographic" | "flashcards" | "quiz";

type SubTabId =
  | "video"
  | "briefing" | "study-guide" | "facts"
  | "flashcards" | "quiz"
  | "slides" | "mindmap" | "infographic";

interface SubTab { id: SubTabId; label: string; labelAr: string; labelFr: string; icon: React.FC<{ className?: string }>; }
interface Mode {
  id: ModeId;
  label: string;
  labelAr: string;
  labelFr: string;
  shortLabel?: string;
  shortLabelAr?: string;
  shortLabelFr?: string;
  subtitle: string;
  subtitleAr: string;
  subtitleFr: string;
  hint: string;
  icon: React.FC<{ className?: string }>;
  subTabs: SubTab[];
  primary?: boolean;
  /**
   * For modes with a single sub-tab but multiple internal view variants
   * (Slides → type, Infographic → style, Flashcards → level), this says
   * which variant catalog the mode button's dropdown should list, instead
   * of listing sub-tabs (which Read uses).
   */
  variantKind?: "slideType" | "infographicStyle" | "flashcardLevel";
}

/** Label and subtitle for each lesson tab. English, Arabic, and French stay on the mode objects. */
const MODE_COPY: Partial<Record<CourseLang, Partial<Record<ModeId, { label: string; short?: string; subtitle: string }>>>> = {
  id: {
    watch: { label: "Tonton", subtitle: "Pelajaran video" },
    read: { label: "Baca", subtitle: "Catatan terstruktur" },
    slides: { label: "Slide", subtitle: "Presentasi" },
    infographic: { label: "Infografis", short: "Visual", subtitle: "Ringkasan visual" },
    flashcards: { label: "Kartu", short: "Kartu", subtitle: "Ulasan ingatan" },
    quiz: { label: "Kuis", subtitle: "Uji pengetahuan" },
  },
  ms: {
    watch: { label: "Tonton", subtitle: "Pelajaran video" },
    read: { label: "Baca", subtitle: "Nota berstruktur" },
    slides: { label: "Slaid", subtitle: "Pembentangan" },
    infographic: { label: "Infografik", short: "Visual", subtitle: "Ringkasan visual" },
    flashcards: { label: "Kad", short: "Kad", subtitle: "Ulangan ingatan" },
    quiz: { label: "Kuiz", subtitle: "Uji pengetahuan" },
  },
  zh: {
    watch: { label: "观看", subtitle: "视频课程" },
    read: { label: "阅读", subtitle: "结构化笔记" },
    slides: { label: "幻灯片", subtitle: "演示文稿" },
    infographic: { label: "信息图", short: "图示", subtitle: "视觉摘要" },
    flashcards: { label: "闪卡", short: "卡片", subtitle: "记忆复习" },
    quiz: { label: "测验", subtitle: "检验知识" },
  },
  ru: {
    watch: { label: "Смотреть", subtitle: "Видеоурок" },
    read: { label: "Читать", subtitle: "Структурные заметки" },
    slides: { label: "Слайды", subtitle: "Презентация" },
    infographic: { label: "Инфографика", short: "Схема", subtitle: "Наглядное резюме" },
    flashcards: { label: "Карточки", short: "Карты", subtitle: "Повторение" },
    quiz: { label: "Тест", subtitle: "Проверка знаний" },
  },
  sw: {
    watch: { label: "Tazama", subtitle: "Somo la video" },
    read: { label: "Soma", subtitle: "Maelezo yaliyopangwa" },
    slides: { label: "Slaidi", subtitle: "Wasilisho" },
    infographic: { label: "Infografia", short: "Picha", subtitle: "Muhtasari wa kuona" },
    flashcards: { label: "Kadi", short: "Kadi", subtitle: "Marudio ya kumbukumbu" },
    quiz: { label: "Maswali", subtitle: "Pima ujuzi" },
  },
  es: {
    watch: { label: "Ver", subtitle: "Lección en video" },
    read: { label: "Leer", subtitle: "Notas estructuradas" },
    slides: { label: "Diapositivas", subtitle: "Presentación" },
    infographic: { label: "Infografía", short: "Visual", subtitle: "Resumen visual" },
    flashcards: { label: "Tarjetas", short: "Tarjetas", subtitle: "Repaso de memoria" },
    quiz: { label: "Cuestionario", subtitle: "Pon a prueba" },
  },
  de: {
    watch: { label: "Ansehen", subtitle: "Videolektion" },
    read: { label: "Lesen", subtitle: "Strukturierte Notizen" },
    slides: { label: "Folien", subtitle: "Präsentation" },
    infographic: { label: "Infografik", short: "Grafik", subtitle: "Visuelle Zusammenfassung" },
    flashcards: { label: "Karteikarten", short: "Karten", subtitle: "Wiederholung" },
    quiz: { label: "Quiz", subtitle: "Wissen testen" },
  },
  tr: {
    watch: { label: "İzle", subtitle: "Video ders" },
    read: { label: "Oku", subtitle: "Yapılandırılmış notlar" },
    slides: { label: "Slaytlar", subtitle: "Sunum" },
    infographic: { label: "İnfografik", short: "Görsel", subtitle: "Görsel özet" },
    flashcards: { label: "Kartlar", short: "Kartlar", subtitle: "Hafıza tekrarı" },
    quiz: { label: "Kısa sınav", subtitle: "Bilgini sına" },
  },
  hi: {
    watch: { label: "देखें", subtitle: "वीडियो पाठ" },
    read: { label: "पढ़ें", subtitle: "संरचित नोट्स" },
    slides: { label: "स्लाइड", subtitle: "प्रस्तुति" },
    infographic: { label: "इन्फोग्राफिक", short: "चित्र", subtitle: "दृश्य सारांश" },
    flashcards: { label: "फ्लैशकार्ड", short: "कार्ड", subtitle: "स्मृति समीक्षा" },
    quiz: { label: "प्रश्नोत्तरी", subtitle: "ज्ञान परखें" },
  },
  ur: {
    watch: { label: "دیکھیں", subtitle: "ویڈیو سبق" },
    read: { label: "پڑھیں", subtitle: "منظم نوٹس" },
    slides: { label: "سلائیڈز", subtitle: "پیشکش" },
    infographic: { label: "انفوگرافک", short: "تصویر", subtitle: "بصری خلاصہ" },
    flashcards: { label: "فلیش کارڈز", short: "کارڈ", subtitle: "یادداشت کا جائزہ" },
    quiz: { label: "کوئز", subtitle: "علم کی جانچ" },
  },
  bn: {
    watch: { label: "দেখুন", subtitle: "ভিডিও পাঠ" },
    read: { label: "পড়ুন", subtitle: "কাঠামোবদ্ধ নোট" },
    slides: { label: "স্লাইড", subtitle: "উপস্থাপনা" },
    infographic: { label: "ইনফোগ্রাফিক", short: "চিত্র", subtitle: "দৃশ্যমান সারাংশ" },
    flashcards: { label: "ফ্ল্যাশকার্ড", short: "কার্ড", subtitle: "স্মৃতি পর্যালোচনা" },
    quiz: { label: "কুইজ", subtitle: "জ্ঞান যাচাই" },
  },
  fa: {
    watch: { label: "تماشا", subtitle: "درس ویدیویی" },
    read: { label: "بخوانید", subtitle: "یادداشت‌های ساخت‌یافته" },
    slides: { label: "اسلایدها", subtitle: "ارائه" },
    infographic: { label: "اینفوگرافیک", short: "تصویر", subtitle: "خلاصه تصویری" },
    flashcards: { label: "فلش‌کارت", short: "کارت", subtitle: "مرور حافظه" },
    quiz: { label: "آزمون", subtitle: "سنجش دانش" },
  },
};

function modeCopy(mode: Mode, lang: CourseLang) {
  return MODE_COPY[lang]?.[mode.id];
}

/** Pick the lesson-tab label for the active course language. */
function modeLabel(mode: Mode, lang: CourseLang): string {
  return modeCopy(mode, lang)?.label ?? loc(lang, mode.label, mode.labelAr, mode.labelFr);
}
function modeShortLabel(mode: Mode, lang: CourseLang): string {
  const copy = modeCopy(mode, lang);
  if (copy) return copy.short ?? copy.label;
  return loc(
    lang,
    mode.shortLabel ?? mode.label,
    mode.shortLabelAr ?? mode.labelAr,
    mode.shortLabelFr ?? mode.labelFr,
  );
}
function modeSubtitle(mode: Mode, lang: CourseLang): string {
  return modeCopy(mode, lang)?.subtitle ?? loc(lang, mode.subtitle, mode.subtitleAr, mode.subtitleFr);
}
function subTabLabel(tab: SubTab, lang: CourseLang): string {
  return loc(lang, tab.label, tab.labelAr, tab.labelFr);
}

// ─── Mode definitions ─────────────────────────────────────────────────────────

const MODES: Mode[] = [
  {
    id: "watch", label: "Watch", labelAr: "مشاهدة", labelFr: "Regarder",
    subtitle: "Video Lesson", subtitleAr: "فيديو الدرس", subtitleFr: "Leçon vidéo",
    hint: "Video lesson", icon: Video, primary: true,
    subTabs: [{ id: "video", label: "Video", labelAr: "الفيديو", labelFr: "Vidéo", icon: Video }],
  },
  {
    id: "read", label: "Read", labelAr: "قراءة", labelFr: "Lire",
    subtitle: "Structured Notes", subtitleAr: "ملاحظات منظمة", subtitleFr: "Notes structurées",
    hint: "Written content", icon: BookOpen, primary: true,
    subTabs: [
      { id: "briefing", label: "Briefing", labelAr: "الموجز", labelFr: "Briefing", icon: FileText },
      { id: "study-guide", label: "Study Guide", labelAr: "دليل الدراسة", labelFr: "Guide d'étude", icon: BookOpen },
      { id: "facts", label: "Facts", labelAr: "الحقائق", labelFr: "Faits", icon: BarChart2 },
    ],
  },
  {
    id: "slides", label: "Slides", labelAr: "الشرائح", labelFr: "Diapositives",
    subtitle: "Presentation", subtitleAr: "عرض تقديمي", subtitleFr: "Présentation",
    hint: "Slide decks", icon: Layers, primary: true,
    subTabs: [{ id: "slides", label: "Slides", labelAr: "الشرائح", labelFr: "Diapositives", icon: Layers }],
    variantKind: "slideType",
  },
  {
    id: "infographic", label: "Infographic", labelAr: "إنفوجرافيك", labelFr: "Infographie",
    shortLabel: "Visual", shortLabelAr: "مرئي", shortLabelFr: "Visuel",
    subtitle: "Visual Summary", subtitleAr: "ملخص مرئي", subtitleFr: "Résumé visuel",
    hint: "Visual summary", icon: ImageIcon,
    subTabs: [{ id: "infographic", label: "Infographic", labelAr: "إنفوجرافيك", labelFr: "Infographie", icon: ImageIcon }],
    variantKind: "infographicStyle",
  },
  {
    id: "mindmap", label: "Mindmap", labelAr: "الخريطة الذهنية", labelFr: "Carte mentale",
    shortLabel: "Mindmap", shortLabelAr: "خريطة", shortLabelFr: "Carte",
    subtitle: "Connected Ideas", subtitleAr: "أفكار مرتبطة", subtitleFr: "Idées liées",
    hint: "Visual map", icon: Map,
    subTabs: [{ id: "mindmap", label: "Mindmap", labelAr: "الخريطة الذهنية", labelFr: "Carte mentale", icon: Map }],
  },
  {
    id: "flashcards", label: "Flashcards", labelAr: "البطاقات التعليمية", labelFr: "Cartes",
    shortLabel: "Cards", shortLabelAr: "بطاقات", shortLabelFr: "Cartes",
    subtitle: "Memory Review", subtitleAr: "مراجعة الحفظ", subtitleFr: "Révision mémoire",
    hint: "Memory cards", icon: Layers2,
    subTabs: [{ id: "flashcards", label: "Flashcards", labelAr: "البطاقات التعليمية", labelFr: "Cartes", icon: Layers2 }],
    variantKind: "flashcardLevel",
  },
  {
    id: "quiz", label: "Quiz", labelAr: "الاختبار", labelFr: "Quiz",
    subtitle: "Test Knowledge", subtitleAr: "اختبار المعرفة", subtitleFr: "Tester ses connaissances",
    hint: "Test yourself", icon: HelpCircle,
    subTabs: [{ id: "quiz", label: "Quiz", labelAr: "الاختبار", labelFr: "Quiz", icon: HelpCircle }],
  },
];

// ─── Access Control ───────────────────────────────────────────────────────────

/**
 * All paid users get complete access. previewMode is used only for the
 * homepage Part 1 demo (no purchase required).
 */
function _isTabAccessible(_id: SubTabId, _userPlan: UserPlan, _previewMode?: boolean): boolean {
  return true;
}

function _isModeAccessible(_mode: Mode, _userPlan: UserPlan, _previewMode?: boolean): boolean {
  return true;
}

// ─── Content availability ─────────────────────────────────────────────────────

function subTabHasContent(id: SubTabId, part: Part): boolean {
  switch (id) {
    case "video":       return part.assets.videoUrl !== undefined ? !!part.assets.videoUrl : true;
    case "briefing":    return !!part.assets.briefingText;
    case "study-guide": return !!part.assets.studyGuideText;
    case "facts":       return !!part.assets.statementOfFactsText;
    case "flashcards":  return !!part.assets.flashcards;
    case "quiz":        return !!part.assets.quiz;
    case "slides":      return !!(
      part.assets.slides?.presented.length ||
      part.assets.slides?.detailed.length ||
      part.assets.slides?.facts.length
    );
    case "mindmap":     return part.assets.mindmapUrl !== undefined ? !!part.assets.mindmapUrl : true;
    case "infographic": return !!(
      part.assets.infographics?.concise ||
      part.assets.infographics?.standard ||
      part.assets.infographics?.bentoGrid
    );
  }
}

function getModeSubTabs(mode: Mode, part: Part): SubTab[] {
  return mode.subTabs.filter((t) => subTabHasContent(t.id, part));
}

// ─── Variant catalogs (internal view options for single-subtab modes) ────────
// These power the mode button's own dropdown for Slides / Infographic /
// Flashcards, the same way subTabs power it for Read.

const INFOGRAPHIC_STYLES = [
  { id: "concise"   as const, label: "Concise",    labelAr: "مختصر", labelFr: "Concis" },
  { id: "standard"  as const, label: "Standard",   labelAr: "قياسي", labelFr: "Standard" },
  { id: "bentoGrid" as const, label: "Bento Grid", labelAr: "شبكي",  labelFr: "Grille Bento" },
];

function getAvailableInfographicStyles(part: Part) {
  const inf = part.assets.infographics;
  return INFOGRAPHIC_STYLES.filter((s) => inf?.[s.id]);
}

function getAvailableSlideTypes(part: Part) {
  const slides = part.assets.slides;
  return SLIDE_TYPES.filter((t) => (slides?.[t.key]?.length ?? 0) > 0);
}

/** Generic entry for a mode button's dropdown — either a sub-tab (Read) or a variant (Slides/Infographic/Flashcards). */
interface ModeMenuItem { id: string; label: string; icon?: React.FC<{ className?: string }>; }

function getModeMenuItems(mode: Mode, part: Part, lang: CourseLang): ModeMenuItem[] {
  const subTabs = getModeSubTabs(mode, part);
  if (subTabs.length > 1) {
    return subTabs.map((tab) => ({ id: tab.id, label: subTabLabel(tab, lang), icon: tab.icon }));
  }
  switch (mode.variantKind) {
    case "slideType": {
      const avail = getAvailableSlideTypes(part);
      return avail.length > 1 ? avail.map((t) => ({ id: t.key, label: loc(lang, t.label, t.labelAr, t.labelFr) })) : [];
    }
    case "infographicStyle": {
      const avail = getAvailableInfographicStyles(part);
      return avail.length > 1 ? avail.map((s) => ({ id: s.id, label: loc(lang, s.label, s.labelAr, s.labelFr) })) : [];
    }
    case "flashcardLevel": {
      if (!part.assets.flashcards) return [];
      return LEVELS.map((l) => ({ id: l.id, label: loc(lang, l.label, l.labelAr, l.labelFr) }));
    }
    default:
      return [];
  }
}

/** Which menu item (sub-tab id or variant id) should show as selected in a mode button's own dropdown. */
function getActiveMenuItemId(
  mode: Mode,
  currentSubTab: SubTabId | undefined,
  slideType: "presented" | "detailed" | "facts",
  infographicStyle: "concise" | "standard" | "bentoGrid",
  flashcardLevel: FlashcardLevel,
): string | undefined {
  if (mode.subTabs.length > 1) return currentSubTab;
  switch (mode.variantKind) {
    case "slideType": return slideType;
    case "infographicStyle": return infographicStyle;
    case "flashcardLevel": return flashcardLevel;
    default: return undefined;
  }
}

// ─── Content panels ───────────────────────────────────────────────────────────

function EmptyContent({
  label,
  labelAr,
  labelFr,
  lang = "en",
}: {
  label: string;
  labelAr?: string;
  labelFr?: string;
  lang?: CourseLang;
}) {
  const name = loc(lang, label, labelAr ?? label, labelFr ?? label);
  return (
    <div className="py-14 text-center">
      <p className="text-text-secondary text-sm font-medium">
        {locf(
          lang,
          "{name} not available for this part",
          "{name} غير متاح لهذا الجزء",
          "{name} non disponible pour cette partie",
          { name },
        )}
      </p>
      <p className="text-xs text-text-muted mt-1">
        {loc(
          lang,
          "New content is added progressively",
          "يتم إضافة محتوى جديد تدريجيًا",
          "Le nouveau contenu est ajouté progressivement",
        )}
      </p>
    </div>
  );
}


/** Derive a pre-generated WebP URL from an R2 PNG URL. */
function infographicWebp(url: string, suffix: "-medium" | "-large" | ""): string | null {
  if (!url.startsWith("http")) return null;
  // Signed URLs have query params after .png — match \.png(\?|$) not \.png$
  return suffix === ""
    ? url.replace(/\.png(\?|$)/i, ".webp$1")
    : url.replace(/\.png(\?|$)/i, `${suffix}.webp$1`);
}

export function InfographicPanel({ part, previewMode, lang = "en", style: controlledStyle }: { part: Part; previewMode?: boolean; lang?: CourseLang; style?: "concise" | "standard" | "bentoGrid" }) {
  const [lightboxOpen, setLightboxOpen] = useState(false);
  const [loaded, setLoaded] = useState(false);
  const [useFallback, setUseFallback] = useState(false);
  const [hasTrackedView, setHasTrackedView] = useState(false);
  const inf = part.assets.infographics;
  const styles = getAvailableInfographicStyles(part);
  const style = controlledStyle ?? "standard";
  // French (and Arabic) ship one infographic. "standard" is the English default,
  // so fall back to whichever style actually has a file.
  const activeStyle = styles.some((s) => s.id === style) ? style : (styles[0]?.id ?? "concise");
  const currentSrc = inf?.[activeStyle];
  // French files are watermarked PNGs with no WebP twin. Rewriting the signed
  // URL would point at a key the signature does not cover.
  const mediumSrc = (lang === "en" || lang === "ar") && currentSrc ? infographicWebp(currentSrc, "-medium") : null;
  // Lightbox uses the original signed URL — avoids invalid-signature from client-side URL rewriting
  const lightboxSrc = currentSrc;
  const altLabel = `Part ${part.partNumber} Infographic — ${activeStyle}`;

  // Track when infographic is viewed — require 1.5s dwell after image loads
  // so that a URL-param (?mode=infographic) auto-open does not count unless
  // the user actually stays on the tab long enough to view it.
  useEffect(() => {
    if (!loaded || hasTrackedView || previewMode || !part.partNumber) return;
    const timer = setTimeout(() => {
      trackAssetOpened(part.partNumber, "infographic").catch(() => {});
      window.dispatchEvent(new CustomEvent("seerah:progressUpdate", { detail: { openedAssets: ["infographic"] } }));
      setHasTrackedView(true);
    }, 1500);
    return () => clearTimeout(timer);
  }, [loaded, hasTrackedView, previewMode, part.partNumber]);

  // Reset loading state whenever the parent switches styles (via the mode
  // button's own dropdown) — skip the very first render since loaded/useFallback
  // already start false.
  const isFirstStyleSync = useRef(true);
  useEffect(() => {
    if (isFirstStyleSync.current) { isFirstStyleSync.current = false; return; }
    setLoaded(false);
    setUseFallback(false);
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeStyle]);

  return (
    <div className="space-y-3">
      {currentSrc ? (
        <>
          {/* Image container — warm elevation, embedded fullscreen */}
          <div
            className="relative group rounded-2xl overflow-hidden cursor-zoom-in min-h-[200px]"
            style={{
              border: "1px solid rgba(200, 169, 110, 0.18)",
              boxShadow: "0 4px 24px rgba(0,0,0,0.45), 0 0 0 1px rgba(200,169,110,0.06), inset 0 1px 0 rgba(200,169,110,0.08)",
            }}
            onClick={() => setLightboxOpen(true)}
            onTouchEnd={() => setLightboxOpen(true)}
            title={loc(lang, "Tap to view fullscreen", "انقر للعرض بملء الشاشة", "Appuyez pour plein écran")}
          >
            {/* Loading spinner */}
            {!loaded && (
              <div className="absolute inset-0 flex items-center justify-center bg-surface/80">
                <div className="w-8 h-8 border-2 border-gold/30 border-t-gold rounded-full animate-spin" />
              </div>
            )}

            {useFallback || !mediumSrc ? (
              <NextImage
                key={currentSrc}
                src={currentSrc}
                alt={altLabel}
                width={1200}
                height={675}
                className={`w-full h-auto transition-opacity duration-300 ${loaded ? "opacity-100" : "opacity-0"}`}
                priority
                unoptimized
                onLoad={() => setLoaded(true)}
              />
            ) : (
              // eslint-disable-next-line @next/next/no-img-element
              <img
                key={mediumSrc}
                src={mediumSrc}
                alt={altLabel}
                 
                fetchPriority="high"
                className={`w-full h-auto transition-opacity duration-300 ${loaded ? "opacity-100" : "opacity-0"}`}
                onLoad={() => setLoaded(true)}
                onError={() => { setUseFallback(true); setLoaded(false); }}
              />
            )}

            {/* Fullscreen button — always visible in corner on mobile, hover-reveal on desktop */}
            <button
              className={clsx(
                "absolute bottom-2.5 right-2.5 flex items-center gap-1 px-2.5 rounded-lg",
                "bg-black/65 backdrop-blur-sm border border-white/10",
                "text-white/70 hover:text-white transition-all duration-150",
                "sm:opacity-0 sm:group-hover:opacity-100 opacity-80",
                "min-h-[44px]"
              )}
              onClick={(e) => { e.stopPropagation(); setLightboxOpen(true); }}
              aria-label={loc(lang, "View infographic fullscreen", "عرض الإنفوجرافيك بملء الشاشة", "Voir l'infographie en plein écran")}
            >
              <Maximize2 className="w-3.5 h-3.5" />
              <span className="text-[10px] font-medium">{loc(lang, "Expand", "تكبير", "Agrandir")}</span>
            </button>
          </div>
          <ImageLightbox
            src={lightboxSrc ?? currentSrc}
            alt={altLabel}
            isOpen={lightboxOpen}
            onClose={() => setLightboxOpen(false)}
          />
        </>
      ) : (
        <EmptyContent label="Infographic" labelAr="إنفوجرافيك" labelFr="Infographie" lang={lang} />
      )}
    </div>
  );
}

const SLIDE_TYPES = [
  { key: "presented" as const, label: "Presented", labelAr: "المُقدَّمة", labelFr: "Présentées" },
  { key: "detailed"  as const, label: "Detailed",  labelAr: "التفصيلية", labelFr: "Détaillées" },
  { key: "facts"     as const, label: "Facts",     labelAr: "الحقائق",   labelFr: "Faits" },
];

export function SlidesPanel({ part, previewMode, lang = "en", isRtl, type: controlledType }: { part: Part; previewMode?: boolean; lang?: CourseLang; isRtl?: boolean; type?: "presented" | "detailed" | "facts" }) {
  const slides = part.assets.slides;
  const available = getAvailableSlideTypes(part);
  const type = available.some((t) => t.key === controlledType) ? controlledType! : (available[0]?.key ?? "presented");
  // Track which slide types have been visited — keep them mounted to preserve loaded images
  const [rendered, setRendered] = useState<Set<string>>(() => new Set([type]));
  useEffect(() => {
    setRendered((prev) => (prev.has(type) ? prev : new Set([...prev, type])));
  }, [type]);

  return (
    <div>
      {/* Render each visited slide type once and keep it mounted — switching back is instant */}
      {[...rendered].map((key) => {
        const typeInfo = SLIDE_TYPES.find((t) => t.key === key);
        const typeLabel = typeInfo
          ? loc(lang, typeInfo.label, typeInfo.labelAr, typeInfo.labelFr)
          : "";
        const title = locf(
          lang,
          "Part {n} — {type} Slides",
          "الجزء {n} — شرائح {type}",
          "Partie {n} — Diapositives {type}",
          { n: part.partNumber, type: typeLabel },
        );
        return (
          <div key={key} className={type === key ? "" : "hidden"}>
            <SlidesViewer
              slides={slides?.[key as "presented" | "detailed" | "facts"] ?? []}
              title={title}
              type={key === "facts" ? "presented" : key as "presented" | "detailed"}
              partNumber={part.partNumber}
              previewMode={previewMode}
              isRtl={isRtl}
              lang={lang}
            />
          </div>
        );
      })}
    </div>
  );
}

import { fetchPartAssets, type PartAssets as PartAssetUrls } from "@/lib/part-asset-cache";

function SubTabContent({ id, part, previewMode, assetUrls, onSwitchMode, videoCompleted, initialVideoPercent, initialQuizBestScore, quizDraft, onQuizDraftChange, learnerProfileId, lang = "en", isRtl, slideType, infographicStyle, flashcardLevel }: {
  id: SubTabId;
  part: Part;
  previewMode?: boolean;
  assetUrls: PartAssetUrls;
  onSwitchMode?: (mode: ModeId) => void;
  videoCompleted?: boolean;
  initialVideoPercent?: number;
  initialQuizBestScore?: number;
  quizDraft?: QuizDraft | null;
  onQuizDraftChange?: (draft: QuizDraft | null) => void;
  learnerProfileId?: string;
  lang?: CourseLang;
  isRtl?: boolean;
  /** Variants selected via the mode button's own dropdown (Slides/Infographic/Flashcards). */
  slideType?: "presented" | "detailed" | "facts";
  infographicStyle?: "concise" | "standard" | "bentoGrid";
  flashcardLevel?: FlashcardLevel;
}) {
  const wrap = (child: React.ReactNode) => (
    <div className="rounded-xl bg-surface/60 p-4 sm:p-6">{child}</div>
  );

  const hasQuiz = !!part.assets.quiz;

  switch (id) {
    case "video":
      return (
        <div className="space-y-4">
          <LazyVideoPlayer
            partNumber={part.partNumber}
            title={part.title}
            poster={assetUrls.thumbnailUrl ?? part.assets.slides?.presented[0]?.medium}
            previewMode={previewMode}
            videoUrl={assetUrls.videoUrl}
            // Companion MP3 only for still-5K Arabic masters. Part 1 is re-encoded to 1440p.
            companionAudioSrc={isRtl && part.partNumber !== 1 ? assetUrls.audioUrl : undefined}
            initialVideoPercent={initialVideoPercent}
            isRtl={isRtl}
            lang={lang}
          />
          <LazyListenOnTheGo
            partNumber={part.partNumber}
            title={part.title}
            previewMode={previewMode}
            audioUrl={assetUrls.audioUrl}
            videoCompleted={videoCompleted}
            isRtl={isRtl}
            lang={lang}
          />
        </div>
      );
    case "briefing":
      return part.assets.briefingText
        ? <div dir={isRtl ? "rtl" : undefined}><TextViewer
            content={part.assets.briefingText}
            partNumber={part.partNumber}
            assetId="briefing"
            previewMode={previewMode}
            hasQuiz={hasQuiz}
            onSwitchToQuiz={onSwitchMode && hasQuiz ? () => onSwitchMode("quiz") : undefined}
            isRtl={isRtl}
            lang={lang}
          /></div>
        : wrap(<EmptyContent label="Briefing" labelAr="الموجز" labelFr="Briefing" lang={lang} />);
    case "study-guide":
      return part.assets.studyGuideText
        ? <div dir={isRtl ? "rtl" : undefined}><TextViewer
            content={part.assets.studyGuideText}
            partNumber={part.partNumber}
            assetId="study_guide"
            previewMode={previewMode}
            hasQuiz={hasQuiz}
            onSwitchToQuiz={onSwitchMode && hasQuiz ? () => onSwitchMode("quiz") : undefined}
            isRtl={isRtl}
            lang={lang}
          /></div>
        : wrap(<EmptyContent label="Study Guide" labelAr="دليل الدراسة" labelFr="Guide d'étude" lang={lang} />);
    case "facts":
      return wrap(<div dir={isRtl ? "rtl" : undefined}>{part.assets.statementOfFactsText ? <FactsViewer content={part.assets.statementOfFactsText} partNumber={part.partNumber} previewMode={previewMode} isRtl={isRtl} lang={lang} /> : <EmptyContent label="Facts" labelAr="الحقائق" labelFr="Faits" lang={lang} />}</div>);
    case "flashcards":
      return wrap(<div dir={isRtl ? "rtl" : undefined}>{part.assets.flashcards ? <FlashcardsViewer flashcards={part.assets.flashcards} partNumber={part.partNumber} previewMode={previewMode} isRtl={isRtl} lang={lang} level={flashcardLevel} /> : <EmptyContent label="Flashcards" labelAr="البطاقات التعليمية" labelFr="Cartes" lang={lang} />}</div>);
    case "quiz":
      return wrap(<div dir={isRtl ? "rtl" : undefined}>{part.assets.quiz
        ? <QuizViewer
            quiz={part.assets.quiz}
            partNumber={part.partNumber}
            previewMode={previewMode}
            initialBestScore={initialQuizBestScore}
            draft={quizDraft}
            onDraftChange={onQuizDraftChange}
            learnerProfileId={learnerProfileId}
            isRtl={isRtl}
            lang={lang}
          />
        : <EmptyContent label="Quiz" labelAr="الاختبار" labelFr="Quiz" lang={lang} />}</div>);
    case "slides":      return <SlidesPanel part={part} previewMode={previewMode} lang={lang} isRtl={isRtl} type={slideType} />;
    case "mindmap":     return <LazyMindmapViewer partNumber={part.partNumber} title={locf(lang, "Part {n} — Mindmap", "الجزء {n} — الخريطة الذهنية", "Partie {n} — Carte mentale", { n: part.partNumber })} previewMode={previewMode} mindmapUrl={assetUrls.mindmapUrl} />;
    case "infographic": return <InfographicPanel part={part} previewMode={previewMode} lang={lang} style={infographicStyle} />;
  }
}



// ─── Timeline button ──────────────────────────────────────────────────────────

function TimelineButton({
  partNumber,
  era: _era,
  previewMode: _previewMode,
}: {
  partNumber: number;
  era: string;
  previewMode?: boolean;
}) {
  return null;

  return (
    <Link
      href={`/seerah/part-${partNumber}/timeline`}
      className="group relative flex items-center gap-3 px-4 py-3.5 rounded-xl border flex-shrink-0 transition-all duration-200 text-left min-w-0 border-border bg-surface text-text-muted hover:border-gold/30 hover:bg-surface-raised hover:text-gold"
    >
      <div
        className="w-8 h-8 rounded-lg flex items-center justify-center flex-shrink-0 transition-colors bg-surface-raised group-hover:bg-gold/10"
      >
        <Clock className="w-4 h-4" />
      </div>
      <div className="min-w-0 flex-1">
        <p className="text-[13px] font-semibold leading-none">Timeline</p>
        <p className="text-[10px] mt-0.5 leading-none opacity-55 hidden sm:block">
          Where this fits
        </p>
      </div>
    </Link>
  );
}

// ─── Mode button ──────────────────────────────────────────────────────────────

/**
 * A mode tab (Watch / Read / Slides / ...). When the mode has more than one
 * entry to offer — sub-tabs for Read (Briefing / Study Guide / Facts), or an
 * internal variant for Slides / Infographic / Flashcards (type / style /
 * level) — clicking it doesn't switch immediately. It opens a small dropdown
 * of those entries right under the button, and picking one switches to that
 * mode (+ sub-tab or variant) together. Modes with a single entry switch
 * immediately on click, as before.
 */
function ModeButton({
  mode,
  isActive,
  isAvailable,
  isLocked,
  menuItems,
  activeItemId,
  onSelect,
  lang = "en",
}: {
  mode: Mode;
  isActive: boolean;
  isAvailable: boolean;
  isLocked: boolean;
  menuItems: ModeMenuItem[];
  activeItemId?: string;
  onSelect: (itemId?: string) => void;
  lang?: CourseLang;
}) {
  const Icon = mode.icon;
  const isPrimary = !!mode.primary;
  const isDisabled = !isAvailable && !isLocked;
  const hasSubMenu = isAvailable && menuItems.length > 1;

  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);
  const listId = useId();

  useEffect(() => {
    if (!open) return;
    function onPointer(event: MouseEvent) {
      if (!rootRef.current?.contains(event.target as Node)) setOpen(false);
    }
    function onKey(event: KeyboardEvent) {
      if (event.key === "Escape") setOpen(false);
    }
    document.addEventListener("mousedown", onPointer);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onPointer);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  function handleClick() {
    if (isDisabled) return;
    if (hasSubMenu) {
      setOpen((v) => !v);
      return;
    }
    onSelect();
  }

  function selectItem(itemId: string) {
    setOpen(false);
    onSelect(itemId);
  }

  return (
    <div ref={rootRef} className="relative flex-1 lg:flex-none lg:w-[150px] 2xl:w-[160px]">
      <button
        onClick={handleClick}
        disabled={isDisabled}
        aria-disabled={isDisabled ? "true" : undefined}
        aria-pressed={isActive}
        aria-haspopup={hasSubMenu ? "listbox" : undefined}
        aria-expanded={hasSubMenu ? open : undefined}
        aria-controls={hasSubMenu ? listId : undefined}
        className={clsx(
          "relative flex flex-col items-center justify-center w-full rounded-xl border",
          "transition-all duration-200 active:scale-[0.96]",
          "min-h-[52px] sm:min-h-[56px]",
          isPrimary
            ? "px-1.5 sm:px-4 py-2.5 sm:py-3 gap-0.5"
            : "px-1 sm:px-3 py-2 sm:py-2.5 gap-0.5",
          // Active — softer gold so media stays dominant
          isActive
            ? "border-gold bg-gold/8 text-gold shadow-sm shadow-gold/10"
            : isDisabled
            ? "border-gold/25 bg-surface/20 text-text-muted/25 cursor-not-allowed pointer-events-none"
            : isAvailable
            ? isPrimary
              // Primary inactive — clearer, more prominent
              ? "border-gold/60 bg-surface-raised/70 text-text-secondary hover:border-gold hover:bg-surface-high hover:text-text cursor-pointer"
              // Secondary inactive — brighter than before, still quieter than primary
              : "border-gold/50 bg-surface-raised/50 text-text-secondary/75 hover:border-gold/80 hover:bg-surface-raised hover:text-text-secondary cursor-pointer"
            : "border-gold/35 bg-surface/40 text-text-muted/60 hover:border-gold/60 hover:bg-surface-raised/50 cursor-pointer"
        )}
      >
        {/* Icon */}
        <Icon className={clsx(
          "flex-shrink-0 transition-all duration-200",
          isPrimary ? "w-4 h-4" : "w-3.5 h-3.5",
          isActive ? "opacity-100" : isDisabled ? "opacity-20" : isPrimary ? "opacity-65" : "opacity-75"
        )} />

        {/* Label — use shortLabel on narrow screens when available */}
        <span className={clsx(
          "flex items-center gap-0.5 truncate leading-none font-semibold",
          isPrimary ? "text-[11px] sm:text-[13px]" : "text-[10px] sm:text-xs",
          isActive ? "opacity-100" : isDisabled ? "opacity-25" : "opacity-90"
        )}>
          {mode.shortLabel ? (
            <>
              <span className="min-[360px]:hidden">{modeShortLabel(mode, lang)}</span>
              <span className="hidden min-[360px]:inline">{modeLabel(mode, lang)}</span>
            </>
          ) : modeLabel(mode, lang)}
          {hasSubMenu && (
            <ChevronDown className={clsx("w-3 h-3 flex-shrink-0 transition-transform", open && "rotate-180")} aria-hidden />
          )}
        </span>

        {/* Subtitle — primary on mobile, all on desktop */}
        <span className={clsx(
          "leading-none truncate",
          isPrimary ? "text-[10px] sm:text-[11px]" : "hidden sm:block text-[10px]",
          isActive ? "text-gold/70" : isDisabled ? "opacity-20" : isPrimary ? "text-text-muted/70" : "text-text-muted/75",
        )}>
          {modeSubtitle(mode, lang)}
        </span>

        {/* Active underline accent */}
        {isActive && (
          <span className="absolute bottom-0 left-1/2 -translate-x-1/2 w-8 h-[2px] bg-gold/60 rounded-full" />
        )}
      </button>

      {/* Sub-tab dropdown — only for modes with more than one content item (e.g. Read) */}
      {hasSubMenu && open && (
        <ul
          id={listId}
          role="listbox"
          className="absolute z-[100] top-full mt-1 start-0 min-w-[10rem] rounded-lg border border-gold/40 bg-surface-high py-1 shadow-2xl shadow-black/70"
        >
          {menuItems.map((item) => {
            const ItemIcon = item.icon;
            const isItemActive = isActive && item.id === activeItemId;
            return (
              <li key={item.id} role="presentation">
                <button
                  type="button"
                  role="option"
                  aria-selected={isItemActive}
                  onClick={() => selectItem(item.id)}
                  className={clsx(
                    "flex w-full items-center gap-2 px-3 py-2 text-start text-xs font-medium transition-colors",
                    isItemActive
                      ? "bg-gold/15 text-gold"
                      : "text-text-secondary hover:bg-gold/10 hover:text-gold-light",
                  )}
                >
                  {ItemIcon && <ItemIcon className="w-3 h-3 flex-shrink-0" />}
                  <span className="truncate">{item.label}</span>
                </button>
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}

// ─── Main component ───────────────────────────────────────────────────────────

interface PartTabsProps {
  part: Part;
  userPlan: UserPlan;
  previewMode?: boolean;
  initialAssetUrls?: PartAssetUrls;
  initialVideoCompleted?: boolean;
  initialVideoPercent?: number;
  initialQuizBestScore?: number;
  /** Force a specific tab to be active on first render, overriding URL param and default. */
  forcedInitialMode?: ModeId;
  /** Hide the mode/tab navigation row entirely (used in marketing previews to reduce friction). */
  hideTabNav?: boolean;
  /**
   * The learner profile this page was rendered for, snapshotted server-side
   * at page load. Passed through to progress-tracking writes (e.g. quiz
   * submission) so a stale tab's writes aren't silently attributed to a
   * different family profile switched to in another tab. Undefined for
   * contexts without family profiles (e.g. the classroom lesson page).
   */
  learnerProfileId?: string;
  /** Language the page was rendered in — drives EN/AR/FR chrome labels. */
  initialLang?: CourseLang;
  /** Omit modes that would mount a second copy of something already on the page (homepage video). */
  excludeModes?: ModeId[];
}

export function PartTabs({ part, userPlan: _userPlan, previewMode = false, initialAssetUrls, initialVideoCompleted, initialVideoPercent, initialQuizBestScore, forcedInitialMode, hideTabNav = false, learnerProfileId, initialLang = "en", excludeModes }: PartTabsProps) {
  // Mind maps exist only in English.
  const modes = (courseHasMindmaps(initialLang) ? MODES : MODES.filter((m) => m.id !== "mindmap"))
    .filter((m) => !excludeModes?.includes(m.id));
  const availableModes = modes.filter((m) => getModeSubTabs(m, part).length > 0);
  const defaultMode = availableModes[0] ?? modes[0];

  const searchParams = useSearchParams();
  const router = useRouter();

  // Initialise from ?mode= URL param so deep links and browser back/fwd work.
  // The URL takes top precedence: if the visitor explicitly switched tabs (e.g.
  // clicked "Watch"), that choice is reflected in ?mode= and must survive a
  // refresh or a language switch (which re-renders this component with fresh
  // server props). forcedInitialMode is only the *default* for a fresh visit
  // with no ?mode= in the URL yet (used by the free preview to open on Read).
  const modeParam = searchParams.get("mode") as ModeId | null;
  const resolvedInitialMode: ModeId = modeParam && availableModes.some((m) => m.id === modeParam)
    ? modeParam
    : forcedInitialMode && availableModes.some((m) => m.id === forcedInitialMode)
      ? forcedInitialMode
      : defaultMode.id;

  const [activeMode, setActiveMode] = useState<ModeId>(resolvedInitialMode);
  const currentMode = modes.find((m) => m.id === activeMode) ?? defaultMode;
  const subTabs = getModeSubTabs(currentMode, part);

  const [activeSubTab, setActiveSubTab] = useState<SubTabId>(subTabs[0]?.id ?? "video");

  // Sync state when the URL's ?mode= actually changes (true browser back/forward
  // navigation) — not on mount. The initial state above already resolved
  // forcedInitialMode / the URL param / the default mode correctly; re-deriving
  // from modeParam on every mount (including React Strict Mode's double-invoke)
  // would clobber a forcedInitialMode whenever it differs from the first
  // available mode. Comparing against the last-seen modeParam value (rather
  // than a simple "has this run before" flag) makes the skip immune to
  // Strict Mode's extra effect invocation, since modeParam doesn't change
  // between those two calls.
  const prevModeParamRef = useRef(modeParam);
  useEffect(() => {
    if (prevModeParamRef.current === modeParam) return;
    prevModeParamRef.current = modeParam;
    const incoming = modeParam && availableModes.some((m) => m.id === modeParam) ? modeParam : defaultMode.id;
    if (incoming !== activeMode) {
      setActiveMode(incoming);
      const newSubTabs = getModeSubTabs(modes.find((m) => m.id === incoming)!, part);
      setActiveSubTab(newSubTabs[0]?.id ?? modes.find((m) => m.id === incoming)!.subTabs[0].id as SubTabId);
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [modeParam, initialLang]);

  // Use server-provided URLs immediately; update state whenever the server refreshes
  // (e.g. after a lang switch via router.refresh()). Fall back to a client-side fetch
  // only when the server didn't provide any URLs at all.
  const [assetUrls, setAssetUrls] = useState<PartAssetUrls>(initialAssetUrls ?? {});
  useEffect(() => {
    if (initialAssetUrls?.videoUrl || initialAssetUrls?.audioUrl || initialAssetUrls?.mindmapUrl) {
      // Server gave us valid URLs (initial render or after router.refresh()) — adopt them.
      setAssetUrls(initialAssetUrls);
      return;
    }
    fetchPartAssets(part.partNumber, initialLang).then(setAssetUrls);
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [part.partNumber, initialAssetUrls, initialLang]);


  // Keep the video panel mounted once visited so the player state (seek position,
  // buffered data) is preserved when the user switches to Read and back.
  // All other panels unmount when not active to avoid mounting hidden heavy components.
  const [videoMounted, setVideoMounted] = useState(resolvedInitialMode === "watch");

  // Quiz in-progress state — held here so it survives the QuizViewer unmounting
  // when the user switches away from the Quiz tab. Never stores the "done" state.
  const [quizDraft, setQuizDraft] = useState<QuizDraft | null>(null);

  // Internal view variants for single-subtab modes, selected via that mode
  // button's own dropdown (same UX as Read's sub-tabs). Initialised from
  // whichever option actually has content for this part.
  const [slideType, setSlideType] = useState<"presented" | "detailed" | "facts">(
    () => getAvailableSlideTypes(part)[0]?.key ?? "presented",
  );
  const [infographicStyle, setInfographicStyle] = useState<"concise" | "standard" | "bentoGrid">(
    () => getAvailableInfographicStyles(part)[0]?.id ?? "standard",
  );
  const [flashcardLevel, setFlashcardLevel] = useState<FlashcardLevel>("easy");

  /**
   * Single handler behind every ModeButton: switches to `modeId`, and when
   * `itemId` is given, resolves whether it's a sub-tab (Read) or an internal
   * variant (Slides/Infographic/Flashcards) and applies it accordingly. With
   * no `itemId` (a single-entry mode, or programmatic switches like
   * "switch to quiz" links) it falls back to that mode's default sub-tab.
   */
  const selectMode = useCallback((modeId: ModeId, itemId?: string) => {
    const mode = modes.find((m) => m.id === modeId)!;
    const modeSubTabs = getModeSubTabs(mode, part);
    const isSubTabItem = itemId !== undefined && modeSubTabs.some((t) => t.id === itemId);
    const subTabId = (modeSubTabs.length > 1 && isSubTabItem ? itemId : modeSubTabs[0]?.id ?? mode.subTabs[0].id) as SubTabId;

    setActiveMode(modeId);
    setActiveSubTab(subTabId);
    if (modeId === "watch" || subTabId === "video") setVideoMounted(true);

    if (itemId !== undefined && !isSubTabItem) {
      if (mode.variantKind === "slideType") setSlideType(itemId as "presented" | "detailed" | "facts");
      if (mode.variantKind === "infographicStyle") setInfographicStyle(itemId as "concise" | "standard" | "bentoGrid");
      if (mode.variantKind === "flashcardLevel") setFlashcardLevel(itemId as FlashcardLevel);
    }

    if (!previewMode) {
      trackEvent("lesson_tab_viewed", { part_number: part.partNumber, tab: modeId }, { allowDuplicates: true });
      if (isSubTabItem) {
        trackEvent("lesson_subtab_viewed", { part_number: part.partNumber, mode: modeId, sub_tab: itemId }, { allowDuplicates: true });
      } else if (itemId !== undefined) {
        trackEvent("lesson_variant_selected", { part_number: part.partNumber, mode: modeId, variant: itemId }, { allowDuplicates: true });
      }
    }
    // Persist in URL without full navigation
    const params = new URLSearchParams(searchParams.toString());
    params.set("mode", modeId);
    router.replace(`?${params.toString()}`, { scroll: false });
  }, [part, modes, searchParams, router, previewMode]);

  // Homepage "Watch the First Revelation — Free" buttons scroll to this preview's
  // wrapper (id="hero-player") and dispatch this event instead of linking straight
  // to a video element, since the video now lives behind the "Watch" tab here.
  useEffect(() => {
    if (!previewMode) return;
    const hasWatchMode = availableModes.some((m) => m.id === "watch");
    if (!hasWatchMode) return;
    function onPlayRequest() {
      selectMode("watch");
    }
    window.addEventListener("seerah-play-preview", onPlayRequest);
    return () => window.removeEventListener("seerah-play-preview", onPlayRequest);
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [previewMode]);

  // Fire a single lesson_viewed once per mount — captures the part number,
  // era, and which tab the lesson opened on (deep link vs default "Watch").
  const lessonViewedFiredRef = useRef(false);
  useEffect(() => {
    if (lessonViewedFiredRef.current || previewMode) return;
    lessonViewedFiredRef.current = true;
    trackEvent(
      "lesson_viewed",
      { part_number: part.partNumber, era: part.era, initial_tab: resolvedInitialMode },
      { allowDuplicates: true },
    );
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);


  const currentSubTab = subTabs.find((t) => t.id === activeSubTab)?.id ?? subTabs[0]?.id;

  const isVideoActive = activeMode === "watch" && currentSubTab === "video";

  return (
    <div className="space-y-5">

      <div className="space-y-6">

          {/* Mode selector strip — hidden in marketing preview contexts */}
          <div className={`space-y-1.5 sm:space-y-0${hideTabNav ? " hidden" : ""}`}>
            {/* Mobile: two rows — primary (Watch/Read/Slides) then secondary */}
            {/* Desktop: single row with all tabs */}
            <div className="sm:hidden space-y-2">
              {/* LEARN group */}
              <div className="space-y-1">
                <p className="text-[10px] font-bold uppercase tracking-[0.12em] text-text-muted/35 px-0.5">{t(initialLang, "learn")}</p>
                <div className="flex gap-1.5">
                  {modes.filter((m) => m.primary).map((mode) => {
                    const available = getModeSubTabs(mode, part).length > 0;
                    const menuItems = getModeMenuItems(mode, part, initialLang);
                    const activeItemId = activeMode === mode.id ? getActiveMenuItemId(mode, currentSubTab, slideType, infographicStyle, flashcardLevel) : undefined;
                    return (
                      <ModeButton
                        key={mode.id}
                        mode={mode}
                        isActive={activeMode === mode.id}
                        isAvailable={available}
                        isLocked={false}
                        menuItems={menuItems}
                        activeItemId={activeItemId}
                        onSelect={(itemId) => {
                          if (!available) return;
                          selectMode(mode.id, itemId);
                        }}
                        lang={initialLang}
                      />
                    );
                  })}
                </div>
              </div>
              {/* REVIEW group */}
              <div className="space-y-1">
                <p className="text-[10px] font-bold uppercase tracking-[0.12em] text-text-muted/35 px-0.5">{t(initialLang, "review")}</p>
                <div className="flex gap-1">
                  {modes.filter((m) => !m.primary).map((mode) => {
                    const available = getModeSubTabs(mode, part).length > 0;
                    const menuItems = getModeMenuItems(mode, part, initialLang);
                    const activeItemId = activeMode === mode.id ? getActiveMenuItemId(mode, currentSubTab, slideType, infographicStyle, flashcardLevel) : undefined;
                    return (
                      <ModeButton
                        key={mode.id}
                        mode={mode}
                        isActive={activeMode === mode.id}
                        isAvailable={available}
                        isLocked={false}
                        menuItems={menuItems}
                        activeItemId={activeItemId}
                        onSelect={(itemId) => {
                          if (!available) return;
                          selectMode(mode.id, itemId);
                        }}
                        lang={initialLang}
                      />
                    );
                  })}
                </div>
              </div>
            </div>
            {/* Desktop: all in one row — lg:justify-center prevents giant buttons at ultrawide */}
            <div className="hidden sm:flex gap-2 lg:justify-center lg:flex-wrap">
              {modes.map((mode) => {
                const available = getModeSubTabs(mode, part).length > 0;
                const menuItems = getModeMenuItems(mode, part, initialLang);
                const activeItemId = activeMode === mode.id ? getActiveMenuItemId(mode, currentSubTab, slideType, infographicStyle, flashcardLevel) : undefined;
                return (
                  <ModeButton
                    key={mode.id}
                    mode={mode}
                    isActive={activeMode === mode.id}
                    isAvailable={available}
                    isLocked={false}
                    menuItems={menuItems}
                    activeItemId={activeItemId}
                    onSelect={(itemId) => {
                      if (!available) return;
                      selectMode(mode.id, itemId);
                    }}
                    lang={initialLang}
                  />
                );
              })}
              <TimelineButton partNumber={part.partNumber} era={part.era} previewMode={previewMode} />
            </div>
          </div>

          {/* Content rendering:
              - Video panel: kept mounted once visited so the player state (seek position,
                buffered data) is preserved when the user switches tabs and returns.
              - All other panels: rendered only when active. Quiz in-progress state will
                reset on tab switch (best score from DB is preserved via initialQuizBestScore). */}
          <div className="pt-0.5">
            {/* Video panel — stays in DOM once visited.
                key includes lang so it fully remounts when language switches,
                clearing the browser's buffered stream and loading the new URL. */}
            {videoMounted && (
              <div key={`video-${initialLang}`} className={isVideoActive ? "animate-in fade-in-0 duration-200" : "hidden"}>
                <SubTabContent
                  id="video"
                  part={part}
                  previewMode={previewMode}
                  assetUrls={assetUrls}
                  onSwitchMode={(modeId) => selectMode(modeId)}
                  initialVideoPercent={initialVideoPercent}
                  initialQuizBestScore={initialQuizBestScore}
                  quizDraft={quizDraft}
                  onQuizDraftChange={setQuizDraft}
                  learnerProfileId={learnerProfileId}
                  lang={initialLang}
                  isRtl={isRtlLang(initialLang)}
                />
              </div>
            )}
            {/* Active non-video panel — rendered only when active */}
            {!isVideoActive && currentSubTab && (
              <div className="animate-in fade-in-0 duration-200">
                <SubTabContent
                  id={currentSubTab}
                  part={part}
                  previewMode={previewMode}
                  assetUrls={assetUrls}
                  onSwitchMode={(modeId) => selectMode(modeId)}
                  initialVideoPercent={initialVideoPercent}
                  initialQuizBestScore={initialQuizBestScore}
                  quizDraft={quizDraft}
                  onQuizDraftChange={setQuizDraft}
                  learnerProfileId={learnerProfileId}
                  lang={initialLang}
                  isRtl={isRtlLang(initialLang)}
                  slideType={slideType}
                  infographicStyle={infographicStyle}
                  flashcardLevel={flashcardLevel}
                />
              </div>
            )}
          </div>

        </div>

    </div>
  );
}

