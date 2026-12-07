# Wird von den Upload-Skripten und install/export.sh eingebunden (source).
# Setzt PIO auf das gefundene PlatformIO-Programm oder bricht mit Hinweis ab.
PIO=""
for _p in "$(command -v pio || true)" \
          "$HOME/.local/bin/pio" \
          "$HOME/.platformio/penv/bin/pio" \
          "/usr/local/bin/pio"; do
  if [ -n "$_p" ] && [ -x "$_p" ]; then PIO="$_p"; break; fi
done
unset _p

if [ -z "$PIO" ]; then
  echo "FEHLER: PlatformIO (pio) nicht gefunden. Installieren mit:" >&2
  echo "  sudo apt install pipx && pipx install platformio" >&2
  echo "Details: README.md, Abschnitt 'Neuen Rechner einrichten'" >&2
  exit 1
fi
