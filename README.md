# Genesis — Esodo

**2.1.0 in sviluppo · build 21 · iPhone in orizzontale · iOS 18+**

Fonda due colonie sotto le lune. Apri **Pausa › Missioni** per leggere la tappa, seguire una prova e scambiare perle con biomassa. [Le dieci missioni e le otto prove](Docs/Exodus/README.md) · [108 partite simulate](Docs/Exodus/README.md#verifica-riproducibile) · [Stato delle verifiche](TEST_RESULTS.md).

[Schermate 2.1 dal simulatore iPhone](Media/Exodus/README.md) · [Missioni](Media/Exodus/Missioni.jpg) · [Tentacoli](Media/Exodus/Organi.jpg) · [Shop e minigiochi](Media/Exodus/Vivaio.jpg)

[![Difesa della prima colonia](Media/Exodus/guard21.jpg)](Media/Exodus/README.md)

## Filmati della precedente 2.0

Queste registrazioni precedono la campagna Esodo e il nuovo Vivaio.

[Guarda il gameplay in RealityKit e Metal](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Native.mp4) · [Le dodici tappe e i limiti della registrazione](Media/Awakening/RealityKit/README.md) · [Galleria dei capitoli 3D](Media/Awakening/RealityKit/Chapters/README.md)

[![La riva sotto le due lune](Media/Awakening/Native.jpg)](Media/Awakening/RealityKit/README.md)

Simulatore iPhone 14 Pro Max con iOS 18.6, vista 3D a risoluzione ridotta. Montaggio di 54 secondi senza audio da scenari pilotati, dalla nascita alla sfida con l’Alfa.

**2.0.0 · build 20** · iPhone in orizzontale · iOS 18+ · offline

[Guarda la partita completa in 63 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/FullCycle.mp4) · [Indice del filmato e metodo di ripresa](Media/Awakening/README.md)

Replay della simulazione Swift con grafica diagnostica su CPU e audio procedurale.

[Emersione nel simulatore iOS](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Awakening.mp4) · [Prima mutazione nel simulatore](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Metamorfosi.mp4) · [Shop e minigiochi](Media/Vivaio/README.md)

Due registrazioni accelerate senza audio, con interfaccia SwiftUI, rendering diagnostico su CPU e comandi automatici. Il capitolo terrestre comincia da un salvataggio di prova all’Apice.

[Nove capitoli e confronto delle inquadrature](Media/Awakening/Chapters/README.md) · [Cure con le biomasse](Media/Vivaio/Recupero/README.md) · [Corrente e Aurora](Media/Vivaio/Corrente/README.md) · [289 test nel simulatore](Docs/SIMULATOR_TESTS.csv)

[Guarda le nove mutazioni in RealityKit](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Portrait.mp4) · [Ripresa e controllo dei bordi](Media/Awakening/Portrait/README.md) · [Prima cellula in RealityKit](Docs/Metal/skin.jpg) · [Come sono state acquisite le immagini e i campioni Metal](Docs/Metal/README.md)

La sequenza di 22 secondi mostra un organismo isolato nel simulatore iOS 18.6. Il gioco completo usa anche fondali, luci, particelle, IA, interfaccia e trasferimenti di geometrie che richiedono verifiche separate.

## Come giocare

1. Nuota verso i quattro semi iniziali. Scegli un organo in Evolvi e apri Rami per specializzarlo. [I 48 tratti e le 5 fusioni](Docs/GENOME.md).
2. Usa Missioni per il [Vivaio](Docs/VIVAIO.md) e Stirpe per il [nido](Docs/BROOD.md). Le prove di crescita sono gratuite. Lo shop usa StoreKit 2 con vendite reali disattivate.
3. Scendi seguendo [le correnti](Docs/PELAGIC.md). Sorveglia [le province](Docs/PROVINCES.md), la [rete trofica](Docs/FOOD_WEB.md) e i segnali di [imboscata](Docs/Hunt.md). Cerca gli organi vulnerabili dei [quattro titani](Docs/COVENANT.md).
4. Torna nella Culla all’Apice e scegli [Emergi](Docs/AWAKENING.md). Cerca pozze di ossigeno, sviluppa arti e proteggi il nido terrestre.
5. Trasporta un uovo dal nido a nord e il secondo a sud. Proteggi ciascuna schiusa per tre secondi. Cerca le tinte gratuite in Shop › Trofei.
6. In pausa apri [Fotocamera](Docs/CINEMA.md) per inquadrare la tua creatura e sviluppare lo scatto. [Audio di prova](Media/Awakening/Hydrophone.m4a).

### Compilazione e verifiche

Apri Genesis.xcodeproj in Xcode. Seleziona Genesis e il simulatore di iPhone 14 Pro Max con iOS 18 o successivo. [Immagini del Vivaio su iOS Simulator](Media/Vivaio/README.md). Il target iPhone usa solo framework Apple. Per un dispositivo serve la firma del titolare. I test su telefono sono rinviati. Consulta [risultati e limiti](TEST_RESULTS.md) prima di interpretare la versione come build convalidata.

- `bash Tools/check.sh` esegue il modulo Swift in Debug e Release. Su macOS compila anche il prodotto generico per iPhone senza firma.
- `bash Tools/Release/core-simulator.sh` esegue i test SwiftPM in un simulatore iOS temporaneo senza inizializzare la scena grafica.
- `GENESIS_COMPACT=1 GENESIS_RUNTIME=18.6 bash Tools/simulator.sh --chapter-21` prepara sette controlli di Esodo in una sessione dedicata.
- `bash Tools/simulator.sh --chapter-20` crea un simulatore temporaneo e registra il passaggio a terra. Sostituisci 20 con un numero da 11 a 19 per i rispettivi scenari. Il risultato si trova in DerivedData/Checks.
- `bash Tools/simulator.sh --suite` riusa lo stesso simulatore temporaneo e installa una copia pulita per ogni capitolo. Richiede cartelle di prova libere. Vedi il [registro Apple](Docs/APPLE_CHECKS.md).
- `bash Tools/Release/journey.sh` controlla avvio, gesti, inserimento di una mutazione e riapertura. `bash Tools/Release/nursery.sh` richiede il catalogo locale di StoreKitTest. Le due prove usano simulatori temporanei.
- `GENESIS_REFERENCE=1 bash Tools/simulator.sh --chapter-20` abilita la rappresentazione Swift diagnostica per le macchine che si arrestano durante la creazione di ARView. Per ripetere le due serie di immagini dei capitoli precedenti usa `GENESIS_REFERENCE=1 GENESIS_PART=early bash Tools/simulator.sh --suite` per 1.1–1.5 e sostituisci early con late per 1.6–1.9. Per provare i comandi nella stessa modalità usa `GENESIS_REFERENCE=1 bash Tools/Release/journey.sh`. Le immagini di questa configurazione non convalidano RealityKit.
- `bash Tools/regression.sh` genera e verifica serie estese di partite e geometrie e stampa la cartella di lavoro temporanea.

## Archivio delle prove precedenti

### Prima immersione e recupero

[![Ultima muta](Media/Candidate/mature10.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Candidate/Recovery.mp4)

[Guarda la muta](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Candidate/Recovery.mp4) · [Prima partita in Release](Media/Candidate/README.md) · [Recupero dei salvataggi](Docs/RECOVERY.md) · [Collaudo su iPhone](Docs/DEVICE.md)

Il ciclo di vita conserva una seconda copia locale. Al riavvio è possibile riprendere una mutazione incompleta. Il menu attende la comparsa del corpo luminoso. Nuoto e attacco gestiscono le interruzioni. La versione per iPhone è stata compilata senza firma. La convalida su iPhone 14 Pro Max resta aperta.

## Profili e movimento · 0.9

[![Il Santuario prima della risalita](Media/Profiles/perfHigh.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Profiles/Return09.mp4)

[Guarda la risalita](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Profiles/Return09.mp4) · [Confronta i profili](Media/Profiles/README.md) · [Leggi il rapporto locale](Docs/CADENCE.md) · [Prove CPU e limiti](TEST_RESULTS.md)

In **Pausa → Opzioni** puoi cambiare il dettaglio e controllare la cadenza della sessione. Il protagonista conserva la stessa anatomia in entrambi i profili. La geometria si aggiorna con meno lavoro per la CPU. Le prestazioni effettive su iPhone restano da misurare.

## Stirpe e risalita · 0.8

[![Ali di marea nel diario della stirpe](Media/Presentation/crest08.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/History.mp4)

[Le cinque forme](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/History.mp4) · [Risalita a energia zero](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/Ascent.mp4) · [Fotografia senza interfaccia](Media/Presentation/photograph.jpg) · [Galleria e metodo](Media/Presentation/README.md)

Apri **Pausa → Stirpe → Stirpe in 3D**. Scorri i gradi per ritrovare la prima cellula e vedere dove sono cresciute le pinne. In mare, quando le riserve scarseggiano, cerca la freccia sotto il cuore. I tre petali luminosi identificano il seme. Sei tu a scegliere se deviare per raccoglierlo. Le registrazioni provengono da due prove automatiche nel simulatore di iPhone 14 Pro Max.

## Titani · 0.7

[![Il primo avviso dell’Antico a 164 m](Media/Titans/waveAim.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Escape.mp4)

[Schiva l’onda](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Escape.mp4) · [Rimani al centro](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Stay.mp4) · [Le dieci schermate](Media/Titans/README.md) · [Richiamo dell’Antico](Media/Titans/Ancient.wav) · [Richiamo del Divoratore](Media/Titans/Lunge.wav)

Nel Santuario il mantello si contrae e il bordo si illumina di ambra. Hai 2,2 secondi per uscire prima dell’impulso. Le due registrazioni mute partono dallo stesso stato dell’app nel simulatore di iPhone 14 Pro Max. I comandi sono automatici. I richiami sono estratti separatamente dal sintetizzatore del gioco.

## Predazione · 0.6

[![Il momento per schivare la scarica](Media/Predation/sector.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Predation.mp4)

[Montaggio a metà velocità](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Predation.mp4) · [Schivata](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Evade.mp4) · [Contrattacco](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Counter.mp4) · [Confronti e metodo](Media/Predation/README.md) · [Risultati](TEST_RESULTS.md)

L’Assalitore prende la mira per poco più di mezzo secondo. Nuota di lato o scatta prima della scarica. Quando affronti il Guardiano osserva il fianco protetto dalle spine. Nel secondo filmato il giocatore rischia un ultimo morso con soli 14 punti salute. Le due scene provengono dall’app iOS guidata automaticamente nel simulatore di iPhone 14 Pro Max.

## La fauna si adatta · 0.5

[![La nascita delle pinne](Media/Population/molt.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Population/FirstDive.mp4)

[Guarda i primi 20 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Population/FirstDive.mp4) · [Foresta e Abisso nell’Atlante](Media/Population/README.md) · [Prove e limiti](TEST_RESULTS.md)

Nell’Atlante puoi leggere come si trasforma la fauna intorno a te. La Foresta favorisce il mimetismo, le Fosse il carapace, l’Abisso i sensori e il Santuario le pinne. Il filmato è una registrazione senza audio dell’app guidata automaticamente nel simulatore di iPhone 14 Pro Max. Le misure sul telefono fisico restano aperte.

## La seconda coppia di pinne · 0.4

[![Anteprima di Vela nel laboratorio](Media/Metamorphosis/sail.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Metamorphosis/Sail.mp4)

[Guarda Getto](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Metamorphosis/Jet.mp4) · [Guarda Vela](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Metamorphosis/Sail.mp4) · [Crescita e riavvio](Media/Metamorphosis/README.md) · [Confronto numerico](TEST_RESULTS.md)

Nel laboratorio puoi osservare la crescita prima di spendere biomassa. Getto favorisce lo scatto e Vela stringe la curva. Le due registrazioni mostrano l’app iOS guidata da comandi automatici nel simulatore di iPhone 14 Pro Max. La prova di virata è separata dai video.

## Profondità e impronte · 0.3

[![Il Leviatano nelle Fosse Cremisi](Media/Depth/leviathan.jpg)](Media/Depth/README.md)

[Apri la galleria](Media/Depth/README.md) · [Otto mutazioni in movimento](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Depth/Crowns.mp4) · [Presa al rallentatore](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Depth/Grasp.mp4) · [Verifiche](TEST_RESULTS.md)

La galleria mostra scene predisposte in Debug e ripristinate sul simulatore di iPhone 14 Pro Max. Il filmato dei tentacoli confronta le geometrie in Swift su CPU. Per vedere una partita con progressione continua, usa il replay con audio della 0.2 più sotto.

## Prima mutazione nell’app iOS · 0.2

[![Prima muta nel simulatore di iPhone 14 Pro Max](Media/Simulator/molt.png)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Simulator/FirstMolt.mp4)

[Guarda la registrazione nativa](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Simulator/FirstMolt.mp4) · [Controllo Apple](https://github.com/Cindrime/Genesis/actions/runs/50722444944)

Questa è l’app in esecuzione nel simulatore di iPhone 14 Pro Max, revisione 3e4e84b. I comandi automatici guidano il nuoto, spendono quattro unità di biomassa per le pinne e aprono il diario. Durante le acquisizioni il test sospende l’avanzamento. La registrazione di simctl è senza audio. Il filmato di 20 secondi conserva la velocità originale, con le attese di acquisizione accorciate e l’immagine ruotata in orizzontale.

| [Menu](Media/Simulator/origin.png) | [Nuoto](Media/Simulator/swim.png) | [Laboratorio](Media/Simulator/lab.png) |
|---|---|---|
| ![Menu](Media/Simulator/origin.png) | ![Nuoto](Media/Simulator/swim.png) | ![Laboratorio](Media/Simulator/lab.png) |
| [Muta](Media/Simulator/molt.png) | [Pinne](Media/Simulator/fins.png) | [Diario](Media/Simulator/journal.png) |
| ![Muta](Media/Simulator/molt.png) | ![Dopo la muta](Media/Simulator/fins.png) | ![Diario](Media/Simulator/journal.png) |

[Le otto impronte dell’organismo a sedici gradi](Media/Impronte.png) sono state aggiunte dopo questa registrazione. Si tratta di una tavola diagnostica generata su CPU.

## Discesa a 164 m · Replay diagnostico con audio · 0.2

[![Spedizione a 164 m](Media/abyss.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/LivingAbyss.mp4)

[Guarda la partita di 78 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/LivingAbyss.mp4) · [Build iOS con Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50724455213) · [Registro dei test](TEST_RESULTS.md)

Il video riproduce una partita automatica con seed 2026 attraverso le quattro fasi e i cinque biomi. La velocità è doppia tra le trasformazioni. Il renderer diagnostico su CPU condivide anatomia, movimenti, mostri e sintesi sonora con il gioco. I materiali, l’interfaccia e la telecamera dell'app sono specifici di RealityKit e SwiftUI. La build iOS Release senza firma è riuscita. Le prestazioni su dispositivo rimangono da misurare.

| Istante | Passaggio |
|---|---|
| 00:00 | Origine e sviluppo delle pinne |
| 00:16 | Prima cattura |
| 00:21 | Predominio |
| 00:45 | Apice |
| 00:51 | Madre delle Spore |
| 00:59 | Leviatano |
| 01:06 | Divoratore Abissale |
| 01:14 | L’Antico |

[Comandi](Docs/UI.md) · [Anatomia](Docs/ANATOMY.md) · [Profondità](Docs/ABYSS.md) · [Ecologia](Docs/ECOLOGY.md) · [Combattimento](Docs/Combat.md) · [Materiali](Docs/Render.md) · [Audio](Docs/Audio.md)

## Compilazione

Servono Xcode 16 o successivo, SDK iOS 18 o successivo e un iPhone con iOS 18 o successivo. Il requisito deriva da RealityKit LowLevelMesh. Non sono previste dipendenze esterne, credenziali integrate o servizi di gioco.

Eseguire questo comando dalla radice del ramo feature/living-abyss.

```sh
./Tools/check.sh
```

Con Xcode selezionato lo script prova anche la build Release per iOS generico senza firma. Per l'installazione locale aprire Genesis.xcodeproj, selezionare il target Genesis e il team personale in Signing & Capabilities. L'identificatore provvisorio it.cindrime.genesis può richiedere un suffisso univoco. Per il [collaudo sul telefono](Docs/DEVICE.md) scegliere lo schema **GenesisDevice**, selezionare l’iPhone abbinato con modalità sviluppatore e avviare Run. Sia Run sia Profile usano Release. Lo schema Genesis mantiene Run in Debug. Nessuna pubblicazione è necessaria.

Il pacchetto Swift nella radice serve ai test del nucleo indipendente. Aprire il progetto Xcode per l'app. Il ramo main contiene solo l'inizializzazione. Per scaricare il progetto eseguire `git clone -b feature/living-abyss https://github.com/Cindrime/Genesis.git` in una directory libera.

## Prima partita

Scegli Nuova vita e spingi il joystick sinistro verso l’alto per seguire i primi quattro semi verdi. Nella Culla i predatori si allontanano per un massimo di dieci secondi, fino alla prima mutazione. A quattro unità di biomassa puoi sviluppare pinne o sensori. Trascina la creatura nel laboratorio per esaminarla. Tieni premuto il mirino a distanza ravvicinata per colpire e usa la doppia freccia mentre nuoti per scattare. Le sorgenti rosse danneggiano. Una nuova partita sostituisce il salvataggio previa conferma.

## Verifiche e riproduzione

- `Tools/simulator.sh` usa un simulatore temporaneo iPhone 14 Pro Max e registra menu, immersione, laboratorio, muta, pinne e pausa in DerivedData/Checks. Serve un runtime iOS disponibile su macOS.
- `Tools/Replay/record.sh` rigenera Media/LivingAbyss.mp4. Richiede Swift e FFmpeg con libass. Il filmato originale 0.1 è conservato in Media/Gameplay.mp4.
- `swiftc -O -whole-module-optimization Core/*.swift Tools/Survey/*.swift -o /tmp/genesis-survey && /tmp/genesis-survey` confronta 36 partite e verifica il ripristino ogni 600 passi. [Dati 0.2](Docs/apex-cradle.csv). Le opzioni `12 --return` e `12 --endless` prolungano le stesse spedizioni fino al ritorno e fino al decimo minuto.
- `./Tools/regression.sh` richiede anche Python 3. Ripete le 128 aperture, i tre percorsi di prova e il controllo geometrico di 8.748 anatomie a due livelli di dettaglio. Controlla anche 47.385 transizioni evolutive e salva sei tabelle in una nuova directory temporanea.

## Diagnostica facoltativa

Swift calcola geometrie, pixel RGB e campioni PCM. FFmpeg serve solo a codificare i file di controllo, senza generare contenuti. Questi comandi usano Bash.

```sh
swiftc -O Core/*.swift Tools/Inspect/main.swift -o /tmp/genesis-inspect
/tmp/genesis-inspect | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x480 -r 30 -i - -pix_fmt yuv420p -crf 16 Morfologia.mp4
swiftc Core/*.swift Tools/Listen/main.swift -o /tmp/genesis-listen
/tmp/genesis-listen | ffmpeg -f f32le -ar 44100 -ac 1 -i - Suoni.wav
swiftc -O Tools/Icon/main.swift -o /tmp/genesis-icon
/tmp/genesis-icon | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1024x1024 -i - -frames:v 1 Icona.png
```

Il video affianca Origine, Adattamento, Predominio e Apice. La proiezione ortografica e il colore diagnostico sostituiscono la camera e i materiali dell'app. L'audio contiene alimentazione, scatto, attacco, danno, mutazione, pericolo e corrente, con pause di 250 ms.

[Regole](GAME_DESIGN.md) · [Architettura](TECHNICAL_ARCHITECTURE.md) · [Piano](ROADMAP.md) · [Registro](PROGRESS.md) · [Modifiche](CHANGELOG.md)

## Convalida Apple

Il workflow nel ramo di sviluppo compila per iOS generico senza firmare e senza distribuire. Un commit con indicazione `[simulator]` che riguarda i percorsi del workflow attiva anche la prova del simulatore temporaneo. La compilazione richiede la repository pubblica su runner standard. Il controllo grafico in locale è sempre disponibile con `Tools/simulator.sh`.

Per replicare le immagini delle profondità, usare `Tools/simulator.sh --deep` su macOS con Xcode. Nel workflow abbinare `[deep]` a `[simulator]`.

Con `Tools/simulator.sh --restart` si controlla una muta interrotta da una chiusura del processo. Nel workflow usare `[restart]` e `[simulator]`. Per i confronti locali eseguire `python3 Tools/checkImages.py`. I video diagnostici della muta e della presa si rigenerano con `Tools/Inspect/record.sh`.

## Confrontare Getto e Vela

Con `Tools/simulator.sh --fins` il simulatore prepara due organismi identici al primo grado di pinne. L’operazione registra l’acquisto, la trasformazione e il ritorno al nuoto per i due rami. Il test esegue anche la chiusura del processo durante una muta finale. Nel workflow abbinare `[fins]` a `[simulator]`.

Per rivedere i controlli sulle immagini e sui video archiviati usare `python3 -B Tools/checkFins.py` con FFmpeg.

Per ripetere il confronto numerico senza Xcode, eseguire dalla radice con Bash, Swift e Python 3.

```sh
work=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/FinTrials/main.swift -o "$work/trials"
"$work/trials" > "$work/fin-trials.csv"
"$work/trials" --trace > "$work/fin-paths.csv"
python3 Tools/FinTrials/verify.py "$work"
```

## Ripetere il censimento

Dalla radice del progetto con Swift, Python 3 e Bash.

```sh
work=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/Population/main.swift -o "$work/population"
"$work/population" > "$work/current.csv"
"$work/population" --holdout > "$work/holdout.csv"
python3 Tools/Population/verify.py Docs/population-*.csv "$work/current.csv" "$work/holdout.csv"
swiftc -O -whole-module-optimization Core/*.swift Tools/Population/Pressure/main.swift -o "$work/pressure"
"$work/pressure" > "$work/pressure.csv"
cmp Docs/pressure.csv "$work/pressure.csv"
```

Per controllare le barre nelle schermate archiviate esegui `python3 Tools/Population/checkMeters.py` con FFmpeg.

Per ripetere la misura iniziale usa lo strumento corrente con la logica della 0.4 dal commit c0ab1c1. Per esempio, nella stessa sessione Bash esegui i comandi seguenti.

```sh
git archive c0ab1c1 Core | tar -xf - -C "$work"
swiftc -O -whole-module-optimization "$work"/Core/*.swift Tools/Population/main.swift -o "$work/base"
"$work/base" > "$work/base.csv"
"$work/base" --holdout > "$work/base-holdout.csv"
python3 Tools/Population/verify.py "$work/base.csv" "$work/base-holdout.csv"
```

La simulazione è riproducibile con gli stessi binari e la stessa piattaforma. Differenze numeriche fra architetture possono cambiare gli incontri successivi. Su macOS, `Tools/simulator.sh` include il controllo dell’Atlante dopo la prima mutazione.

La diagnosi del danno fatale dipende dalle righe della revisione misurata e dai risultati archiviati. Eseguila con il codice della 0.5 e la cartella temporanea della 0.4 appena estratta. Lo strumento verifica che la strumentazione non cambi i risultati della partita.

```sh
mkdir "$work/legacy"
git archive 95cadd3 Core Tools/Survey Tools/Population Docs/voyages-04-05.csv | tar -xf - -C "$work/legacy"
python3 "$work/legacy/Tools/Population/finalHit.py" "$work/Core" 0.4 > "$work/final04.csv"
python3 "$work/legacy/Tools/Population/finalHit.py" > "$work/final05.csv"
cmp Docs/final-hit-04.csv "$work/final04.csv"
cmp Docs/final-hit-05.csv "$work/final05.csv"
```

## Ripetere le prove di predazione

Per le schermate e le due registrazioni usa `Tools/simulator.sh --contact` su macOS con Xcode. Nel workflow abbina `[contact]` a `[simulator]`. La prova imposta un incontro senza input, lo ripete con uno scatto a 300 ms e verifica salute, recupero e causa del successivo decesso in un’altra scena.

Per le verifiche Swift esegui dalla radice con Bash, Swift, Python 3 e FFmpeg. Il primo comando verifica l’integrità delle serie archiviate. Il secondo misura zone di colore nelle schermate. I comandi seguenti generano nuovi dati in una cartella temporanea.

```sh
python3 Tools/Contact/verify.py
python3 Tools/Contact/frames.py
work=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/Contact/main.swift -o "$work/contact"
"$work/contact" > "$work/contact-06.csv"
"$work/contact" --holdout > "$work/holdout-06.csv"
swiftc -O -whole-module-optimization Core/*.swift Tools/Contact/Dodge/main.swift -o "$work/dodge"
"$work/dodge" > "$work/dodge-06.csv"
swiftc -O -whole-module-optimization Core/*.swift Tools/Contact/Inertia/main.swift -o "$work/inertia"
"$work/inertia" > "$work/inertia-06.csv"
./Tools/Contact/compare.sh
```

Per ottenere la tabella delle spedizioni ordinarie esegui `./Tools/regression.sh`, quindi passa a `python3 Tools/Contact/export.py` la cartella stampata dalla procedura. La tabella viene scritta sull’uscita standard. Per ripetere il controllo degli urti della 0.5, compila Tools/Contact/main.swift insieme ai sorgenti Core estratti dal commit 95cadd3. Per il fascio iniziale usa 2e2f7fd con Tools/Contact/Dodge/main.swift. La prova indipendente in compare.sh richiede una copia Git con la cronologia dei tre commit confrontati. Le simulazioni lunghe possono divergere cambiando piattaforma e compilatore.

## Ripetere gli incontri con i Titani

Da una copia Git con i commit 6e29c17 e 648c947, usa Bash, Python 3 e Swift per controllare i dati e riprodurre le tre tarature. La verifica del caso 2033 usa il nucleo 0.7 di questa revisione. Cambiando compilatore o architettura possono cambiare le traiettorie successive.

```sh
python3 Tools/Titans/verify.py
python3 Tools/Titans/frames.py  # richiede FFmpeg
./Tools/Titans/compare.sh
work=$(mktemp -d)
python3 Tools/Titans/retrace.py > "$work/trace.csv"
python3 Tools/Titans/retrace.py --routes > "$work/routes.csv"
python3 Tools/Ascent/measure.py > "$work/ascents.csv"
cmp Docs/ascents-07.csv "$work/ascents.csv"
swiftc -O -whole-module-optimization Core/*.swift Tools/Titans/Listen/main.swift -o "$work/listen"
"$work/listen" "$work"
```

Per ripetere la verifica sul simulatore di iPhone 14 Pro Max usa `Tools/simulator.sh --titans` su macOS con Xcode. Nel workflow GitHub si usano `[titans]` e `[simulator]` nello stesso commit. Il programma registra due esecuzioni dalla stessa situazione nel Santuario e cattura anche gli altri tre incontri. Gli estratti sonori sono esportati dal generatore Swift, separatamente dalla registrazione dello schermo.

## Verificare la presentazione e la guida ai semi

La prova completa della 0.8 usa una copia Git con la cronologia della 0.7, tar, Python 3.10 e Swift 6.1.2. I CSV archiviati sono stati generati su Linux x86_64. Le traiettorie lunghe possono divergere cambiando piattaforma o compilatore. La prima verifica rilegge direttamente le 272 risalite. Le successive rigenerano i risultati con gli input del pilota.

```sh
python3 Tools/Ascent/verify.py
work=$(mktemp -d)
python3 Tools/Ascent/View/estimate.py > "$work/visibility.csv"
cmp Docs/visibility-07.csv "$work/visibility.csv"
python3 Tools/Ascent/trials.py "$work" > "$work/guide.csv"
cmp Tools/Ascent/ascent-2033.json "$work/ascent-2033.json"
cmp Docs/guide-08.csv "$work/guide.csv"
python3 Tools/Ascent/trials.py "$work" 2140 > "$work/second.csv"
cmp Docs/guide-independent-08.csv "$work/second.csv"
python3 Tools/Ascent/damage.py > "$work/wounds.csv"
cmp Docs/guide-damage-2145.csv "$work/wounds.csv"
./Tools/Cost/run.sh --presentation > "$work/cost.csv"
python3 Tools/Cost/compare.py "$work/cost.csv"
```

Per una prova nativa con Xcode usa `Tools/simulator.sh --presentation`. Il simulatore temporaneo di iPhone 14 Pro Max ripete il ciclo a tre dimensioni del testo. L’archivio di ingresso della risalita è stato prodotto da Tools/Ascent/trials.py al passo 6.574, nella terza strategia del seed 2033. La procedura carica il file soltanto nel simulatore di test in Debug. Per verificare gli stati acquisiti e le fotografie serve anche FFmpeg. Esegui `python3 Tools/Ascent/check.py DerivedData/Checks` oppure indica la cartella estratta dall’artefatto GitHub. Nel workflow Apple seleziona la prova con `[presentation] [simulator]` nel messaggio di commit.

Per ripetere soltanto la verifica delle barre usa `Tools/simulator.sh --guide` salvando prima i risultati completi in una cartella separata. Il comando `python3 Tools/Ascent/check.py cartella-completa cartella-guida` confronta gli stati del mondo e applica il controllo visivo alla seconda acquisizione. Se le acquisizioni differiscono per pochi passi, lo strumento compila con Swift il pilota di allineamento e confronta tutti i campi allo stesso passo. Per controllare separatamente il registratore esegui `bash Tools/record-test.sh`. Sono richiesti i PNG originari del simulatore e gli archivi JSON. Le immagini compresse nella galleria servono alla lettura.

## Riprodurre le prove della 0.9

Servono la cronologia Git del ramo, tar, Python 3.10+ e Swift. Il confronto dei vertici e le coppie cronometrate usano il commit 155202c come riferimento. Lo script delle coppie confronta le revisioni fissate nel codice. Il controllo audit.py verifica i file conservati senza compilazione. I tempi dipendono dall’host.

```sh
work=$(mktemp -d)
python3 Tools/PoseCheck/check.py
python3 Tools/Budget/audit.py
python3 Tools/Cost/pairs.py > "$work/pose.csv"
python3 Tools/Budget/measure.py --retention > "$work/retention.csv"
cmp Docs/retention-09.csv "$work/retention.csv"
```

Per le schermate usa `bash Tools/simulator.sh --performance` con Xcode e `python3 Tools/Budget/simulator.py DerivedData/Checks` con FFmpeg. Il workflow Apple usa i marcatori `[performance] [simulator]` su una modifica ai file monitorati. Trovi il metodo e i limiti in [PoseCheck](Tools/PoseCheck/README.md) e nella [prova delle geometrie fuori campo](Tools/Budget/README.md).


## Riprodurre le verifiche della candidata 1.0

Dalla radice del progetto, su macOS con Xcode 16.4 e un runtime iOS 18 installato.

```bash
./Tools/check.sh
./Tools/Release/journey.sh
python3 Tools/ColdLaunch/check.py DerivedData/Checks/Journey
./Tools/simulator.sh --restart
python3 Tools/ColdLaunch/continuity.py DerivedData/Checks/Recovery.mp4
python3 Tools/Device/test.py
python3 Tools/Device/scheme.py
```

Il percorso Release usa CoreGraphics per controllare i sette fotogrammi. La seconda lettura dei PNG e la verifica del filmato richiedono FFmpeg e FFprobe. Le procedure creano simulatori temporanei separati. Usare una cartella DerivedData nuova per ciascuna esecuzione. Il percorso Release usa lo schema GenesisJourney, senza argomenti o partite iniettate nell’app. L’altro test usa lo schema Genesis in Debug con una muta predisposta. Il workflow accetta i marcatori `[journey] [simulator] [restart]` sul ramo di sviluppo quando cambiano i percorsi osservati. Le misure su disco sono riproducibili con [SaveTiming](Tools/SaveTiming/README.md).
