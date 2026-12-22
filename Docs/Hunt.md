# Caccia e lesioni · 1.4

## Mirare e reagire

Con il mirino si morde la preda più vicina. Tenendo premuta la freccia
obliqua si carica l’affondo. Orienta il disco a sinistra e lascialo tornare
al centro. Il corpo e il ventaglio mantengono l’ultima mira. Rilascia
la freccia per attaccare. Il settore si restringe con la carica e privilegia
la preda in asse. I quattro petali dell’anello segnalano il bersaglio
primario. Il colore arancione segnala che le sue spine possono rispondere.

Il Cacciatore si arresta a media distanza, fissa la traiettoria e scatta
nell’ultimo tratto dell’avviso. Le due file di denti mostrano il percorso.
Nuota verso il bordo del corridoio oppure attendi il colpo. Uno scatto
laterale negli ultimi 150 ms di un agguato o di una scarica diretta
verso di te annulla il recupero del morso e rallenta l’azione al 40%
per circa mezzo secondo reale. Un doppio anello azzurro segnala il momento
del contrattacco. Il gesto richiede lo scatto disponibile e la sua energia.

I tentacoli scambiano impulsi con la preda in proporzione alla massa dei
due corpi. Quando il nemico ti afferra, il pulsante dello scatto mostra
una catena. Scatta per spezzarla oppure colpisci il predatore. Lo stordimento,
la perdita delle braccia, la morte o una distanza eccessiva interrompono
la trazione. Una presa nemica dura al massimo 0,78 secondi.

## Colpire il punto vulnerabile

Gli urti diretti da almeno 7 punti dopo la difesa danneggiano un organo
sul lato colpito. La direzione dipende dall’orientamento della vittima.
Un organo reciso lascia un moncone luminoso. Entrambi i lati possono
subire danni indipendenti.

| Zona | Effetto di una perdita completa da un lato |
| --- | --- |
| Testa, in asse | Il morso perde il 35% di forza fisica. |
| Testa, obliqua | La percezione perde il 27% della portata, inclusi sonar, ricerca e IA. |
| Fianco corazzato | I colpi successivi attraverso la breccia ignorano i gradi del guscio. |
| Parte posteriore | La potenza elettrica si dimezza. Perdendo entrambe le batterie resta il morso. |
| Pinne e tentacoli | Nuoto asimmetrico, minore superficie di presa e portata ridotta. |

Con più di 22 di energia gli organi interni ricrescono. La rigenerazione
accelera il recupero. Le lesioni guariscono anche durante le mute successive,
mentre le cicatrici rimangono sulla membrana. Un organismo appena nato
senza mutazioni è esente dalla distruzione degli organi interni.

## Veleno e febbre di marea

Il morso ravvicinato del Guardiano sottrae salute per 2,4 secondi.
Il cuore vira al verde acido. La scarica del Sifone può causare la febbre
di marea. Il cuore diventa fucsia, l’energia cala di 2,4 unità al secondo
per cinque secondi e gli organismi vicini possono ricevere un’eco di
2,5 secondi. Le eco si fermano al primo passaggio. Allontanarsi dal gruppo
protegge i vicini. Dopo la febbre il contagio si arresta per otto secondi.

Raccogliere un seme verde neutralizza entrambi gli effetti e garantisce
otto secondi di protezione da nuove febbri e dal veleno del Guardiano.
La guida ai semi, se attiva, appare anche a energia piena durante questi
effetti. Evita le traiettorie di agguati e scariche già segnalate.
L’immunità dello scatto evita sia il danno diretto sia gli effetti associati.

## Verifiche

La simulazione usa passi da 1/60 s. Durante la schivata perfetta rallentano
il tempo accumulato dalla sessione e l’orologio delle pose. Gli intervalli
di presentazione continuano a usare il tempo reale.

- `swift test --filter HuntTests` verifica il combattimento, i salvataggi,
  le lesioni, il contagio, le geometrie e l’origine delle scene.
- La modalità di debug del simulatore `--chapter-14` richiede la registrazione
  di `HuntCheck.self` nel selettore dei capitoli. Le sedici scene passano dai
  comandi e dalla serializzazione di gioco. Le scene statiche bloccano
  l’istante scelto. La schivata usa il ciclo di visualizzazione attivo.
- Sul simulatore verificare le direzioni del ventaglio e della corsia, i petali
  sul bersaglio, le due prese, le ferite su ciascun lato e la leggibilità dei
  colori del cuore. I test Swift non sostituiscono il controllo di questi pixel.
