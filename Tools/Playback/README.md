# Replay diagnostico di Genesis 2.0

Il comando `bash Tools/Playback/record.sh` ricostruisce un percorso a partire dal seed 2026 e stampa i percorsi dei file. Si può indicare un nuovo file MP4 come primo argomento. Per i soli campioni, usare `INSPECT=1 FILM_WIDTH=512 bash Tools/Playback/record.sh`. Le immagini di controllo sono in formato PPM.

Servono Swift 6, FFmpeg con libass, libx264 e AAC, ffprobe e un carattere sans serif locale. Il profilo di riferimento usa Linux x86_64 e DejaVu Sans. I file intermedi sono separati dal progetto e rimangono nella cartella temporanea segnalata. La riproduzione a 1280 × 720 usa diverse centinaia di megabyte temporanei. Non viene eseguito il gioco iOS.

- `Swimmer.swift` pilota `World.step` con movimento, morso, scatto e immersione. Nasce nella Culla con i valori iniziali normali. Acquista ogni mutazione con `evolve`. La muta subacquea usa lo stesso avanzamento del timer di `Game.frame`. Il percorso terrestre utilizza solo i comandi di `Pilot.next` e `adapt`. Non usa la configurazione avanzata di `Pilot.sample`.
- `Route.swift` conserva brevi sequenze della stessa partita. Taglia i trasferimenti, mantiene l'ordine degli eventi e seleziona un fotogramma ogni due passi a 60 Hz. Verifica i quattro innesti, il ritorno e il completamento del nido prima di produrre il film. L'ultima orbita osserva lo stato finale fermo. Differenze numeriche fra piattaforme o nuove regole di gioco possono richiedere la rivalutazione del percorso.
- I file di [App/Reference](../../App/Reference), `Scene.swift`, `Land.swift`, `Water.swift` e `Frame.swift` trasformano i vertici procedurali di `GenesisCore` in immagini con proiezione prospettica e buffer di profondità. Usano le pose di `Anatomy`, le superfici di `Seascape`, la locomozione di `Gait` e una resa software approssimata di illuminazione, colore, trasparenze, particelle e atmosfera.
- `Mix.swift` combina il sintetizzatore, gli avvisi, il paesaggio sonoro e le voci ambientali di Core. L'overlay di montaggio mostra dati della partita. Non riproduce i controlli touch.

Il film è un montaggio di simulazione Swift renderizzato su CPU. Non è una cattura del simulatore iOS o del dispositivo. Non valida RealityKit, Metal, audio in tempo reale, interfaccia o prestazioni del telefono. Il numero di fotogrammi al secondo del file riguarda soltanto l'esportazione.

La procedura esegue anche VerifyTissue.swift sul corpo iniziale, senza prede o cibo, dopo l’avvio del metabolismo. Il campione centrale deve mostrare almeno 60 pixel di tessuto ciano in ciascuna delle dieci pose. Questa regressione a 640 × 296 è indipendente dai controlli di luminosità sui PNG di XCUIScreen.
