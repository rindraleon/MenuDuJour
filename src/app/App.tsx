import { useState, useEffect } from "react";
import { BottomNav } from "./components/BottomNav";
import { HomeScreen } from "./components/HomeScreen";
import { CalendarScreen } from "./components/CalendarScreen";
import { SettingsScreen } from "./components/SettingsScreen";
import { DetailScreen } from "./components/DetailScreen";
import { motion, AnimatePresence } from "motion/react";

type Screen = "home" | "calendar" | "settings" | "detail";

interface Meal {
  name: string;
  description: string;
}

interface DayMenu {
  breakfast: Meal;
  lunch: Meal;
  dinner: Meal;
}

const MENUS_POOL: DayMenu[] = [
  {
    breakfast: { name: "Tartines au beurre & confiture", description: "Pain de campagne, confiture de fraise maison" },
    lunch: { name: "Salade niçoise", description: "Thon, olives, tomates, œuf dur, vinaigrette" },
    dinner: { name: "Poulet rôti aux herbes", description: "Thym, romarin, pommes de terre grenaille" },
  },
  {
    breakfast: { name: "Bol de granola & fruits", description: "Granola maison, lait d'amande, banane, myrtilles" },
    lunch: { name: "Pâtes carbonara", description: "Spaghetti, lardons fumés, œuf, parmesan" },
    dinner: { name: "Saumon grillé & légumes", description: "Saumon atlantique, courgettes sautées, riz basmati" },
  },
  {
    breakfast: { name: "Crêpes maison", description: "Crêpes fines, sirop d'érable, beurre de noisette" },
    lunch: { name: "Buddha bowl végétarien", description: "Quinoa, avocat, pois chiches, houmous, roquette" },
    dinner: { name: "Bœuf bourguignon", description: "Mijotage lent, champignons, carottes, pommes de terre" },
  },
  {
    breakfast: { name: "Smoothie vert & toast avocat", description: "Épinards, banane, kiwi — avocat, citron, graines" },
    lunch: { name: "Wrap poulet & crudités", description: "Poulet grillé, laitue, tomates, sauce yaourt" },
    dinner: { name: "Tarte aux légumes & fromage", description: "Courgette, feta, basilic, pâte brisée maison" },
  },
  {
    breakfast: { name: "Porridge aux pommes", description: "Flocons d'avoine, pomme, cannelle, miel de fleurs" },
    lunch: { name: "Soupe de lentilles corail", description: "Lentilles, cumin, coriandre, pain pita" },
    dinner: { name: "Risotto aux champignons", description: "Riz arborio, cèpes, parmesan, vin blanc" },
  },
];

function randomMenu(): DayMenu {
  return MENUS_POOL[Math.floor(Math.random() * MENUS_POOL.length)];
}

const todayKey = () => {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
};

const INITIAL_MENUS: Record<string, DayMenu> = {
  [todayKey()]: MENUS_POOL[0],
  [`${new Date().getFullYear()}-${String(new Date().getMonth() + 1).padStart(2, "0")}-${String(new Date().getDate() - 1).padStart(2, "0")}`]: MENUS_POOL[1],
  [`${new Date().getFullYear()}-${String(new Date().getMonth() + 1).padStart(2, "0")}-${String(new Date().getDate() - 2).padStart(2, "0")}`]: MENUS_POOL[2],
};

