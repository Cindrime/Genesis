# Genesis — Living Abyss

**0.2.0 in sviluppo** · iPhone in orizzontale · iOS 18+ · offline

[![Spedizione a 164 m](Media/abyss.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/LivingAbyss.mp4)

[Guarda la partita di 78 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/LivingAbyss.mp4) · [Build iOS con Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50720455330) · [Registro dei test](TEST_RESULTS.md)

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

Dal checkout del ramo feature/living-abyss eseguire:

```sh
./Tools/check.sh
```

Con Xcode selezionato lo script prova anche la build Release per iOS generico senza firma. Per l'installazione locale aprire Genesis.xcodeproj, selezionare il target Genesis e il team personale in Signing & Capabilities. L'identificatore provvisorio it.cindrime.genesis può richiedere un suffisso univoco. Selezionare l'iPhone abbinato con modalità sviluppatore e avviare Run. Nessuna pubblicazione è necessaria.

Il pacchetto Swift nella radice serve ai test del nucleo indipendente. Aprire il progetto Xcode per l'app. Il ramo main contiene solo l'inizializzazione. Per scaricare il progetto eseguire `git clone -b feature/living-abyss https://github.com/Cindrime/Genesis.git` in una directory libera.

## Prima partita

Scegli Nuova vita e segui i semi verdi con il joystick sinistro. A quattro unità di biomassa puoi sviluppare pinne o sensori. Trascina la creatura nel laboratorio per esaminarla. Tieni premuto il mirino a distanza ravvicinata per colpire e usa la doppia freccia mentre nuoti per scattare. Le sorgenti rosse danneggiano. Una nuova partita sostituisce il salvataggio previa conferma.

## Verifiche e riproduzione

- `Tools/simulator.sh` usa un simulatore temporaneo iPhone 14 Pro Max e registra schermate di menu, immersione e laboratorio in DerivedData/Checks. Serve un runtime iOS disponibile su macOS.
- `Tools/Replay/record.sh` rigenera Media/LivingAbyss.mp4. Richiede Swift e FFmpeg con libass. Il filmato originale 0.1 è conservato in Media/Gameplay.mp4.
- `swiftc -O -whole-module-optimization Core/*.swift Tools/Survey/*.swift -o /tmp/genesis-survey && /tmp/genesis-survey` confronta 36 partite e verifica il ripristino ogni 600 passi. [Dati 0.2](Docs/balance-0.2.csv).

## Diagnostica facoltativa

Swift calcola geometrie, pixel RGB e campioni PCM. FFmpeg serve solo a codificare i file di controllo, senza generare contenuti. Da bash:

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
