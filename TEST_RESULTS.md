# Verifiche di Living Abyss

## Esodo · 2.1.0 in sviluppo, build 21

- **Superati localmente.** Swift 6.1.2 su Linux, 297 test XCTest Debug e 291 Release. Integrità dei tre schemi condivisi, identificatori Metal, sintassi Swift dell’app e dei test UI, progetto e manifest privacy. Controllo sintattico aggiuntivo per iOS Simulator in DEBUG e GENESIS_COMPACT. Sette scenari sintetici per gli script del simulatore e cinque per la registrazione.
- Le otto prove XCTest di Esodo in Debug includono contatti, sonar, crescita senza catture, lesioni, spesa esatta, dati non validi, successione, obiettivi estetici, trasporto, interruzione, due schiuse e ripristino in mare. Sei sono eseguite anche in Release. Il pilota del finale parte da una configurazione Apice. Due test utilizzano il pilota riservato al Debug.
- **Difetto rilevato e corretto.** Il primo test del recupero registrava 39,937 energia dopo l’ingresso con 40. Il calcolo del metabolismo sovrascriveva il recupero appena applicato. Ora il test sul guadagno netto di salute ed energia passa. Il finale di prova è passato da 325 passi a 888 dopo aver richiesto una traversata e due presidi. Non sono tempi umani.
- **Partite complete.** [Confronto fra tre economie](Docs/Exodus/README.md#verifica-riproducibile). 103 vittorie su 108 tentativi dalla nascita, senza risorse precaricate. Cinque sconfitte del pilota nella simulazione. Nessuna transazione reale o simulata tramite StoreKit in questa serie.
- [Regressione estesa](Docs/Exodus/Regression/README.md) superata. Confrontate le decisioni precedenti del pilota su 36 rotte. I 36 esiti coincidono con il registro 2.0 a parità di strategia. La nuova strategia cambia il numero di rientri da 35 a 32.
- **Build e simulatore.** [932ff18](https://github.com/Cindrime/Genesis/actions/runs/52513256368) ha superato con Xcode 16.4 la compilazione Release senza firma per iPhoneOS e Debug per il simulatore. 297 test Debug e 291 Release superati su Mac. 297 test Debug della logica superati sul simulatore iPhone 14 Pro Max, inclusi gli otto di Esodo.
- **Campagna nativa.** [Sette tappe su sette](Media/Exodus/README.md) su 82e0102, iOS 18.6 e RealityKit a risoluzione ridotta. Il pilota parte da Apice. Osservati il passaggio da 11 a 9 perle per una dose di Ambra, il presidio della pozza, la seconda consegna, il ripristino della vittoria e il pigmento Alba. La leggibilità dell’uovo resta da migliorare. Nome della riva corretto dopo gli scatti.
- **Percorso touch Release.** [Registro Apple](Docs/APPLE_CHECKS.md). Su 325d4f0 i gesti e il salvataggio sono riusciti, il controllo dei colori è fallito durante l’impatto. Dopo la correzione di shader e controllo dei duplicati in 6a9c795, la [nuova esecuzione](https://github.com/Cindrime/Genesis/actions/runs/52510594136/job/162455093922) ha superato i gesti, il salvataggio, i sette confronti cromatici e i 32 campioni Metal. Le nuove immagini di nuoto non contengono un impatto. Il campione Metal lo verifica separatamente.
- **Limiti.** Prova fisica rinviata. Nessuna misurazione di FPS su dispositivo. La stabilità a piena risoluzione rimane da verificare. Nessuna vendita reale.

## Risultato cumulativo della grafica nativa fino alla 2.0

**94 tappe su 99** con rapporti e immagini. Apple iPhone 14 Pro Max simulato, runtime 18.6. La vista RealityKit occupa un terzo della larghezza e dell’altezza prima della composizione con SwiftUI. I risultati riguardano le revisioni indicate nel [registro Apple](Docs/APPLE_CHECKS.md). Una tappa superata conferma i controlli specifici dello scenario. La raccolta è cumulativa e non certifica la stabilità dell’ultima build.

| Versione | Schermate e rapporti | Osservazioni |
|---|---:|---|
| 1.1 | 9/9 | Tessuti, recisione e recupero |
| 1.2 | 7/10 | cove, litCove e midnightSea da completare |
| 1.3 | 8/8 | 48 tratti e cinque sinergie |
| 1.4 | 16/16 | Caccia, controllo della presa, ferite, schivata e stati |
| 1.5 | 10/10 | Collasso e migrazione, tratti della discendenza |
| 1.6 | 10/10 | Uova e nuova generazione |
| 1.7 | 7/7 | Organi dei titani e innesti |
| 1.8 | 2/4 | lastPulse ed extinctionLedger da completare |
| 1.9 | 13/13 | [Copia in argento](Media/Awakening/RealityKit/Chapters/19/silver-print.jpg), controlli sull’audio e sulla camera |
| 2.0 | 12/12 | [Emersione e Alfa](Media/Awakening/RealityKit/README.md) prima della correzione grafica |

**Fallito.** Primo avvio del viaggio touch in Release a risoluzione piena. Primo fotogramma in un lancio del capitolo 12. **Non eseguito.** Ripetizioni del ramo 37d2644 senza Mac assegnato. **Da confermare.** Compilazione Apple dell’ultima opzione del simulatore, nuova ripresa della muta e passaggio alla superficie in b265850. L’esaurimento del tempo prima di acquisire le prove resta un risultato incompleto. [Galleria di 82 schermate e rapporti](Media/Awakening/RealityKit/Chapters/README.md).

## Cattura nativa di Awakening

Superate 12 tappe con RealityKit e Metal in c5af52d, dalla conferma di prima luce all’archivio sul terreno. [Video, indice e valori](Media/Awakening/RealityKit/README.md). I rapporti sono distinti dalle prove effettuate con il renderer Swift su CPU. Confermate 35 tappe precedenti in due sessioni interrotte dal limite di tempo. [Dettagli delle esecuzioni](Docs/APPLE_CHECKS.md). Nel montaggio della prima traversata la creatura sparisce per un istante durante l’apertura della crisalide. Le immagini in apertura della riva mostrano per un istante il fondale di riserva. La compilazione della modifica è riuscita sui due target Apple.

## Verifica grafica sul simulatore · 2.0.0 candidata

- [Filmato della cellula](Media/Awakening/Portrait/README.md) superato dopo una correzione. La prima serie aveva 122 fotogrammi sul bordo. La ripetizione ha 352 pose, nove mutazioni e quattro fasi. Zero immagini sul bordo e zero duplicati in entrambe le verifiche prima e dopo la codifica. Il controllo dei vertici è attivo su tutte le pose. La scena è isolata.
- [Prove Metal](Docs/Metal/README.md) superate per 30 campioni su iOS 18.5 e 18.6. La scena completa ha superato tre passaggi su 18.6 in b9f789a. Le altre esecuzioni hanno incontrato arresti in CoreRE o limiti di tempo. Vedi il [registro dettagliato](Docs/APPLE_CHECKS.md).
- [Build c5af52d](https://github.com/Cindrime/Genesis/actions/runs/50995014208/job/157434297294) con Xcode 16.4, iPhoneOS arm64 Release senza firma, controllo del pacchetto e Debug simulatore superati. 289 test Debug e 285 Release su macOS. Stessi risultati su Linux prima dell’aggiornamento della vista. Sette scenari di orchestrazione e cinque di registrazione su Linux. Riproduzione dei quattro filmati, salto temporale, minigiochi e 35 immagini verificati nel lettore mobile con Chromium, a 430 × 932, 932 × 430 e 375 × 667.

## Riepilogo dopo le correzioni · 2.0.0 candidata

| Ambito | Esito e provenienza |
|---|---|
| Swift su iOS Simulator | [289 test](Docs/SIMULATOR_TESTS.csv) in 54 suite senza errori, incluso il nuovo test della camera. [Esecuzione fe33be2](https://github.com/Cindrime/Genesis/actions/runs/50971337897/job/157357213371). Il successivo intervento modifica solo la UI e il test StoreKit |
| Swift su macOS e Linux | 289 Debug e 285 Release superati. [Build Apple 8ae50c7](https://github.com/Cindrime/Genesis/actions/runs/50973060025/job/157362885645) con iPhoneOS arm64 Release senza firma e Debug simulatore |
| Capitoli nel simulatore con grafica diagnostica | [53 tappe iniziali e 34 finali](Media/Awakening/Chapters/README.md) superate nelle ripetizioni e [12 tappe di Awakening](Media/Awakening/Simulator/steps.txt) nel percorso 2.0. Gli esiti sono cumulativi. Le due registrazioni iOS derivano dal percorso 2.0 |
| Vivaio nel simulatore | [Tre colture ed Eco](Media/Vivaio/README.md), [Corrente gratuita e Aurora](Media/Vivaio/Corrente/README.md), [autorizzazione e recupero](Media/Vivaio/Recupero/README.md) superati. Solo transazioni locali |
| Regressione estesa su Linux | [Sei registri CSV](Docs/Regression20/README.md), 128 aperture, tre serie di 36 spedizioni, 157.464 pose, 47.385 mute e 21.534 pose di innesti |
| Ancora da verificare | Regressione completa con RealityKit e Metal. Arresti intermittenti in CoreRE su Intel e [annullamento per indisponibilità dei runner ARM](Docs/APPLE_CHECKS.md). L’iPhone fisico è rinviato. Nessun dato di prestazioni su dispositivo o acquisto reale |

Il primo gruppo di acquisizioni ha evidenziato un errore di selezione del test e due inquadrature da migliorare. Le immagini del Vivaio hanno rivelato una conferma mostrata sulla scheda sbagliata. Le evidenze prima delle correzioni seguono per tracciabilità.

## Prove supplementari e ritest

[Corrente e Aurora](Media/Vivaio/Corrente/README.md) superati in Release sul simulatore iOS con grafica diagnostica. Il test della creatura ferita ha superato le verifiche di autorizzazione, salute, energia, riparazione e persistenza. Il primo collaudo dei capitoli in modalità CPU ha superato 82 verifiche su 87 previste prima delle correzioni. Il gruppo 1.2 si è fermato all’omonimia fra i due vortici. Dettagli nel [registro Apple](Docs/APPLE_CHECKS.md). La prova del simulatore grafico ordinario non è partita per indisponibilità di macOS arm64.

Dopo la modifica alla camera del nido sono passati 289 test Debug e 285 Release su Linux. Lo script di orchestrazione ha superato sei prove con un simulatore fittizio. Il registratore ne ha superate cinque. Questi controlli degli script non producono evidenze visive del gioco.

## Prima serie delle verifiche disponibili · 2.0, build 20

| Ambito | Esito | Evidenza |
|---|---|---|
| Simulatore iOS, logica | 288 test Debug superati in 54 suite, zero errori | [Job](https://github.com/Cindrime/Genesis/actions/runs/50963522089/job/157331508013) e [singoli risultati](Docs/SIMULATOR_TESTS_40aae6a.csv) |
| App Release, comandi | XCUITest superato. Salvataggio e copia identici dopo la riapertura al passo 479. Sette regioni su sette sopra soglia | [Dieci immagini e misure](Media/Awakening/Journey/README.md) |
| App Debug, percorso 2.0 | Segnale iniziale e dodici tappe superate. 14 frutti, tre adattamenti, Alfa sconfitto e nido protetto | [Rapporti](Media/Awakening/Simulator/steps.txt) e [filmati](Media/Awakening/README.md) |
| StoreKitTest locale | Tre colture, ripristino, revoca e 23 di massa confermati in Release | [Dieci schermate](Media/Vivaio/README.md) |
| Compilazione ordinaria | iPhoneOS arm64 senza firma e simulatore compilati. 288 Debug e 284 Release passati su macOS e Linux | [Build](https://github.com/Cindrime/Genesis/actions/runs/50958196807/job/157313956944) |
| Esecuzione RealityKit | Fallita su Intel nella creazione di ARView. Mac ARM indisponibili su due immagini macOS | [Registro Apple](Docs/APPLE_CHECKS.md) |

Il percorso dei gesti e quello di Awakening usano il renderer di prova su CPU. Il Vivaio è isolato dalla vista 3D. I test di GenesisCore girano senza rendering. L’ultima modifica del rasterizzatore riguarda solo il simulatore esplicito e il generatore di filmati.

Controllati i fotogrammi di entrambe le riprese dopo la correzione. Le copie H.264 a 1560 × 720 conservano rispettivamente 142 e 265 fotogrammi. Confermata la lettura parziale dei tre MP4 su GitHub con HTTP 206 e la riproduzione nel lettore alle tre misure di pagina. Non sono stati misurati FPS, consumi o temperature su telefono.

## Candidata 2.0 · correzione del segnale di digestione

- [Percorso dei gesti](https://github.com/Cindrime/Genesis/actions/runs/50958196807/job/157313956248). Un test XCUITest superato in Release sul simulatore Intel con vista su CPU. Stesso salvataggio e copia di sicurezza dopo la riapertura al passo 470. Fallimento successivo dell’analisi cromatica su sei delle sette regioni controllate. L’ispezione ha mostrato una membrana gialla anche durante il digiuno.
- La codifica di Anatomy vale −1 per il tratto vuoto e si avvicina allo zero con il pasto. La resa Swift interpretava il valore in senso inverso. Dopo la correzione, la nuova prova di dieci pose isolate della creatura iniziale misura da 547 a 654 pixel ciano nella regione centrale a 640 × 296. Con il codice precedente misura 0 o 1 pixel. La soglia della prova isolata è 60. L’analisi dei PNG originali del simulatore ha mantenuto la soglia distinta di 750 pixel.
- [Prima traversata nel simulatore](https://github.com/Cindrime/Genesis/actions/runs/50958196807/job/157313956704). Segnale iniziale e 12 controlli successivi superati con rendering su CPU prima della correzione cromatica. Dalla configurazione Apice, 14 frutti, tre adattamenti, Alfa sconfitto, nido protetto, salvataggio ricaricabile. Ispezionati fotogrammi e registrazioni.
- Filmato FullCycle aggiornato con il rasterizzatore corretto, stesso percorso e stesso numero di fotogrammi. La versione cb20169 è di 44.668.873 byte, H.264 yuv420p 1280 × 720, 1.896 fotogrammi a 30 Hz, 63,2 secondi, audio stereo AAC con picco a −2,5 dB. Decodifica completa senza errori, nessuna sequenza nera sopra 150 ms, indice in testa. Le frequenze di esportazione video non misurano il gioco su dispositivo.

## Vivaio · StoreKitTest sul simulatore iPhone 14 Pro Max

[Il secondo test in Release](https://github.com/Cindrime/Genesis/actions/runs/50956739817/job/157309188240) è terminato con un test XCUITest superato e nessun errore. Verificati anche i metadati del pacchetto del simulatore e [dieci schermate](Media/Vivaio/README.md). I prezzi fittizi valgono solo per il catalogo locale.

Acquisto di Ambra, persistenza dopo la chiusura dell’app e ripristino. Prima dose da 6, apertura di Corrente e uscita, vittoria in Eco per altri 9, revoca con ritorno all’offerta e conservazione della crescita. Acquisto separato e dose da 4 per Azzurra e Corallina, totale finale 23. La prova non avvia il fondale 3D e non verifica Aurora, la sandbox dei server Apple, il pagamento reale o una vittoria touch in Corrente.

Il [controllo successivo di 4e46f3d](https://github.com/Cindrime/Genesis/actions/runs/50958196807/job/157313956944) ha superato i 288 test Debug e i 284 Release su macOS, compilazione iPhoneOS arm64, controlli del pacchetto e compilazione Debug del simulatore nelle configurazioni ordinarie.

## Verifiche Apple e controllo del renderer Swift

- [Build 0af7641](https://github.com/Cindrime/Genesis/actions/runs/50954542071/job/157301914737) su macOS. 288 test Debug e 284 Release senza errori. Compilazioni iPhoneOS arm64 e simulatore riuscite. Controllati iOS minimo 18.0, versione, orientamento, icona, libreria Metal e manifesto privacy del prodotto senza firma.
- [Registro di esecuzione](Docs/APPLE_CHECKS.md). La creazione della vista RealityKit sul simulatore Intel si è interrotta in CoreRE prima di costruire la scena. La richiesta separata di macOS 15 ARM non ha ottenuto una macchina disponibile.
- Rasterizzatore di riferimento su Linux. Verificata la produzione di 90 immagini in mare e 90 sulla riva a 640 × 296 con ispezione di un campione di ciascuna serie. Dopo la condivisione dei sorgenti, il comando INSPECT ha riprodotto il percorso di 9.516 passi e 1.896 fotogrammi del filmato, con 20 catture, nove mutazioni e quattro trofei. Questo controllo non collauda le immagini di RealityKit.

## Candidata 2.0 · Vivaio e compilazione

- Ubuntu, Swift 6.1.2. Tools/check.sh ha completato 288 test Debug e 284 Release senza errori. Nuove prove sul recupero parziale, revoca tra vittoria e assimilazione, saturazione della massa, muta in corso, schiusa di un erede e passaggio tra mare e terra. Nel test a nove gradi il costo è 27 vittorie gratuite o 18 con la coltura Ambra, a parità di cinque prede richieste. È un confronto a percorso fisso senza la prima dose, non una durata media di gioco.
- [Verificatore indipendente](Tools/Vivaio/README.md) su 64 sequenze, 15 configurazioni e 836 stati del lettore. Superati 2.000 controlli dei tocchi. Chromium touch a 430 × 932, 932 × 430 e 375 × 667 ha completato in ciascun formato tre vittorie in Eco, un errore volontario, una vittoria in Corrente, la selezione delle biomasse, il confronto e l’apertura dei documenti. È una prova web su Linux.
- Superati quattro test sintetici dell’orchestrazione del simulatore, compresi uno scenario senza primo segnale e un errore intermedio con recupero degli scenari successivi. Non usano gli SDK Apple.
- Il [job di Xcode su 4628154](https://github.com/Cindrime/Genesis/actions/runs/50951273172/job/157290989658) conferma la correzione Metal, la compilazione iPhoneOS arm64 senza firma e il controllo del pacchetto. Il target Debug del simulatore ha riportato un errore in CinemaCheck a riga 67. Corretto in ab6ddf9. Le ripetizioni e le prove di StoreKit sono annotate nel [registro Apple](Docs/APPLE_CHECKS.md).

## Avvio e shop

La [tabella delle esecuzioni](Docs/APPLE_CHECKS.md) distingue le verifiche di compilazione da quelle interattive. Nella build 14 il test StoreKitTest è arrivato all’avvio dell’app, che si è chiusa prima del pulsante di accesso allo shop. Acquisto, consegna, ripristino e revoca non sono stati verificati con questo tentativo. Le correzioni di avvio hanno superato la verifica sintattica, cinque scenari di avvio e arresto del registratore e un controllo sintetico di estrazione dei soli dati di arresto.

## Prove di regressione e video · 2.0

- La regressione estesa di 054ada6 su Linux ha superato le verifiche di apertura, spedizioni, continuità a dieci minuti, geometria e innesti. Il campione comprende 128 aperture e 108 percorsi con tre strategie. 36 percorsi su 36 hanno raggiunto Apice, 35 su 36 sono tornati alla Culla e 34 su 36 sono sopravvissuti per dieci minuti. Gli ultimi due confronti sono esperimenti separati. I risultati attestano gli invarianti del test. Non implicano che ogni partita sia vinta.
- [Replay Core](Media/Awakening/README.md) dal seed 2026 con 9 gradi, 4 innesti e 20 catture. Confermati 1.896 fotogrammi, H.264 yuv420p 1280 × 720, 63,2 secondi, traccia AAC stereo e indice MP4 in testa. Decodifica completa senza errori, picco −2,6 dB, nessun intervallo nero sopra 150 ms. Controllati riproduzione, ricerca temporale, link MP4, documenti e calcolatore con Chromium a 430 × 932, 932 × 430 e 375 × 667.
- Prova 50944848942 su Intel, build 14. La compilazione Debug del simulatore ha avuto successo. I capitoli 11, 12 e 14 non hanno prodotto il primo segnale. La registrazione di XCUITest mostra il ritorno alla schermata Home e manca menu-new. Prova di avvio fallita. La causa non è identificata dalla sola registrazione. Nessuna di queste immagini è stata usata per il filmato Core.

## 2.0.0 · build 20

Linux Swift 6.1.2 ha superato 283 test Debug e 279 Release. MovieRouteTests ha completato la sequenza a 1, 2 e 4 passi per aggiornamento, con quattro catture terrestri e il nido conquistato in tutti i casi. La prova inizia da un salvataggio preparato per Apice. I passi non sono misure di FPS. [Prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50947202907) richiesta per iPhoneOS, simulatore, StoreKitTest e controlli reali via XCUITest.

## 1.9.0 · build 19

260 XCTest Debug e 259 Release superati su Linux. Generato un montaggio audio dimostrativo di 30 secondi con il banco Swift. La [prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50946731591) include menu, obiettivo, pixel della stampa e quattro scenari audio.

## 1.8.0 · build 18

250 XCTest Debug e 249 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 18.

## 1.7.0 · build 17

240 XCTest Debug e 239 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 17.

## 1.6.0 · build 16

231 XCTest Debug e 230 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 16.

## 1.5.0 · build 15

220 XCTest Debug e 219 Release superati su Linux. Parsing dei sorgenti Swift con destinazione simulatore Intel riuscito. Resta da controllare la prova Apple del capitolo 15.

## 1.4.0 · build 14

210 XCTest Debug e 209 Release superati su Linux. La differenza è la matrice di sedici scene inclusa solo in Debug. Primo [tentativo Apple 1.1](https://github.com/Cindrime/Genesis/actions/runs/50942243380) annullato per capacità ARM dopo 15 minuti. [Nuova prova integrata](https://github.com/Cindrime/Genesis/actions/runs/50944848942) su Mac Intel richiesta per le scene 11–14, il Vivaio e il percorso di prima immersione. Su macOS con Xcode 16.4 al commit fc07e4d sono passati gli stessi 210 test Debug e 209 Release. La build iPhoneOS generica senza firma è riuscita. Verificati arm64, versione minima iOS 18, icona, shader e privacy.

## 1.3.0 · build 13

199 XCTest Linux superati in Debug e Release, inclusi i 15 nuovi test di genetica. [Prova Apple](https://github.com/Cindrime/Genesis/actions/runs/50944567633) richiesta per otto scene e la verifica dei 48 innesti.

## 1.2.1 · build 12

184 XCTest Linux superati sia in Debug sia in Release. Testate 512 generazioni del rompicapo, la mancata duplicazione e la parità di accesso ad Apice. Le prove StoreKitTest e visive richiedono ancora un runner Apple.

## 1.2.0 · build 12

179 XCTest Linux superati in Debug e Release. Controllate geometria, proiezioni, migrazione, energia e visibilità. La prova Apple prevede dieci scene con attraversamento in nuoto, foto e due livelli di dettaglio.

## 1.1.0 · build 11

169 XCTest superati su Linux in Debug e Release. La prima verifica della rotazione è stata corretta per tollerare un errore in virgola mobile inferiore a 0,0001. Superate aperture, spedizioni, continuità, matrice geometrica e innesti in Tools/regression.sh. [Controllo Apple](https://github.com/Cindrime/Genesis/actions/runs/50942243380) richiesto, immagini ancora da verificare.

## 1.0.0 candidata · build 10

- Linux x86_64, Swift 6.1.2, e macOS con Xcode 16.4. Superati 154 XCTest sia in Debug sia in Release su ciascuna piattaforma. Incluse 576 sequenze dei quattro comandi mantenuti, annullamenti, pausa, perdita di uscita audio, protezione dei salvataggi e ordine delle scritture.
- La build Release per iOS generico senza firma ha superato la verifica del pacchetto. Destinazione iPhone, iOS 18, due orientamenti orizzontali, icona, default.metallib, manifesto privacy e assenza dei marcatori di test cercati.
- La regressione su Linux include 128 aperture, 157.464 pose, 47.385 innesti e 108 spedizioni. Gli esiti delle spedizioni coincidono byte per byte con Docs/voyages-07.csv. Le due serie di 136 risalite riprodotte sulla base 60de518 coincidono con i CSV della 0.8, incluso il salvataggio del seed 2033. Superato il confronto bit per bit su 2.610 record di posa con 155202c, inclusi i nove controlli negativi. Verificati i dati storici di Tools/Budget e Tools/Ascent.

I 154 test su Linux sono passati anche in Debug con AddressSanitizer. Il controllo riguarda accessi alla memoria durante i test del nucleo Swift. La ricerca di perdite è disattivata. Il rendering RealityKit, gli shader e la memoria dell’app iOS sono esclusi. La prova è ripetibile con `ASAN_OPTIONS=detect_leaks=0:halt_on_error=1 swift test --sanitize=address --scratch-path "$(mktemp -d)" --jobs 2`.

## Prove su disco

[Prima serie](Docs/saves-10.csv) · [Confronto appaiato](Docs/save-pairs-10.csv) · [Metodo di riproduzione](Tools/SaveTiming/README.md)

La prima serie ha verificato entrambe le copie in 662 scritture, compresi 16 stati terminali verificati anche dopo la rimozione del principale. La mediana è di 10,903 ms, il p95 di 21,328 ms. A 60 Hz un periodo è di circa 16,67 ms. Questo rischio ha motivato lo spostamento del salvataggio ordinario fuori dal ciclo di rendering.

Nel confronto appaiato entrambe le modalità hanno ripristinato gli stessi dati su 320 coppie.

| Voce | Mediana | p95 |
|---|---:|---:|
| Salvataggio sincrono | 13,0153 ms | 28,6318 ms |
| Consegna della copia alla coda | 0,0406 ms | 0,2337 ms |
| Dalla richiesta al ritorno del risultato asincrono | 13,5009 ms | 35,2437 ms |

La consegna alla coda libera il chiamante prima che il salvataggio sia completo. Il costo complessivo rimane e può aumentare. Questi tempi sono misure di Linux con altri lavori in esecuzione. Restano da misurare gli stalli su dispositivo, anche alla pausa, al cambio di vita e durante la muta.

## Percorso nativo

La [prima esecuzione](https://github.com/Cindrime/Genesis/actions/runs/50752255869) ha fallito due attività per la perdita dello schema automatico Genesis. Il commit ef259b7 lo rende esplicito e controlla i riferimenti. Il percorso separato GenesisJourney era passato. Le immagini del primo avvio evidenziavano due difetti sfuggiti agli assert sui pulsanti. Durante la rotazione il diario era ancora inclinato e nelle immagini del menu e del nuoto risultava visibile soltanto il fondale dietro l’interfaccia. La foto e il laboratorio mostravano correttamente il corpo. La causa esatta del ritardo di visualizzazione resta da confermare.

La [revisione 4399244](https://github.com/Cindrime/Genesis/actions/runs/50753842538) aggiunge un controllo iniziale di luminosità sulla scena RealityKit e attende la fine della rotazione prima di acquisire il diario. Il controllo separato Tools/ColdLaunch/check.py misura l’area turchese nelle schermate XCUIScreen, con soglia 750 pixel nelle regioni previste. Sul primo set trova zero pixel sia nel menu sia nel nuoto, 23.722 nella foto e 28.767 nel laboratorio. È un controllo mirato alla prima immersione, non una misura universale di visibilità delle mutazioni.

Nella [seconda esecuzione](https://github.com/Cindrime/Genesis/actions/runs/50753842538) sono passate tutte e tre le attività Apple. Il percorso Release si è concluso al passo 441 con due copie identiche. Il diario appare orizzontale e il menu ha 8.360 pixel turchesi nella regione. La prova visiva separata è fallita in nuoto con 378 pixel e nel laboratorio con zero. La foto ne ha 22.456. Le sole tracce del movimento in nuoto non bastano a riconoscere la creatura.

Nel simulatore Debug il processo si è riaperto due volte durante la sedicesima muta. La seconda ripresa è partita al 24% da una copia di sicurezza. Al termine sono stati verificati DNA, sedici voci nella cronologia, stato di animazione, conservazione del principale troncato e corrispondenza delle copie aggiornate. Il filmato di questa prova è conservato nella cronologia al commit b3bc9b9.

La [terza esecuzione](https://github.com/Cindrime/Genesis/actions/runs/50755547940) riguarda 6379b16. Il lampo del pasto o dell’attacco viene scritto con la posa in UV1. Il materiale viene riutilizzato per pigmento. Le posizioni, le normali, UV0 e gli indici coincidono col riferimento su 2.610 record e il passo del vertice resta di 48 byte. Superati i controlli dell’impulso su tutti i vertici nelle undici pose campione per profilo. I sei CSV della regressione coincidono con quelli di 60de518 e 4399244. La verifica del prodotto iOS generico ha superato i controlli di compilazione e di pacchetto.

Con la prima soglia della revisione 6379b16, due immagini del nuoto sembravano valide. La verifica manuale ha mostrato altri nuotatori blu al posto del protagonista. La seconda misura cerca il colore saturo del corpo iniziale. Il [metodo](Tools/ColdLaunch/README.md) richiede almeno 750 pixel per ciascuna delle due misure indipendenti. Nelle tre sessioni di controllo, ripetute sui PNG originali con FFmpeg, la doppia soglia rileva rispettivamente due, due e sei mancanze. Su 6379b16 supera il controllo solo la foto. Il problema compare nelle schermate animate anche dopo il primo rilevamento della luce del protagonista.

| Schermata 6379b16 | Luce | Membrana |
|---|---:|---:|
| Menu | 0 | 0 |
| Prima del gesto | 879 | 33 |
| Nuoto | 116 | 55 |
| Inerzia | 2.091 | 0 |
| Foto | 20.908 | 21.896 |
| Laboratorio | 0 | 0 |
| Seconda anteprima | 0 | 0 |

## Trasferimento delle geometrie

Nella [quarta esecuzione](https://github.com/Cindrime/Genesis/actions/runs/50757257193) su 339b53f le copie di pelle e particelle sono associate al completamento di un comando Metal. I test su macOS e Linux sono passati in entrambe le configurazioni e Xcode ha verificato il pacchetto Release per iOS generico.

Il percorso Release ha superato l’interazione con joystick, rotazione, fotocamera, uscita e riapertura, anteprima dei tentacoli e ritorno dalla Home. Al passo 544 il salvataggio e la copia sono identici. Il primo seme è visibile nel contatore. Le [nove schermate](Media/Candidate/README.md) sono state verificate anche a vista. In Debug il riavvio a partire dal file di sicurezza è avvenuto al 25% della sedicesima muta, al passo 240. Il file corrotto è stato isolato. Entrambe le copie aggiornate conservano la storia completa.

| Schermata 339b53f | Luce | Membrana |
|---|---:|---:|
| Menu | 7.166 | 23.710 |
| Prima del gesto | 4.370 | 5.511 |
| Nuoto | 6.914 | 5.859 |
| Inerzia | 5.046 | 5.504 |
| Foto | 24.777 | 25.341 |
| Laboratorio | 28.809 | 20.323 |
| Seconda anteprima | 31.467 | 26.221 |

Il controllo passa in tutti e sette i punti campionati. L’esito non dimostra l’assenza di fotogrammi mancanti tra i campioni o sul telefono. Le due schermate del diario sono escluse dal controllo cromatico perché il pannello copre il centro.

La [quinta esecuzione](https://github.com/Cindrime/Genesis/actions/runs/50758659936) su 0f67bba ha ripetuto il percorso su un simulatore pulito con il controllo di CoreGraphics integrato. Le sette regioni superano entrambe le soglie. Il minimo è di 4.773 pixel per la luminosità e 5.999 per la membrana. Le copie della partita corrispondono al passo 538.

## Continuità della muta

Il controllo di prima immersione non esercita la fine della muta. Il [controllo del filmato](Tools/ColdLaunch/README.md) legge tutti i fotogrammi della registrazione di recupero con Ali di marea. Nell’estratto b3bc9b9 ricavato da 4399244 la creatura manca alle immagini 169 e 170 su 273. Nel video grezzo di 339b53f manca alle immagini 893 e 894 su 1.209. L’esame visivo conferma entrambe le assenze nel passaggio fra apertura dei petali e rilascio del corpo.

In 4607b38 la pelle conserva lo stesso materiale. L’opacità e il lampo dipendono dalla frazione di crescita inviata ai vertici. Un test aggiuntivo verifica 101 punti della muta e il ritorno al riposo. Il confronto con 155202c ha verificato di nuovo le 2.610 pose, 14.902.636 vertici campionati e 2.679.984 indici. I nove controlli negativi sono stati rilevati.

La [sesta esecuzione](https://github.com/Cindrime/Genesis/actions/runs/50759912545) su 4607b38 ha superato la verifica del pacchetto con Xcode 16.4 e tutti i 154 test nelle due configurazioni. Su Linux i sei CSV di `Tools/regression.sh` coincidono byte per byte con quelli della revisione 6379b16. Il controllo geometrico esclude le nuove coordinate di luce. Per queste si usano i tre test dedicati di PoseLightTests.

Sul simulatore pulito il percorso Release di 4607b38 ha superato i sette controlli CoreGraphics. Il minimo di luce è 4.785 pixel, il minimo di membrana 5.480. Le copie della partita corrispondono al passo 528. Sono quindi tre le prove consecutive con il protagonista rilevato in tutti i punti, a partire da 339b53f.

La prova Debug di 4607b38 ha conservato i sedici innesti dopo entrambi i riavvii. Al passo 240 rimanevano 1,2132835 secondi della muta. Ripartenza al 24%, file danneggiato isolato, due copie identiche a fine prova. Sulla registrazione originale di 71,38 s il controllo ha esaminato tutti i 3.367 fotogrammi. Il minimo è di 213 pixel luminosi, nessuna immagine sotto soglia. Il [filmato allegato](Media/Candidate/README.md) di 9,6 s ha superato il controllo su tutte le 288 immagini con un minimo di 216 pixel. Anche all’ispezione visiva l’organismo permane durante il ritiro dei petali. La dimensione di controllo è 312 × 144. Anche un effetto luminoso può contribuire alla misura. La prova non certifica la continuità in altri scenari o sul dispositivo fisico.

## Controlli degli strumenti

Il [lettore dei rapporti](Docs/CADENCE.md) ha superato 16 prove con dati sintetici, tra cui nove alterazioni. La prova verifica l’analisi di un’esportazione prodotta dal codice Swift. Non include misure del dispositivo.

Nel lettore personale sono stati verificati con Chromium e interazione touch emulata i comandi degli undici video, le undici immagini della galleria della candidata, i 16 pannelli e le larghezze di 390, 430 e 932 pixel CSS. La prima prova si è interrotta per due collegamenti alla guida. La selezione del collegamento nella nuova galleria ha consentito la ripetizione completa. Confermati i 400 valori dei tratti e le 85 posizioni del grafico della metamorfosi. Nessun test su Safari fisico.

## Capacità delle sorgenti Metal

L’[analisi](Tools/Budget/README.md) ripete 68 percorsi di risalita per ciascun profilo. Due esecuzioni hanno prodotto lo stesso CSV. Le 680 righe della prova precedente sulla conservazione restano identiche. Le 136 righe del [registro](Docs/uploads-10.csv) coincidono con il controllo della 0.9 per passo d’arrivo, numero di aggiornamenti, salute ed energia. La stima include i vertici in memoria temporaneamente nascosti e 80.640 byte per i tre lotti di particelle per ogni copia.

| Profilo simulato | Mediana dei massimi con una copia | Massimo con una copia | Massimo con tre copie |
|---|---:|---:|---:|
| 60 Hz | 1.215.792 B | 2.148.096 B | 6.444.288 B |
| 30 Hz | 918.120 B | 1.601.424 B | 4.804.272 B |

Il modello considera solo la capacità riutilizzabile delle sorgenti in quei percorsi. Non comprende l’eventuale allocazione aggiuntiva in volo quando tutte e tre le sorgenti sono impegnate, il cambio simultaneo di topologia o le risorse di RealityKit. Il picco su telefono può essere maggiore.

## Preparazione del bersaglio fisico

La [verifica Apple di 1bcb8c6](https://github.com/Cindrime/Genesis/actions/runs/50762898900) ha compilato lo schema GenesisDevice in Release con Xcode 16.4 senza firma e ha verificato il pacchetto, il codice arm64, la piattaforma iOS del file Mach-O e il requisito minimo iOS 18.0. Ripetuti i 154 XCTest in Debug e in Release su macOS e Linux. I test su simulatore non sono stati richiesti in questa esecuzione. Il codice in App, Core, Tests e UITests coincide con la revisione applicativa 4607b38.

Su Linux `python3 Tools/Device/scheme.py` accetta il progetto e rileva dieci regressioni in copie temporanee, comprese l’attivazione del debugger e le configurazioni Debug. L’uso effettivo di Run e Profile con il dispositivo collegato resta da provare.

## Controlli aperti

Il [protocollo su iPhone](Docs/DEVICE.md) rimane da eseguire. Non sono state misurate le prestazioni reali di presentazione, il consumo, la memoria di picco o la temperatura dell’iPhone. Il simulatore non conferma multitocco umano, audio, aptica o comportamento termico. Nessuna versione da 1.0 a 2.0 è convalidata.

# Archivio · 0.9.0


## Geometria dell’organismo

Il [confronto binario](Tools/PoseCheck/README.md) fra 155202c e c1a6aae ha verificato 90 mesh in entrambi i profili, con 29 stati per mesh. Su Linux i 2.610 record includono 14.902.636 vertici campionati e 119.221.088 componenti Float di posizione, normale e coordinate di texture. Tutti coincidono bit per bit. La prova verifica anche i 2.679.984 indici. Superata la ripetizione con due compilazioni della base. Rilevate tutte e nove le alterazioni intenzionali di un singolo bit.

La matrice comprende le due specializzazioni delle pinne, le otto corone, le ferite, la presa e le transizioni fra stati di movimento. Il confronto verifica la geometria generata da Swift. Per il risultato finale intervengono anche i materiali, l’illuminazione, la proiezione e la GPU.

## Tempo CPU in Swift

Le [sei coppie](Docs/pose-09.csv) alternano l’ordine fra le revisioni per limitare gli effetti del carico della macchina. Swift 6.1.2 su Linux x86_64, ottimizzazione dell’intero modulo, 30 iterazioni iniziali escluse per operazione. Si riportano le mediane delle sei mediane e le mediane dei sei percentili 95, in microsecondi. Gli stessi conteggi e checksum parziali risultano in tutte le esecuzioni. In ciascuna delle sei coppie tutte le operazioni elencate mostrano una mediana inferiore.

| Operazione | Mediana 0.8 | Mediana 0.9 | p95 0.8 | p95 0.9 |
|---|---:|---:|---:|---:|
| Origine | 82,6 | 25,1 | 292,5 | 65,3 |
| Assalitore distante | 116,4 | 46,0 | 481,2 | 210,5 |
| Assalitore vicino | 393,1 | 100,5 | 983,1 | 362,8 |
| Apice con corona | 844,4 | 227,9 | 2.125,6 | 591,9 |
| Costruzione della forma finale | 2.570,4 | 659,3 | 5.177,4 | 1.676,5 |
| Costruzione delle forme in galleria | 1.283,3 | 452,0 | 3.108,6 | 1.091,3 |

Per Apice la mediana delle singole serie varia fra 789 e 1.125 µs prima della modifica e fra 212 e 232 µs dopo. La riduzione del 73,0% riguarda la sola posa su questo host. Restano esclusi trasferimento dei buffer, rendering, postproduzione e presentazione. Questa misura non permette di indicare gli FPS o il consumo su iPhone.

## Tempo di permanenza fuori campo

Su 68 risalite e due frequenze teoriche il [programma di controllo](Tools/Budget/README.md) riproduce le [136 osservazioni della base](Docs/geometry-08.csv) e confronta [cinque intervalli](Docs/retention-09.csv), 680 osservazioni. A ogni aggiornamento il livello di dettaglio visibile deve coincidere con quello della 0.8. Al rientro la posa si aggiorna subito. Le colonne in byte indicano il massimo di vertici e indici nascosti durante un aggiornamento. Le creazioni si sommano sulle 68 risalite del profilo.

| Durata | Byte nascosti, alto | Creazioni, alto | Byte nascosti, risparmio | Creazioni, risparmio |
|---|---:|---:|---:|---:|
| 0.8, senza scadenza | 1.717.344 | 705 | 1.207.920 | 538 |
| 0,25 s | 854.448 | 838 | 414.624 | 675 |
| 0,50 s | 1.206.864 | 806 | 517.344 | 643 |
| **1 s** | **1.262.832** | **773** | **620.064** | **610** |
| 2 s | 1.619.184 | 752 | 729.816 | 587 |
| 4 s | 1.619.184 | 717 | 962.520 | 550 |

La durata scelta di un secondo contiene l’aumento delle creazioni entro il 15% in entrambi i profili. Dimezzarla aggiunge 33 costruzioni in ciascun profilo e riduce di altri 55.968 byte il picco nascosto nel profilo alto. A due secondi gran parte del vantaggio nel profilo alto scompare. La scelta va riesaminata in Instruments.

Nel seed 2031 con Getto il profilo alto passa da 20 a 21 creazioni. Il picco totale previsto per vertici e indici scende da 3.074.448 a 2.976.288 byte. Il massimo totale del profilo leggero sulle 68 risalite scende da 2.728.296 a 2.150.952 byte. I picchi delle sole geometrie nascoste diminuiscono rispettivamente del 26,5% e del 48,7%. La stima esclude gli altri elementi della scena, gli array Swift di lavoro e le copie interne di RealityKit.

## Verifiche native e simulazione

La [verifica Apple di a1ef3f3](https://github.com/Cindrime/Genesis/actions/runs/50749418052) ha superato la compilazione Release senza firma per iOS generico e la compilazione Debug del simulatore. Sono passati 127 XCTest in Debug e altrettanti in Release su macOS e Linux. Il confronto binario con 155202c, ripetuto sulla revisione a1ef3f3 compilata da Xcode 16.4 per iOS, ha dato lo stesso esito su Linux. Il simulatore di iPhone 14 Pro Max ha acquisito otto schermate, compresa quella iniziale. Il [filmato e la galleria](Media/Profiles/README.md) mostrano la stessa partita e il ritorno dalla galleria.

Al passo 6.574 il numero di vertici delle sei creature abilitate passa da 23.323 a 19.409. Nel diario resta solo la forma del primo grado con 3.900 vertici. La fotocamera ripristina le sei creature in risparmio, il ritorno al nuoto ripristina i dettagli elevati. Le cinque verifiche su stato fermo confermano che il mondo non avanza. Dopo 181 passi di risalita ci sono 23 unità di biomassa, 24,64 di energia e 57,78 di salute. Confrontati tutti i campi con la cattura XXXL della 0.8 al medesimo passo 6.755. Nessuna differenza.

L’analisi iniziale del rapporto attendeva erroneamente due intestazioni per ogni profilo. Il controllo corretto separa i paragrafi e verifica una singola intestazione, tre percentili e la soglia per ogni profilo. L’esportazione interna e il controllo cromatico della creatura nelle sei viste di gioco sono passati. Il [rapporto del simulatore](Media/Profiles/intervals.txt) contiene numerosi ritardi in entrambi i profili. I 199 e 34 intervalli sono insufficienti per il protocollo su dispositivo. La durata registrata e la temperatura del simulatore non descrivono un iPhone fisico.

La regressione estesa ha superato le verifiche di apertura, la continuità con ricariche, 157.464 pose e 47.385 transizioni evolutive. Il riepilogo delle 108 spedizioni coincide byte per byte con il [riferimento storico](Docs/voyages-07.csv). Rigenerate le 272 rotte con Swift ottimizzato. I due file coincidono byte per byte con le serie [2026–2037](Docs/guide-08.csv) e [2140–2151](Docs/guide-independent-08.csv) della 0.8. Anche l’archivio del seed 2033 coincide.

## Lettore personale

In Chromium sono stati controllati il filmato della 0.9, le sette viste selezionabili e i sei confronti di tempo CPU. Sono passati anche i controlli sui dieci lettori video, sui documenti e sulle larghezze emulate di 390 × 844, 430 × 932 e 932 × 430. Questi controlli riguardano il lettore web. I comandi della partita sono stati pilotati dalla verifica Swift.

## Verifiche aperte

Servono prove su iPhone 14 Pro Max con la build Release, dieci minuti o più per profilo, frequenza di presentazione da Instruments, memoria, energia, temperatura e interruzioni. Verificare anche la condivisione in File del rapporto e della fotografia, la risposta multitocco, l’audio e l’aptica. Nessun obiettivo di FPS è stato convalidato.

# Archivio · 0.8.0

## Che cosa copre il cibo

Nelle [34 risalite](Docs/visibility-07.csv) di riferimento ci sono 10.222 passi con energia inferiore a 15. Il seme più vicino con un tratto libero dalle sorgenti entra nell’inquadratura in tutti questi passi. Otto volte il centro ricade nell’area stimata dei comandi e 1.177 volte dietro la mesh del giocatore. Nel caso 2033 con Vela e mimetismo la seconda situazione si presenta in 406 passi su 771, fino a 194 consecutivi. Un’alternativa supera le maschere in tutti i 771 passi. Il testo per l’energia avrebbe priorità in 574.

Il [modello geometrico](Tools/Ascent/View/README.md) riproduce 932 × 430 punti, la camera inclinata e le pose dell’organismo. Tratta le membrane come opache. Non stima trasparenza, contrasto, occlusione da parte di altre creature o dita. Una freccia accanto alle riserve rimane consultabile anche quando il corpo nasconde il bersaglio.

## Ritorni con e senza la freccia

Ogni prova parte dal medesimo archivio del Santuario. Le tre varianti campionano la direzione ogni 50 ms e applicano il comando immediatamente, oppure con 300 o 600 ms di ritardo. Se il campione corrispondente non ha direzione, si usa il comando della strategia di riferimento. Il pilota continua a risalire e attacca i nemici vicini in tutte le varianti. Il ritardo si applica anche alla scomparsa della freccia, quindi può prolungare una virata. La guida cambia solo le indicazioni. Le decisioni automatiche appartengono allo strumento di verifica.

Ogni riga riassume 34 risalite. Ciascun gruppo ha iniziato 36 spedizioni, due delle quali si sono concluse prima del tratto in esame. Le colonne energia e salute sono le medie al ritorno. I passi a zero sono sommati prima di ciascun comando. La sopravvivenza si misura al decimo minuto di tempo simulato totale con la stessa politica di esplorazione libera dopo il ritorno.

| Campione e ritardo | Esaurimenti | Passi a zero | Semi raccolti | Energia | Salute | Vivi |
|---|---:|---:|---:|---:|---:|---:|
| [2026–2037](Docs/guide-08.csv) senza guida | 9 | 3.287 | 22 | 24,05 | 80,32 | 33 |
| Immediato | 3 | 101 | 73 | 38,09 | 96,25 | 34 |
| 300 ms | 3 | 139 | 83 | 44,00 | 95,74 | 34 |
| 600 ms | 3 | 172 | 92 | 47,26 | 94,13 | 34 |
| [2140–2151](Docs/guide-independent-08.csv) senza guida | 10 | 2.304 | 31 | 23,78 | 81,31 | 34 |
| Immediato | 2 | 22 | 91 | 41,77 | 94,91 | 34 |
| 300 ms | 2 | 38 | 103 | 46,58 | 94,48 | 34 |
| 600 ms | 4 | 91 | 121 | 53,33 | 94,39 | 34 |

Su 68 controlli, in 9 casi l’energia è ancora a zero nella Culla. Tutte le 204 varianti guidate ritornano con almeno 15 energia. La guida si attiva in 47 dei 68 controlli. Nell’esempio 2033, con risposta a 300 ms, l’organismo raggiunge la Culla al passo 7.345 con 79,01 di salute e 21,79 di energia. Nella partita di controllo muore al passo 7.354. Entrambi gli esiti sono coerenti con il gioco in cui l’energia può tornare a salire per raccolta e caccia. I ritardi non sono una raccomandazione di attendere. Il pilota conosce la corrente, usa direzioni precise ed è capace di muoversi mentre attacca e risale.

### Il costo di una deviazione

Per il seed 2145 con Getto il controllo torna con 100 di salute e 6,76 di energia. A 300 ms il pilota torna con 88,11 di salute e 43,94 di energia. È l’unica coppia del secondo campione a perdere salute al ritorno rispetto al controllo. Il [tracciato dei colpi](Docs/guide-damage-2145.csv) conferma un attacco dell’Assalitore da 11,59 e due contrattacchi da 6,30 ciascuno, in parte compensati dalla rigenerazione. La guida esclude le scariche già orientate nella posizione osservata. Non prevede gli attacchi futuri, né decide se attaccare un avversario con spine. Anche il controllo con risposta immediata del primo campione ha un caso di energia inferiore al ritorno, nel seed 2028 con Getto.

## Regressioni e tempi CPU

Su Linux Swift 6.1.2 ha superato 119 XCTest in Debug e 119 in Release. Fra questi ci sono 6 test per la direzione, 4 per le foto e 4 per la galleria. Verificate 272 ricostruzioni della stirpe, corrispondenti a otto famiglie iniziali, due specializzazioni e diciassette stati ciascuna. Verificati 21 abbinamenti fra larghezza disponibile e dimensione del testo per la fotocamera. Le prove Swift controllano gli ingombri previsti.

Superati 128 percorsi iniziali, 157.464 pose, 47.385 transizioni evolutive e la continuità con ricariche. Il CSV delle 108 spedizioni senza cambiamenti al pilota corrisponde byte per byte a [quello della 0.7](Docs/voyages-07.csv). L’archivio 2033 ottenuto dal confronto lungo corrisponde al file usato dal simulatore.

Le [tre serie CPU](Docs/presentation-cost-08.csv) usano il compilatore Swift ottimizzato su Linux. Le mediane delle mediane valgono 1,7 µs per cercare un seme, 1,2 µs per ricostruire un antenato e 1,05 ms per costruire la geometria dettagliata nelle diciassette tappe. La geometria finale da sola richiede 2,11 ms e una sua posa 0,77 ms. I valori escludono SwiftUI, trasferimenti a Metal, materiali, GPU e presentazione del fotogramma. Non permettono di stimare gli FPS su iPhone.

## Confronti in app

La [prima esecuzione Apple](https://github.com/Cindrime/Genesis/actions/runs/50741356241) su 243b43b ha superato i 119 XCTest in Debug e in Release su macOS, la build Release per iOS generico senza firma e la build Debug del simulatore con Xcode 16.4. Il simulatore di iPhone 14 Pro Max ha acquisito 16 schermate per ciascuna delle categorie Large, XXXL e Accessibility Medium. Il controllo della categoria usata da UIKit distingue i tre casi.

- La chiusura forzata della prima partita è avvenuta al 24,07%, 25,60% e 26,99% della muta finale. Dopo il riavvio il mondo conserva i 16 gradi nello stesso ordine, il DNA e le 15 unità di biomassa. La galleria verifica gli stati 0, 1, 5, 9 e 16. Consultazione, fotografia e apertura del laboratorio lasciano invariati sia il mondo in memoria sia il salvataggio.
- Le tre foto hanno un soggetto ciano nella regione centrale. Il [JPEG originale](Media/Presentation/photograph.jpg) della prova Large è identico al file esportato dalla vista RealityKit. Il controllo visivo conferma che griglia e comandi restano fuori dalla foto. La prova non include il pannello Condividi di iOS.
- **Controllo visivo fallito nella prima esecuzione.** La freccia copriva le barre e la prima categoria di accessibilità troncava l’avviso dell’Antico. La verifica automatica aggiunta in [check.py](Tools/Ascent/check.py) rileva il fulmine arancione coperto nella prima schermata Large.

La [prova successiva](https://github.com/Cindrime/Genesis/actions/runs/50743486595) ha superato la compilazione e i test Swift. Il simulatore ha acquisito tre schermate prima di superare il limite di tempo. La registrazione è iniziata 0,95 s dopo la schermata finale, quando il comando di arresto era già stato inviato. L’esecuzione intermedia ec838af con limiti di tempo distinti è stata sostituita da 176c447. Ora lo script attende la conferma di avvio e limita anche la chiusura del processo. Le cinque prove locali di `bash Tools/record-test.sh` coprono partenza ritardata, mancato avvio, nessuna conferma, file assente e processo che ignora l’arresto.

La [ripetizione su 176c447](https://github.com/Cindrime/Genesis/actions/runs/50746006880) ha superato i 119 test in ciascuna configurazione, entrambe le compilazioni e le nove acquisizioni del simulatore. Nelle tre immagini di partenza il cuore, il fulmine e la freccia occupano righe distinte. La lettura a vista conferma il testo completo «L’Antico · Resta fuori» con il tempo residuo. Il controllo cromatico trova il segnalatore verde su 24 righe in ogni formato e su zero righe dopo la raccolta. Nelle 15 immagini della galleria il soggetto è visibile e l’area ciano delle due ultime forme supera del 50% quella della prima. È una verifica specifica per questa stirpe.

L’esempio di risalita carica lo stato del seed 2033 al passo 6.574, continua a risalire e attende 18 passi prima di seguire il suggerimento in ogni passo, senza scatto né attacco. Il protocollo differisce dalla serie delle 272 rotte. Al passo 6.754 la profondità passa da 164,20 a 128,20 m, la biomassa da 19 a 23, l’energia da 0 a 24,73 e la salute da 57,16 a 57,74. La seconda acquisizione XXXL termina al passo 6.755 con energia 24,64 e salute 57,78. Il simulatore può elaborare più passi prima della verifica successiva. Dopo avere applicato lo stesso comando per un solo passo al salvataggio precedente, i due mondi coincidono in ogni campo. Gli altri due confronti coincidono già al passo 6.754.

Nel lettore personale sono stati verificati i due filmati, tredici immagini, l’accesso alle 272 osservazioni e l’apertura dei documenti. Le larghezze sono state controllate in Chromium con formati emulati 390 × 844, 430 × 932 e 932 × 430.

[Filmati e schermate](Media/Presentation/README.md) · [Stirpe](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/History.mp4) · [Risalita](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/Ascent.mp4)

I comandi del simulatore sono automatici. Restano da verificare su iPhone i gesti, la lettura in movimento, l’uscita in File, il suono e l’aptica, le prestazioni, la memoria e i consumi.

## Base per le prestazioni della 0.9

Due esecuzioni del [modello della geometria](Tools/Budget/README.md) hanno riprodotto i valori di arrivo delle 68 risalite di controllo. La seconda aggiunge il conteggio del protagonista e conferma gli altri campi della prima. Si parte con geometrie da costruire nel Santuario. Le [136 osservazioni](Docs/geometry-08.csv) contano il lavoro previsto da OceanRenderer con 60 aggiornamenti o 30 aggiornamenti al secondo, in assenza di ritardi.

| Misura sulle 68 risalite | Dettaglio alto | Risparmio |
|---|---:|---:|
| Aggiornamenti simulati | 52.428 | 26.180 |
| Creazioni di geometria | 705 | 538 |
| Di cui per cambio di solo dettaglio | 166 | 0 |
| Pose di creature | 106.797 | 63.996 |
| Vertici copiati durante le pose | 649.654.993 | 318.849.198 |
| Quota del protagonista | 79,26% | 80,64% |
| Picco di vertici in un aggiornamento | 36.554 | 26.683 |
| Picco di byte per vertici e indici trattenuti | 3.074.448 | 2.728.296 |

Il picco di geometrie trattenute nel profilo alto riguarda il seed 2031 con Getto. Il massimo di vertici nascosti e relativi indici nella stessa risalita è 1.717.344 byte. Il modello non misura la memoria effettiva del processo. Le scritture iniziali sovrascritte dalla prima posa pesano meno dello 0,5% delle copie previste in entrambi i profili.

### Prove isolate sulla disposizione dei dati

Le [quattro coppie per alternativa](Docs/layout-08.csv) alternano l’ordine della misura su Linux. Le mediane dei tempi mediani per la posa completa passano da 0,828 a 2,615 ms usando sei Float contigui per posizione e normale con UV nello stesso buffer. Con due vettori SIMD e UV separati passano da 0,834 a 0,862 ms. La seconda variante ridurrebbe da 48 a 32 i byte dinamici per vertice, ma aumenta anche il tempo mediano di costruzione della galleria da 1,201 a 1,487 ms. I checksum dei campioni coincidono. Le prove non includono il trasferimento verso Metal, la verifica esaustiva delle superfici o gli effetti sul consumo. Entrambe le varianti restano fuori dall’app.

# Archivio · 0.7.0

## Che cosa anticipa il colore

Il [riferimento 0.6](Docs/titan-signals-06.csv) mostrava l’Antico con il bordo rosso per 1.320 passi, di cui 666 senza impulso attivo. Nella [0.7](Docs/titan-signals-07.csv) il rosso copre 360 passi, tutti attivi. Il primo contatto possibile al centro fisso passa dal passo 1 al passo 186. I cinque impulsi hanno ciascuno 132 passi di preavviso e 72 di attività. La misura controlla il canale di intensità inviato allo shader. La capacità di riconoscere il segnale con le dita sullo schermo richiede il telefono.

## Prove di reazione

Tools/Titans/Response usa il comando di nuoto del gioco. Un organismo ad Apice ha doppio carapace, velocità iniziale laterale di 0,6 e 90 punti energia. Si variano otto orientamenti, due fasi di corrente e due versi di fuga. I ritardi dalla comparsa vanno da 0 a 6 s ogni 250 ms. La virata si arresta a sette unità di spostamento e la corrente continua ad agire. Sono attivi inerzia, metabolismo, sorgenti e temperatura. Cibo e fauna sono rimossi. Si conta l’ingresso del centro nel campo attivo prima del passo di nuoto, anche se la rigenerazione nasconde un danno minimo.

| Incontri interamente fuori dal campo offensivo, su 800 | [0.6](Docs/titan-response-06.csv) | [Prima prova](Docs/titan-response-15.csv) | [0.7](Docs/titan-response-22.csv) |
|---|---:|---:|---:|
| Antico | 0 | 244 | 287 |
| Divoratore | 626 | 626 | 626 |
| Leviatano | 470 | 470 | 470 |
| Madre delle Spore | 800 | 800 | 800 |

In ciascuna serie si aggiungono 16 casi passivi per specie. La Madre rimane inoffensiva e nelle prove senza comandi produce in media 16,26 punti energia in più rispetto allo stesso ambiente privo di titano. Il Leviatano intercetta tutte le 16 creature passive, il Divoratore 13. L’Antico intercetta tutte le 16, inizialmente al passo zero della prova, poi al 166 e infine al 185. L’indice zero è il primo passo con il titano in scena.

Le due serie nuove aggiungono nove ritardi dopo il primo richiamo per l’Antico e il Divoratore. Il comando è applicato al passo successivo ai passi neutri prescritti. A 300 ms il giocatore evita il primo Antico in 24 prove su 32, la taratura finale in 32. A 600 ms si passa da 14 a 30. Sono cambiati sia il preavviso, da 1,5 a 2,2 s, sia la durata attiva, da circa 1,85 a 1,2 s. Nel caso finale rimangono due contatti di uno e quattro passi a 600 ms. Per il Divoratore si evitano tutti i 32 contatti a entrambi i ritardi.

In totale 3.264 + 3.840 + 3.840 = 10.944 prove. Per 1.088 di esse è stata eseguita una seconda partita con cinque passaggi attraverso l’archivio. Le verifiche non hanno trovato differenze nello stato finale, nel conteggio delle esposizioni o nella sequenza degli eventi sonori. Una nuova esecuzione di Tools/Titans/compare.sh su Linux ha prodotto cinque CSV identici byte per byte a quelli archiviati.

## Regressioni e un decesso aggiuntivo

Swift 6.1.2 su Linux ha superato 105 XCTest in Debug e 105 in Release. Il test iniziale degli avvisi aveva un’etichetta di parametro errata. Dopo il cambio dei tempi anche la previsione di quiete a 4,65 s era errata. Ora il test distingue 4,45 s in quiete da 4,65 s in preparazione. Verificati anche 128 percorsi iniziali, 157.464 pose anatomiche, 47.385 transizioni evolutive e la continuità con ricariche.

Nelle [108 spedizioni](Docs/voyages-07.csv), 35 su 36 raggiungono Apice, 34 ritornano e 33 sopravvivono per dieci minuti. Nella [0.6](Docs/voyages-06.csv) le sopravvivenze erano 34. La strategia Vela e mimetismo nel seed 2033 ritorna al passo 7.345 con 1,56 salute e zero energia. Un Assalitore dà il colpo fatale al passo 7.354. Il [tracciato](Docs/return-2033.csv) mostra che la posizione entra nella mira solo due passi prima del colpo. Richiedere uno scatto al ritorno non ha effetto a energia zero. Su 24 direzioni e una prova a riposo, 17 superano il passo 7.354 e nessuna resiste altri due secondi con comando fisso.

Sei [varianti di risalita](Docs/forage-2033.csv) partono dal medesimo stato nel Santuario e seguono il cibo più vicino per tempi diversi, poi cercano di ritornare verso il punto di partenza. Con raccolta per due secondi, l’organismo raggiunge la Culla allo stesso passo con 80,27 salute e 20,37 energia. Tutte le cinque varianti con raccolta superano i primi due secondi dopo il ritorno. Il campione riguarda un solo seed e l’automatismo conosce l’intera mappa.

### Energia durante la risalita

Per [34 risalite](Docs/ascents-07.csv) su 36 spedizioni, il controllo aggiunto a Tools/Survey osserva i passi prima del comando senza modificare la rotta. Due spedizioni non raggiungono il tratto di risalita. La ripetizione del nucleo 648c947 conferma i 36 esiti originali e riproduce il CSV delle risalite byte per byte.

In 20 risalite l’energia scende sotto 15, in 9 tocca zero e in 5 è ancora a zero al ritorno. In 10 delle 20 non viene raccolto cibo durante la risalita. Nei 10.222 passi sotto soglia, almeno un seme è entro il raggio sensoriale e raggiungibile in linea retta lasciando un margine di 0,25 unità oltre il raggio delle sorgenti. Il segnale misura solo la geometria all’istante del passo. Il seme può trovarsi fuori dall’inquadratura, muoversi o essere conteso. Il calcolo non considera né la corrente né i nemici sulla rotta.

Per Vela e mimetismo nel seed 2033 il giocatore affronta tutti i 771 passi con riserve esaurite. A ogni passo esiste almeno un seme che soddisfa il criterio. Le colonne firstLow e firstEmpty usano indici da zero e −1 se la soglia non è stata osservata.

## Simulatore e immagini

La [sessione Apple su 648c947](https://github.com/Cindrime/Genesis/actions/runs/50738593985) ha superato 105 test in Debug e 105 in Release su macOS. Xcode 16.4 ha compilato la configurazione Release iOS senza firma e quella Debug per il simulatore di iPhone 14 Pro Max. Tutti gli 11 controlli dei Titani sono passati, compresi gli avvisi simultanei, il ripristino degli stati di partenza e le due risposte all’onda.

[Restando al centro](Media/Titans/Stay.mp4) la salute scende sotto 99. [Nuotando a destra](Media/Titans/Escape.mp4) dopo 300 ms dalla ripresa la salute rimane a 100 mentre l’onda è ancora attiva. In entrambe le catture iniziali l’avviso mostra 2,1 s. La verifica automatica inizia al passo 771. La ripresa parte dal passo 605.

Ho controllato le [dieci schermate e le due sequenze](Media/Titans/README.md). Al centro l’animale turchese copre una parte dell’Antico. Restano leggibili il bordo e il timer. La coppia di avvisi lascia visibili sia il conto alla rovescia sia l’invito alla schivata laterale. Il controllo a 920 × 424 in Tools/Titans/frames.py conta 349 pixel rosa nel secondo avviso e zero nello stesso riquadro di controllo. A sinistra si contano 1.126 pixel rossi nel campo dopo la schivata e zero nella prova passiva. I conteggi dipendono dalla codifica e dalla riduzione FFmpeg. Il controllo non misura la percezione del giocatore.

FFmpeg ha decodificato per intero le due clip. Il fermo per la cattura è visibile soprattutto alla fine. I 30 fotogrammi al secondo sono il formato di consegna. I richiami [dell’Antico](Media/Titans/Ancient.wav) e [del Divoratore](Media/Titans/Lunge.wav) contengono rispettivamente 49.392 e 30.429 campioni PCM mono a 44,1 kHz. Servono ancora prove sul telefono per volume, sincronizzazione aptica, precisione dei comandi e prestazioni.

Nel lettore personale, Chromium ha riprodotto i due filmati e i due richiami. Verificate cinque coppie di immagini, 27 valori dei tempi di risposta, le sezioni precedenti e gli ingombri a 390 × 844, 430 × 932 e 932 × 430. Il test usa formati mobili emulati. Safari su iPhone resta da verificare.

# Archivio · 0.6.0

## Effetto degli urti

Prima delle modifiche ho riprodotto i tre decessi dopo il ritorno della strategia Vela e mimetismo della 0.5. I seed 2028 e 2030 terminavano ai passi 8.541 e 8.234 per le spine. Il seed 2037 terminava al passo 7.847 per una sorgente. I tre risultati con il nucleo 95cadd3 coincidono con [le partite archiviate](Docs/voyages-04-05.csv) e con la [diagnosi del danno fatale](Docs/final-hit-05.csv).

A 0, 48, 90, 132 e 174 m il giocatore rimane senza comandi. Prima di ogni passo vengono ripristinate salute ed energia. Ogni campione contiene 12 seed per quota, 1.800 passi per scena, 108.000 osservazioni del giocatore. La misura indipendente usa la somma delle proiezioni di due ellissi di semiassi 0,50 e 0,835 in unità di taglia. Un rapporto distanza/somma sotto 1 indica contatto, sotto 0,75 indica sovrapposizione profonda. I passi multipli contano almeno due vicini in contatto. Il test misura il piano dei mantelli, senza classificare code, pinne e occlusioni in prospettiva.

| Prova | Passi in contatto | Profondi | Multipli |
|---|---:|---:|---:|
| [0.5 · 2026–2037](Docs/contact-05.csv) | 52.376 | 45.885 | 14.478 |
| [Prima separazione e spine](Docs/contact-first.csv) | 2.344 | 0 | 589 |
| [0.6 · 2026–2037](Docs/contact-06.csv) | 1.022 | 0 | 92 |
| [0.5 · 4026–4037](Docs/holdout-05.csv) | 62.706 | 56.994 | 16.205 |
| [0.6 · 4026–4037](Docs/holdout-06.csv) | 1.676 | 0 | 13 |

Al passo 1.800 del seed 2026 i rapporti minimi a 48 e 132 m passano da 0,609 e 0,685 a 1,001 e 1,000 arrotondati. Sono due simulazioni dalla stessa condizione iniziale. Il moto della fauna, la scelta delle prede e la fotocamera cambiano. Le immagini del simulatore e le misure Linux possono divergere.

## Finestra di risposta alla scarica

La prova imposta una larva a 2,6 unità con l’Assalitore già in mira. Varia il ritardo da 0 a 33 passi, il verso laterale, 24 orientamenti e l’uso dello scatto. Ogni geometria della scarica è stata provata in 3.264 condizioni. A 33 passi il comando arriva dopo il colpo. L’ultima finestra di 160 ms di protezione dello scatto può evitare un danno anche restando dentro il fascio.

| Ritardo | [Scatto con il primo fascio](Docs/dodge-wide.csv) | [Nuoto corretto](Docs/dodge-06.csv) | [Scatto corretto](Docs/dodge-06.csv) |
|---|---:|---:|---:|
| 0 ms | 48 | 48 | 48 |
| 200 ms | 0 | 48 | 48 |
| 300 ms | 0 | 42 | 48 |
| 383 ms | 0 | 5 | 48 |
| 400 ms | 48 | 3 | 48 |
| 550 ms | 0 | 0 | 0 |

Sono riportate le prove senza danno su 48 per cella. Con coseno limite 0,70 il vecchio fascio colpiva sempre tra i passi 8 e 23, prima dell’immunità tardiva. Dopo avere confrontato sette aperture, la soglia 0,99 ha eliminato il vuoto nello scenario fermo. L’asse resta bloccato per 550 ms. Due test XCTest fissano i bordi e la risposta sui due lati. La ripresa da archivio è verificata dopo 18 passi di preparazione, compreso un bersaglio secondario.

In altre [2.160 prove con inerzia](Docs/inertia-06.csv), lo stick rimane libero per 300 ms. La larva parte a cinque velocità laterali da tre distanze diverse. A 3,4 unità, invertire una velocità iniziale di 3 con lo scatto evita il danno 30 volte su 48. Seguendo il moto iniziale lo evita 48 volte su 48. A 2,6 unità e velocità iniziale nulla, il nuovo strumento riproduce gli stessi esiti della tabella.

## Sopravvivenza dopo il ritorno

Le strategie seguono una mappa nota e scattano sopra la soglia di energia prevista dallo strumento. Queste prove misurano il comportamento degli automatismi. Il gioco umano richiede una verifica a parte.

| Codice | Apice | Ritorno | Dieci minuti | Dieci minuti, seed 6026–6037 |
|---|---:|---:|---:|---:|
| [0.5](Docs/voyages-04-05.csv) | 32 | 26 | 23 | 26 |
| [Prima separazione, attacco immediato](Docs/voyages-first.csv) | 27 | 20 | 19 | non eseguito |
| [Primo fascio](Docs/voyages-wide.csv) | 33 | 31 | 29 | 33 |
| [Fascio finale](Docs/voyages-06.csv) | 35 | 34 | 34 | 31 |

Ciascuna colonna usa 36 partite. La prima regressione ha mostrato 11 decessi per attacco dell’Assalitore su 17. Dopo la correzione i tre casi del 2028, 2030 e 2037 arrivano a dieci minuti. Restano due sconfitte, una per energia e una per spine.

Nelle [108 spedizioni aggiuntive](Docs/expeditions-6026.csv) le tre strategie della 0.6 sopravvivono 12, 12 e 7 volte su 12. Vela e mimetismo perdono due volte per le spine, due per energia, una per attacco dell’Assalitore. La revisione finale ha due sopravvivenze in meno del primo fascio su questo campione. Il risultato dei tempi di risposta è più netto di quello sulla difficoltà complessiva.

## Compilazione e regressione

Linux con Swift 6.1.2 ha completato 98 XCTest in Debug e 98 in Release senza errori. La prima compilazione della regressione ha rivelato due tipi Census con lo stesso nome. Corretto lo strumento offline in eb7cc0f. Nella prova successiva il seed 2149 produceva tre unità di biomassa per uno spostamento della larva causato da un altro organismo. La precedenza nella Culla in 7d87065 ha ripristinato il quarto seme. Nella regressione finale i 128 percorsi di apertura terminano con almeno quattro unità e salute piena al sesto secondo. Il test segue una sola direzione di nuoto.

Tools/regression.sh ha superato i controlli sulle spedizioni, la continuità con ricariche, 8.748 anatomie per profilo, 157.464 pose complessive e 47.385 transizioni evolutive. Superati anche i controlli su 111 innesti e 21.534 pose campionate.

## App iOS e verifica visiva

[Contatti iniziali](https://github.com/Cindrime/Genesis/actions/runs/50734865629) · [Primo fascio](https://github.com/Cindrime/Genesis/actions/runs/50735852040) · [Schivata a 300 ms](https://github.com/Cindrime/Genesis/actions/runs/50736560048) · [Galleria](Media/Predation/README.md)

Le tre verifiche Apple sono riuscite. Sulla revisione 37f7859 Xcode 16.4 ha completato la build iOS Release senza firma e quella Debug per il simulatore di iPhone 14 Pro Max. Su macOS sono passati 98 test in Debug e 98 in Release. Il simulatore ha controllato le due quote, la perdita di salute senza risposta, la schivata dopo 300 ms a salute piena, le due posizioni termiche, il diverso rischio ruotando il Guardiano e la causa della sconfitta dopo un morso reale.

Le catture sono state ispezionate singolarmente. A 48 m il giocatore è sul bordo del banco, ancora parzialmente coperto da alcune appendici. A 132 m il nucleo è visibile sopra l’altro organismo. Tools/Contact/frames.py riduce le immagini a 920 × 424 e misura campioni di colore. Nella regione centrale di 160 × 160 i pixel turchesi passano da 1.119 a 1.560 nella Foresta e da 1.766 a 2.612 nell’Abisso. La tinta di altre creature e lo zoom possono alterare questi valori. Sul pulsante di attacco i pixel ambra passano da 0 a 725 mostrando il fianco. Nella regione della barra salute i pixel rossi passano da 390 dopo il colpo a 465 con la schivata.

Il [filmato della schivata](Media/Predation/Evade.mp4) contiene 251 fotogrammi in 8,37 s. Il [contrattacco](Media/Predation/Counter.mp4) ne contiene 137 in 4,57 s e comincia appena dopo l’impatto. Entrambi sono stati decodificati integralmente. Il [montaggio](Media/Predation/Predation.mp4) di 314 fotogrammi mostra le schermate precedenti, le azioni a metà velocità e taglia le attese. Le durate includono gli effetti della registrazione e non stimano le prestazioni.

Nel lettore personale Chromium con emulazione touch ha riprodotto i tre video di predazione e aperto sei coppie di immagini. Il cursore ha restituito tutti i 102 valori previsti dai CSV. I 13 pannelli della guida si aprono senza eccedere le larghezze di 390, 430 e 932 px. Ricontrollati anche i capitoli, 17 immagini della galleria precedente, 400 valori delle popolazioni e 85 posizioni dei percorsi. Safari su iPhone rimane da verificare.

Restano aperte le prove su iPhone fisico, compresi comandi simultanei, tempi di risposta percepiti, fluidità, consumi, memoria, audio, aptica e temperatura.

# Archivio · 0.5.0

## Cinque habitat

[Misure iniziali](Docs/population-04.csv) · [Misure dopo la taratura](Docs/population-05.csv) · [Confronto delle spedizioni](Docs/voyages-04-05.csv)

Il nucleo Swift è stato eseguito su Linux x86_64 con Swift 6.1.2. Per ciascuna versione sono state simulate 60 comunità, cioè cinque profondità per i seed da 2026 a 2037. Ogni sessione dura 7.200 passi e usa lo stesso osservatore in deriva senza attacchi, con energia e salute ripristinate a ogni passo. Ai secondi 0, 30, 60, 90 e 120 l’archivio viene scritto, riletto e confrontato byte per byte prima di continuare. Una seconda esecuzione della 0.5 ha riprodotto esattamente le 300 righe.

| Quota | Stirpi 0.4 | Stirpi 0.5 | Tratto locale | Gradi 0.4 | Gradi 0.5 |
|---|---:|---:|---|---:|---:|
| 0 m | 8,17 | 8,08 | Nessuno | — | — |
| 48 m | 7,92 | 8,58 | Mimetismo | 12,25 | 25,92 |
| 90 m | 7,08 | 8,33 | Carapace | 5,83 | 13,00 |
| 132 m | 8,42 | 9,17 | Sensori | 5,25 | 13,58 |
| 174 m | 9,50 | 9,08 | Pinne | 4,17 | 12,50 |

Le colonne sono medie a 120 secondi. I gradi sono la somma degli incrementi rispetto al DNA di base degli animali vivi. L’Atlante in gioco conta i portatori una sola volta per organo. Il numero di stirpi comprende i nuovi fondatori. L’indice inverso di Simpson è il quadrato del numero di animali vivi diviso per la somma dei quadrati delle dimensioni delle singole stirpi. Un valore maggiore indica meno concentrazione in poche famiglie. La media delle 60 prove passa da 6,80 a 7,18. Le stirpi vive passano da 8,22 a 8,65, con una lieve diminuzione nella Culla e nel Santuario.

La prima taratura della 0.5 con il 30% di tentativi locali e 0,045 punti per grado aggiungeva in media 39,42 gradi di mimetismo nella Foresta contro 4,50 per tutti gli altri tratti insieme. Si è scesi al 12% e 0,03 punti. Nella stessa prova ora si osservano 25,92 gradi di mimetismo e 11,67 degli altri tratti. Questi 12 seed per quota sono usati anche per tarare il sistema. Le medie descrivono gli scenari ripetuti.

## Verifica su 60 scenari indipendenti dalla taratura

[Altri seed nella 0.4](Docs/population-holdout-04.csv) · [Gli stessi nella 0.5](Docs/population-holdout-05.csv)

Con la taratura fissata si è ripetuto l’esperimento su 12 seed nuovi da 4026 a 4037 per ciascuna quota. Tra 0.4 e 0.5 il numero medio di stirpi sale da 8,23 a 8,78 e l’indice medio da 6,84 a 7,25. Quest’ultimo migliora in 38 coppie di partite, resta uguale in una e diminuisce in 21. Crescono in media tutti e quattro i tratti favoriti nel proprio habitat. Il mimetismo nella Foresta passa da 11,00 a 25,42 gradi, il carapace nelle Fosse da 6,42 a 18,83, i sensori nell’Abisso da 2,58 a 11,25 e le pinne nel Santuario da 3,25 a 13,17.

Il lettore mobile emulato ha verificato 400 valori aggregati dei due campioni, oltre a riproduzione, navigazione e larghezza su tre formati. Corretto un simbolo mancante sostituendolo con un tracciato vettoriale e assegnato un collegamento diretto alla sezione Ecologia. Restano da provare apertura e comandi in Safari su iPhone.

## Risposta a pressioni alternate

[Trenta combinazioni di specie e ambiente](Docs/pressure.csv). Il test mirato ha seguito 32 stirpi per ognuna delle sei specie e dei cinque habitat per 96 generazioni, cioè 92.160 discendenti. Ogni blocco di dodici generazioni impone due esposizioni elettriche massime, due inseguimenti massimi e otto nascite senza queste pressioni. Tutte le 7.680 verifiche dopo la seconda esposizione hanno raggiunto il 70% di isolamento. In tutti i 7.680 controlli dopo la coppia di inseguimenti il discendente aveva pinne o mimetismo sopra il livello innato. Rispettati i due spazi accessori, le soglie di isolamento e la discendenza. È una prova forzata dello stesso donatore per ciascuna nascita, separata dalla competizione tra famiglie.

## Gioco completo e regressioni

80 test XCTest superati in Debug e 80 in Release su Linux. Confermati i casi di riavvio, la perdita dell’isolamento quando un grado di carapace viene sostituito, i limiti dei genomi e la distinzione tra sensori innati e acquisiti. Una prova iniziale della deriva silenziosa falliva con l’Assalitore a distanza 1,4, già dentro la soglia di contatto di 1,64. Ora verifica entrambi i lati della soglia per due specie, a distanza di 0,02 dal limite, e il ritorno alla visibilità con la ripresa della spinta.

Le sei tabelle di regressione hanno superato i controlli di coerenza. Tre sono identiche alle precedenti, comprese le 128 aperture, 157.464 pose e 47.385 transizioni. Le spedizioni usano un giocatore automatico che conosce la mappa. La salute e l’energia seguono le normali regole di gioco.

| Risultato su 12 prove per strategia | Pinne e spine | Corazza | Vela e mimetismo | Totale su 36 |
|---|---:|---:|---:|---:|
| Apice 0.4 → 0.5 | 10 → 11 | 12 → 12 | 9 → 9 | 31 → 32 |
| Ritorno 0.4 → 0.5 | 9 → 7 | 12 → 11 | 6 → 8 | 27 → 26 |
| Dieci minuti 0.4 → 0.5 | 9 → 7 | 12 → 11 | 5 → 5 | 26 → 23 |

Il calo nella prova lunga riguarda soprattutto pinne e spine. La variante Vela guadagna due ritorni ma tre dei suoi otto sopravvissuti al viaggio muoiono dopo il ritorno. Il pilota automatico non usa sistematicamente la deriva silenziosa. La tabella non determina da sola la difficoltà per una persona.

### Origine del danno fatale

[0.4](Docs/final-hit-04.csv) · [0.5](Docs/final-hit-05.csv)

Lo strumento `Tools/Population/finalHit.py` compila una copia temporanea che registra il punto di chiamata della funzione di danno. Ogni riga dei 72 riepiloghi di fine partita coincide con l’archivio della prova lunga. Dopo il ritorno anche la copia ricaricata deve terminare nello stesso passo con la stessa causa. Nella prima prova diagnostica le istruzioni aggiunte spostavano le righe nel file temporaneo. Lo strumento ha interrotto l’esportazione. Corretto il problema preservando la numerazione delle righe, poi ripetute tutte le partite.

| Ultimo danno subito | 0.4 | 0.5 |
|---|---:|---:|
| Attacco diretto | 6 | 4 |
| Contrattacco delle spine | 1 | 2 |
| Energia esaurita | 2 | 3 |
| Temperatura o compressione | 1 | 0 |
| Divoratore | 0 | 2 |
| Sorgente | 0 | 2 |

Dei tre decessi dopo il ritorno nella 0.5, due seguono il contrattacco delle spine e uno il contatto con una sorgente. Questo identifica l’ultimo evento di danno. Per capire se il pericolo fosse evitabile servono dati sui segnali e sulle azioni precedenti. Il confronto non giustifica da solo un aumento generale della salute.

## App iOS e verifica dell’Atlante

[Prima prova](https://github.com/Cindrime/Genesis/actions/runs/50731254920) · [Ripetizione](https://github.com/Cindrime/Genesis/actions/runs/50732284396) · [Immagini e metodo](Media/Population/README.md) · [Filmato](Media/Population/FirstDive.mp4)

Nelle due sessioni Xcode 16.4 ha completato la compilazione Release senza firma e la build Debug del simulatore. Su macOS si sono conclusi senza errori 80 test in Debug e 80 in Release in ciascuna sessione. Il filmato della prima sessione è stato decodificato integralmente dopo la conversione, 600 fotogrammi in 20 secondi, senza audio. L’acquisizione include soste automatiche. Le diverse durate osservate tra le due sessioni non sono utilizzabili come misura della fluidità su iPhone.

In 35dc5f7 la griglia disponeva tre barre sulla prima riga e una sola sulla seconda. Le due schermate dell’Atlante avevano lo stesso fondale perché la prova metteva in pausa la partita prima che venisse disegnata la nuova scena. In bee485c la griglia mostra due colonne nel formato esaminato e la prova visualizza l’habitat in modalità foto prima di aprire l’Atlante. I due file CSV dei conteggi sono identici fra le acquisizioni. Il simulatore ha confrontato il censimento corrente con quello ricaricato dopo il salvataggio.

| Ambiente | Vivi | Stirpi | Arrivi | Generazione | Pinne | Mimetismo | Sensori | Carapace |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Foresta a 48 m | 30 | 11 | 79 | 4 | 4 | 7 | 3 | 3 |
| Abisso a 132 m | 31 | 19 | 52 | 3 | 2 | 8 | 1 | 1 |

Le otto lunghezze misurate con `python3 Tools/Population/checkMeters.py` corrispondono ai conteggi dei portatori con errore inferiore a 1,4 pixel a 920 × 424. Il controllo rifiuta la prima griglia. Nel lettore mobile emulato funzionano i quattro capitoli del nuovo filmato, le due coppie di immagini, i filmati precedenti e i pannelli della guida.

**Problema aperto.** Nelle due prove in modalità foto diverse sagome coprono la larva in deriva. Verificare collisioni, posizione della camera e possibilità di fuga nella 0.6. I comandi automatici non collaudano le gesture reali. Mancano ancora prove di prestazioni, audio, aptica, energia e temperatura sul dispositivo fisico.

# Archivio · 0.4.0

## Anteprime e movimento

Swift 6.1.2 su Linux x86_64 ha eseguito 72 XCTest in Debug e gli stessi 72 in Release, senza fallimenti. L’ultima esecuzione include il controllo della rotazione a 96 intervalli per 15 coppie di orientamenti iniziali e finali. Le prove del laboratorio coprono prezzi, fondi insufficienti, salvataggio invariato, scorrimento in entrambe le direzioni, selezione massima, identità fra anatomia prevista e acquisto, corone e taglia iniziale per entrambe le specializzazioni.

La regressione estesa ha restituito sei tabelle identiche byte per byte alla 0.3. Comprende le aperture, gli arrivi ad Apice, i ritorni, le sessioni estese, la matrice anatomica e le transizioni. La modifica successiva all’interpolazione dell’angolo è coperta da XCTest. La regressione numerica non usa la camera né l’angolo della muta.

### Prova delle due specializzazioni

[96 righe di confronto](Docs/fin-trials.csv) · [Due tracciati da 85 campioni ciascuno](Docs/fin-paths.csv)

Pinne di secondo grado, seed 2026, partenza al centro, correnti attive e assenza di altri animali e di cibo. Ciascuna prova usa due copie distinte della partita. La prima scatta al primo passo. La seconda nuota per 36 passi e vira di 90° senza scatto. Si ripete su 24 direzioni a intervalli di 15°, in senso orario e antiorario. Le due varianti di virata condividono la prova di scatto nella medesima direzione.

| Misura mediana | Getto | Vela |
|---|---:|---:|
| Avanzamento nella direzione dello scatto dopo 20 passi | 4,290 | 2,878 |
| Energia consumata nei 20 passi | 21,49 | 21,07 |
| Passi per entrare entro 10° dal nuovo comando | 12 | 8 |
| Avanzamento residuo lungo la direzione precedente | 0,418 | 0,246 |

Getto ha superato Vela nello scatto in tutte le direzioni. Vela ha raggiunto prima la soglia nella virata in tutte le 48 coppie. La soglia usa la velocità controllata dell’animale. Lo spostamento comprende anche le correnti. Il tempo è quello simulato a passi fissi di 1/60 s. Il protocollo esclude il tempo di risposta del touch e il disegno su schermo.

### Laboratorio e ripresa nel simulatore

[Workflow Apple 50729238988](https://github.com/Cindrime/Genesis/actions/runs/50729238988) · [Immagini e metodo](Media/Metamorphosis/README.md) · [Getto](Media/Metamorphosis/Jet.mp4) · [Vela](Media/Metamorphosis/Sail.mp4)

Alla revisione 366a60a, Xcode 16.4 ha completato la compilazione Release per iOS generico senza firma e quella Debug per il simulatore di iPhone 14 Pro Max. Il pacchetto Swift su macOS ha superato 72 test in Debug e 72 in Release. Il simulatore ha poi eseguito il percorso `Tools/simulator.sh --fins`.

- In laboratorio il tempo resta fermo al passo zero con 32 unità e un grado di pinne. Le immagini mostrano la forma iniziale, la crescita al 50% e le due forme finali. Le etichette sono leggibili nel formato osservato.
- Dopo la conferma il gioco torna al nuoto in entrambi i casi. Una nuova istanza rilegge dal disco il ramo scelto, la forma adulta e 21 unità. Nelle immagini successive in acqua il contatore mostra 22.
- In una sessione separata la sedicesima mutazione viene salvata al passo 240, con 1,1954063 secondi residui su 1,6. Dopo la chiusura del processo il menu indica il 25% e mostra ancora la crisalide. Alla ripresa sono visibili il corpo in crescita e infine la forma di Apice con l’impronta delle pinne.

Entrambi i file H.264 si decodificano interamente. Il controllo `python3 -B Tools/checkFins.py` esamina le immagini e ricampiona i filmati a 20 Hz. Nei 114 campioni di Getto e nei 289 di Vela rileva in ordine il pulsante del laboratorio, la trasformazione e il ritorno della barra salute. L’area ciano in acqua è di 1.401 pixel per Getto e 2.344 per Vela nel ritaglio normalizzato. Le pose e le impostazioni grafiche sono differenti. Il colore è un indicatore di regressione per queste immagini specifiche, non una misura anatomica.

**Errore corretto nel test.** Il controllo dei riflessi usato in acqua ha segnalato un falso negativo sul menu scuro. Il controllo dedicato osserva i bordi superiore e sinistro dell’involucro e la zona centrale. Riconosce il nuovo menu e rifiuta il riferimento della 0.3 che anticipava la forma adulta. Superata anche la serie precedente con `python3 Tools/checkImages.py`.

**Lettore personale.** In Chromium emulato sono passati il cambio fra i filmati, la riproduzione, la navigazione fra capitoli e la verifica delle larghezze a 390 × 844, 430 × 932 e 932 × 430. Controllati anche 85 punti del grafico con i due tracciati. Resta da provare Safari su iPhone.

**Limiti.** Il simulatore mostra attese, specialmente nel video Vela. Le riprese documentano aspetto e sequenza. Non misurano il frame rate né il ritardo dei comandi. Mancano ancora prove su iPhone fisico per trasparenza, reattività del cursore, multi-touch, audio, aptica, prestazioni e consumi.

# Archivio · 0.3.0

## Nucleo e app iOS

| Revisione | Procedura | Esito |
|---|---|---|
| 373244a | [Prima prova profonda sul simulatore](https://github.com/Cindrime/Genesis/actions/runs/50725201900) | 62/62 per configurazione. Build e acquisizione di cinque scene di incontro, muta e otto corone. Individuati problemi di inquadratura e selezione |
| 34c919c | Linux x86_64, Swift 6.1.2 e [macOS, Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50726194226) | 66/66 XCTest in Debug e 66/66 in Release su entrambi. Compilazione iOS Release senza firma su macOS |
| 3bf4f30 | [macOS, Xcode 16.4 e simulatore di iPhone 14 Pro Max](https://github.com/Cindrime/Genesis/actions/runs/50726488309) | 66/66 per configurazione, build Release iOS e simulatore Debug. Quindici immagini di gioco oltre al menu |
| ef4d129 | Linux x86_64, Swift 6.1.2 | 68/68 in Debug e 68/68 in Release. Inclusi 256 ripristini dopo gli acquisti fra otto stirpi, due percorsi delle pinne e sedici gradi, più i casi senza cronologia |
| ef4d129 | [Xcode 16.4 e simulatore di iPhone 14 Pro Max](https://github.com/Cindrime/Genesis/actions/runs/50727673708) | 68/68 in Debug e 68/68 in Release. Build iOS Release senza firma e simulatore Debug. Chiusura e riapertura del processo riuscite |

I sette casi aggiunti coprono l’area di danno a ±0,1% dal bordo, la previsione del moto, la continuità del colore, la posizione delle punte su una preda ruotata, il passaggio da un fianco all’altro, il rilascio, l’archiviazione e i limiti di tensione. La prima prova su CPU con preda dietro mostrava i tentacoli attraverso il corpo. Dopo la correzione della curva i bracci passano ai lati nella [sequenza di 24 fotogrammi](Media/Depth/Grasp.mp4). Il contatto è calcolato sul mantello ellittico. Restano da verificare le compenetrazioni con appendici di altre specie.

### Regressione su Linux

- 128 aperture su 128 con salute piena e biomassa sufficiente al sesto secondo, con lo stesso itinerario.
- 31 arrivi ad Apice, 27 ritorni e 26 sopravvivenze fino al decimo minuto su 36 prove per traguardo. Tutti i 1.214 ripristini dopo il ritorno concordano con il percorso continuo.
- Quattro tabelle identiche byte per byte ai risultati precedenti per nascita, Apice, ritorno e geometria. Nel [quinto confronto](Docs/endless-grasp.csv) con la [0.2](Docs/endless-cradle.csv) cambia solo la dimensione massima di cinque salvataggi, con aumenti tra 19 e 39 byte. Picco osservato di 21.012 byte.
- 157.464 pose di corpi base verificate. Controllo aggiuntivo di [47.385 transizioni](Docs/molts.csv) e 21.534 pose di innesti separati. Dopo la revisione ef4d129 è stato ripetuto Tools/regression.sh con tutti e sei i controlli in un’unica esecuzione. Le sei tabelle risultano identiche byte per byte a quelle delle prove precedenti della 0.3. I conteggi misurano copertura geometrica, senza fornire dati sulle prestazioni del dispositivo.

### Schermate e difetti

Il simulatore alla revisione [3bf4f30](https://github.com/Cindrime/Genesis/actions/runs/50726488309) mostra tutte le corone con il primo organo selezionato. Il testo ingrandito resta leggibile nella posa con i tentacoli. Il bordo inferiore del velo si avvicina al suggerimento, ora su fondo scuro. Il colore del fondale cambia e le istruzioni restano leggibili nei cinque stati di incontro provati. Sono scene predisposte, con il tempo di gioco sospeso ai punti di cattura.

L’onda iniziale nascondeva il centro della crisalide. Dopo avere svuotato il centro dell’onda, il corpo risultava ancora invisibile. Le due immagini difettose nella [galleria di controllo](Media/Depth/README.md) sono conservate come casi negativi. Tools/checkImages.py rileva zero pixel chiari o caldi nella porzione centrale di entrambe. Il criterio è locale e dipende dai pigmenti, dall’esposizione e dall’inquadratura. È affiancato dall’ispezione visiva.

Nella prova di riavvio ef4d129 il file JSON scritto prima della chiusura contiene il passo 240, la cronologia di sedici mutazioni e il 26,03% di crescita. Il nuovo processo ha riconosciuto il primo organo, l’ultima mutazione e il progresso entro la finestra attesa. Il menu mostra la forma adulta, poi Continua riprende la muta. Nella [sequenza nativa](Media/Depth/README.md) il corpo risulta visibile prima della chiusura, dopo il ripristino, durante l’apertura e nel nuoto. Il controllo sulle quattro immagini restituisce 2.152, 1.208, 1.302 e 905 pixel chiari o caldi, contro zero nei due casi difettosi. Le pose distinte non garantiscono la continuità fra tutti i fotogrammi. La prova guida Game direttamente e usa un salvataggio esplicito, senza simulare i tocchi o una chiusura imprevista prima di scrivere il file.

La [crescita comparata](Media/Depth/Crowns.mp4) contiene 210 fotogrammi a 30 fps. Ogni fotogramma avanza di un sessantesimo di secondo. Sono stati esaminati gli istanti 0, 42, 84 e 196 e verificati i limiti di proiezione per tutti i vertici. Lo strumento usa le stesse geometrie Swift dell’app, con un rasterizzatore diagnostico opaco e una rotazione contenuta per confrontare le sagome.

### Costi Swift su Linux

Tre ripetizioni con Swift 6.1.2 ottimizzato su Linux x86_64 [durante la regressione](Docs/cost-concurrent.csv) e altre tre [a regressione terminata](Docs/cost-sequential.csv). Ogni ripetizione scarta 30 campioni iniziali. Le somme di controllo coincidono fra le sei serie. Le cifre sotto sono in millisecondi e si riferiscono alla seconda serie.

| Operazione | Campioni per ripetizione | Mediana delle mediane | P95 più alto |
|---|---:|---:|---:|
| Un passo del mondo | 600 | 0,017 | 0,075 |
| Posa del nuovo nato | 600 | 0,082 | 0,179 |
| Posa del predatore distante | 600 | 0,117 | 0,355 |
| Posa dello stesso predatore vicino | 600 | 0,338 | 1,162 |
| Posa ad Apice con Ali di marea | 600 | 0,784 | 3,003 |
| Creazione dell’anatomia completa | 120 | 2,134 | 3,696 |
| Codifica JSON in memoria | 300 | 1,036 | 3,277 |
| Ripristino JSON in memoria | 300 | 0,820 | 2,165 |

Il predatore passa da 6.792 a 2.049 vertici. Nel campione sequenziale la mediana delle mediane della posa scende di circa il 65%. Durante la regressione il p95 della creazione dell’anatomia completa ha raggiunto 15,947 ms. La forte variabilità del carico condiviso impedisce di trasferire queste cifre al telefono. Su iPhone controllare in particolare i picchi alla creazione della mesh e le copie dei vertici, poi la durata del salvataggio effettivo con scrittura su disco.

# Archivio · 0.2.0

## Esiti riproducibili

Le configurazioni Debug e Release eseguono gli stessi casi XCTest. I campioni di gioco automatico sono separati dai test unitari. Non è stato eseguito alcun test su iPhone fisico.

| Revisione | Ambiente e procedura | Risultato osservato |
|---|---|---|
| a985172 | [Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50720455330) | Prima compilazione iOS Release senza firma sul ramo, inclusi gli shader |
| 88f6f56 | [macOS e simulatore di iPhone 14 Pro Max](https://github.com/Cindrime/Genesis/actions/runs/50720830017) | 52/52 in ciascuna configurazione. Build iOS, avvio Debug e tre schermate riusciti |
| 4b83c41 | [macOS, Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50721885561) | 56/56 in ciascuna configurazione e compilazione Release iOS senza firma |
| 3e4e84b | Linux x86_64, Swift 6.1.2, Tools/check.sh | 57/57 in ciascuna configurazione, sintassi App e progetto pbx validi. Xcode assente in locale |
| 3e4e84b | [Xcode 16.4 e simulatore di iPhone 14 Pro Max](https://github.com/Cindrime/Genesis/actions/runs/50722444944) | 57/57 in ciascuna configurazione. Build iOS, sei schermate, mutazione e rilettura del salvataggio riuscite |
| 178d688 | Linux x86_64, Swift 6.1.2 | 59/59 in Debug e 59/59 in Release. App analizzata sintatticamente |
| 178d688 | [macOS e Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50724051255) | 59/59 in Debug e 59/59 in Release. Compilazione iOS senza firma riuscita |
| 3972201 | [macOS e Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50724455213) | 59/59 in Debug e 59/59 in Release. Compilazione iOS senza firma riuscita dopo il cambio del pannello |

Le prove includono migrazione da un salvataggio reale 0.1, ripetibilità della simulazione, vincoli anatomici, combattimento, selezione, costo delle mutazioni, riavvio del ciclo, effetti delle profondità, quattro titani, ritorno, audio sintetizzato, joystick, profilo energetico e conteggio degli intervalli del display link. La compilazione senza firma non consente l'installazione diretta sul telefono.

## Ispezione visiva e correzione della Culla

[Menu iniziale](Media/Simulator/FirstPass/origin.png) · [Nuoto iniziale](Media/Simulator/FirstPass/swim.png) · [Laboratorio iniziale](Media/Simulator/FirstPass/lab.png). Prima acquisizione in Debug, revisione 88f6f56. I tre PNG di simctl sono stati orientati in orizzontale. La rotazione inversa restituisce i pixel originali. SwiftUI e la scena 3D risultano visibili. Nel menu la fascia scura terminava bruscamente. Durante il nuoto un predatore copriva il giocatore, già sotto metà salute. Il tempo di attesa dello screenshot lasciava proseguire la simulazione. La seconda procedura ferma l'avanzamento ai punti di cattura.

Per isolare il problema in gioco, Tools/Hatch usa 128 seed da 2026 a 2153. Lo stick punta in alto per 120 passi e poi rimane neutro per 240 passi. I conteggi si riferiscono alla singola lettura al sesto secondo e non coprono traiettorie differenti.

| Stato al sesto secondo | [Prima](Docs/hatch-before.csv) | [Dopo](Docs/hatch-after.csv) |
|---|---:|---:|
| Salute sotto 100 | 80 | 0 |
| Meno di 4 biomasse | 7 | 0 |
| Cacciatore vivo a meno di 1,6 unità | 68 | 0 |
| Morti | 0 | 0 |

La scia iniziale riserva quattro semi e dissuade i cacciatori vicini. La prova unitaria controlla anche pausa tramite archivio, acquisto, uscita dalla zona, attacco e scadenza. Nessun bonus di salute applicato.

### Seconda acquisizione nativa

[Nuoto](Media/Simulator/swim.png) · [Laboratorio](Media/Simulator/lab.png) · [Muta](Media/Simulator/molt.png) · [Pinne](Media/Simulator/fins.png) · [Diario](Media/Simulator/journal.png) · [Menu](Media/Simulator/origin.png)

La revisione 3e4e84b avvia un simulatore temporaneo e pilota Game da una classe compilata solo in Debug per simulatore. Nella Culla si osservano il personaggio libero al centro e cinque unità di biomassa a salute piena. Il laboratorio ne spende quattro. Nel diario appare un grado di pinne. Una seconda istanza di Game ha riletto dal file locale la cronologia e il passo alla pausa. Questa prova non simula tocchi UIKit né un riavvio del processo. La fascia del menu copre ora l'altezza dello schermo. La temperatura e la pressione si leggono con più difficoltà se un predatore luminoso passa sotto i numeri. Il pannello più scuro introdotto in 3972201 è stato poi osservato nelle schermate di profondità della 0.3.

La [registrazione di simctl](Media/Simulator/FirstMolt.mp4) è un estratto senza audio a velocità originale. Dalla sorgente di circa 46,09 s, orientata in orizzontale e ricodificata a 1560 × 720, sono stati conservati gli intervalli 0–16 e 26,5–30,5 s. Le pause di acquisizione sono state accorciate. I 30 fps del contenitore indicano il formato di esportazione.

## Bilanciamento e continuità

Tools/Survey usa i seed 2026–2037 per ciascuna strategia. Il giocatore automatico conosce le posizioni del mondo e sceglie un ordine di sviluppo fisso. I tempi riportano la mediana delle sole partite riuscite in secondi simulati a 60 passi/s. Sono esclusi tempi di scelta e transizioni della UI.

| Strategia | [Apice](Docs/apex-cradle.csv) | Tempo | [Ritorno alla Culla](Docs/return-cradle.csv) | Tempo |
|---|---:|---:|---:|---:|
| 0 · Mista | 10/12 | 52,0 s | 9/12 | 124,9 s |
| 1 · Corazzata | 12/12 | 78,7 s | 12/12 | 151,1 s |
| 2 · Furtiva | 9/12 | 54,1 s | 6/12 | 126,4 s |

Nel [primo confronto](Docs/balance-0.2.csv) arrivavano ad Apice rispettivamente 10, 12 e 8 organismi. Introducendo il ritorno dopo quattro incontri, i risultati sono passati da [8, 12 e 0](Docs/return-baseline.csv) a [8, 12 e 5](Docs/return-drift.csv) con Deriva silenziosa e poi a 9, 12 e 6 con la Culla. I primi due percorsi sono rimasti identici durante il confronto isolato della deriva. La variante corazzata beneficia molto delle regole del bot. Restano da confrontare durata, rischio e comprensione dei comandi con giocatori umani.

## Prova della modalità libera

Su 36 partite, 27 hanno raggiunto il traguardo e 26 hanno poi raggiunto dieci minuti simulati con sedici gradi acquisiti. La creatura furtiva del seed 2031 è morta dopo il traguardo. In modalità libera la strategia sceglie sempre il grado meno costoso e resta in superficie. Questo favorisce la convergenza anatomica e suggerisce di riesaminare i vantaggi della specializzazione a lungo termine.

Per ogni ritorno il programma ha diviso la simulazione in due copie. La copia di riferimento è proseguita in memoria. L'altra è stata ricaricata a ogni multiplo di 600 passi e alla morte. Il confronto include gli eventi a ogni passo, gli acquisti, la rappresentazione JSON ordinata a ogni controllo e il risultato permanente del viaggio. In [1.214 ripristini](Docs/endless-cradle.csv) dopo il ritorno non sono emerse divergenze. Il salvataggio più grande osservato in questi controlli è di 20.974 byte. Il test esclude il filesystem dell'app e la sospensione del processo iOS.

La ripetizione con Tools/regression.sh su Linux ha confermato i risultati delle esecuzioni singole. I cinque CSV coincidono byte per byte.

## Matrice anatomica

Sono stati generati tutti i 6.561 vettori di gradi possibili, più una seconda forma per i 2.187 vettori con pinne di secondo grado. Per ciascuna delle 8.748 anatomie sono state controllate nove pose a metà gesto, con flessione alternata e ferita durante il colpo subito, sia da vicino sia da lontano. In [157.464 pose](Docs/morphology-cradle.csv) nessun indice fuori intervallo, posizione non finita, normale fuori tolleranza 0,001 sul quadrato della lunghezza, UV non valido o vertice oltre i limiti locali ±4. Massimi osservati per singola creatura di 12.942 vertici e 22.964 triangoli da vicino, 3.934 vertici e 6.260 triangoli da lontano. Il test non misura tempi di presentazione né esclude intersezioni fra parti.

### Riproduzione

Eseguire `./Tools/check.sh` e `./Tools/regression.sh` dalla radice con Bash, Swift e Python 3. Il secondo script crea gli eseguibili e cinque CSV in una cartella temporanea, poi controlla la copertura e la coerenza dei risultati. Le differenze di piattaforma nei calcoli in virgola mobile possono cambiare le traiettorie. Il confronto di continuità avviene sulla stessa piattaforma. Per la parte nativa eseguire `./Tools/simulator.sh` con Xcode e un runtime iOS 18 o successivo.

### Impronte al sedicesimo grado

Dopo la prova di continuità sono state aggiunte otto varianti in base al primo organo. Il test aggiuntivo copre 8 impronte × 2 rami delle pinne × 2 livelli di dettaglio × 9 movimenti. Verificati anche la memoria del primo organo e il caso senza cronologia. [Tavola ispezionata](Media/Impronte.png) con pinne Getto, opaca su CPU. La scena nativa con le corone è ancora da osservare. Gli otto profili hanno identità visiva distinta, mentre a sedici gradi le statistiche di base convergono.

## Errori intermedi risolti

- Le antenne a ventaglio nella prima iterazione superavano il limite di 4.500 vertici semplificati con 4.558 vertici in entrambi i rami. Ridotte da otto a sei estremità, sono rientrate nella soglia senza allentare il test.

- Un controllo del veleno confondeva la risposta immediata delle spine con l'attacco del bersaglio paralizzato. Le asserzioni separano le due cause.
- Il primo test della deriva usava un predatore di rango inferiore alla preda. Falliva la prova di contatto, mentre l'assenza di danno a distanza da sola non dimostrava alcunché. Ora il test usa un assalitore di rango 4 con un controllo positivo sulla creatura in movimento.

## Filmato diagnostico

[Living Abyss](Media/LivingAbyss.mp4) contiene 1566 fotogrammi a 20 fps, 78,30 secondi, H.264 960 × 540 e AAC. Registrato prima della modifica alla Culla. Il seed 2026 ha raggiunto il nono grado all'indice di passo 4007 con otto catture e 100 salute. Il replay mostra la successiva discesa fino a 164 m e i quattro titani. Termina prima della risalita. La geometria e il suono provengono dal codice Swift. La proiezione su CPU e l'interfaccia diagnostica sono specifiche del replay.

## Lettore di prova

Il lettore personale esterno al gioco è stato provato in Chromium senza interfaccia a 390 × 844, 430 × 932 e 932 × 430. Entrambi i video si avviano, il capitolo Leviatano si apre, il primo video si interrompe all’avvio del secondo e le tredici sezioni della guida si espandono senza allargare la pagina. Le richieste parziali hanno restituito il codice 206 e il tipo video/mp4. I file ricevuti localmente coincidono con gli originali serviti. Safari e accesso dal telefono fisico restano da provare.

## Da verificare su iPhone 14 Pro Max

- Sessione offline firmata localmente, avvio e ripristino dopo chiusura del processo, entrambi i versi orizzontali, Dynamic Island e caratteri ingranditi.
- Tocchi simultanei, rilascio del joystick con menu aperto, interruzione durante la carica e la muta, foto ed esportazione, audio in modalità silenziosa e interruzioni, risposta aptica.
- Leggibilità di caccia e ferite, innesti in movimento, ombre e ordine delle membrane trasparenti, passaggio di quota e anticipazione degli attacchi dei titani.
- Almeno dieci minuti per profilo in Release con strumenti Apple, stato termico iniziale e finale, carico CPU/GPU, memoria, energia, fotogrammi presentati e persi, intervalli mediani e p95. Confrontare con 16,67 e 33,33 ms. Le misure interne sono intervalli CADisplayLink. Nessuna certificazione di 60 o 30 fps.

---

# Archivio storico delle verifiche 0.1.0

Ambiente Linux x86_64 Debian 13, Swift 6.1.2. Script Tools/check.sh. La suite XCTest è la stessa nelle due configurazioni. Il messaggio separato di Swift Testing su zero test riguarda un altro runner.

| Verifica | Esito |
|---|---|
| swift test | 14 superati, 0 falliti |
| swift test -c release | 14 superati, 0 falliti |
| swiftc -frontend -parse App/*.swift | Sintassi valida, senza type checking Apple |
| plutil sul project.pbxproj | Sintassi valida |
| Rasterizzatore diagnostico Swift | Eseguito, H.264 1280 × 480, 180 fotogrammi, 6 s. Campioni visivi esaminati |
| Sintesi Swift | 7 segnali distinti per durata, con campioni finiti e ampiezza entro i limiti. WAV mono 44,1 kHz, 8,19 s |
| Xcode, compilatore Metal, simulatore e hardware Apple | Non disponibili |

Geometry verifica indici, deformazione e posa nei nove stati. Interactions copre crescita, normali, velocità, visibilità, fuga, scarica, trazione, spine, corazza e metabolismo. Ocean verifica ripristino ripetibile, alimentazione, caccia, morte, costi e progressione. Endurance esercita cinque seed fino a 1200 passi ciascuno, salvataggi non validi e soglie. Waves controlla potenza media, picchi e estremi dei campioni.

## Difetti trovati

Con la prima economia il bot raggiungeva Apice senza catture. Sono state introdotte soglie e costi crescenti. Due esecuzioni intermedie hanno fallito la progressione con morte prima del traguardo. Sono cambiati sia il comportamento di fuga e la protezione dai colpi sia la strategia del bot con scatti. Nell'ultima prova, seed 2026, il bot ha raggiunto il nono grado all'indice di passo 3974, con otto catture e 100 salute. Il bot conosce tutte le posizioni dei semi. Questa prova non misura la durata o la difficoltà per una persona.

Il primo video mostrava sovrapposizioni e appendici prossime al bordo. Sono stati corretti il piano degli anelli, alcuni punti di innesto e la scala della proiezione diagnostica. Restano da verificare compenetrazione e trasparenza in movimento in RealityKit.

## Protocollo su iPhone 14 Pro Max

- Avviare offline in entrambi i versi orizzontali. Verificare zone sicure, joystick e attacco simultanei, scatto, laboratorio, rotazione e ritorno dal background.
- Verificare salvataggio, ripristino dopo chiusura, preferenze, morte e rinascita. Provare audio in modalità silenziosa e interruzioni. Controllare intensità aptica e segnalazione del danno.
- Acquisire in Release almeno dieci minuti per profilo, inclusi alta densità di animali, elettrociti e mutazioni ad Apice. Registrare versione iOS, stato termico iniziale e finale, intervallo mediano e p95 dei frame, frame persi, CPU/GPU, memoria e consumo con Instruments e Metal System Trace. Confrontare con 16,67 e 33,33 ms. Nessun FPS reale misurato.

## Replay completo

Tools/Replay usa lo stesso World.step del gioco, lo stesso seed e la strategia di testNaturalRun. Il primo abbattimento avviene al fotogramma 215, Predominio al 383 e Apice al 903. Il controllo finale richiede nove avanzamenti e otto catture. Il filmato verificato ha 963 fotogrammi a 20 fps (48,15 secondi), video H.264 960 × 540 e audio AAC. Il frame rate del filmato è una scelta di esportazione e non misura le prestazioni iPhone.
