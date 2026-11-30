"use client";
import type { CourseLang } from "@/lib/course-lang";
import { isRtlLang } from "@/lib/course-lang";
import { loc } from "@/lib/loc";

import { useState, useCallback, useRef, useEffect } from "react";
import { clsx } from "clsx";
import { ChevronLeft, ChevronRight, RotateCcw, Shuffle } from "lucide-react";
import type { FlashcardSet, FlashcardLevel, Flashcard } from "@/lib/types";
import { trackFlashcardsReviewed } from "@/app/actions/progress";
import { trackEvent } from "@/lib/analytics";
import { PillDropdown } from "@/components/ui/pill-dropdown";

interface FlashcardsViewerProps {
  flashcards: FlashcardSet;
  partNumber?: number;
  previewMode?: boolean;
  isRtl?: boolean;
  lang?: CourseLang;
  /**
   * When provided, the level is controlled by a parent — e.g. the main mode
   * button's own dropdown — and this viewer's built-in level selector is
   * hidden. Omit to keep this viewer fully self-contained (used standalone
   * outside the lesson mode strip).
   */
  level?: FlashcardLevel;
}

export const LEVELS: { id: FlashcardLevel; label: string; labelAr: string; labelFr: string }[] = [
  { id: "easy",   label: "Easy",   labelAr: "سهل",   labelFr: "Facile" },
  { id: "medium", label: "Medium", labelAr: "متوسط", labelFr: "Moyen" },
  { id: "full",   label: "Full",   labelAr: "كامل",  labelFr: "Complet" },
];

function shuffleArray<T>(arr: T[]): T[] {
  const copy = [...arr];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

function FlipCard({
  card,
  index,
  total,
  onEngage,
  isRtl,
  lang,
}: {
  card: Flashcard;
  index: number;
  total: number;
  onEngage?: () => void;
  isRtl?: boolean;
  lang?: CourseLang;
}) {
  const resolvedLang: CourseLang = lang ?? (isRtl ? "ar" : "en");
  const [flipped, setFlipped] = useState(false);

  const toggle = () => {
    onEngage?.();
    setFlipped((f) => !f);
  };

  return (
    <div className="flex flex-col gap-6">
      {/* Progress indicator */}
      <div className="flex items-center justify-between">
        <span className="text-sm font-semibold text-amber-400">
          {loc(resolvedLang, `Card ${index + 1} of ${total}`, `البطاقة ${index + 1} من ${total}`, `Carte ${index + 1} sur ${total}`)}
        </span>
        <div className="flex gap-1.5 flex-wrap justify-end max-w-[60%]">
          {Array.from({ length: Math.min(total, 20) }).map((_, i) => (
            <div
              key={i}
              className={clsx(
                "h-1.5 rounded-full transition-all",
                i < index   ? "bg-amber-500/30 w-3" :
                i === index ? "bg-amber-500 w-6"     :
                              "bg-zinc-700 w-3"
              )}
            />
          ))}
          {total > 20 && (
            <span className="text-xs text-zinc-500 ms-2">+{total - 20}</span>
          )}
        </div>
      </div>

      {/* Live region announces flip state to screen readers */}
      <div aria-live="polite" aria-atomic="true" className="sr-only">
        {loc(resolvedLang, flipped ? `Answer: ${card.side2}` : `Question: ${card.side1}`, flipped ? `الجواب: ${card.side2}` : `السؤال: ${card.side1}`, flipped ? `Réponse : ${card.side2}` : `Question : ${card.side1}`)}
      </div>

      {/* Flip card — using opacity swap for universal mobile compatibility */}
      <div
        className="relative cursor-pointer select-none min-h-[260px] sm:min-h-[300px]"
        onClick={toggle}
        onKeyDown={(e) => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); toggle(); } }}
        role="button"
        tabIndex={0}
        aria-label={
          resolvedLang === "ar"
            ? (flipped ? "البطاقة تعرض الجواب — اضغط Enter أو انقر للعودة إلى السؤال" : "البطاقة تعرض السؤال — اضغط Enter أو انقر لإظهار الجواب")
            : (flipped ? "Card showing answer — press Enter or tap to flip back to question" : "Card showing question — press Enter or tap to reveal answer")
        }
      >
        {/* Front — question */}
        <div
          className={clsx(
            "absolute inset-0 flex flex-col justify-center items-center rounded-2xl border-2 border-zinc-800 bg-gradient-to-br from-zinc-900 via-zinc-900 to-zinc-950 p-6 sm:p-10 shadow-xl transition-all duration-300",
            flipped ? "opacity-0 pointer-events-none scale-95" : "opacity-100 scale-100"
          )}
        >
          <div className="absolute top-4 left-1/2 -translate-x-1/2">
            <span className="inline-block px-3 py-1 rounded-full bg-amber-500/10 border border-amber-500/20 text-xs font-semibold tracking-wider uppercase text-amber-400">
              {loc(resolvedLang, "Question", "السؤال", "Question")}
            </span>
          </div>
          <p className="text-base sm:text-xl font-semibold text-white leading-relaxed text-center max-w-2xl mt-4">
            {card.side1}
          </p>
          <div className="absolute bottom-4 left-1/2 -translate-x-1/2 flex items-center gap-2 text-amber-400/80 text-sm font-medium whitespace-nowrap">
            <svg className="w-4 h-4 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 15l-2 5L9 9l11 4-5 2zm0 0l5 5M7.188 2.239l.777 2.897M5.136 7.965l-2.898-.777M13.95 4.05l-2.122 2.122m-5.657 5.656l-2.12 2.122" />
            </svg>
            <span>{loc(resolvedLang, "Tap to reveal answer", "انقر لإظهار الجواب", "Appuyez pour révéler la réponse")}</span>
          </div>
        </div>

        {/* Back — answer */}
        <div
          className={clsx(
            "absolute inset-0 flex flex-col justify-center items-center rounded-2xl border-2 border-amber-500/40 bg-gradient-to-br from-amber-950/20 via-zinc-900 to-zinc-950 p-6 sm:p-10 shadow-xl transition-all duration-300",
            flipped ? "opacity-100 scale-100" : "opacity-0 pointer-events-none scale-95"
          )}
        >
          <div className="absolute top-4 left-1/2 -translate-x-1/2">
            <span className="inline-block px-3 py-1 rounded-full bg-amber-500/20 border border-amber-500/30 text-xs font-semibold tracking-wider uppercase text-amber-300">
              {loc(resolvedLang, "Answer", "الجواب", "Réponse")}
            </span>
          </div>
          <p className="text-base sm:text-xl font-semibold text-white leading-relaxed text-center max-w-2xl mt-4 mb-4">
            {card.side2}
          </p>
          {/* Tags are English-only topic labels — hide on Arabic to avoid mixed-language chips */}
          {!isRtl && card.tags.length > 0 && (
            <div className="flex flex-wrap justify-center gap-2">
              {card.tags.map((tag) => (
                <span
                  key={tag}
                  className="text-xs px-3 py-1 rounded-lg bg-zinc-800/50 border border-zinc-700 text-zinc-400"
                >
                  #{tag}
                </span>
              ))}
            </div>
          )}
          <div className="absolute bottom-4 left-1/2 -translate-x-1/2 text-zinc-500 text-xs whitespace-nowrap">
            {loc(resolvedLang, "Tap to flip back", "انقر للعودة", "Appuyez pour retourner")}
          </div>
        </div>
      </div>
    </div>
  );
}

