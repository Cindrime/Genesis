# Architettura

## Esodo · 2.1

- `World.chapter` deriva la tappa da DNA, incontri, ritorno, riva attiva o sospesa e schiuse. Il valore ordinale corrisponde al numero di tappe superate. Mantenerne l’ordine per la compatibilità economica. `Mastery` conta gli eventi di gioco. La registrazione di un traguardo satura al limite e spegne il tracciamento. I requisiti del laboratorio e della simulazione leggono entrambi `requiredKills`.
- `World.pearls` deriva da tappe e prove concluse meno spese validate. `Game.redeem` persiste una copia contenente il pagamento e il recupero prima di applicarla. Le dosi acquistate, vinte e scambiate condividono il recupero limitato alla capacità residua. Solo la vittoria in un minigioco può ricevere la maggiorazione permanente.
- `Clutch` vive in Shore. Umidità e presidio si sospendono in mare. La mappa, il suggerimento e la convalida usano gli stessi siti. `ShoreStage` usa il corion e i sepali procedurali con i materiali Metal del nido, un guscio riutilizzato e al massimo due rosette. Lo stato grafico viene ricostruito ai cambi di dettaglio.
- L’archivio v2 accetta i campi opzionali assenti nei vecchi salvataggi. Una stirpe eredita DNA, non prove o spese. `CollectionBook` vive nelle preferenze locali, separato da StoreKit. I pigmenti cambiano solo il materiale della creatura principale. `ExodusCheck` esiste soltanto in Debug sul simulatore.

## Verifica grafica dei gesti

In 37d2644 l’opzione GENESIS_COMPACT=1 di Tools/Release/journey.sh passa al compilatore la condizione omonima per eseguire la suite dei gesti con lo stesso rapporto di riduzione dei capitoli. Nella build Release del simulatore questa opzione imposta la dimensione della vista senza aggiungere argomenti diagnostici al prodotto. La condizione è circoscritta alla destinazione simulatore. Il test in coda non ha avuto accesso a un Mac. Il test precedente della suite dei gesti con grafica su CPU resta documentato [separatamente](Media/Awakening/Journey/README.md).

## Prima posa e prove sul simulatore

OceanRenderer prepara la gerarchia prima di ancorarla alla scena. L’aggiunta avviene soltanto dopo la prima composizione riuscita, quando anche il blocco differito di PoseBatch ha inviato i trasferimenti. La vista in attesa è un riferimento debole. Il fondale mantiene il proprio colore. Le 62 colonie compaiono alla prima immersione. Un confronto dei quattro valori del materiale evita di riassegnare parametri invariati.

Sui simulatori Debug ci sono tre controlli distinti. NativeControl isola materiali e geometrie in singoli lanci. NativePortrait aspetta la lettura di una posa prima di cambiare quella successiva. In una normale sessione dei capitoli, GENESIS_COMPACT=1 riduce le due dimensioni della vista RealityKit a un terzo e la ingrandisce sotto il livello SwiftUI. Usa il codice di rendering ordinario. Il rapporto e l’interfaccia restano quelli del telefono. L’opzione si applica solo alla cattura dei capitoli e non entra nel prodotto iPhoneOS. È indipendente da GENESIS_REFERENCE, che seleziona la rappresentazione Swift su CPU.

Gli script della sessione e delle prove touch usano [lo stesso selettore](Tools/Release/runtime.py) per GENESIS_RUNTIME. Le tracce delle pose 1, 2, 10 e 30 e della richiesta e risposta di ARView.snapshot permettono di distinguere i passaggi. Quando simctl restituisce il PID, le nuove acquisizioni cercano il rapporto di quel processo. Il [protocollo di ripresa dell’organismo](Media/Awakening/Portrait/README.md) conserva i CSV delle pose e dei margini.

## Diagnostica dei capitoli e dose assimilata

