import { ChevronLeft, ChevronRight, Sun, UtensilsCrossed, Moon, Eye } from "lucide-react";
import { useState } from "react";
import { motion } from "motion/react";

const DAYS_FR = ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"];
const MONTHS_FR = [
  "Janvier", "Février", "Mars", "Avril", "Mai", "Juin",
  "Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre",
];

interface DayMenu {
  breakfast: { name: string; description: string };
  lunch: { name: string; description: string };
  dinner: { name: string; description: string };
}

interface CalendarScreenProps {
  menus: Record<string, DayMenu>;
  currentMenu: DayMenu;
  onViewDetail: () => void;
}

function getDaysInMonth(year: number, month: number) {
  return new Date(year, month + 1, 0).getDate();
}

function getFirstDayOfWeek(year: number, month: number) {
  const day = new Date(year, month, 1).getDay();
  return day === 0 ? 6 : day - 1;
}

export function CalendarScreen({ menus, currentMenu, onViewDetail }: CalendarScreenProps) {
  const today = new Date();
  const [viewYear, setViewYear] = useState(today.getFullYear());
  const [viewMonth, setViewMonth] = useState(today.getMonth());
  const [selectedDay, setSelectedDay] = useState(today.getDate());

  const daysInMonth = getDaysInMonth(viewYear, viewMonth);
  const firstDayOfWeek = getFirstDayOfWeek(viewYear, viewMonth);
  const selectedKey = `${viewYear}-${String(viewMonth + 1).padStart(2, "0")}-${String(selectedDay).padStart(2, "0")}`;
  const selectedMenu = menus[selectedKey] || currentMenu;

  const prevMonth = () => {
    if (viewMonth === 0) { setViewMonth(11); setViewYear(y => y - 1); }
    else setViewMonth(m => m - 1);
    setSelectedDay(1);
  };
  const nextMonth = () => {
    if (viewMonth === 11) { setViewMonth(0); setViewYear(y => y + 1); }
    else setViewMonth(m => m + 1);
    setSelectedDay(1);
  };

  const isToday = (d: number) =>
    d === today.getDate() && viewMonth === today.getMonth() && viewYear === today.getFullYear();

  const hasMenu = (d: number) => {
    const k = `${viewYear}-${String(viewMonth + 1).padStart(2, "0")}-${String(d).padStart(2, "0")}`;
    return !!menus[k];
  };

  const cells: (number | null)[] = [
    ...Array(firstDayOfWeek).fill(null),
    ...Array.from({ length: daysInMonth }, (_, i) => i + 1),
  ];

  const selectedDate = new Date(viewYear, viewMonth, selectedDay).toLocaleDateString("fr-FR", {
    weekday: "long", day: "numeric", month: "long",
  });

  function cap(s: string) { return s.charAt(0).toUpperCase() + s.slice(1); }

  return (
    <div className="flex flex-col h-full">
      {/* Header */}
      <div className="px-5 pt-12 pb-4">
        <h1 style={{ fontSize: "1.6rem", fontWeight: 700, lineHeight: 1.2, color: "var(--foreground)" }}>
          Choisir un jour
        </h1>
      </div>

      {/* Calendar */}
      <div className="mx-5 bg-card rounded-2xl shadow-sm border border-border p-4">
        {/* Month navigation */}
        <div className="flex items-center justify-between mb-4">
          <button onClick={prevMonth} className="p-1.5 rounded-full hover:bg-muted transition-colors">
            <ChevronLeft size={18} className="text-muted-foreground" />
          </button>
          <span style={{ fontWeight: 600, color: "var(--foreground)", fontSize: "0.95rem" }}>
            {MONTHS_FR[viewMonth]} {viewYear}
          </span>
          <button onClick={nextMonth} className="p-1.5 rounded-full hover:bg-muted transition-colors">
            <ChevronRight size={18} className="text-muted-foreground" />
          </button>
        </div>

        {/* Day headers */}
        <div className="grid grid-cols-7 mb-2">
          {DAYS_FR.map(d => (
            <div key={d} className="text-center text-xs font-medium text-muted-foreground py-1">
              {d}
            </div>
          ))}
        </div>

        {/* Day cells */}
        <div className="grid grid-cols-7 gap-y-1">
          {cells.map((day, i) => {
            if (!day) return <div key={`e-${i}`} />;
            const today_ = isToday(day);
            const selected = day === selectedDay;
            const hasM = hasMenu(day);

            return (
              <button
                key={day}
                onClick={() => setSelectedDay(day)}
                className="relative flex flex-col items-center justify-center aspect-square rounded-xl transition-all"
                style={{
                  backgroundColor: selected
                    ? "var(--primary)"
                    : today_
                    ? "var(--secondary)"
                    : "transparent",
                  color: selected
                    ? "var(--primary-foreground)"
                    : today_
                    ? "var(--primary)"
                    : "var(--foreground)",
                  fontWeight: selected || today_ ? 600 : 400,
                  fontSize: "0.85rem",
                }}
              >
                {day}
                {hasM && !selected && (
                  <span
                    className="absolute bottom-1 w-1 h-1 rounded-full"
                    style={{ backgroundColor: selected ? "white" : "var(--primary)" }}
                  />
                )}
              </button>
            );
          })}
        </div>
      </div>

      {/* Selected day summary */}
      <motion.div
        key={selectedKey}
        initial={{ opacity: 0, y: 8 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.28 }}
        className="mx-5 mt-4 bg-card rounded-2xl shadow-sm border border-border p-4"
      >
        <p className="text-muted-foreground text-xs mb-3">{cap(selectedDate)}</p>
        <div className="space-y-2.5">
          {[
            { icon: Sun, color: "#E6A817", label: "Petit‑déjeuner", meal: selectedMenu.breakfast },
            { icon: UtensilsCrossed, color: "#3A8A5C", label: "Déjeuner", meal: selectedMenu.lunch },
            { icon: Moon, color: "#6B67D4", label: "Dîner", meal: selectedMenu.dinner },
          ].map(({ icon: Icon, color, label, meal }) => (
            <div key={label} className="flex items-center gap-3">
              <div
                className="w-7 h-7 rounded-full flex items-center justify-center shrink-0"
                style={{ backgroundColor: `${color}18` }}
              >
                <Icon size={13} style={{ color }} strokeWidth={2.2} />
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-xs text-muted-foreground">{label}</p>
                <p className="text-sm truncate" style={{ fontWeight: 500, color: "var(--foreground)" }}>
                  {meal.name}
                </p>
              </div>
            </div>
          ))}
        </div>
      </motion.div>

      {/* View full menu button */}
      <div className="px-5 mt-4 pb-24">
        <button
          onClick={onViewDetail}
          className="w-full flex items-center justify-center gap-2 py-3.5 rounded-2xl border transition-colors"
          style={{
            borderColor: "var(--primary)",
            color: "var(--primary)",
            backgroundColor: "var(--secondary)",
            fontWeight: 600,
            fontSize: "0.95rem",
          }}
        >
          <Eye size={17} />
          Voir le menu complet
        </button>
      </div>
    </div>
  );
}
