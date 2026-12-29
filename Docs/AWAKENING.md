# Risveglio terrestre

## Dopo il radicamento · 2.1

Il nido consegna il primo uovo. Segui la direzione indicata verso una pozza settentrionale e resta al suo interno per tre secondi. Torna al nido e ripeti verso sud. Le zone acide asciugano l’uovo e il carapace lo protegge. La colonia già fondata resiste anche alla perdita del secondo uovo. [Regole di Esodo](Exodus/README.md).

## Dalla Culla alla riva

Il viaggio parte da una partita nella fase Apice dopo gli incontri con i quattro titani. La risalita a meno di dieci metri registra il ritorno alla Culla. Da quel momento il pulsante **Emergi** permette di raggiungere la riva tutte le volte che vuoi. Entra nella pozza centrale, contrassegnata da un punto nero, e premi **Torna in mare** per riprendere la vita acquatica.

La prima pozza è al centro. La mappa mostra le altre quattro, le fratture rosse e il nido dell’Alfa a nord. I frutti e la fauna compaiono sulla mappa solo entro il raggio visivo dell’organismo. La freccia suggerisce il prossimo traguardo e aiuta ad aggirare le fratture. Usa la levetta per muoverti e gli stessi comandi di caccia del mare per mordere, caricare e scattare.

## Adattamenti

I requisiti sono cumulativi. Il prezzo viene sottratto dalla biomassa una sola volta, quando premi il pulsante dell’organo.

| Adattamento | Frutti raccolti | Pozze visitate, inclusa la prima | Prede terrestri | Biomassa | Vantaggio |
| --- | ---: | ---: | ---: | ---: | --- |
| Polmoni | 3 | 1 | 0 | 3 | Perdi meno ossigeno e avanzi più in fretta. |
| Arti | 7 | 2 | 0 | 4 | Cammini più velocemente e il movimento costa meno energia. |
| Scheletro e pelle | 10 | 3 | 1 | 5 | La pelle riduce la corrosione del 62%. Da fermo recuperi ossigeno anche sulla terraferma. |

Gli adattamenti terrestri lasciano invariati il genoma, la scelta delle pinne e la sequenza delle mutazioni marine. Le prime tre bacche si trovano a nord dell’approdo. Da lì puoi scegliere il sentiero orientale o quello occidentale.

## Respiro e territorio

Le pozze restituiscono 41 unità di ossigeno al secondo. Corsa, scatto e corrosione aumentano il consumo fuori dalle pozze. A ossigeno zero l’organismo perde salute e rallenta. I frutti ambrati restituiscono energia e neutralizzano il veleno. Le prede competono per il cibo. I cacciatori seguono le tracce delle prede mentre i guardiani difendono il loro territorio.

L’Alfa difende il nido a nord. Quando compare l’anello, raggiungi il bordo esterno prima dello scadere dei 1,4 secondi di preavviso. Dopo l’onda hai una finestra di 3,6 secondi prima che possa caricare la successiva. Il nido si stabilizza se hai raggiunto il terzo adattamento, hai sconfitto l’Alfa e rimani nel suo centro per tre secondi consecutivi. Puoi poi continuare a esplorare.

## Persistenza e collaudo

Il salvataggio contiene la comunità attiva e una copia sospesa di quella lasciata. Ogni comunità conserva fauna, cibo, posizione e sequenza casuale. Il viaggiatore conserva salute, energia, ferite, genoma e biomassa. La schiusa di un erede avviene sempre nelle acque di origine e rimuove gli adattamenti terrestri del genitore.

Il comando `swift test --filter ShoreTests` verifica il passaggio, la riapertura di una partita, le soglie, la respirazione, il movimento, la corrosione, l’eredità, l’onda e la stabilizzazione del nido. Nelle build di debug `Pilot.sample()` prepara una partita Apice con gli incontri marini già registrati. Dopo l’emersione `Pilot.next(_:)` restituisce solo comandi di gioco. Il test esegue le scelte di adattamento quando i requisiti sono soddisfatti e controlla il risultato dopo salvataggi e ripristini intermedi.