Su iOS Simulator con GENESIS_REFERENCE, ReferenceView produce un’immagine da 640 × 296. Ogni capitolo mantiene la stessa preparazione di gioco della prova RealityKit. Le asserzioni di scena dipendono dal renderer. La camera del nido usa BroodMesh.gallery e un campo visivo verticale di 49°. La diagnosi Swift legge i vertici di Anatomy, le traiettorie, le posizioni degli organi e le transizioni degli schermi. Le prove ordinarie continuano a verificare ModelEntity, materiali e uniformi. Il confronto delle immagini non sostituisce il controllo GPU.

In App/Reference, Family usa slot negativi per distinguere le anteprime di genitori ed embrioni dagli animali nella partita. Conditions legge correnti, lanterne e stato delle colonie senza modificare il mondo. Il sistema di mira legge gli stessi HuntSignal che informano l’attacco. Il campo si allarga in presenza del titano. Nei report il prefisso renderer=SwiftCPU distingue il percorso diagnostico.

Il Vivaio calcola il recupero sui valori della creatura in pausa. Game.harvest salva una copia insieme al registro delle dosi prima di aggiornare lo schermo. Solo dopo la riuscita compare il riepilogo. Cambiando varietà o avviando una prova si cancella il riepilogo. Le transazioni verificate restano separate dalla partita.

## Due percorsi di rappresentazione nel collaudo

L’app usa normalmente RealityKit e Metal. La configurazione esplicita GENESIS_REFERENCE è limitata al simulatore. Permette di collaudare la logica della prima partita e di Awakening quando la macchina virtuale Intel si arresta dentro ARView.init. App/Reference condivide il rasterizzatore Swift con Tools/Playback. ReferenceView converte i fotogrammi RGB in un’immagine di UIKit. La simulazione riceve i comandi e aggiorna la scena durante l’esecuzione. Il lettore MP4 non fa parte dell’app.

Con questa opzione restano da verificare separatamente il rendering RealityKit, i materiali e gli shader Metal, la composizione del menu, la fedeltà dei colori, l’acquisizione nativa tramite ARView.snapshot e le scene specifiche dei capitoli da 11 a 19. Il collaudo della riva dichiara il renderer in ogni rapporto. I due percorsi non possono essere usati per confrontare FPS o consumi.

## Awakening · 2.0.0

La partita conserva due comunità. La comunità inattiva è sospesa in un archivio separato per evitare la ricorsione. Shore, LandCycle e LandRoute separano passaggio, bisogni, combattimento, raccolta e guida. Gait pianifica i contatti dei piedi. Amphibian e Locomotion deformano il corpo anche tra due appoggi. ShoreStage compone la riva, i due astri e la telecamera. Il salvataggio contiene la progressione. Il pilota delle prove è disponibile solo in Debug.

## Camera oscura e idrofono · 1.9.0

TitleStage anima la rosetta. FilmRecipe descrive la resa dei colori e l’area di fuoco. FilmSession prepara una prova e un JPEG alla risoluzione di partenza, con annullamento dei calcoli precedenti. Hydrophone prepara il mix direzionale e attenua i fondali durante gli avvisi. [Note audio](Docs/HYDROPHONE.md).

## Province · 1.8.0

Provinces memorizza lo stato locale e i passaggi degli eventi ambientali. ProvinceStage e ProvinceMap condividono la posizione dei territori. La persistenza delle perdite viene verificata con salvataggi e ricariche.

## I patti dei titani · 1.7.0

L’incontro conserva le finestre di vulnerabilità e la ricompensa per specie. CovenantCheck controlla i segnali di pericolo, la zona sicura e l’applicazione degli innesti.

## Il nido · 1.6.0

La partita conserva il mondo alla successione. Il registro conserva otto generazioni precedenti e la galleria costruisce gli esemplari dal patrimonio ereditato. Il recupero dopo la morte è incluso nel controllo del salvataggio.

## Rete trofica · 1.5.0

FoodWeb registra pressione di selezione, disponibilità e cause di perdita. Il prefisso activeFood è condiviso da ricerca, consumo, sonar e rendering. FoodWebSurvey prepara il censimento per l’interfaccia.

## Caccia e lesioni · 1.4.0

Hunt, Trauma e HuntSignals separano presa, lesioni, strategie di attacco e segnali visivi. HuntTrial è compilato solo in Debug per condividere tra XCTest e simulatore sedici scenari di gioco.

