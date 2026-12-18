# MOTE Flight

Ein meditatives Godot-4.7-Flugspiel auf Basis des prozeduralen Partikel-Vogels (`bird.gd` + `bird.gdshader`) aus *MOTE* sowie der Musik- und AV-Score-Pipeline (`mote.ogg` + `mote_score.json` via `render-track --ogg --export-score` und `score.gd`) aus `pypi-agentic-asset-pipeline`.

## Steuerung
- `W / S` oder `↑ / ↓`: Steigen / Sinken
- `A / D` oder `← / →`: Kurvenflug (mit automatischem Bank/Roll)
- `Space`: Flügelschlag & Aufwind (Loslassen = lautloser Gleitflug)
- `H`: HUD ein/aus · `R`: Neustart · `ESC`: Beenden

## Starten & Prüfen
```bash
godot --headless --path . --import
godot --headless --path . -s res://test_game.gd
godot --path . res://main.tscn
```
