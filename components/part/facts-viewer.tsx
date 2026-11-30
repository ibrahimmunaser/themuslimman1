"use client";
import type { CourseLang } from "@/lib/course-lang";
import { isRtlLang } from "@/lib/course-lang";
import { loc, locf } from "@/lib/loc";

import { useEffect } from "react";
import { trackAssetOpened } from "@/app/actions/progress";
import { trackEvent } from "@/lib/analytics";

interface FactsViewerProps {
  content: string;
  partNumber?: number;
  previewMode?: boolean;
  isRtl?: boolean;
  lang?: CourseLang;
}

// Apply semantic inline formatting to a single line of text
function formatFactLine(text: string): string {
  // Escape HTML first
  let processed = text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');

  // Apply semantic highlighting — same palette as the Briefing/Study Guide
  // viewer (lib/text-formatter.ts): gold for the Prophet ﷺ, bold-but-inherited
  // color for proper nouns/terms, muted italic for quotes. No rainbow hues —
  // those don't survive theme switching (they were hardcoded for one dark theme).
  processed = processed
    // 1. The Prophet Muhammad - gold, semibold
    .replace(/\b(Muhammad|Prophet\s+Muhammad)\s*(ﷺ)?/gi, '<span class="text-gold font-semibold">$1 ﷺ</span>')
    
    // 2. Places - semibold, inherits body color
    .replace(/\b(Makkah|Mecca|Madinah|Medina|Yemen|Syria|Iraq|Hijaz|Arabia|Abyssinia|Ethiopia|Byzantine|Persia|Persian|Constantinople|Jerusalem|Ta&#039;if|Taif|Khaybar|Badr|Uhud|Hunayn|Tabuk|Najran|Bahrain|Oman|Egypt|Rome)\b/gi, '<span class="text-text font-medium">$1</span>')
    
    // 3. Other people's names with honorifics - semibold, inherits body color
    .replace(/\b([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?)\s*(ﷺ|رضي الله عنه|رضي الله عنها|عليه السلام)/g, '<span class="text-text font-medium">$1 $2</span>')
    
    // 4. Key Islamic terms - semibold, inherits body color
    .replace(/\b(Allah|Quran|Qur&#039;an|Islam|Islamic|Muslim|Muslims|Hadith|Sunnah|Sahaba|Hijrah|Revelation)\b/gi, '<span class="text-text font-medium">$1</span>')
    
    // 5. Dates and years - muted, tabular
    .replace(/(\d{1,4}\s?(?:CE|AH|AD|BC|BCE))/gi, '<span class="text-text-muted font-medium">$1</span>')
    
    // 6. Quoted text - muted italic
    .replace(/&quot;([^&]+?)&quot;/g, '<span class="text-text-muted italic">&quot;$1&quot;</span>');

  return processed;
}

export function FactsViewer({ content, partNumber, previewMode, isRtl, lang: langProp }: FactsViewerProps) {
  const lang: CourseLang = langProp ?? (isRtl ? "ar" : "en");
  const facts = content
    .split("\n")
    .map((l) => l.trim())
    .filter((l) => l.length > 0);

  useEffect(() => {
    if (!partNumber || previewMode) return;
    trackAssetOpened(partNumber, "statement-of-facts").catch(() => {});
    trackEvent("content_read", { part_number: partNumber, asset_id: "statement-of-facts" }, { allowDuplicates: true });
  // Run once on mount
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div>
      {/* Header */}
      <div className="mb-5">
        <p className="text-[10px] font-bold uppercase tracking-widest text-gold/60">{loc(lang, "Statement of Facts", "معلومات الدرس", "Énoncé des faits")}</p>
        <p className="text-[11px] text-text-muted/50 mt-0.5">{locf(lang, "{n} key points from this lesson", "{n} نقطة رئيسية في هذا الدرس", "{n} points clés de cette leçon", { n: facts.length })}</p>
      </div>

      <ol className="space-y-2.5">
        {facts.map((fact, i) => {
          const split = fact.indexOf(": ");
          const hasLabel = split > 0 && split <= 48;
          const label = hasLabel ? fact.slice(0, split) : "";
          const rest = hasLabel ? fact.slice(split + 2) : fact;
          return (
          <li key={i} className="flex gap-3 sm:gap-4">
            <span className="flex-shrink-0 w-6 text-end text-[11px] font-semibold text-gold/40 tabular-nums pt-[3px] select-none">
              {i + 1}
            </span>
            <span className="text-[0.9375rem] sm:text-base text-text-secondary leading-[1.7] flex-1 min-w-0">
              {hasLabel ? <strong className="font-semibold text-text">{label}: </strong> : null}
              <span dangerouslySetInnerHTML={{ __html: formatFactLine(rest) }} />
            </span>
          </li>
          );
        })}
      </ol>
    </div>
  );
}
