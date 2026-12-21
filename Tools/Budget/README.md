# Geometrie durante la risalita

Per riprodurre [le 136 osservazioni](../../Docs/geometry-08.csv) serve una copia con la cronologia Git fino a 176c447, Python 3.10+, tar e Swift 6.1.2 su Linux x86_64.

```sh
work=$(mktemp -d)
python3 Tools/Budget/measure.py > "$work/geometry.csv"
cmp Docs/geometry-08.csv "$work/geometry.csv"
```

Il programma estrae solo Core e il pilota Survey in una cartella temporanea. Mantiene le decisioni del pilota originale e aggiunge due contatori dopo ogni passo della risalita. Controlla che tick, energia e salute coincidano con i 68 controlli della 0.8. Differenze fra compilatori e architetture possono far divergere le traiettorie.

## Modello

Ogni risalita comincia con un insieme vuoto di creature grafiche. Il primo profilo considera un aggiornamento per passo della simulazione e il secondo un aggiornamento dopo ogni coppia. La fase dell’alternanza riparte dal primo fotogramma. Il modello applica le soglie di distanza, la frequenza delle pose e le sostituzioni di Skin di OceanRenderer in 176c447. Ogni geometria distinta viene costruita una volta per ricavarne le dimensioni. Il contatore moltiplica questi costi per i riusi previsti. Nessuna cache aggiuntiva viene attribuita all’app.

| Campo | Unità e significato |
|---|---|
| frames | Aggiornamenti ipotizzati. A 30 Hz l’ultimo passo dispari non produce un aggiornamento |
| cold, builds | Creazioni al primo aggiornamento e creazioni totali, compreso il primo |
| lodChanges | Sostituzioni sullo stesso indice dovute al solo cambio di dettaglio |
| repeated | Creazioni con DNA e dettaglio già incontrati durante la risalita |
| peakVisible | Massimo numero di creature incluse dal criterio di distanza |
| peakResidentBytes, peakHiddenBytes | Picchi indipendenti di vertici e indici trattenuti e della sola parte nascosta |
| poses | Chiamate previste a Skin.update |
| vertices, heroVertices | Vertici copiati durante le pose, totali e del solo protagonista |
| p95Vertices, maxVertices | Percentile 95 e picco dei vertici aggiornati per fotogramma ipotizzato |
| initBytes | Byte di vertici e indici copiati durante la costruzione |
| duplicateBytes | Sottoinsieme di initBytes sovrascritto dalla prima posa nello stesso aggiornamento |

I valori includono un solo insieme di buffer per creatura. Il formato Swift di riferimento usa 48 byte per vertice e 4 per indice. Non sono inclusi gli array di lavoro, il costo delle entità, il cibo, i titani, i fondali, le particelle, la memoria grafica aggiuntiva e il comportamento reale del display. Gli Hz sono ipotesi e non indicano prestazioni misurate.

## Confronto dei formati di vertice

```sh
python3 Tools/Budget/layout.py > "$work/layout.csv"
```

Due esperimenti locali confrontano il formato originale con sei Float contigui e coordinate UV nello stesso buffer (packed), poi con due SIMD3 per la posa e le coordinate UV in un array separato (split). Nel secondo caso la posa occupa 32 byte dinamici più 8 statici. La configurazione proposta richiederebbe un secondo buffer in RealityKit. Il programma prova solo gli array Swift.

Il benchmark è compilato da 176c447 in una cartella temporanea. Usa quattro coppie per esperimento, scambiando l’ordine a ogni ripetizione. I checksum ridotti di Tools/Cost devono coincidere in tutte le coppie. Riguardano campioni di coordinate e conteggi. Prima di adottare una rappresentazione nuova occorre confrontare ogni posizione, normale e coordinata UV e ripetere le verifiche di rendering.

## Durata delle geometrie nascoste nella 0.9

```sh
python3 Tools/Budget/measure.py --retention > "$work/retention.csv"
cmp Docs/retention-09.csv "$work/retention.csv"
```

Questa variante mantiene la simulazione di 176c447 e applica il codice di Core/SkinWindow.swift. A ogni passo osservato il programma controlla che il livello di dettaglio coincida con quello della 0.8, anche quando si ricostruisce un organismo. Prova cinque intervalli della geometria fuori campo a entrambe le frequenze teoriche. Al rientro la prima posa viene aggiornata subito, anche quando il turno periodico di quell’organismo sarebbe successivo. I campi delle [680 righe](../../Docs/retention-09.csv) sono gli stessi della prova precedente con una prima colonna aggiuntiva in secondi. Il profilo dell’app usa 1,0 s di aggiornamenti cumulativi. Durante la pausa il tempo non avanza.

## Controllare le entità RealityKit

In Xcode usare un simulatore temporaneo con `bash Tools/simulator.sh --performance`. Lo script fa il confronto di due preferenze grafiche usando lo stesso stato. Con Python 3 e FFmpeg eseguire `python3 Tools/Budget/simulator.py DerivedData/Checks` oppure passare il percorso dell’archivio decompresso. I file CSV contengono, nell’ordine, passo, frequenza richiesta, numero di geometrie trattenute, numero abilitato, numero a dettaglio alto e somma dei vertici abilitati. I primi valori di cadenza servono per controllare che le due distribuzioni si popolino. Il simulatore, i fermi per le schermate e i comandi automatici non rappresentano le condizioni di una sessione su dispositivo.

## Sorgenti dei trasferimenti della candidata

Ripetere il modello 176c447 con la conservazione di un secondo e la topologia della serie storica. I vertici usano ancora 48 byte. La stima tiene conto delle geometrie fuori campo temporaneamente conservate e di tre lotti di particelle con 136, 100 e 184 quadrilateri. I 68 percorsi di ritorno sono simulati in entrambi i profili.

```sh
work=$(mktemp -d)
python3 Tools/Budget/measure.py --uploads > "$work/uploads.csv"
cmp Docs/uploads-10.csv "$work/uploads.csv"
python3 Tools/Budget/uploads.py
```

Per ogni percorso [il CSV](../../Docs/uploads-10.csv) riporta il massimo dei byte dei vertici residenti e la capacità complessiva delle tre famiglie di particelle. Le ultime due colonne di memoria assumono una o tre copie per superficie simultaneamente. Nella realtà il numero di copie riutilizzabili è variabile. Queste cifre escludono allineamento delle allocazioni Metal, transitori durante i cambi di superficie, copie in volo oltre le tre conservate, indici, texture, destinazioni RealityKit, array Swift e comandi di rendering. Non rappresentano il picco di memoria dell’app. Le risalite usano creature al nono grado senza corona.
