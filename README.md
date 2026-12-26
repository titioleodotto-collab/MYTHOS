# MYTHOS

**MYTHOS** è un roguelike deckbuilder 2D ambientato nella mitologia greca, sviluppato in Godot 4 con GDScript.

## Avvio
1. Clona questo repository.
2. Apri Godot 4.x.
3. Seleziona **Importa** e scegli la cartella del progetto.
4. Avvia il progetto con **F6/F5**.

## Prototipo attuale
La prima versione contiene:
- selezione della divinità iniziale (Zeus, Poseidone, Atena o Ade);
- combattimento a turni basato su carte;
- energia per turno, attacco, difesa e recupero;
- nemico iniziale: Guardiano del Tempio;
- struttura pronta per espandere mappa ramificata, territori, boss, eventi, negozi e reliquie.

La divinità scelta resta quella del giocatore per tutta la partita.

## Struttura
- `scenes/`: scene Godot.
- `scripts/`: logica di gioco.
- `docs/GDD.md`: game design document iniziale.

Il progetto privilegia codice semplice e modulare, così da poter essere ampliato progressivamente anche tramite Devin.