## Albero dei tratti · 1.3.0

Genome ricostruisce da una sequenza di innesti validata i tratti attivi, le statistiche e le cinque sinergie. GeneticShapes genera tessuti distinti. La proiezione conserva la partita e la linea ancestrale segue l’ordine degli innesti.

## Vivaio · 1.2.1

Culture.recovery calcola quanto manca a energia e salute e tratta separatamente la parte persa di ogni arto. La schermata del Vivaio e l’assegnazione della dose usano la stessa funzione. L’[esportatore di prova](Tools/Vivaio/README.md) calcola da Swift gli stati di Eco e Corrente per il lettore, senza contatti con StoreKit.

NurseryStore usa StoreKit 2 e accetta solo transazioni verificate del catalogo. Il salvataggio della vita registra il prelievo, il tempo di nuoto e la ricompensa insieme. Il catalogo di prova resta nel target UI. I pagamenti reali sono disabilitati.

## La Faglia · 1.2.0

Trench condivide le quote tra fondale e colonie. ReefStage proietta la vista sul tetto per aprire un varco. La penombra, il banco e la tempesta di PelagicWeather dipendono da tempo e profondità. PelagicStage gestisce scattering, particelle e banco.

## Corpi vivi · 1.1.0

Physiology opzionale conserva fino a cinque cicatrici e le perdite laterali. ArmContact limita la compenetrazione delle braccia localmente, senza modificare gli impulsi fra i corpi. UV1 trasmette i segnali a Lagoon. ChapterCheck coordina prove solo in Debug su simulatore.

Il target iPhone include le cartelle sincronizzate Core e App. SwiftPM compila separatamente Core e i test XCTest. Gli strumenti CLI sono esclusi dall'app.

- World applica gli input a passi fissi di 1/60 s e produce eventi. Il generatore congruenziale a 64 bit appartiene alla partita. Behavior distribuisce le decisioni dei 32 agenti su dodici passi e le opportunità di attacco su sei. Le collisioni sono a coppie, con impulso e inerzia. Prima di ampliare la popolazione misurare il costo quadratico.
- Evolution definisce i gradi e compone i tessuti. Anatomy costruisce anelli lungo curve deformate, triangoli e normali dalle tangenti locali. La posa usa fase, velocità di nuoto per stato, flessione residua e progresso del gesto. Il confronto dei tessuti identifica le nuove strutture da far crescere. Una nuova famiglia richiede aggiornamento delle tabelle, conseguenza simulata, geometria e migrazione del salvataggio.
- OceanRenderer usa ARView in modalità non AR e PerspectiveCamera. Un LowLevelMesh per organismo contiene posizione, normale e coordinate con codice del tessuto, parametro longitudinale e impulso di luce. Il buffer degli indici rimane stabile finché anatomia e dettaglio non cambiano. Gli anelli dipendono dal tessuto. Il mantello usa 28 × 24 intervalli da vicino, 14 × 12 da lontano. Le pose degli altri organismi si aggiornano ogni due o tre fotogrammi. Due soglie evitano cambi continui di dettaglio. Le particelle usano buffer riutilizzabili.
- Lagoon.metal e Abyssal.metal implementano emissione, trasparenza, bordi luminosi, attenuazione in profondità, caustiche, aloni e archi elettrici. La luce morbida è stilizzata nello shader. Le superfici trasparenti richiedono verifica dell'ordine di composizione su GPU.
- Game coordina CADisplayLink, ciclo di vita, autosalvataggio ogni 600 passi, pausa ed evoluzione. Genesis, DiveHUD, GeneLab e Sonar gestiscono i controlli SwiftUI. L'interfaccia legge lo stato della partita. La sintesi a 44,1 kHz è separata dai nodi AVAudioEngine e dagli impulsi UIKit.
- Archive serializza il mondo in JSON versione 2 compatibile in lettura con la versione 1, con stato del generatore, animali e risorse. Scrittura atomica in Documents/ocean-v1.json. UserDefaults conserva le preferenze. Non ci sono servizi remoti.

## Rischi di prestazione

