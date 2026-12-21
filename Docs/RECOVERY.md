# Recupero della partita

SaveSlot conserva il JSON di Archive in `Documents/ocean-v1.json` e una seconda copia locale in `Documents/ocean-v1.backup.json`. Legge i formati 1 e 2. La semplice apertura non modifica i file.

Il principale valido ha precedenza. Se manca o è danneggiato, una copia valida permette di riprendere dall’ultimo stato disponibile. La morte registrata in quel file conclude il ciclo. In caso di doppia corruzione la sostituzione richiede una nuova vita esplicita. Prima di sostituire dati corrotti, SaveSlot conserva gli originali come `ocean-damaged-<UUID>.json` nella stessa directory. Se questa operazione fallisce, annulla la scrittura.

I file inaccessibili, quelli di almeno 2.000.000 byte e le versioni future impediscono la sovrascrittura. Se il principale è inaccessibile o più recente, la lettura si ferma per evitare di riprendere da un salvataggio obsoleto.

## Ordine delle scritture

Game usa un solo scrittore. SaveSlot valida i nuovi byte con Archive.restore prima di scrivere. Per morte e nuova vita ritira la vecchia copia prima di rendere visibile il nuovo principale. Se il solo salvataggio valido era la copia, ne ripristina prima il contenuto nel principale. Così un’interruzione successiva alla registrazione di un nuovo ciclo non può ripescare il precedente.

La sostituzione è atomica per file. Un errore prima della scrittura del principale lascia in vigore lo stato precedente. Se fallisce solo la copia, `save` restituisce `false` e il principale è già aggiornato. In un salvataggio ordinario la copia può allora risalire al passo precedente della stessa vita. Dopo il cambio di ciclo può mancare del tutto.

## Verifica

Eseguire `swift test --filter SaveSlotTests`. Le prove usano cartelle temporanee, il file storico v1 e interruzioni simulate nelle scritture. Sul dispositivo restano da verificare la protezione dati a schermo bloccato, la chiusura forzata e il comportamento a spazio esaurito.

## Scrittura durante il nuoto

SaveWriter usa una sola coda seriale. Ogni 600 passi accetta una fotografia dello stato in memoria. Fino alla risposta evita di accodare altre copie. Se una scrittura periodica non riesce, il gioco mostra l’errore e riprova dopo 120 passi. Una scrittura per pausa, muta, ritorno, morte o nuova vita attende i lavori precedenti e invalida le loro notifiche tardive. In questo modo una vecchia conferma non può coprire un errore più recente. Il danno fatale viene registrato al primo passo che esaurisce la salute. Se fallisce il salvataggio, il gioco riprova a fine animazione.

Per riprodurre le prove della coda usare `swift test --filter SaveWriterTests`. Con Xcode, `Tools/simulator.sh --restart` interrompe la sedicesima muta. Controlla prima la ripresa normale, poi tronca il principale nel solo simulatore temporaneo e riavvia ancora. Controlla che l’originale danneggiato sia isolato, che la cronologia sia identica e che entrambe le copie coincidano al termine della muta.
