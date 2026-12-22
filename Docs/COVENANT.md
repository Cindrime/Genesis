# Il patto dei Titani

La visita di ogni titano offre una sfida facoltativa. Il ritorno alla Culla richiede ancora l'incontro con tutti e quattro, anche per chi sceglie di osservarli senza combattere. Non vengono assegnati punti caccia o biomassa per il patto.

## Tre organi, una scelta di percorso

Segui la freccia accanto ai tre rombi. Il nervo luminoso sale dalla valvola sul corpo del titano fino al punto raggiungibile sul piano di nuoto. La posizione della valvola dipende da specie, orientamento e traiettoria.

- **Madre delle Spore**. Segui ciascuna spora verde e mantieni il contatto per circa mezzo secondo. Se ti allontani, la sintonia cala gradualmente. Non serve attaccare. La Madre rimane benefica per tutta la comunità.
- **Leviatano**. Nuota da una vela branchiale alla successiva mentre il vortice trascina verso il centro. Mordi nella direzione del nucleo turchese.
- **Divoratore Abissale**. Inizia sul fianco prima dell'affondo. Lascia la scia e intercetta le fauci al termine dello scatto.
- **L’Antico**. Alterna avvicinamento alle valvole della corona e ritirata dal cerchio dell'onda. Lo spazio tra un impulso e il successivo permette di passare al lato opposto.

Un morso mirato a contatto con un organo ostile consuma il colpo fisico. Una scarica può colpire anche le prede. La portata incorpora la lunghezza utile dei tentacoli, la carica e la conduzione residua. Il controllo di mira usa lo stesso asse dell'affondo. Restano attivi recupero, stordimento e costo energetico.

Dopo il primo colpo ostile compare un disco rosso sul punto del morso. Se dopo 1,26 secondi il centro del tuo organismo è ancora nel disco, subisci fino a 10 danni prima delle resistenze. Il secondo colpo provoca una fascia anulare che scatta dopo 1,55 secondi per 14 danni base. Si può uscire o passare nel foro centrale. Il campo principale del titano resta indipendente. Anche gli altri organismi possono subire il contraccolpo. L'impulso del Leviatano trascina, quello del Divoratore segue il suo asse e quello dell'Antico respinge.

Dopo la terza attivazione, il campo si spegne e il titano scende per 2,4 secondi. Una doppia elica di particelle raggiunge la creatura. La partita continua mentre si sviluppa il nuovo tessuto.

## Innesti

| Titano | Innesto visibile | Effetto |
| --- | --- | --- |
| Madre | Corolla dorsale verde | Recupero di 5,2 energia al secondo nella fascia esterna delle sorgenti, tra 1,48 e 3,08 unità dal centro. Il nucleo della sorgente resta pericoloso. |
| Leviatano | Tre branchie arancioni per lato | Dimezza i danni da calore, cumulabile con gli adattamenti termici. |
| Divoratore | Falci cave azzurre | Recupera 8 salute alla cattura. Una scarica con più vittime cura una sola volta. |
| Antico | Diadema d'oro | Riduce del 32% il tempo di recupero dello scatto. |

I quattro innesti si combinano. Una seconda vittoria sulla stessa specie non duplica il beneficio. Restano quando si cambia bioma e durante le mute. Si estinguono alla schiusa di una nuova generazione. L'atlante mostra gli innesti conquistati accanto alle specie osservate.

## Implementazione e verifiche

- `Covenant` archivia fase, sintonia, punto di risposta e tempo residuo. I salvataggi precedenti partono senza innesti. Riprendendo durante un attacco si conserva la posizione di impatto originale. Cambiare bioma interrompe la sfida.
- `Seascape.monument` espande la superficie specifica del titano con vele, cortine, denti o lobi. Le coordinate `Titan.socket` sono condivise con il calcolo della mira. `RegaliaStage` riutilizza nervo e anelli e riaggancia i tessuti alla creatura anche dopo un cambio di dettaglio.
- `swift test --filter CovenantTests` esercita le quattro sfide mediante input, la priorità dei bersagli, il contatto non violento, i contraccolpi, la compatibilità degli innesti, la geometria e il ripristino degli stati.
- Il capitolo di simulatore `--chapter-17` prepara sette inquadrature di controllo. L'ambiente iniziale è isolato, con una creatura già evoluta e senza prede. Il percorso fino a ogni inquadratura usa il passo di simulazione con movimento e morso. La foto finale riunisce gli innesti da quattro percorsi separati. Sono scene di verifica riproducibili, non una partita continua.
