"use client";

import { useState, useRef, useEffect, useId } from "react";
import { clsx } from "clsx";
import { ChevronDown } from "lucide-react";

export interface PillDropdownOption {
  id: string;
  label: string;
  /** Optional trailing badge (e.g. a card count) shown on both the trigger and the option. */
  badge?: React.ReactNode;
}

/**
 * A compact "pill" trigger that shows the active option and opens a small
 * dropdown of alternatives on click — used to replace inline rows of
 * selector buttons (slide type, infographic style, flashcard level, etc.)
 * that would otherwise take up a full row of horizontal space.
 */
export function PillDropdown({
  options,
  activeId,
  onChange,
  ariaLabel,
  triggerClassName,
}: {
  options: PillDropdownOption[];
  activeId: string;
  onChange: (id: string) => void;
  ariaLabel?: string;
  triggerClassName?: string;
}) {
  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);
  const listId = useId();
  const active = options.find((o) => o.id === activeId) ?? options[0];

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

  function select(id: string) {
    setOpen(false);
    if (id !== activeId) onChange(id);
  }

  if (!active) return null;

  return (
    <div ref={rootRef} className="relative inline-block">
      <button
        type="button"
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-controls={listId}
        aria-label={ariaLabel}
        onClick={() => setOpen((v) => !v)}
        className={clsx(
          "flex items-center gap-1.5 pl-3 pr-2.5 rounded-lg text-xs font-medium",
          "transition-all duration-150 active:scale-95 min-h-[44px]",
          "bg-gold/12 text-gold ring-1 ring-gold/20",
          triggerClassName,
        )}
      >
        {active.label}
        {active.badge !== undefined && (
          <span className="text-[10px] font-bold px-1.5 py-0.5 rounded-full bg-gold/20 text-gold">
            {active.badge}
          </span>
        )}
        <ChevronDown className={clsx("w-3.5 h-3.5 transition-transform", open && "rotate-180")} aria-hidden />
      </button>
      {open && (
        <ul
          id={listId}
          role="listbox"
          className="absolute z-[100] top-full mt-1 start-0 min-w-[10rem] rounded-lg border border-gold/40 bg-surface-high py-1 shadow-2xl shadow-black/70"
        >
          {options.map((opt) => {
            const isActive = opt.id === activeId;
            return (
              <li key={opt.id} role="presentation">
                <button
                  type="button"
                  role="option"
                  aria-selected={isActive}
                  onClick={() => select(opt.id)}
                  className={clsx(
                    "flex w-full items-center justify-between gap-2 px-3 py-2 text-start text-xs font-medium transition-colors whitespace-nowrap",
                    isActive
                      ? "bg-gold/15 text-gold"
                      : "text-text-secondary hover:bg-gold/10 hover:text-gold-light",
                  )}
                >
                  <span className="truncate">{opt.label}</span>
                  {opt.badge !== undefined && (
                    <span className={clsx(
                      "text-[10px] font-bold px-1.5 py-0.5 rounded-full flex-shrink-0",
                      isActive ? "bg-gold/20 text-gold" : "bg-surface text-text-muted"
                    )}>
                      {opt.badge}
                    </span>
                  )}
                </button>
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}