Il lavoro su vertici avviene sulla CPU nel thread principale. Misurare in Release i tempi di simulazione, copia su GPU, rendering e aggiornamenti SwiftUI. Controllare anche il costo di creazione delle mesh, il numero di entità trasparenti, il picco di memoria nelle mutazioni e la temperatura. In caso di costo elevato valutare se spostare la deformazione su GPU conservando la versione Swift di riferimento.

## Living Abyss

- Abyss aggiorna quota, temperatura, pressione e incontri persistenti. Seascape genera i vertici usati da Vistas e dal replay. Plume raggruppa i punti luminosi su mesh dinamiche.
- Combat applica gli effetti sulla propulsione prima dell'integrazione del moto. Ecology usa un flusso casuale dedicato per selezione ed ereditarietà. Expedition registra una singola conclusione del viaggio e lascia proseguire la partita.
- L'archivio mantiene il nome precedente per caricare le vecchie partite e verifica limiti, DNA e coerenza dei dati. Le nuove proprietà opzionali vengono inizializzate al primo utilizzo. Tests/Fixtures/v1.json proviene dal core storico b768ed3 dopo 82 passi e la prima mutazione, seed 2026.
- Il controller audio modula tre tracce sintetizzate più il battito su nodi AVAudioEngine. Il replay usa la stessa logica di mixaggio in mono, con geometrie proiettate via CPU. Non sostituisce le verifiche di trasparenza e compositing su GPU.
- Cadence mantiene due istogrammi fissi di 1001 intervalli in millisecondi, separati per frequenza richiesta. Ignora pause e transizioni fra profili. Mostra la mediana, il 95° percentile e gli intervalli oltre 1,5 periodi. I ritardi di almeno un secondo sono aggregati nell'ultimo intervallo. Lo strumento non misura la presentazione della GPU.
- Il workflow Genesis Apple validation esegue il controllo soltanto su Genesis pubblica, ramo feature/living-abyss. Nessun segreto di firma, caricamento di build o distribuzione. L'automazione del simulatore opera solo in Debug con l'argomento --genesis-check.

## Impronta e compatibilità

Lineage legge il primo elemento della cronologia solo se i sedici gradi sono documentati. Il renderer aggiunge le parti in coda alla lista originale. La comparazione fra i tessuti prima e dopo la muta anima la crescita senza cambiare la topologia durante la posa. La chiave della mesh include l’impronta anche quando il DNA numerico coincide. Il laboratorio e il diario usano la stessa definizione. Nessun campo di salvataggio supplementare.

## Contatti e previsioni

- TitanSignals condivide i raggi con la simulazione, il sonar e la geometria del bordo. La previsione avanza una copia del colosso. La tinta del fondale si interpola nello spazio delle profondità.
- Combat sceglie il bersaglio. World conserva un GripLock opzionale con indice e orientamento iniziale. Archive verifica l’indice al caricamento. I vecchi salvataggi possono omettere il campo. Grasp produce punti locali per Anatomy. OceanRenderer e il replay usano la stessa geometria.
- DeepCheck ripristina stati predisposti attraverso Archive e usa gli stessi comandi del laboratorio. La procedura è inclusa solo per Debug sul simulatore. Tools/simulator.sh aspetta la conferma di ogni posa prima della cattura e rimuove il simulatore temporaneo all’uscita.

## Ripresa della crescita

Quando il renderer entra nella muta, World.growingParts ricostruisce il DNA precedente togliendo il grado dell’ultimo organo registrato. Dal confronto con i tessuti correnti ricava quali regioni far crescere. Funziona anche se la mesh completa era già stata creata per il menu. Senza cronologia o durante la nascita iniziale nessuna appendice viene inventata.

Tools/simulator.sh --restart isola una partita predisposta al sedicesimo innesto, scrive il salvataggio, chiude il processo con simctl e riavvia l’app nello stesso contenitore. Il secondo processo deve ritrovare la muta in corso fra il 24% e il 30%, la cronologia, il passo 240 e la scelta della rigenerazione. Le immagini successive documentano crescita e ritorno al nuoto.

## Costi locali del nucleo Swift

