# Verifiche di Living Abyss · 0.2.0 in sviluppo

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

La revisione 3e4e84b avvia un simulatore temporaneo e pilota Game da una classe compilata solo in Debug per simulatore. Nella Culla si osservano il personaggio libero al centro e cinque unità di biomassa a salute piena. Il laboratorio ne spende quattro. Nel diario appare un grado di pinne. Una seconda istanza di Game ha riletto dal file locale la cronologia e il passo alla pausa. Questa prova non simula tocchi UIKit né un riavvio del processo. La fascia del menu copre ora l'altezza dello schermo. La temperatura e la pressione si leggono con più difficoltà se un predatore luminoso passa sotto i numeri. Il pannello più scuro introdotto in 3972201 deve ancora essere osservato in esecuzione.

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
