import { ArrowLeft, Sun, UtensilsCrossed, Moon, RefreshCw, Bookmark, Check } from "lucide-react";
import { useState } from "react";
import { motion } from "motion/react";

interface Meal {
  name: string;
  description: string;
}

interface DayMenu {
  breakfast: Meal;
  lunch: Meal;
  dinner: Meal;
}

interface DetailScreenProps {
  menu: DayMenu;
  date?: string;
  onBack: () => void;
  onChangeMeal: (meal: "breakfast" | "lunch" | "dinner") => void;
}

const MEAL_IMAGES = {
  breakfast: "https://images.unsplash.com/photo-1533089860892-a7c6f0a88666?w=600&h=300&fit=crop&auto=format",
  lunch: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600&h=300&fit=crop&auto=format",
  dinner: "https://images.unsplash.com/photo-1559847844-5315695dadae?w=600&h=300&fit=crop&auto=format",
};

function MealSection({
  type,
  label,
  icon: Icon,
  iconBg,
  iconColor,
  meal,
  imgSrc,
  onChange,
  delay,
}: {
  type: string;
  label: string;
  icon: React.ElementType;
  iconBg: string;
  iconColor: string;
  meal: Meal;
  imgSrc: string;
  onChange: () => void;
  delay: number;
}) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 14 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay, duration: 0.35, ease: [0.22, 1, 0.36, 1] }}
      className="bg-card rounded-2xl border border-border overflow-hidden shadow-sm"
    >
      <div className="relative h-36 bg-muted overflow-hidden">
        <img src={imgSrc} alt={meal.name} className="w-full h-full object-cover" />
        <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent" />
        <div
          className="absolute bottom-3 left-3 flex items-center gap-1.5 px-2.5 py-1 rounded-full"
          style={{ backgroundColor: iconBg }}
        >
          <Icon size={12} style={{ color: iconColor }} strokeWidth={2.2} />
          <span className="text-xs font-semibold" style={{ color: iconColor }}>
            {label}
          </span>
        </div>
      </div>
      <div className="px-4 py-3">
        <p style={{ fontWeight: 700, color: "var(--foreground)", fontSize: "1.05rem" }}>
          {meal.name}
        </p>
        {meal.description && (
          <p className="text-sm text-muted-foreground mt-1">{meal.description}</p>
        )}
        <button
          onClick={onChange}
          className="mt-3 flex items-center gap-1.5 text-sm px-3 py-1.5 rounded-full transition-colors"
          style={{ backgroundColor: "var(--secondary)", color: "var(--primary)", fontWeight: 500 }}
        >
          <RefreshCw size={13} />
          Changer ce repas
        </button>
      </div>
    </motion.div>
  );
}

export function DetailScreen({ menu, date, onBack, onChangeMeal }: DetailScreenProps) {
  const [saved, setSaved] = useState(false);

  const handleSave = () => {
    setSaved(true);
    setTimeout(() => setSaved(false), 2500);
  };

  const displayDate = date || new Date().toLocaleDateString("fr-FR", {
    weekday: "long", day: "numeric", month: "long",
  });

  function cap(s: string) { return s.charAt(0).toUpperCase() + s.slice(1); }

  return (
    <div className="flex flex-col h-full">
      {/* Header */}
      <div className="px-4 pt-12 pb-4 flex items-center gap-3">
        <button
          onClick={onBack}
          className="w-9 h-9 rounded-full flex items-center justify-center hover:bg-muted transition-colors"
          style={{ backgroundColor: "var(--card)" }}
        >
          <ArrowLeft size={18} className="text-foreground" />
        </button>
        <div>
          <h1 style={{ fontSize: "1.3rem", fontWeight: 700, color: "var(--foreground)", lineHeight: 1.2 }}>
            Menu du jour
          </h1>
          <p className="text-muted-foreground text-xs">{cap(displayDate)}</p>
        </div>
      </div>

      {/* Sections */}
      <div className="flex-1 overflow-y-auto px-5 pb-4 space-y-3">
        <MealSection
          type="breakfast"
          label="Petit‑déjeuner"
          icon={Sun}
          iconBg="rgba(255,255,255,0.92)"
          iconColor="#E6A817"
          meal={menu.breakfast}
          imgSrc={MEAL_IMAGES.breakfast}
          onChange={() => onChangeMeal("breakfast")}
          delay={0.05}
        />
        <MealSection
          type="lunch"
          label="Déjeuner"
          icon={UtensilsCrossed}
          iconBg="rgba(255,255,255,0.92)"
          iconColor="#3A8A5C"
          meal={menu.lunch}
          imgSrc={MEAL_IMAGES.lunch}
          onChange={() => onChangeMeal("lunch")}
          delay={0.11}
        />
        <MealSection
          type="dinner"
          label="Dîner"
          icon={Moon}
          iconBg="rgba(255,255,255,0.92)"
          iconColor="#6B67D4"
          meal={menu.dinner}
          imgSrc={MEAL_IMAGES.dinner}
          onChange={() => onChangeMeal("dinner")}
          delay={0.17}
        />
      </div>

      {/* Save button */}
      <div className="px-5 pb-24 pt-2">
        <motion.button
          onClick={handleSave}
          whileTap={{ scale: 0.97 }}
          className="w-full py-4 rounded-2xl flex items-center justify-center gap-2 transition-colors"
          style={{
            backgroundColor: saved ? "#2C6E49" : "var(--primary)",
            color: "white",
            fontWeight: 600,
            fontSize: "1rem",
          }}
        >
          {saved ? (
            <>
              <Check size={18} strokeWidth={2.5} />
              Menu sauvegardé !
            </>
          ) : (
            <>
              <Bookmark size={17} />
              Sauvegarder ce menu
            </>
          )}
        </motion.button>
      </div>
    </div>
  );
}