Eseguire `Tools/Cost/run.sh > /tmp/genesis-cost.csv` e poi `python3 Tools/Cost/compare.py /tmp/genesis-cost.csv`. Il programma esegue tre processi consecutivi con Swift ottimizzato. Per ogni operazione scarta i primi 30 campioni, poi calcola mediana e p95 con l’orologio monotono. La colonna vertices riporta il numero di vertici solo per le pose. Il programma di confronto verifica gli stessi conteggi e le somme di controllo per evitare di confrontare operazioni diverse.

La prova comprende la serializzazione in memoria di un mondo al sedicesimo grado, il caricamento, i passi della simulazione e la generazione della mesh completa. I quattro gruppi di posa misurano il nuovo nato, un predatore a due livelli di dettaglio e la forma finale con Ali di marea. Restano esclusi accesso al disco, trasferimento dei vertici, materiali, SwiftUI, audio, presentazione GPU e allocazioni RealityKit.

## Laboratorio reversibile · 0.4

MutationStudy rappresenta la selezione del giocatore. La proprietà illustration di Game è una copia del mondo creata solo al cambio della selezione, del cursore o del ramo delle pinne. Alla frazione zero viene usato il mondo originale. Una copia può rappresentare anche un acquisto ancora bloccato. La copia non viene passata al salvataggio, al motore audio o alla simulazione. Tutte le uscite dal laboratorio la scartano.

MutationStudy.projection e World.evolve condividono la stessa funzione interna per l’innesto. Soltanto evolve controlla e consuma il prezzo, dopo la verifica di salute, disponibilità e soglia di caccia. Game salva l’inizio della trasformazione, l’eventuale pausa e ora anche il termine prima di riprendere la simulazione. All’apertura del menu dopo un’interruzione il renderer ricostruisce i germogli usando la cronologia della partita.

## Selezione · 0.5

`World.reproduce` conta i parenti per stirpe della stessa specie in una prima scansione. Nella seconda sceglie un donatore idoneo. Il costo è lineare nel numero di organismi per sostituzione. `Ecology.offspring` riceve il bioma corrente, conserva il generatore indipendente e limita il DNA a due gradi accessori. Le scelte dipendono dallo stato già salvato. Lo schema di archivio resta alla versione 2.

`Census` deriva i conteggi dal mondo in pausa. Non avanza la simulazione e non introduce dati duplicati nei salvataggi. `PopulationPanel` distingue il numero di portatori dalla somma dei gradi usata in `Tools/Population`. `Animal.concealed(from:)` centralizza la soglia per reazione di fuga, caccia e danno diretto.

## Predazione · 0.6

- Core/Contact.swift proietta due ellissi di semiassi 0,51 e 0,835, moltiplicati per la taglia, lungo la congiungente. Le coppie vengono visitate in ordine stabile, poi il giocatore riceve un secondo passaggio inverso. La correzione è inversamente proporzionale all’area. Limite radiale 22, restituzione normale 0,06, scorrimento tangenziale e flessione secondaria sugli urti rapidi. Nella Culla protetta gli altri organismi cedono il passo alla larva.
- Core/Spines.swift condivide origine, estensione e curvatura della spina con la geometria generata. Due capsule per elemento approssimano la curva nel riferimento del difensore. Il raggio diminuisce verso la punta. La prova impiega la proiezione planare della posa a riposo e la traiettoria verso il mantello. Rimangono fuori dalla prova le oscillazioni istantanee e il contatto fra tutte le superfici triangolate.
- Core/Discharge.swift distribuisce le decisioni dei predatori a 10 Hz. Una scarica già avviata avanza a 60 Hz. Il campo facoltativo contiene asse normalizzato e tempo residuo. Un controllo dell’archivio scarta segnali impossibili. Combat.attackTargets filtra portata, occultamento, direzione e rango sia per l’attacco sia per la previsione. OceanRenderer riutilizza i piani di segnalazione e invia a Lagoon.metal centro, angolo e avanzamento. Il limite di 0,99 del coseno è ripetuto nello shader.
- Core/Danger.swift proietta per 420 ms la velocità più la corrente. Il danno dipende dalla posizione effettiva del centro entro 1,48 unità dalla sorgente. Il primo evento fatale fissa Defeat. I campi facoltativi permettono di riaprire le partite precedenti senza ricostruire eventi mai registrati.
- ContactCheck e SimulatorCheck funzionano solo in Debug sul simulatore. La prova dello scatto inserisce il comando al passo 623 dopo il puntamento al passo 605. Il controllo della risposta resta indipendente dal ritmo dei fotogrammi.