export function FlashcardsViewer({ flashcards, partNumber, previewMode, isRtl, lang: langProp, level: controlledLevel }: FlashcardsViewerProps) {
  const lang: CourseLang = langProp ?? (isRtl ? "ar" : "en");
  const rtl = isRtlLang(lang);
  const isControlled = controlledLevel !== undefined;
  const [internalLevel, setInternalLevel] = useState<FlashcardLevel>(controlledLevel ?? "easy");
  const level = isControlled ? controlledLevel : internalLevel;
  const [index, setIndex] = useState(0);
  const [deck, setDeck] = useState<Flashcard[]>(flashcards[level]);
  const [shuffled, setShuffled] = useState(false);
  const trackedRef = useRef(false);

  // Track the flashcards tab being opened (same cadence as lesson_subtab_viewed
  // but scoped here so it captures the deck size at open time).
  const openFiredRef = useRef(false);
  useEffect(() => {
    if (openFiredRef.current || previewMode || !partNumber) return;
    openFiredRef.current = true;
    trackEvent(
      "flashcards_started",
      { part_number: partNumber, card_count: flashcards.counts.easy ?? deck.length },
      { allowDuplicates: true },
    );
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // Track after the user flips/navigates a card (engagement), not on mount —
  // mirrors mobile flashcards_tab first-flip tracking.
  const markReviewed = useCallback(() => {
    if (!partNumber || trackedRef.current || previewMode) return;
    trackedRef.current = true;
    trackFlashcardsReviewed(partNumber).catch(() => {});
    window.dispatchEvent(
      new CustomEvent("seerah:progressUpdate", { detail: { flashcardsReviewed: true } })
    );
  }, [partNumber, previewMode]);

  const switchLevel = useCallback((newLevel: FlashcardLevel) => {
    setInternalLevel(newLevel);
    setIndex(0);
    setShuffled(false);
    setDeck(flashcards[newLevel]);
    if (!previewMode && partNumber) {
      trackEvent("flashcard_level_switched", { part_number: partNumber, level: newLevel }, { allowDuplicates: true });
    }
  }, [flashcards, previewMode, partNumber]);

  // Controlled mode: a parent (the mode button's own dropdown) drives the
  // level. React to changes it makes, but skip the reset on first mount —
  // the deck state above was already initialised to the right level.
  const isFirstLevelSync = useRef(true);
  useEffect(() => {
    if (!isControlled) return;
    if (isFirstLevelSync.current) { isFirstLevelSync.current = false; return; }
    setIndex(0);
    setShuffled(false);
    setDeck(flashcards[controlledLevel]);
    if (!previewMode && partNumber) {
      trackEvent("flashcard_level_switched", { part_number: partNumber, level: controlledLevel }, { allowDuplicates: true });
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [controlledLevel]);

  const handleShuffle = () => {
    markReviewed();
    setDeck(shuffleArray(deck));
    setIndex(0);
    setShuffled(true);
  };

  const handleReset = () => {
    setDeck(flashcards[level]);
    setIndex(0);
    setShuffled(false);
  };

  const prev = () => {
    markReviewed();
    setIndex((i) => Math.max(0, i - 1));
  };
  const next = () => {
    markReviewed();
    setIndex((i) => Math.min(deck.length - 1, i + 1));
  };

  const card = deck[index];

  if (!card) {
    return (
      <div className="py-16 text-center">
        <p className="text-zinc-400 text-base">
          {loc(lang, "No flashcards available for this level.", "لا توجد بطاقات تعليمية لهذا المستوى.", "Aucune flashcard disponible pour ce niveau.")}
        </p>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-8">
      {/* Level selector + controls — the selector is hidden when a parent
          (the mode button's own dropdown) controls the level directly. */}
      <div className="flex flex-wrap items-center gap-3 justify-between rounded-xl border border-border bg-surface-raised/30 p-1.5">
        {isControlled ? (
          <span className="pl-2 text-xs font-medium text-text-muted/75">
            {loc(lang, LEVELS.find((l) => l.id === level)?.label ?? "", LEVELS.find((l) => l.id === level)?.labelAr ?? "", LEVELS.find((l) => l.id === level)?.labelFr ?? "")}
          </span>
        ) : (
          <PillDropdown
            options={LEVELS.map((l) => ({
              id: l.id,
              label: loc(lang, l.label, l.labelAr, l.labelFr),
              badge: flashcards.counts[l.id],
            }))}
            activeId={level}
            onChange={(id) => switchLevel(id as FlashcardLevel)}
            ariaLabel={loc(lang, "Flashcard level", "مستوى البطاقات", "Niveau des cartes")}
          />
        )}

        <div className="flex gap-2 pr-0.5">
          {shuffled ? (
            <button
              onClick={handleReset}
              className="flex items-center gap-2 px-3 min-h-[44px] rounded-lg text-xs font-medium text-text-muted/75 hover:text-text-secondary hover:bg-surface-raised transition-all"
            >
              <RotateCcw className="w-4 h-4" />
              {loc(lang, "Reset Order", "إعادة الترتيب", "Réinitialiser l'ordre")}
            </button>
          ) : (
            <button
              onClick={handleShuffle}
              className="flex items-center gap-2 px-3 min-h-[44px] rounded-lg text-xs font-medium text-text-muted/75 hover:text-text-secondary hover:bg-surface-raised transition-all"
            >
              <Shuffle className="w-4 h-4" />
              {loc(lang, "Shuffle", "ترتيب عشوائي", "Mélanger")}
            </button>
          )}
        </div>
      </div>

      {/* Card */}
      <FlipCard
        key={`${level}-${index}-${shuffled}`}
        card={card}
        index={index}
        total={deck.length}
        onEngage={markReviewed}
        isRtl={rtl}
      lang={lang}
      />

      {/* Navigation */}
      <div className="flex items-center justify-between gap-4 pt-4 border-t border-zinc-800">
        <button
          onClick={prev}
          disabled={index === 0}
          className={clsx(
            "flex items-center gap-2 px-5 py-3 rounded-xl border text-sm font-semibold transition-all",
            index === 0
              ? "border-zinc-800 text-zinc-600 opacity-50 cursor-not-allowed bg-zinc-900/30"
              : "border-zinc-700 bg-zinc-900/50 text-zinc-300 hover:border-zinc-600 hover:bg-zinc-900 hover:text-white"
          )}
        >
          {rtl ? <ChevronRight className="w-4 h-4" /> : <ChevronLeft className="w-4 h-4" />}
          {loc(lang, "Previous", "السابق", "Précédent")}
        </button>

        <div className="flex flex-col items-center gap-1">
          <span className="text-sm font-bold text-white tabular-nums">
            {index + 1} / {deck.length}
          </span>
          <div className="h-1 w-16 bg-zinc-800 rounded-full overflow-hidden">
            <div 
              className="h-full bg-gradient-to-r from-amber-500 to-amber-400 transition-all duration-300"
              style={{ width: `${((index + 1) / deck.length) * 100}%` }}
            />
          </div>
        </div>

        <button
          onClick={next}
          disabled={index === deck.length - 1}
          className={clsx(
            "flex items-center gap-2 px-5 py-3 rounded-xl border text-sm font-semibold transition-all",
            index === deck.length - 1
              ? "border-zinc-800 text-zinc-600 opacity-50 cursor-not-allowed bg-zinc-900/30"
              : "border-amber-500/40 bg-amber-500/20 text-amber-400 hover:bg-amber-500/30 hover:border-amber-500/60 shadow-lg shadow-amber-500/10"
          )}
        >
          {loc(lang, "Next", "التالي", "Suivant")}
          {rtl ? <ChevronLeft className="w-4 h-4" /> : <ChevronRight className="w-4 h-4" />}
        </button>
      </div>
    </div>
  );
}
