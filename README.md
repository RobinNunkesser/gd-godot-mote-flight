# MOTE Flight

Ein meditatives Godot-4.7-Flugspiel auf Basis des prozeduralen Partikel-Vogels (`bird.gd` + `bird.gdshader`) aus *MOTE* sowie der Musik- und AV-Score-Pipeline (`mote.ogg` + `mote_score.json` via `render-track --ogg --export-score` und `score.gd`) aus `pypi-agentic-asset-pipeline`.

## Steuerung (Tastatur, Touch/Maus & Gamepad)
- **Tastatur:** `W/S` oder `↑/↓` (Steigen/Sinken) · `A/D` oder `←/→` (Kurvenflug) · `Space` (kräftiger Aufwind-Flügelschlag)
- **Touch / Maus:** Tippen oder Ziehen auf eine Bildschirmstelle lenkt den Vogel sanft dorthin · Doppeltap / 2-Finger-Tap (Aufwind)
- **Gamepad:** Linker Stick (Lenken) · `A` oder `RB` (Aufwind-Flügelschlag)
- **System:** `H` HUD ein/aus · `R` Neustart · `ESC` Beenden

## Starten & Prüfen
```bash
godot --headless --path . --import
godot --headless --path . -s res://test_game.gd
godot --path . res://main.tscn
```
