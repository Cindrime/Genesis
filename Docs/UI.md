# Comandi e diario

## In immersione

- Il disco a sinistra controlla la spinta. Ha una zona neutra centrale di quattro punti e raggiunge la spinta piena a 44 punti. Le frecce verticali modificano la profondità finché restano premute.
- Le barre rosa e verde indicano rispettivamente salute ed energia. La fascia centrale indica il bioma, la profondità in metri, la temperatura e la pressione. Se appare l’avviso di compressione, risali.
- Il mirino attacca ripetutamente. Con gli elettrociti diventa un fulmine. Tieni premuta la freccia obliqua per caricare, mira con il disco e rilascia per l’affondo. La doppia freccia attiva lo scatto. La pausa e il laboratorio annullano una carica in corso.
- I sensori attivano il sonar. La portata tiene conto della visibilità del bioma. La linea bianca mostra l’orientamento della creatura.

## Evolvi

La simulazione si sospende nel laboratorio. Trascina il modello per ruotarlo. Scegli un organo per consultare i compromessi, la prima sinergia inedita eventualmente disponibile e i requisiti ancora da soddisfare. Al secondo grado di pinne puoi privilegiare velocità di scatto o precisione nelle virate. La conferma acquista il grado e avvia la metamorfosi.

## Pausa

| Voce | Funzione |
|---|---|
| Stirpe | Statistiche del ciclo, limite di profondità, sinergie e mutazioni con passaggi di fase. Per i salvataggi precedenti viene mostrato un riepilogo quando manca la cronologia. |
| Atlante | Specie osservate, incontri con titani per bioma e nascite. |
| Comandi | Guida consultabile durante la partita. |
| Opzioni | Dettaglio, audio, volume della musica e aptica. |
| Fotocamera | Sposta la visuale trascinando e regola lo zoom da 0,6× a 2×. Scatta acquisisce la vista RealityKit senza i controlli SwiftUI. Esporta scatto apre il foglio di condivisione di sistema per il JPEG temporaneo. |

La preferenza per i dettagli elevati resta memorizzata. Ogni due secondi l'app controlla lo stato termico e il risparmio energetico. In risparmio energetico, con temperatura grave o critica e per trenta secondi dopo l'ultimo rilevamento termico critico o grave, richiede il profilo ridotto a 30 Hz al display link e al renderer.

## Controlli di qualità

Le prove Swift di InterfaceModelTests coprono joystick, acquisti dei sedici gradi, precedenza dei requisiti, cronologia e criteri termici. La validazione iOS deve ancora controllare i seguenti punti.

1. Provare entrambi i versi orizzontali e le aree sicure su iPhone 14 Pro Max. Controllare scorrimento delle griglie, selettori e caratteri grandi.
2. Tenere contemporaneamente direzione e carica, interrompere con la pausa o passando in background e verificare che al ritorno la creatura sia ferma e non attacchi.
3. Controllare l'aggancio di pinne a getto o a vela e la cronologia dopo chiusura e ripristino.
4. Acquisire una foto a ogni estremo di zoom. Esportarla in File, controllare che il JPEG contenga solo la scena, poi riprendere la stessa partita.
5. Confrontare in Instruments i profili, attivare il risparmio energetico e verificarne l'effetto sul ritmo di aggiornamento. La frequenza richiesta al display link non è una misura dei fotogrammi renderizzati.

## Impronta finale

Con la cronologia completa, al sedicesimo grado il laboratorio evidenzia l’organo fondatore e mostra il nome della corona. Gli altri pulsanti restano consultabili. La scelta evidenziata può cambiare senza alterare la stirpe. Il titolo della fase affianca il ritorno, così il suggerimento di rotazione lascia più spazio alle appendici. La prova in simulatore include il testo di sistema Extra Extra Extra Large.

## Anteprima nel laboratorio · 0.4

Scegli una famiglia nella griglia. Il modello a sinistra mostra la forma prevista. Trascina il corpo per ruotarlo. Il cursore sotto il modello percorre la crescita degli organi, con la forma attuale all’estremità sinistra e l’anteprima completa a destra. Il tasto con due frecce alterna i due estremi. Cambiando famiglia si torna all’anteprima completa. Per il secondo grado di pinne scegli Getto o Vela nel selettore a destra.

L’anteprima è disponibile anche quando mancano prede o biomassa. La quantità di risorse e i gradi nella griglia si riferiscono alla partita reale. Il titolo sopra il modello anticipa la fase mostrata. Solo il pulsante Muta conferma la spesa. La posizione del cursore non modifica il costo né la durata. Ritorna abbandona lo studio. A grado massimo il cursore lascia spazio al suggerimento di rotazione.

## Pausa e Atlante · 0.5

Apri Pausa e scegli Atlante. Vivi esclude il giocatore, i titani di passaggio e gli organismi morti. Stirpi conta le famiglie ancora rappresentate. Generazione indica il valore massimo fra i vivi, con zero per i fondatori. Nuovi arrivi include tutte le sostituzioni di un posto libero, comprese le immigrazioni.

Le barre indicano quanti organismi possiedono un organo oltre il livello di base della specie. Due gradi dello stesso organo contano una volta. La freccia indica il tratto favorito, anche se al momento ci sono pochi portatori. Per ogni specie già scoperta puoi leggere anche il numero di individui vivi e di stirpi.

## Avvisi di predazione · 0.6

- **Scarica**. Schiva di lato. Il fronte luminoso avanza verso il bordo del fascio. Il messaggio scompare quando il nucleo esce dalla mira.
- **Spine**. Le frecce ambra sul Guardiano e il bordo del comando di attacco segnalano un possibile contrattacco. Se più avvisi competono per lo spazio, una sorgente già attraversata e una scarica imminente precedono la previsione termica.
- **Sorgente**. Il primo avviso anticipa l’incrocio fra la rotta prevista e il bordo. Dentro l’anello appare l’invito a uscire. Inverti la direzione o aggira la zona.
- **Fine del ciclo**. Leggi la causa del danno fatale e il consiglio prima di scegliere Rinasci. La causa può mancare nei vecchi salvataggi.

## Due segnali contemporanei · 0.7

Sotto la profondità appare la riga del titano. Un secondo avviso rimane disponibile per un nemico, una sorgente o le riserve critiche. Il timer in decimi di secondo indica l’inizio della fase attiva. Il fronte luminoso avanza dall’interno verso il bordo. La distanza di sicurezza si misura rispetto al bordo esterno.

| Indicatore | Significato |
|---|---|
| Luna e punti azzurri | Quiete dell’Antico |
| Timer e bordo tratteggiato ambra | Preparazione dell’onda o dell’affondo |
| Triangolo e linea continua rossa | Danno possibile all’interno |
| Foglia e bordo verde | Campo di nutrimento della Madre |

Con un grado di sensori il sonar ripete il campo in scala. Quando il centro del titano è fuori portata può essere visibile solo una parte del cerchio. La scia indica il percorso del titano. La zona d’aspirazione del Leviatano supera il cerchio rosso.
