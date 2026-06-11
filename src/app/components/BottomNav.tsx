import { Home, Calendar, Settings } from "lucide-react";

type Screen = "home" | "calendar" | "settings" | "detail";

interface BottomNavProps {
  active: Screen;
  onNavigate: (screen: Screen) => void;
}

export function BottomNav({ active, onNavigate }: BottomNavProps) {
  const items = [
    { id: "home" as Screen, label: "Accueil", icon: Home },
    { id: "calendar" as Screen, label: "Calendrier", icon: Calendar },
    { id: "settings" as Screen, label: "Paramètres", icon: Settings },
  ];

  return (
    <nav className="fixed bottom-0 left-1/2 -translate-x-1/2 w-full max-w-[390px] bg-card border-t border-border flex items-center justify-around px-4 pb-safe z-50"
      style={{ paddingBottom: "max(16px, env(safe-area-inset-bottom))" }}>
      {items.map(({ id, label, icon: Icon }) => {
        const isActive = active === id;
        return (
          <button
            key={id}
            onClick={() => onNavigate(id)}
            className="flex flex-col items-center gap-1 py-3 px-5 transition-all"
          >
            <Icon
              size={22}
              className={isActive ? "text-primary" : "text-muted-foreground"}
              strokeWidth={isActive ? 2.2 : 1.8}
            />
            <span
              className="text-xs transition-colors"
              style={{
                color: isActive ? "var(--primary)" : "var(--muted-foreground)",
                fontWeight: isActive ? 600 : 400,
              }}
            >
              {label}
            </span>
          </button>
        );
      })}
    </nav>
  );
}
