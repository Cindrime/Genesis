# Cadenza della sessione

Durante una partita apri **Pausa → Opzioni** e scorri fino a **Cadenza della sessione**. Le due schede separano gli intervalli del profilo richiesto a 60 Hz da quelli del profilo richiesto a 30 Hz. Un cambio automatico dovuto a temperatura o risparmio energetico può alimentare la seconda scheda anche quando hai scelto i dettagli elevati.

**Esporta rapporto** apre il foglio di condivisione di iOS. Per tenere una copia sul telefono scegli **Salva su File** e una cartella su iPhone. Il nome proposto è `Genesis-cadenza.txt`. Il testo UTF-8 contiene solo durate, conteggi, percentuali, percentili e spiegazioni. Non include salvataggi, seed, orari, immagini o identificatori. Il gioco non invia il rapporto in autonomia.

## Come leggere i risultati

- **Sessione breve** indica meno di dieci minuti cumulativi di intervalli validi nel singolo profilo. La soglia è quella del protocollo di collaudo. Raggiungerla non certifica le prestazioni.
- **p50** è la mediana. Se p95 vale 33 ms, almeno il 95% degli intervalli arriva entro circa 33 ms. Il p99 evidenzia rallentamenti meno frequenti. Un valore più basso indica intervalli più brevi.
- **Ritardi** conta gli intervalli superiori a una volta e mezza il periodo richiesto. Le soglie sono 25 ms a 60 Hz e 50 ms a 30 Hz. Il conteggio precede l’arrotondamento, con una tolleranza di un nanosecondo per le sottrazioni in virgola mobile. Un intervallo di 25,1 ms può apparire come 25 ms nei percentili e contare comunque come ritardo.
- **Nessun campione** compare finché mancano due segnali consecutivi di uno stesso profilo durante nuoto o muta. L’esportazione si attiva appena esiste un intervallo valido.

Il gioco calcola la differenza tra due valori successivi di `CADisplayLink.timestamp`. Pause, sospensioni e cambi di profilo interrompono la sequenza. Il primo segnale dopo un’interruzione serve solo come riferimento. Gli intervalli lunghi durante il gioco restano nel conteggio. Le durate sommano i valori originali, mentre ciascun istogramma conserva 1001 contatori. I percentili usano il rango arrotondato per eccesso e classi in millisecondi, con la classe 999 estesa fino a poco meno di un secondo e la classe finale da un secondo in poi.

Le misure sono in memoria. Una nuova partita o un riavvio dell’app azzera le schede. Riprendere la stessa partita senza chiudere l’app conserva i conteggi.

## Collaudo

1. Esegui `swift test --filter CadenceTests` per controllare i calcoli con segnali sintetici.
2. In Release su iPhone raccogli almeno dieci minuti per profilo, includendo nuoto, mutazioni e una scena affollata. Fai una pausa e manda l’app in background. Alla ripresa verifica che l’attesa non compaia fra i ritardi.
3. Controlla entrambe le schede, annulla una condivisione e poi salva il testo. Confronta gli intervalli sullo schermo con quelli esportati.
4. Registra a parte le misure di Instruments e Metal System Trace. Gli intervalli di CADisplayLink non danno la durata di esecuzione dei callback, i fotogrammi effettivamente presentati, il carico GPU o il consumo energetico.

## Verifica locale dei rapporti della candidata

Sul Mac si possono controllare i file esportati senza inviarli a servizi esterni.

```sh
python3 Tools/Device/cadence.py "esportazione A.txt" "esportazione B.txt"
```

Per ogni profilo il lettore cerca almeno una scheda con dieci minuti completi. Accetta anche una sola esportazione che li contenga entrambi. Usa la durata maggiore trovata per ciascun profilo per evitare di sommare sessioni cumulative o copie dello stesso rapporto. Controlla intestazioni, durata, soglia, conteggi, percentuale arrotondata, ordine dei percentili e compatibilità dei ranghi con i ritardi. I valori sul bordo della soglia possono includere intervalli da entrambi i lati a causa dell’arrotondamento.

Il codice di uscita 0 indica durata sufficiente e superamento di questi controlli. 1 indica durata insufficiente in almeno un profilo. 2 indica un errore di lettura o di coerenza. Questi esiti non certificano la provenienza del file o gli FPS. Conservare separatamente il contesto delle prove e le misure di Instruments. Il programma funziona anche con esportazioni del simulatore, che vanno tenute separate da quelle fisiche.

Per provare il lettore su dati sintetici, usare `python3 Tools/Device/test.py` con Swift e Python 3. Gli esempi sono generati in una cartella temporanea dal codice di esportazione della candidata.