## Segnali dei Titani · 0.7

Colossus ricava la fase esclusivamente da specie ed età. Il periodo dell’Antico è 2π / 1,7 s. Si conservano solo i cinque picchi con entrambe le metà dell’onda nell’intervallo di vita. Il profilo è il cubo di un coseno su ±0,6 s dal picco, modulato dall’inviluppo di vita. L’avviso precede l’inizio del profilo di 2,2 s. Il comando fisico applica una spinta proporzionale all’intensità e il danno solo in fase attiva.

TitanSignal distingue nutrimento, quiete, preparazione e attacco. Il quarto parametro di strikeBoundary codifica intensità o avanzamento. L’ampiezza del fronte interno segue il tempo della simulazione e riparte dal progresso salvato. Lo stesso valore di fase governa il sonar, il comando di danno e il messaggio. Il materiale del titano riceve separatamente specie e intensità, con segno negativo durante la contrazione preparatoria.

Il nuovo modello conserva il formato 2 degli archivi. Riaprendo un incontro salvato nella 0.6 l’età è conservata e la fase viene ricalcolata secondo le regole correnti. Per evitare un secondo suono al ripristino il motore confronta le età prima e dopo ciascun passo. Il sintetizzatore scarta una sequenza quando cambia il titano, termina la preparazione o l’app si interrompe.

## Presentazione · 0.8

- **Guida ai semi.** World.seedGuide seleziona il seme più vicino nel raggio sensoriale. A pari distanza conserva l’ordine del mondo. Verifica la distanza del segmento dalle sorgenti, dai cerchi ostili in attesa o in attacco e dalle scariche già orientate. Per le scariche usa una capsula conservativa intorno all’asse. Il raggio è la semilarghezza massima del settore più 0,25 unità. Nessuna rotta viene memorizzata. La guida si sospende in presenza di incoming o ventAlert. Il disco e la freccia usano gli stessi assi. La vista richiama il modello alla cadenza dell’interfaccia, il renderer a ogni disegno. La scelta può differire per pochi passi al cambio di bersaglio.
- **Rendering.** OceanRenderer riutilizza un piano trasparente per i tre petali Metal. La posizione verticale condivide l’oscillazione del seme. Il piano si disattiva nelle modalità diverse dal nuoto e quando la guida è disattivata o non ha un bersaglio.
- **Diario.** World.ancestor ricostruisce una copia da un prefisso della cronologia con i gradi e la specializzazione originali. Verifica la corrispondenza tra ogni grado, ordine e percorso delle pinne. Sostituisce nella copia solo la posa del giocatore e i dati incompatibili con l’anteprima. La vista usa l’inquadratura del laboratorio. I comandi di acquisto richiedono la schermata del laboratorio. Game.save serializza sempre il mondo giocato.
- **Foto.** PhotoPose definisce l’orbita e lo zoom relativi all’orientamento della creatura. La composizione SwiftUI è esterna ad ARView. Ogni richiesta di snapshot ha un UUID. La risposta è valida una sola volta e scade dopo otto secondi. Una cancellazione, l’uscita o lo scollegamento della vista invalidano l’UUID. PhotoVault scrive un JPEG per scatto con sostituzione atomica. All’inizializzazione elimina solo le foto temporanee riconosciute più vecchie di un giorno. L’archivio del gioco resta alla versione 2.

## Geometrie, visibilità e cadenza · 0.9

