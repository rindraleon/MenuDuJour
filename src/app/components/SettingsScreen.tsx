import { Bell, Palette, Globe, Check } from "lucide-react";
import { useState } from "react";
import { motion } from "motion/react";

interface SettingsScreenProps {
  theme: "light" | "dark";
  onThemeChange: (t: "light" | "dark") => void;
}

function SectionTitle({ icon: Icon, label }: { icon: React.ElementType; label: string }) {
  return (
    <div className="flex items-center gap-2 mb-3">
      <div
        className="w-7 h-7 rounded-lg flex items-center justify-center"
        style={{ backgroundColor: "var(--secondary)" }}
      >
        <Icon size={14} style={{ color: "var(--primary)" }} strokeWidth={2.2} />
      </div>
      <span style={{ fontWeight: 600, color: "var(--foreground)", fontSize: "0.9rem" }}>
        {label}
      </span>
    </div>
  );
}

export function SettingsScreen({ theme, onThemeChange }: SettingsScreenProps) {
  const [notifEnabled, setNotifEnabled] = useState(true);
  const [notifHour, setNotifHour] = useState("17");
  const [notifMin, setNotifMin] = useState("30");
  const [lang, setLang] = useState<"fr" | "en" | "mg">("fr");
  const [saved, setSaved] = useState(false);

  const LANGS = [
    { id: "fr" as const, label: "Français", flag: "🇫🇷" },
    { id: "en" as const, label: "English", flag: "🇬🇧" },
    { id: "mg" as const, label: "Malgache", flag: "🇲🇬" },
  ];

  const handleSave = () => {
    setSaved(true);
    setTimeout(() => setSaved(false), 2000);
  };

  return (
    <div className="flex flex-col h-full overflow-y-auto pb-24">
      {/* Header */}
      <div className="px-5 pt-12 pb-6">
        <h1 style={{ fontSize: "1.6rem", fontWeight: 700, lineHeight: 1.2, color: "var(--foreground)" }}>
          Paramètres
        </h1>
      </div>

      <div className="px-5 space-y-5">
        {/* Notifications */}
        <div className="bg-card rounded-2xl border border-border shadow-sm p-4">
          <SectionTitle icon={Bell} label="Notifications" />
          <div className="space-y-4">
            {/* Toggle */}
            <div className="flex items-center justify-between">
              <div>
                <p style={{ fontWeight: 500, color: "var(--foreground)", fontSize: "0.9rem" }}>
                  Notifications journalières
                </p>
                <p className="text-xs text-muted-foreground mt-0.5">Rappel quotidien du menu</p>
              </div>
              <button
                onClick={() => setNotifEnabled(e => !e)}
                className="relative w-12 h-6 rounded-full transition-colors shrink-0"
                style={{
                  backgroundColor: notifEnabled ? "var(--primary)" : "var(--switch-background)",
                }}
              >
                <span
                  className="absolute top-0.5 w-5 h-5 bg-white rounded-full shadow transition-all"
                  style={{ left: notifEnabled ? "calc(100% - 22px)" : "2px" }}
                />
              </button>
            </div>

            {/* Time picker */}
            <div
              className="rounded-xl p-3 flex items-center justify-between"
              style={{ backgroundColor: "var(--muted)", opacity: notifEnabled ? 1 : 0.4 }}
            >
              <div>
                <p style={{ fontWeight: 500, color: "var(--foreground)", fontSize: "0.85rem" }}>
                  Heure de notification
                </p>
              </div>
              <div className="flex items-center gap-1">
                <select
                  disabled={!notifEnabled}
                  value={notifHour}
                  onChange={e => setNotifHour(e.target.value)}
                  className="bg-card border border-border rounded-lg px-2 py-1 text-sm text-center"
                  style={{ color: "var(--foreground)", fontWeight: 600, width: "3rem" }}
                >
                  {Array.from({ length: 24 }, (_, i) => String(i).padStart(2, "0")).map(h => (
                    <option key={h} value={h}>{h}</option>
                  ))}
                </select>
                <span style={{ color: "var(--foreground)", fontWeight: 700 }}>:</span>
                <select
                  disabled={!notifEnabled}
                  value={notifMin}
                  onChange={e => setNotifMin(e.target.value)}
                  className="bg-card border border-border rounded-lg px-2 py-1 text-sm text-center"
                  style={{ color: "var(--foreground)", fontWeight: 600, width: "3rem" }}
                >
                  {["00", "15", "30", "45"].map(m => (
                    <option key={m} value={m}>{m}</option>
                  ))}
                </select>
              </div>
            </div>

            <p
              className="text-xs rounded-xl px-3 py-2.5"
              style={{ backgroundColor: "var(--accent)", color: "var(--accent-foreground)", lineHeight: 1.5 }}
            >
              Tu recevras une notification chaque soir pour rappeler le menu du dîner.
            </p>
          </div>
        </div>

        {/* Appearance */}
        <div className="bg-card rounded-2xl border border-border shadow-sm p-4">
          <SectionTitle icon={Palette} label="Apparence" />
          <div className="flex gap-3">
            {(["light", "dark"] as const).map(t => (
              <button
                key={t}
                onClick={() => onThemeChange(t)}
                className="flex-1 flex items-center justify-between px-4 py-3 rounded-xl border-2 transition-all"
                style={{
                  borderColor: theme === t ? "var(--primary)" : "var(--border)",
                  backgroundColor: theme === t ? "var(--secondary)" : "transparent",
                }}
              >
                <div className="flex items-center gap-2">
                  <span>{t === "light" ? "☀️" : "🌙"}</span>
                  <span style={{ fontWeight: 500, color: "var(--foreground)", fontSize: "0.85rem" }}>
                    {t === "light" ? "Clair" : "Sombre"}
                  </span>
                </div>
                {theme === t && (
                  <div
                    className="w-4 h-4 rounded-full flex items-center justify-center"
                    style={{ backgroundColor: "var(--primary)" }}
                  >
                    <Check size={10} className="text-primary-foreground" strokeWidth={3} />
                  </div>
                )}
              </button>
            ))}
          </div>
        </div>

        {/* Language */}
        <div className="bg-card rounded-2xl border border-border shadow-sm p-4">
          <SectionTitle icon={Globe} label="Langue" />
          <div className="space-y-2">
            {LANGS.map(({ id, label, flag }) => (
              <button
                key={id}
                onClick={() => setLang(id)}
                className="w-full flex items-center justify-between px-3 py-2.5 rounded-xl transition-all"
                style={{
                  backgroundColor: lang === id ? "var(--secondary)" : "var(--muted)",
                }}
              >
                <div className="flex items-center gap-2.5">
                  <span className="text-lg">{flag}</span>
                  <span style={{ fontWeight: lang === id ? 600 : 400, color: "var(--foreground)", fontSize: "0.9rem" }}>
                    {label}
                  </span>
                </div>
                {lang === id && (
                  <div
                    className="w-4 h-4 rounded-full flex items-center justify-center"
                    style={{ backgroundColor: "var(--primary)" }}
                  >
                    <Check size={10} className="text-primary-foreground" strokeWidth={3} />
                  </div>
                )}
              </button>
            ))}
          </div>
        </div>

        {/* Save button */}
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
              Enregistré !
            </>
          ) : (
            "Enregistrer"
          )}
        </motion.button>
      </div>
    </div>
  );
}