export default function App() {
  const [screen, setScreen] = useState<Screen>("home");
  const [prevScreen, setPrevScreen] = useState<Screen>("home");
  const [theme, setTheme] = useState<"light" | "dark">("light");
  const [menus, setMenus] = useState<Record<string, DayMenu>>(INITIAL_MENUS);
  const [isGenerating, setIsGenerating] = useState(false);
  const currentMenu = menus[todayKey()] || MENUS_POOL[0];

  useEffect(() => {
    document.documentElement.classList.toggle("dark", theme === "dark");
  }, [theme]);

  const handleNavigate = (s: Screen) => {
    setPrevScreen(screen);
    setScreen(s);
  };

  const handleGenerate = () => {
    setIsGenerating(true);
    setTimeout(() => {
      setMenus(prev => ({ ...prev, [todayKey()]: randomMenu() }));
      setIsGenerating(false);
    }, 1200);
  };

  const handleChangeMeal = (meal: "breakfast" | "lunch" | "dinner") => {
    const pool = MENUS_POOL.map(m => m[meal]);
    const pick = pool[Math.floor(Math.random() * pool.length)];
    setMenus(prev => ({
      ...prev,
      [todayKey()]: { ...currentMenu, [meal]: pick },
    }));
  };

  const navScreens: Screen[] = ["home", "calendar", "settings"];
  const showNav = navScreens.includes(screen);

  return (
    <div
      className="flex items-center justify-center w-full h-full"
      style={{ backgroundColor: "var(--muted)" }}
    >
      {/* Phone frame */}
      <div
        className="relative overflow-hidden"
        style={{
          width: 390,
          height: 844,
          maxHeight: "100vh",
          backgroundColor: "var(--background)",
          borderRadius: 44,
          boxShadow: "0 32px 80px rgba(0,0,0,0.22), 0 0 0 1px rgba(0,0,0,0.06)",
        }}
      >
        {/* Status bar */}
        <div
          className="absolute top-0 left-0 right-0 z-50 flex items-center justify-between px-8 pt-3"
          style={{ height: 44 }}
        >
          <span
            className="text-xs font-semibold"
            style={{ color: "var(--muted-foreground)", fontSize: "0.75rem" }}
          >
            9:41
          </span>
          <div
            className="absolute left-1/2 -translate-x-1/2 top-2 w-28 h-7 rounded-full"
            style={{ backgroundColor: "var(--foreground)" }}
          />
          <div className="flex items-center gap-1.5">
            {/* signal */}
            <svg width="16" height="12" viewBox="0 0 16 12" fill="none">
              <rect x="0" y="6" width="3" height="6" rx="0.5" fill="currentColor" fillOpacity="0.4" />
              <rect x="4.5" y="4" width="3" height="8" rx="0.5" fill="currentColor" fillOpacity="0.6" />
              <rect x="9" y="2" width="3" height="10" rx="0.5" fill="currentColor" fillOpacity="0.8" />
              <rect x="13.5" y="0" width="2.5" height="12" rx="0.5" fill="currentColor" />
            </svg>
            {/* battery */}
            <svg width="24" height="12" viewBox="0 0 24 12" fill="none">
              <rect x="0.5" y="0.5" width="20" height="11" rx="2.5" stroke="currentColor" strokeOpacity="0.35" />
              <rect x="1.5" y="1.5" width="16" height="9" rx="1.5" fill="currentColor" />
              <path d="M21.5 4v4a2 2 0 0 0 0-4z" fill="currentColor" fillOpacity="0.4" />
            </svg>
          </div>
        </div>

        {/* Screen content */}
        <div className="absolute inset-0 overflow-hidden" style={{ paddingTop: 44 }}>
          <AnimatePresence mode="wait">
            <motion.div
              key={screen}
              initial={{ opacity: 0, x: screen === "detail" ? 30 : prevScreen === "detail" ? -30 : 0, scale: 0.98 }}
              animate={{ opacity: 1, x: 0, scale: 1 }}
              exit={{ opacity: 0, x: screen === "detail" ? -20 : prevScreen === "detail" ? 20 : 0, scale: 0.98 }}
              transition={{ duration: 0.3, ease: [0.22, 1, 0.36, 1] }}
              className="absolute inset-0 overflow-hidden"
              style={{ backgroundColor: "var(--background)" }}
            >
              {screen === "home" && (
                <HomeScreen
                  menu={currentMenu}
                  onChangeMeal={handleChangeMeal}
                  onGenerate={handleGenerate}
                  onViewDetail={() => handleNavigate("detail")}
                  isGenerating={isGenerating}
                />
              )}
              {screen === "calendar" && (
                <CalendarScreen
                  menus={menus}
                  currentMenu={currentMenu}
                  onViewDetail={() => handleNavigate("detail")}
                />
              )}
              {screen === "settings" && (
                <SettingsScreen
                  theme={theme}
                  onThemeChange={setTheme}
                />
              )}
              {screen === "detail" && (
                <DetailScreen
                  menu={currentMenu}
                  onBack={() => handleNavigate(prevScreen === "detail" ? "home" : prevScreen)}
                  onChangeMeal={handleChangeMeal}
                />
              )}
            </motion.div>
          </AnimatePresence>
        </div>

        {/* Bottom nav */}
        {showNav && (
          <div className="absolute bottom-0 left-0 right-0">
            <BottomNav
              active={screen}
              onNavigate={handleNavigate}
            />
          </div>
        )}

        {/* Home indicator */}
        <div
          className="absolute bottom-2 left-1/2 -translate-x-1/2 w-32 h-1 rounded-full"
          style={{ backgroundColor: "var(--foreground)", opacity: 0.2 }}
        />
      </div>
    </div>
  );
}
