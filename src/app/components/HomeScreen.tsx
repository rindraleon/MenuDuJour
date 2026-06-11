import { Sun, UtensilsCrossed, Moon, RefreshCw, ChevronRight } from "lucide-react";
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

interface HomeScreenProps {
  menu: DayMenu;
  onChangeMeal: (meal: "breakfast" | "lunch" | "dinner") => void;
  onGenerate: () => void;
  onViewDetail: () => void;
  isGenerating: boolean;
}

const MEAL_IMAGES = {
  breakfast: "https://images.unsplash.com/photo-1533089860892-a7c6f0a88666?w=400&h=200&fit=crop&auto=format",
  lunch: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=200&fit=crop&auto=format",
  dinner: "https://images.unsplash.com/photo-1559847844-5315695dadae?w=400&h=200&fit=crop&auto=format",
};

const today = new Date().toLocaleDateString("fr-FR", {
  weekday: "long",
  day: "numeric",
  month: "long",
});

function capitalize(s: string) {
  return s.charAt(0).toUpperCase() + s.slice(1);
}

function MealCard({
  type,
  label,
  icon: Icon,
  iconColor,
  meal,
  imgSrc,
  onChangeMeal,
  onViewDetail,
  delay,
}: {
  type: "breakfast" | "lunch" | "dinner";
  label: string;
  icon: React.ElementType;
  iconColor: string;
  meal: Meal;
  imgSrc: string;
  onChangeMeal: () => void;
  onViewDetail: () => void;
  delay: number;
}) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 18 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay, duration: 0.38, ease: [0.22, 1, 0.36, 1] }}
      className="bg-card rounded-2xl overflow-hidden shadow-sm border border-border"
    >
      <div className="relative h-28 bg-muted overflow-hidden">
        <img
          src={imgSrc}
          alt={meal.name}
          className="w-full h-full object-cover"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent" />
        <div
          className="absolute top-3 left-3 flex items-center gap-1.5 px-2.5 py-1 rounded-full"
          style={{ backgroundColor: "rgba(255,255,255,0.9)" }}
        >
          <Icon size={13} style={{ color: iconColor }} strokeWidth={2.2} />
          <span className="text-xs font-semibold" style={{ color: iconColor }}>
            {label}
          </span>
        </div>
      </div>
      <div className="px-4 py-3 flex items-center justify-between">
        <div className="flex-1 min-w-0">
          <p className="text-card-foreground truncate" style={{ fontWeight: 600, fontSize: "0.95rem" }}>
            {meal.name}
          </p>
          <p className="text-muted-foreground text-xs mt-0.5 truncate">{meal.description}</p>
        </div>
        <div className="flex items-center gap-1 ml-3 shrink-0">
          <button
            onClick={onViewDetail}
            className="p-1.5 rounded-full hover:bg-muted transition-colors"
            title="Voir détails"
          >
            <ChevronRight size={16} className="text-muted-foreground" />
          </button>
          <button
            onClick={onChangeMeal}
            className="flex items-center gap-1 px-3 py-1.5 rounded-full text-xs font-medium transition-colors"
            style={{ backgroundColor: "var(--secondary)", color: "var(--primary)" }}
          >
            Changer
          </button>
        </div>
      </div>
    </motion.div>
  );
}

export function HomeScreen({ menu, onChangeMeal, onGenerate, onViewDetail, isGenerating }: HomeScreenProps) {
  return (
    <div className="flex flex-col h-full">
      {/* Header */}
      <div className="px-5 pt-12 pb-4">
        <p className="text-muted-foreground text-sm">{capitalize(today)}</p>
        <h1 className="text-card-foreground" style={{ fontSize: "1.6rem", fontWeight: 700, lineHeight: 1.2 }}>
          Menu du jour
        </h1>
      </div>

      {/* Cards */}
      <div className="flex-1 overflow-y-auto px-5 pb-4 space-y-3">
        <MealCard
          type="breakfast"
          label="Petit‑déjeuner"
          icon={Sun}
          iconColor="#E6A817"
          meal={menu.breakfast}
          imgSrc={MEAL_IMAGES.breakfast}
          onChangeMeal={() => onChangeMeal("breakfast")}
          onViewDetail={onViewDetail}
          delay={0.05}
        />
        <MealCard
          type="lunch"
          label="Déjeuner"
          icon={UtensilsCrossed}
          iconColor="#3A8A5C"
          meal={menu.lunch}
          imgSrc={MEAL_IMAGES.lunch}
          onChangeMeal={() => onChangeMeal("lunch")}
          onViewDetail={onViewDetail}
          delay={0.12}
        />
        <MealCard
          type="dinner"
          label="Dîner"
          icon={Moon}
          iconColor="#6B67D4"
          meal={menu.dinner}
          imgSrc={MEAL_IMAGES.dinner}
          onChangeMeal={() => onChangeMeal("dinner")}
          onViewDetail={onViewDetail}
          delay={0.19}
        />
      </div>

      {/* Generate button */}
      <div className="px-5 pb-24 pt-2">
        <button
          onClick={onGenerate}
          disabled={isGenerating}
          className="w-full flex items-center justify-center gap-2.5 py-4 rounded-2xl text-primary-foreground transition-all active:scale-[0.98] disabled:opacity-70"
          style={{ backgroundColor: "var(--primary)", fontWeight: 600, fontSize: "1rem" }}
        >
          <RefreshCw
            size={18}
            className={isGenerating ? "animate-spin" : ""}
          />
          {isGenerating ? "Génération…" : "Générer un nouveau menu"}
        </button>
      </div>
    </div>
  );
}
