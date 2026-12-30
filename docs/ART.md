# MYTHOS — Linee guida per le risorse grafiche

Stile target: **fantasy mitologico colorato**, ispirato a *Slay the Spire*
(2D laterale, personaggi su sfondi disegnati, UI scura con ornamenti dorati).

## Struttura cartelle

| Percorso | Contenuto | Formato consigliato |
|---|---|---|
| `assets/backgrounds/` | Sfondi delle scene (tempio, inferi, oceano...) | PNG 1920×1080 o SVG |
| `assets/characters/` | Eroe/giocatore, PNG con sfondo trasparente | PNG, ~512×512 |
| `assets/characters/<divinita>/` | Sprite della divinità scelta (zeus, poseidone, atena, ade) | PNG, ~512×512, alpha |
| `assets/enemies/` | Nemici e boss, PNG con sfondo trasparente | PNG, ~512×512 |
| `assets/cards/` | Illustrazioni delle carte (arte dentro la card) | PNG ~512×512 o SVG |
| `assets/icons/` | Icone UI: energia, HP, tipi di carta, status | **SVG** (scalabile) o PNG 128×128 |
| `assets/ui/` | Texture UI: pannelli, bottoni, cornici, barra energia | PNG con 9-patch o SVG |
| `assets/fonts/` | Font di gioco (es. titoli in stile epico) | TTF/OTF |
| `assets/relics/` | Icone delle reliquie | PNG 256×256 o SVG |
| `assets/vfx/` | Effetti: fulmini, onde, anime | PNG sequenze o SVG |
| `assets/audio/music/` | Musiche per scene/boss | OGG |
| `assets/audio/sfx/` | Effetti sonori carte, attacchi, UI | OGG/WAV |

## Convenzioni di naming

- **snake_case**, minuscolo, niente spazi: `guardiano_tempio.png`, `fulmine_zeus.svg`
- Prefisso per categoria quando utile: `card_fendente_celeste.png`, `enemy_cerbero.png`
- Le risorse vengono referenziate nei file `.tscn`/`.gd` come `res://assets/...`

## Note tecniche Godot 4

- I PNG vengono importati automaticamente alla prima apertura del progetto;
  le `.import` e la cartella `.godot/` **non vanno committate** (già in `.gitignore`).
- Per le icone preferire **SVG**: restano nitide a ogni risoluzione e occupano poco.
- Sprites con sfondo trasparente: esportare PNG con alpha, non JPG.
- I PNG lasciati nelle cartelle `assets/` vengono importati automaticamente
  da Godot alla prossima apertura del progetto (o con `godot --headless --import`).
- Risoluzione di riferimento viewport: **1280×720** (vedi `project.godot`).

## Dati di gioco (non grafica)

Le definizioni di carte, nemici, divinità, eventi e reliquie vivranno in
`data/*.json` — vedi `docs/GDD.md` per il design.
