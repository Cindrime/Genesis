# La Faglia e il Pellegrino

La Faglia attraversa la mappa da nord a sud. Dal punto di nascita si incontra verso nord una grotta lunga e verso sud una coppia di archi. Sotto il giocatore, i gradoni del fondale scendono nella fenditura. Per seguirne il percorso osservare la luce sulle labbra di roccia e il moto del Pellegrino, un gigante filtratore che percorre il canale in 96 secondi. È una presenza ambientale senza danni, bottino o inseguimento.

## Disegno dello spazio

- Le quote della Faglia sono coordinate locali della scena. Le profondità dell'immersione in metri restano governate da `Abyss`.
- `Trench` descrive asse, pendii e quota del fondale. `Trench.root` posa le colonie sullo stesso campo di altezza evitando i tratti più ripidi. I diversi piani tridimensionali producono parallasse durante lo spostamento.
- Le tre volte hanno pareti, un tetto e frange pendenti. Sono attraversabili. Non modificano le collisioni della simulazione. `Trench.portal` proietta la linea di vista sulla volta. `vaultSkin` sfuma la roccia davanti all'avatar anche quando la camera orbita in modalità foto.
- Il Pellegrino segue la tangente del canale. L'onda di nuoto in `pilgrimStroke` percorre le ali e la coda con ritardo rispetto al dorso. La posizione dipende dal tempo di simulazione, perciò caricare una partita non riavvia la traversata.
- `ReefStage` mantiene quattro superfici in memoria durante l'esplorazione. Nuove mesh sono necessarie all'ingresso e al cambio di dettaglio. Il fondale originale resta disponibile per menu, laboratorio e muta.

## Geometria

| Profilo | Vertici | Triangoli |
| --- | ---: | ---: |
| Alto | 19 096 | 34 794 |
| Ridotto | 8 133 | 14 118 |

Conteggio delle quattro superfici generate, prima del culling. Le cifre non indicano frequenza dei fotogrammi o tempi GPU.

## Verifiche

Con `swift test --filter TrenchTests` si controllano la topologia, i due livelli di dettaglio, le quote del canale e delle colonie, i passaggi tra le volte, la proiezione della visuale e la migrazione periodica.

Nel simulatore controllare la scena in nuoto con la creatura all'origine e il tempo vicino a zero, poi percorrere la grotta da `Trench.gates[0] + V(0, 3.8)` a `Trench.gates[0] + V(0, -2.5)`. Ruotare la camera della modalità foto sotto ogni arco e cambiare qualità. Verificare che l'avatar sia leggibile, che il corpo del Pellegrino fletta le ali e che il passaggio al laboratorio ripristini lo sfondo tranquillo. Le verifiche numeriche da sole non certificano la resa Metal.