Anatomy prealloca la topologia in base al numero di anelli e lati di ciascun tessuto. Ogni posa prende in prestito il buffer mutabile per la durata di una singola closure. I puntatori restano nella closure e nessun vertice viene aggiunto o rimosso al suo interno. Per una superficie con N intervalli e M lati ci sono (N + 1) × M vertici. Ai poli si usa la tangente, negli anelli interni si leggono le due sezioni adiacenti. La differenza laterale conserva il punto precedente e chiude l’anello sul primo. Il [confronto binario](Tools/PoseCheck/README.md) verifica la rappresentazione Float di ogni attributo in entrambe le configurazioni.

SkinWindow conserva la decisione di dettaglio anche dopo aver rimosso una mesh nascosta. In dettaglio alto si entra sotto 3,65 unità e si esce da 4,65 in su. Il profilo leggero mantiene dettagliato il solo protagonista. Il primo aggiornamento dopo il rientro aggiorna subito la posa. Dopo un secondo fuori campo, durante il quale il renderer ha continuato a lavorare, OceanRenderer rimuove il nodo e libera il riferimento alla geometria. Un avviso di memoria o il passaggio al risparmio automatico scarta subito anche i giardini e i titani inattivi. Il colore dipende dal pigmento della nuova creatura. La candidata 1.0 trasferisce la luce con i vertici.

La fotocamera riusa le pose e i buffer fermi quando posizione di fuoco, zoom e profilo sono invariati. La matrice di vista continua a seguire la rotazione. Vistas cambia lo stato delle colonie solo quando necessario. Il [rapporto di cadenza](Docs/CADENCE.md) raccoglie gli intervalli del display link. La sospensione e il distacco della vista scartano il riferimento temporale senza cancellare i campioni della sessione.

## Candidata 1.0

- SaveSlot convalida i due archivi, protegge le versioni future e separa le generazioni. SaveWriter serializza le richieste su una coda dedicata. L’autosalvataggio acquisisce World per valore. Le transizioni di vita attendono il completamento in ordine. Il token della richiesta impedisce di mostrare un risultato superato. [Protocollo di recupero](Docs/RECOVERY.md) e [metodo di misura](Tools/SaveTiming/README.md).
- HeldControls conserva data e stato dei tocchi. DiveHUD distingue rilascio, annullamento e abbandono della schermata. AudioOutput separa il consenso alla riproduzione dal volume. Synth osserva AVAudioSession e comunica la sospensione a Game sul MainActor.
- FirstLightProbe richiede una cattura della sola scena non AR nel menu di avvio e la riduce in memoria a 224 × 104 pixel. FirstLight cerca una zona luminosa contigua nell’area della creatura. La soglia può produrre falsi positivi o negativi. Dopo 18 secondi si può riprovare o proseguire. Nessun campionamento durante il nuoto. Le immagini non sono conservate.
- PrivacyInfo.xcprivacy dichiara preferenze locali, metadati dei file del contenitore e tempo di attività per il nuovo tentativo audio. Nessun tracciamento, dominio di tracciamento o raccolta dichiarata. L’app non usa la fotocamera fisica.
- Lo schema Genesis esegue l’app in Debug. GenesisDevice usa il medesimo target in Release per Run e Profile senza LLDB. Tools/Release/platform.py verifica iPhoneOS nel pacchetto e la piattaforma iOS nel comando di caricamento Mach-O, insieme all’architettura arm64 e alla versione minima. Anche il simulatore Apple Silicon può produrre codice arm64. Lo schema GenesisJourney esegue un target XCUITest separato in Release sul simulatore. Tools/Release/bundle.py controlla proprietà e risorse del prodotto compilato e cerca residui dei comandi riservati a Debug.
- PoseBatch raggruppa le copie delle superfici dinamiche in un comando Metal. I dati in UV1.x distinguono reazione al danno, lampo e avanzamento della muta. La [documentazione del renderer](Docs/Render.md) descrive durata delle sorgenti e limiti della stima di memoria.
- Il test di prima installazione usa XCUIScreen per le catture e CoreGraphics per la lettura dopo l’esecuzione, indipendentemente da FirstLightProbe. Il [controllo della continuità](Tools/ColdLaunch/README.md) legge separatamente il filmato di recupero. Il [lettore di cadenza](Docs/CADENCE.md) controlla i rapporti esportati. Tutti e tre gli strumenti sono esterni al prodotto iOS.
