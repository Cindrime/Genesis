# Stato di ripresa · Genesis

## Esodo · 2.1.0 in sviluppo, build 21

**Ultimo intervento.** [Esodo](Docs/Exodus/README.md) introduce dieci tappe, otto prove, due colonie, perle, tre pigmenti e record locale. Raccolte le [schermate native](Media/Exodus/README.md) e corretti il colore della membrana all’impatto, il controllo dei duplicati, la località del diario e il saldo singolare. Codice in 932ff18 sul ramo feature/living-abyss. Nessun merge, acquisto o rilascio.

**Verifiche.** [Registro Apple](Docs/APPLE_CHECKS.md). Compilazioni Xcode 16.4 per iPhoneOS Release senza firma e simulatore Debug superate su 932ff18. Sulla stessa revisione, 297 test Debug nel simulatore e 297 Debug più 291 Release su Linux e macOS senza errori. Sette tappe del finale verificate in 82e0102. Percorso touch Release e 32 campioni Metal superati su 6a9c795. Prove 3D del simulatore a risoluzione ridotta. Gli scatti precedono le modifiche testuali finali.

**Bilanciamento.** [103 vittorie su 108 tentativi](TEST_RESULTS.md) del pilota. Le cinque morti sono avvenute con la forma mista. [Confronto delle 36 risalite](Docs/Exodus/Regression/README.md). Lo scenario di spesa dimostra un vantaggio iniziale delle colture. Nessuna decisione su prezzi reali.

**Prossimi compiti.** Distinguere l’uovo dal carapace e dalle pinne. Riprendere un impatto dopo la correzione e ricontrollare le diciture sullo schermo. Misurare su giocatori la comprensione delle prove, il tempo di scoperta dei titani, la difficoltà del trasporto e l’effetto dell’accelerazione. Restano aperti il collaudo a piena risoluzione e la prova su telefono rinviata. I filmati della 2.0 sotto sono storici.

## Ultimo riscontro · 2.0.0 candidata, build 20

**Completato.** Raccolti i dieci scenari della rete alimentare in 8823358 e verificata la galleria. [Partita di 54 secondi](Media/Awakening/RealityKit/README.md) e [nove mutazioni in 22 secondi](Media/Awakening/Portrait/README.md). [82 tappe su 87](Media/Awakening/RealityKit/Chapters/README.md) più [12 su 12](Media/Awakening/RealityKit/steps.txt) con RealityKit e Metal su iPhone 14 Pro Max simulato, iOS 18.6 e vista 3D ridotta. Le prove provengono da esecuzioni diverse. Il percorso grafico diagnostico su CPU ha 99 tappe su 99. Le tre biomasse e i minigiochi sono verificati con transazioni locali, senza vendite reali.

**Verifiche.** Sul codice di 37d2644, Linux ha superato 289 test Debug e 285 Release, sette scenari di orchestrazione e cinque di registrazione, più il controllo sintattico Swift nelle configurazioni Debug e GENESIS_COMPACT. L’ultima compilazione Apple confermata è b265850. [Registro dei job](Docs/APPLE_CHECKS.md).

**Blocco.** In Release a risoluzione piena, menu-new non è risultato disponibile. Un avvio indipendente su iOS 18.6 ha registrato un arresto interno al trasferimento di costanti di CoreRE. La ripetizione di Awakening dopo la modifica alla muta ha superato il limite del job. GitHub ha annullato i tentativi successivi senza assegnare un Mac per il capitolo 18 e per tutti e tre i controlli di 37d2644. La build non è convalidata per il rilascio. Le prove sul telefono rimangono rinviate.

**Prossima attività.** Su un Mac con Xcode e Metal funzionante, eseguire Tools/check.sh, poi Tools/simulator.sh --suite e Tools/Release/journey.sh senza renderer di riferimento. Per riprendere dai controlli mancanti, usare --chapter-12 per cove, litCove e midnightSea e --chapter-18 per lastPulse ed extinctionLedger. Riprendere --chapter-20 per confrontare la crisalide e la prima luce della riva con le immagini della build c5af52d. Ogni esecuzione di cattura richiede una cartella DerivedData/Checks libera. Nessun merge su main. Le annotazioni seguenti descrivono fasi precedenti.

## Prima traversata RealityKit · 2.0.0 candidata

[Filmato di 54 secondi](Media/Awakening/RealityKit/README.md) con 12 tappe confermate dalla nascita alla conquista del nido. Vista tridimensionale ridotta per il simulatore iOS 18.6. Archiviati [35 riscontri dei capitoli precedenti](Media/Awakening/RealityKit/Chapters/README.md). La build b265850 compila su entrambe le destinazioni. Apple ha eseguito 289 test Debug e 285 Release di SwiftPM. Il lettore su tre formati mobili riproduce cinque filmati di questa versione e consente il salto all’emersione e allo scontro con l’Alfa.

Prossima attività, verificare il [secondo passaggio di Awakening](https://github.com/Cindrime/Genesis/actions/runs/51004540430), il [test dei gesti in Release](https://github.com/Cindrime/Genesis/actions/runs/51003931829) e i [sei capitoli in isolamento](https://github.com/Cindrime/Genesis/actions/runs/51006436505). Il primo video mostra brevi interruzioni della visibilità durante la muta e l’ingresso sulla terraferma. L’esito visivo della correzione resta aperto.

## Ripresa 3D · candidata 2.0.0, build 20

Ultimo intervento completato, [nove mutazioni catturate con RealityKit](Media/Awakening/Portrait/README.md) su iOS 18.6. Corretta la distanza della camera del filmato. Tutti i 352 fotogrammi sono distinti e contenuti nell’inquadratura. [Controlli Metal](Docs/Metal/README.md) e [registro delle prove Apple](Docs/APPLE_CHECKS.md). Il lettore mobile ha superato la verifica con i quattro video.

Prossimo compito, raccogliere le [prove dei capitoli con la vista 3D ridotta](https://github.com/Cindrime/Genesis/actions/runs/50995014208) e confrontare le schermate. Resta aperta la stabilità della scena RealityKit completa. Su iOS 18.5 si sono verificati anche arresti interni all’audio CoreRE. Su 18.6 la scena ha raggiunto il laboratorio in una prova precedente al riordino della prima posa. Il test fisico è rinviato.

Le sezioni successive sono uno storico di lavorazione.

## Diagnosi grafica · 2.0.0 candidata, build 20

Ultimo intervento, verifica separata del materiale Metal sul simulatore iOS 18.5. Superati [30 campioni](Docs/Metal/README.md). La vista RealityKit si apre su questo runtime. La scena si arresta in CoreRE dopo l’invio della prima posa. I test della build e la lettura delle immagini nel portale restano superati. L’ultimo tentativo macOS ARM è stato annullato da GitHub per mancanza di capacità.

Prossimo compito, esaminare [i controlli indipendenti su 18.5 e 18.6](https://github.com/Cindrime/Genesis/actions/runs/50981080553). Controllare separatamente vista vuota, materiali Apple, shader del fondale, corpo animabile e modalità con meno effetti. Nessuna verifica sul telefono è richiesta in questa fase.

## Sessioni del Vivaio · 2.0.0 candidata, build 20

**Ultimo intervento completato.** Corretti e collaudati i messaggi del Vivaio in 8ae50c7. [Prova di cura, acquisto in attesa e riavvio](Media/Vivaio/Recupero/README.md). Le tre varietà e i due minigiochi sono disponibili gratuitamente. Vendite reali disattivate.

- [289 test su iOS Simulator](Docs/SIMULATOR_TESTS.csv). [87 tappe dei capitoli 1.1–1.9](Media/Awakening/Chapters/README.md) e [12 tappe della 2.0](Media/Awakening/Simulator/steps.txt) su simulatore iPhone 14 Pro Max con grafica diagnostica Swift. Le evidenze derivano da esecuzioni separate. [Gameplay, registrazioni e percorso di gioco](Media/Awakening/README.md).
- [Tre sessioni del Vivaio](Media/Vivaio/README.md) con 23 immagini. Acquisto locale delle colture, Corrente gratuita, Eco, ripristino, rimborso, Aurora e recuperi. La [regressione estesa](Docs/Regression20/README.md) è stata ripetuta sul codice finale. Compilazione Apple e verifica del pacchetto iPhoneOS senza firma riuscite. Nessun merge o distribuzione.
- **Problema aperto e prossimo compito.** La [configurazione RealityKit e Metal](Docs/APPLE_CHECKS.md) si arresta all’inizializzazione di ARView nel simulatore Intel. GitHub non ha assegnato un Mac ARM nelle tre configurazioni provate. Eseguire `bash Tools/simulator.sh --suite` e `bash Tools/Release/journey.sh` senza GENESIS_REFERENCE su un simulatore compatibile. Verificare poi gli shader, le immagini e la fotocamera e correggere eventuali differenze. Il collaudo su iPhone fisico rimane rinviato. Nessuna misura degli FPS su dispositivo.

Le sezioni seguenti riportano il lavoro precedente, con le verifiche ancora aperte al momento di ciascuna annotazione.

## Verifica delle immagini · candidata 2.0

Il simulatore ha completato [53 tappe iniziali e 34 finali](Media/Awakening/Chapters/README.md) dopo le correzioni. In esecuzioni separate sono state acquisite anche [12 tappe di Awakening](Media/Awakening/Simulator/steps.txt). Sono disponibili 99 rapporti con grafica diagnostica Swift. Le immagini aggiornate mostrano sia l’uovo più a sinistra sia l’intero anello della branchia. La nuova [suite iOS](Docs/SIMULATOR_TESTS.csv) comprende 289 test superati, con il controllo per la camera del nido.

Prossima attività, concludere il controllo delle schede del Vivaio, aggiornare la pagina di visione e verificare la disponibilità di un simulatore compatibile con RealityKit.

## Prima ispezione delle immagini · candidata 2.0

Ultimo intervento, messaggi di acquisto associati alla scheda corretta. Confermate la [vittoria gratuita](Media/Vivaio/Corrente/README.md), la livrea e le cure con il catalogo locale. La verifica su Linux ha superato 289 test Debug e 285 Release. Corrette le inquadrature del nido e della branchia dopo il primo controllo delle schermate del simulatore.

Prossima attività, esaminare le ripetizioni di e0af0a6, fe33be2 e 8ae50c7, confrontare immagini e report e aggiornare la galleria. Il [registro Apple](Docs/APPLE_CHECKS.md) conserva gli esiti parziali. La configurazione RealityKit resta da eseguire su un Mac compatibile. GitHub ha annullato anche la richiesta macos-latest per capacità insufficiente.

## Prima serie supplementare · candidata 2.0

Ultimo intervento, riepilogo delle dosi dopo il salvataggio. Aggiunte le prove di [partita gratuita e Aurora](https://github.com/Cindrime/Genesis/actions/runs/50966921401), dei [capitoli precedenti su simulatore Intel](https://github.com/Cindrime/Genesis/actions/runs/50967771853) e di [recupero e autorizzazione locale](https://github.com/Cindrime/Genesis/actions/runs/50968033603). In locale superati i nove test di CultureTests, sei scenari di orchestrazione e cinque di registrazione. In un banco di prova Linux, il centro della branchia di fireGills era sotto l’immagine. Correzione con distanza 10,6 nella vista diagnostica del titano.

Prossimo compito, raccogliere le immagini e i rapporti delle prove Apple, correggere gli errori e ripetere. Restano aperte la disponibilità di un Mac con RealityKit funzionante e la verifica visiva nella configurazione ordinaria.

## Stato attuale · candidata 2.0, build 20

[Gameplay e registrazioni](Media/Awakening/README.md) · [Gesti e foto](Media/Awakening/Journey/README.md) · [Vivaio](Media/Vivaio/README.md) · [Verifiche Apple](Docs/APPLE_CHECKS.md)

- Completati sul simulatore iPhone 14 Pro Max i [288 test della logica](Docs/SIMULATOR_TESTS_40aae6a.csv), la sessione locale dello shop con tre colture, il percorso XCUITest in Release e le dodici tappe di Awakening in Debug. Dopo la correzione della digestione tutti i sette controlli cromatici sono superati. Registrate le due sequenze con simulatore e interfaccia SwiftUI, usando il percorso grafico esplicito su CPU. Verificati il lettore, gli MP4 e i minigiochi.
- Il target ordinario iPhoneOS arm64 senza firma e il target simulatore hanno superato la compilazione. Le immagini dei dieci capitoli nella configurazione grafica ordinaria restano da validare. Il Mac Intel virtuale si arresta in CoreRE durante ARView.init. Le richieste dei Mac ARM macOS 15 e 26 sono state annullate per mancanza di capacità. Il progetto per iPhone mantiene RealityKit e Metal. Il test su telefono resta rinviato.
- Prossima attività, eseguire Tools/simulator.sh --suite e Tools/Release/journey.sh su un simulatore che avvii RealityKit, senza GENESIS_REFERENCE. Ispezionare scene e report, correggere e ripetere. Servono ancora misure di prestazioni su dispositivo. Vendite disattivate. Ramo principale invariato.

Le sezioni seguenti riportano le fasi precedenti in ordine cronologico inverso.

## Prima registrazione iOS della traversata

La [prova di Awakening](https://github.com/Cindrime/Genesis/actions/runs/50958196807/job/157313956704) ha acquisito il menu, dodici tappe e due filmati con il renderer Swift su CPU nel simulatore Intel. I comandi sono stati verificati separatamente in Release, ma l’analisi dei colori ha trovato un errore nella digestione. Corretto in 3d18c45, con prova di dieci pose e [filmato aggiornato](Media/Awakening/README.md).

Prossima verifica, [nuova traversata e analisi delle immagini](https://github.com/Cindrime/Genesis/actions/runs/50962216613) e [suite SwiftPM nel simulatore](https://github.com/Cindrime/Genesis/actions/runs/50963522089). Integrare i filmati corretti e i relativi rapporti. Rimane il blocco RealityKit su Intel e di disponibilità ARM.

## Verifiche su macOS e acquisti locali

Test Apple superati sul codice 4e46f3d, inclusi 288 test Debug, 284 Release e la compilazione di entrambi i target. Il Vivaio ha superato il test delle tre colture nella [sessione locale](Media/Vivaio/README.md). Dieci acquisizioni controllate. Nessun acquisto reale.

Il simulatore Intel si è arrestato in CoreRE alla creazione di ARView. GitHub ha annullato le due richieste ARM per indisponibilità dei runner. Verificare ora i comandi e la riva con il percorso diagnostico su CPU e conservare separate le immagini. Rieseguire la suite grafica ordinaria quando sarà disponibile un simulatore con RealityKit funzionante. Il telefono fisico resta rinviato.

## Prove del Vivaio e di Awakening

- Sorgenti e filmato nel ramo feature/living-abyss. In pausa, Azzurra e Corallina mostrano il recupero effettivo. Il [lettore interattivo](Tools/Vivaio/README.md) permette di giocare con tre varietà. Tutte le vendite restano disattivate.
- Verificati 288 test Debug e 284 Release in Swift su Linux. Verificati i percorsi dei minigiochi e i comandi su tre formati del lettore. La build senza firma per iPhone è riuscita su 4628154. Corretti lo shader dei titani e la coordinata di messa a fuoco della prova fotografica.
- Il [registro dei tentativi](Docs/APPLE_CHECKS.md) distingue compilazione, avvio dell’app e collaudo di acquisti, scatti e riva. Prossimo intervento, valutare gli esiti di ab6ddf9, 84023a0 e della prova isolata del Vivaio, ispezionare i fotogrammi e correggere i difetti riproducibili. Verifiche sul dispositivo rinviate.

## Cronologia

## Replay 2.0 e regressione

La [partita Swift](Media/Awakening/README.md) è riproducibile con Tools/Playback. Superati i controlli estesi su Linux. L’avvio della build 14 su simulatore Intel si è interrotto prima dei comandi. Diagnostica aggiunta in d52b9d9. Il ramo principale resta invariato.

## 2.0.0 · build 20 · Awakening

Linux Swift 6.1.2 ha superato 283 test Debug e 279 Release. MovieRouteTests ha completato la sequenza a 1, 2 e 4 passi per aggiornamento, con quattro catture terrestri e il nido conquistato in tutti i casi. La prova inizia da un salvataggio preparato per Apice. I passi non sono misure di FPS. [Prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50947202907) richiesta per iPhoneOS, simulatore, StoreKitTest e controlli reali via XCUITest.

Prossimo compito sul ramo feature/living-abyss, leggere l’esito delle prove Apple, correggere gli errori, esaminare le riprese e ripetere i controlli in sospeso. Collaudo fisico, FPS e consumi sono rinviati. Nessun acquisto reale, tag o pubblicazione.

## 1.9.0 · build 19 · Camera oscura e idrofono

260 XCTest Debug e 259 Release superati su Linux. Generato un montaggio audio dimostrativo di 30 secondi con il banco Swift. La [prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50946731591) include menu, obiettivo, pixel della stampa e quattro scenari audio.

Ultima integrazione prevista, la riva di Awakening. Verificare su simulatore l’esportazione JPEG, le riprese e le regressioni precedenti.

## 1.8.0 · build 18 · Province

250 XCTest Debug e 249 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 18.

Prossima integrazione sul ramo dedicato, cinema, fotografia e audio. Registrare gli esiti Apple e correggere le anomalie.

## 1.7.0 · build 17 · I patti dei titani

240 XCTest Debug e 239 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 17.

Prossima integrazione sul ramo dedicato, le province. Registrare gli esiti Apple e correggere le anomalie.

## 1.6.0 · build 16 · Il nido

231 XCTest Debug e 230 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 16.

Prossima integrazione sul ramo dedicato, gli organi dei titani. Registrare gli esiti Apple e correggere le anomalie.

## 1.5.0 · build 15 · Rete trofica

220 XCTest Debug e 219 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 15.

Prossima integrazione sul ramo dedicato, la discendenza. Registrare gli esiti Apple e correggere le anomalie.

## 1.4.0 · build 14 · Caccia e lesioni

210 XCTest Debug e 209 Release superati su Linux. La differenza è la matrice di sedici scene inclusa solo in Debug. Primo [tentativo Apple 1.1](https://github.com/Cindrime/Genesis/actions/runs/50942243380) annullato per capacità ARM dopo 15 minuti. [Nuova prova integrata](https://github.com/Cindrime/Genesis/actions/runs/50944848942) su Mac Intel richiesta per le scene 11–14, il Vivaio e il percorso di prima immersione.

Controllare le correzioni necessarie sulla piattaforma Apple. Integrare la rete trofica.

## 1.3.0 · build 13 · Albero dei tratti

199 XCTest Linux superati in Debug e Release, inclusi i 15 nuovi test di genetica. [Prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50944567633) richiesta per otto scene e la verifica dei 48 innesti.

Controllare le pose e l’anteprima su simulatore. Integrare il combattimento direzionale.

## 1.2.1 · build 12 · Vivaio

184 XCTest Linux superati sia in Debug sia in Release. Testate 512 generazioni del rompicapo, la mancata duplicazione e la parità di accesso ad Apice. Le prove StoreKitTest e visive richiedono ancora un runner Apple.

Verificare il percorso di acquisto simulato, i rimborsi e i due minigiochi. Prossima integrazione, albero delle specializzazioni.

## 1.2.0 · build 12 · La Faglia

179 XCTest Linux superati in Debug e Release. Controllate geometria, proiezioni, migrazione, energia e visibilità. La prova Apple prevede dieci scene con attraversamento in nuoto, foto e due livelli di dettaglio.

Verificare il rendering sul simulatore e proseguire con le colture acquistabili e le specializzazioni. Il collaudo fisico resta rinviato.

## 1.1.0 · build 11 · Corpi vivi

169 XCTest superati su Linux in Debug e Release. La prima verifica della rotazione è stata corretta per tollerare un errore in virgola mobile inferiore a 0,0001. Superate aperture, spedizioni, continuità, matrice geometrica e innesti in Tools/regression.sh. [Controllo Apple](https://github.com/Cindrime/Genesis/actions/runs/50942243380) richiesto, immagini ancora da verificare.

Prossimo passo su feature/living-abyss, esaminare le nove pose e integrare la Faglia. Il telefono fisico è rinviato per tutta la serie.

**Archivio** 1.0.0 candidata, build 10. Ramo `feature/living-abyss` di Cindrime/Genesis. Il ramo principale resta a 15c021f. Nessun tag né distribuzione.

## Ciclo 1.0 · Preparazione al collaudo fisico

- La revisione applicativa rimane 4607b38. Il commit 1bcb8c6 aggiunge GenesisDevice, che usa Release per Run e Profile e disabilita LLDB. La [prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50762898900) ha compilato il pacchetto generico senza firma e verificato piattaforma iPhoneOS, codice arm64 e iOS minimo 18.0. Superati i 154 test in Debug e Release su macOS e Linux. Il controllo e36ae12 su dieci alterazioni dello schema è passato su Linux.
- Il collaudo fisico resta aperto. Il sistema di lavoro è Linux, senza un iPhone associato a Xcode. Non sono disponibili misure di Instruments. Il ramo non introduce modifiche al gioco dopo la prova della muta riportata sotto.

## Ciclo precedente · Prima immersione e recupero

1. I commit 3e6191a e c6cb6a6 correggono le pressioni contrapposte, le cancellazioni e la ripresa audio. I commit f2efea9 e 825b52a aggiungono protezione e recupero della partita, registrazione del colpo fatale e conferma della sostituzione.
2. Con 60de518 è entrato il test di prima installazione in Release. La prima esecuzione ha rivelato uno schema mancante e catture senza la creatura all’avvio. Il commit ef259b7 condivide lo schema Genesis e 4399244 verifica la comparsa del corpo nel menu. In bbe4fda la prova nel simulatore danneggia deliberatamente il principale durante l’ultimo innesto.
3. Con e2a5dd7 gli autosalvataggi periodici passano per una coda seriale. Le prove archiviate in 8627e40 confrontano 320 coppie e verificano su disco anche 16 morti. Il p95 di consegna è di 0,234 ms sul sistema Linux. Le scritture sincrone nelle transizioni restano da profilare.
4. Si sono conclusi i test della logica, 154 per configurazione in Debug e Release su Linux e macOS. Controllati i 108 viaggi, le 272 risalite e le matrici di pose e mutazioni. I sei CSV della regressione di 4399244 sono identici a quelli di 60de518. Xcode 16.4 ha prodotto e controllato l’app Release per iOS generico senza firma.
5. Il commit 6379b16 associa la luce ai vertici. Nella verifica delle immagini della prima partita mancava il corpo in sei punti su sette. La consegna coordinata con Metal in 339b53f ha superato i sette controlli nelle [schermate della nuova prova](Media/Candidate/README.md) archiviate in 347ba50. Nel simulatore Debug il recupero della sedicesima muta ha conservato tutti gli innesti.
6. Il controllo della membrana è entrato nel collaudo con cb3c5bb. La capacità delle sorgenti è stimata in 0f67bba su 136 percorsi. I 680 risultati del controllo storico sono invariati.
7. Il controllo a34f373 ha rilevato una sparizione di due fotogrammi alla fine della muta. L’intervento 4607b38 mantiene il materiale della pelle durante il passaggio. Superati i 154 test anche con AddressSanitizer su Linux senza controllo delle perdite. I sei CSV della regressione sono identici a quelli di 6379b16. Verificata la build senza firma con Xcode 16.4.
8. Il lettore locale 2dbbcb4 ha superato i sedici scenari sintetici. Le esportazioni reali di cadenza rimangono da raccogliere.
9. La [prova nativa su 4607b38](https://github.com/Cindrime/Genesis/actions/runs/50759912545) ha superato i tre controlli Apple. Sette campioni su sette della prima installazione superano la verifica visiva per la terza volta consecutiva. Il test di recupero ha mantenuto tutte le sedici mutazioni. Nessun fotogramma sotto la soglia nella registrazione integrale di 3.367 immagini e nell’[estratto di 9,6 secondi](Media/Candidate/README.md). I risultati sono riferiti al simulatore.

## Archivio 1.0 · Collaudo della candidata

Ripartire dalla revisione applicativa indicata nei [risultati](TEST_RESULTS.md). Collegare un iPhone 14 Pro Max a un Mac con Xcode e firma locale autorizzata. Selezionare GenesisDevice e il telefono come destinazione. Eseguire il [protocollo fisico](Docs/DEVICE.md). Registrare tempi e difetti, ripetere la regressione e valutare il primo intervento della 1.1 soltanto dopo la convalida della 1.0.

## Problemi aperti

L’ambiente Linux dispone della toolchain Swift e le verifiche Apple passano da macOS su GitHub Actions. Nessun iPhone fisico è collegato. Sul 14 Pro Max restano le prove di fluidità e memoria in Instruments, almeno dieci minuti per profilo, temperatura, consumi, comandi multitocco, orientamento, salvataggio in File, audio e aptica. I ritardi osservati nelle brevi sessioni del simulatore non certificano la cadenza del telefono. La simulazione mantiene un piano di movimento per quota. Alcune appendici possono incrociarsi. Nessuna versione da 1.0 a 2.0 è convalidata. I criteri sono in [ROADMAP.md](ROADMAP.md).

## Archivio 0.9 · Profili e movimento

1. Il rapporto 1821256 separa gli intervalli del display link per profilo. L’esportazione è volontaria. La durata del campione compare nel rapporto. La condivisione tramite File resta da verificare su telefono.
2. La posa in c1a6aae riserva in anticipo gli array e aggiorna la superficie in un unico accesso al buffer. Il confronto b3e55d1 verifica 2.610 record sulle due revisioni. In 0938470 archiviate sei coppie di prove CPU. La mediana di Apice su Linux scende da 844,4 a 227,9 µs.
3. Il commit d2d41ee introduce una scadenza di un secondo per le geometrie fuori campo. In 680 confronti il profilo leggero riduce il massimo dei dati nascosti del 48,7% con il 13,4% di ricostruzioni in più. Il picco totale previsto comprende anche gli organismi visibili. [Dati e limiti](TEST_RESULTS.md).
4. La [sessione Apple](https://github.com/Cindrime/Genesis/actions/runs/50749418052) su a1ef3f3 ha superato le due compilazioni e 127 XCTest in Debug e in Release, come su Linux. Confermati i passaggi tra nuoto, galleria, fotocamera e rapporto. Un errore del controllo sul numero di intestazioni si è risolto verificando separatamente i due paragrafi. In 66d9ef5 archiviati [il filmato e le schermate](Media/Profiles/README.md).
5. La regressione Swift comprende 157.464 pose, 47.385 transizioni evolutive e le 108 spedizioni e le 272 risalite con esiti identici alla base. Ripetuto il controllo dei dati archiviati con Tools/Budget/audit.py.

## Archivio 0.8 · Stirpe e risalita

1. Il modello ec519f0 rileva il centro del seme coperto dalla creatura in 1.177 passi su 10.222. In 9fed99b e 8c1b9bf sono entrati la ricerca nel raggio percettivo, la freccia facoltativa e i petali attorno al seme.
2. La galleria di dcfc60d ricostruisce le forme effettive della partita senza toccare il salvataggio. La fotocamera di 39cca15 e d00ba61 permette di cambiare inquadratura e salva un JPEG della scena 3D.
3. I piloti di c0481c5 e 864ef1a confrontano 68 risalite di riferimento con 204 varianti. Il tracciato 9c2daf0 identifica nel seed 2145 una deviazione che costa salute. Superati 119 test Swift per configurazione su Linux e macOS e la regressione su Linux. Le 108 spedizioni storiche conservano i risultati della 0.7.
4. La prova 243b43b ha prodotto 48 schermate e tre foto. La verifica visiva ha rivelato due difetti. Il commit 6c640a9 corregge la sovrapposizione della freccia alle barre e il testo troncato dell’avviso dell’Antico. La prima ripetizione si è fermata in registrazione. Il protocollo di 176c447 ha superato la [verifica Apple](https://github.com/Cindrime/Genesis/actions/runs/50746006880) e il confronto sulle tre dimensioni di testo. [Verifiche e limiti](TEST_RESULTS.md) · [Due filmati e galleria](Media/Presentation/README.md).
5. Le [misure di geometria](Docs/geometry-08.csv) riproducono i 68 controlli in due profili. Il protagonista conta per circa quattro quinti dei vertici aggiornati. I due [esperimenti sui vertici](Docs/layout-08.csv) non dimostrano un guadagno CPU. Il formato dell’app resta invariato.

## Archivio 0.7 · Titani

1. Il confronto di 1a13892 ha individuato 666 passi in rosso senza campo attivo per l’Antico. La prima taratura anticipava l’onda di 1,5 s. In 60a8ad6 il preavviso passa a 2,2 s e l’onda a 1,2 s. Aggiunti i richiami sintetici e le sequenze aptiche.
2. In bc85939 allineati shader, deformazione, sonar e avvisi simultanei. In 648c947 predisposti due tentativi dalla stessa posizione. In e49cf04 riprodotte tre serie per 10.944 prove con 1.088 ripetizioni attraverso salvataggi.
3. In 9ae0b82 riprodotta la sconfitta aggiuntiva del seed 2033. Una prova con raccolta nei primi due secondi di risalita evita la sconfitta immediata. Superati 105 test Swift in Debug e in Release su Linux e la regressione completa. [Misure e limiti](TEST_RESULTS.md).

4. Il commit 00d001b misura 34 risalite. In 20 l’energia passa sotto 15, in 9 raggiunge zero. Nei 10.222 passi sotto soglia c’è sempre cibo nel raggio sensoriale, con una linea libera dalle sorgenti. [Dati di riferimento](Docs/ascents-07.csv).
5. La sessione Apple 50738593985 ha superato le due compilazioni, 105 test per configurazione e gli 11 controlli del simulatore. In 53ca294 archiviati i [due filmati e dieci schermate](Media/Titans/README.md). Verificati i colori nelle immagini, la lettura dei due WAV e il confronto tra le due prove nel lettore mobile emulato.

## Archivio 0.6 · Predazione

1. Riprodotti i tre decessi dopo il ritorno della 0.5. In b4b5f6a misurato l’affollamento. In 5103d14 ed e35355c introdotti separazione dei mantelli, contrattacco geometrico, previsione delle sorgenti e causa della morte. Prima acquisizione in 52eda13.
2. Dopo 11 sconfitte per attacco dell’Assalitore, in 54a3bd7 introdotta la mira bloccata. Corretto il seme mancante nella Culla per il seed 2149 in 7d87065. La registrazione in 2e2f7fd mostra il primo fascio.
3. In 06e230f misurata una finestra di scatto inefficace. In 37f7859 corretti il fascio e la corrispondente indicazione Metal. Eseguiti 98 test in entrambe le configurazioni su Linux. In 9fa6650 e 3df1f21 controllati il campione indipendente di 108 spedizioni e 2.160 casi con inerzia. La regressione completa ha superato i controlli sui percorsi e sulle geometrie.
4. Tre prove Apple riuscite. L’ultima ha completato 98 test per configurazione su macOS e due compilazioni con Xcode 16.4. Controllati i [filmati e i confronti](Media/Predation/README.md) e le regioni di colore nelle schermate. Il commit 1a13892 fissa il confronto per i Titani. In e68493f conservati due filmati del simulatore, un montaggio a metà velocità e 11 schermate. Nel lettore mobile emulato verificati tre video di predazione, sei coppie di immagini e 102 dati sui tempi di risposta.

## Archivio 0.5 · Selezione

1. In c0ab1c1 registrati 60 scenari della 0.4 e in 1642f20 ripetute le stesse prove con il nuovo criterio di riproduzione, l’adattamento alla quota e la deriva silenziosa. Ridotto il peso inizialmente eccessivo del mimetismo nella Foresta.
2. In dd41bdb e 35dc5f7 aggiunto il censimento dell’Atlante e controllata la ricarica del mondo in pausa. In bee485c riequilibrata la disposizione delle barre e corretto il passaggio tra le scene della prova automatica.
3. In 0071d24 valutati altri 60 scenari esclusi dalla taratura e archiviate 216 spedizioni. In 0aa7bff identificato il danno fatale per le 23 sconfitte delle due versioni. In 50e670d verificate 96 generazioni per ciascuna di 960 stirpi sotto pressioni alternate.
4. In 4f1ceb9 aggiunti [filmato, immagini e dati nativi](Media/Population/README.md) e il test delle otto barre. Linux e macOS hanno superato 80 test Debug e 80 Release. Riuscite entrambe le sessioni Apple, con build senza firma e simulatore di iPhone 14 Pro Max. Nel lettore emulato controllati i quattro capitoli, i due habitat, i 400 dati delle popolazioni e le 85 posizioni dei tracciati. [Esiti dettagliati](TEST_RESULTS.md).

## Archivio 0.4 · Metamorfosi


1. In 1b93b57 isolata l’anteprima dal salvataggio e dalla spesa. Verificati 72 test per configurazione su Linux. Le sei tabelle di regressione coincidono con la 0.3.
2. In 71d420f aggiunto il cursore per osservare la crescita nel laboratorio. Rivisti l’orientamento della creatura, il cambio di trasparenza e la ripresa della muta dal menu. Al termine viene salvata la forma adulta.
3. In 366a60a preparati due percorsi controllati per filmare Getto e Vela nel simulatore e ripetere la chiusura del processo durante una muta finale.
4. In 6e58120 misurate le due specializzazioni con le stesse condizioni su 24 direzioni. Getto avanza di più nello scatto in tutte le direzioni. Vela raggiunge la soglia di virata in otto passi contro dodici. [Risultati e limiti](TEST_RESULTS.md).
5. Xcode 16.4 ha compilato la revisione 366a60a per iOS senza firma e per simulatore. Su macOS sono passati tutti i 72 test per configurazione. In 4674063 archiviati i [due filmati e le undici schermate](Media/Metamorphosis/README.md). Il riavvio ha conservato la crisalide al 25%. Il controllo automatico distingue il nuovo menu dalla forma adulta anticipata nella 0.3. Verificati anche la riproduzione nel lettore mobile emulato e gli 85 punti del confronto interattivo.

## Archivio 0.3 · Profondità

1. In 42d805b e 373244a aggiunti i segnali di pericolo, la previsione del moto, la sfumatura del fondale e le pose riproducibili dei quattro colossi. La prima prova nativa ha rivelato un’onda che copriva la creatura, il velo sotto il suggerimento e la selezione delle pinne per tutte le corone.
2. In 34c919c realizzata la presa orientata. Una prima curva attraversava il corpo nelle prese posteriori. Corrette le traiettorie attorno ai fianchi. Verificati 66 test per configurazione in Debug e Release su Linux e macOS, compilazione iOS senza firma e regressione completa del nucleo.
3. In 3bf4f30 modificati il materiale dell’onda, l’inquadratura e la selezione del primo organo nel laboratorio. Aggiunto un controllo con testo ingrandito sul simulatore di iPhone 14 Pro Max.
4. In fcb101e aggiunto il controllo di tutti i 47.385 passaggi fra anatomie base e dei 111 innesti distinti, incluse le corone. Esiti e differenze delle partite salvate in [TEST_RESULTS.md](TEST_RESULTS.md).
5. In a0025cd registrata la [crescita simultanea](Media/Depth/Crowns.mp4). Nella seconda acquisizione del simulatore, i pulsanti sono corretti e leggibili anche con testo ingrandito, ma il corpo scompare nella crisalide.
6. In ef4d129 anticipato il disegno del corpo durante la muta. Ricostruiti gli innesti dalla cronologia. Verificati 68 test per configurazione su Linux e macOS e build iOS senza firma. Il simulatore ha chiuso il processo dopo aver salvato al 26% della muta. Dopo il riavvio la crescita riprende e il corpo resta visibile nei punti di controllo. [Galleria](Media/Depth/README.md). Ripetuta la regressione completa, con sei tabelle identiche.
7. Aggiunti il controllo delle immagini con casi negativi e i costi della logica Swift, misurati esclusivamente su Linux. I risultati sono in [TEST_RESULTS.md](TEST_RESULTS.md).

## Ciclo precedente · Culla e impronte

1. Costruite superfici anatomiche deformabili, comportamento ereditario, incontri in profondità, nuove specializzazioni e combattimento caricato. Integrati HUD, laboratorio, diario, fotografia, colonna sonora e profili termici.
2. Compilato con Xcode 16.4. La prima prova nel simulatore di iPhone 14 Pro Max ha rivelato che un predatore poteva coprire il nuovo nato. In 80 aperture su 128 la salute dopo sei secondi era inferiore al massimo.
3. Protetta per un massimo di dieci secondi la scia iniziale. Ripetendo le stesse 128 aperture la salute era piena e la prima mutazione acquistabile in tutte. La seconda sessione nativa, 3e4e84b, ha acquisito sei schermate e il [video della trasformazione](Media/Simulator/FirstMolt.mp4). Verificata la rilettura della partita in pausa.
4. Registrati 27 ritorni alla Culla in 36 tentativi. I 26 sopravvissuti fino al decimo minuto hanno acquisito tutti gli organi. Il confronto continuo con 1.214 ripristini dopo il traguardo non ha rilevato divergenze. Le cinque tabelle prodotte da Tools/regression.sh sono risultate identiche alla prima esecuzione separata su Linux.
5. Introdotta in 178d688 l’impronta del primo organo per differenziare le forme a sedici gradi. Corretto il superamento del limite geometrico delle antenne. Verificati 59 test in Debug e Release su Linux e macOS e compilazione Release senza firma. Controllata la [tavola diagnostica](Media/Impronte.png).
6. In 3972201 aggiunto uno sfondo scuro sotto quota, temperatura e pressione per evitare interferenze con i predatori luminosi. Confermati 59/59 test per configurazione e build senza firma in [Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50724455213). Aggiornata la documentazione e raccolte le evidenze in [TEST_RESULTS.md](TEST_RESULTS.md).
