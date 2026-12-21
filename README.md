# Genesis — Artificial Evolution

Prototipo nativo offline per iPhone in orizzontale. Il codice della simulazione e gli strumenti di ispezione sono eseguibili su Linux. L'app iOS attende la prima compilazione su macOS. Stato e limiti in [TEST_RESULTS.md](TEST_RESULTS.md).

[![Gameplay simulato](Media/poster.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/first-ocean/Media/Gameplay.mp4)

[Guarda la partita](https://raw.githubusercontent.com/Cindrime/Genesis/feature/first-ocean/Media/Gameplay.mp4) · [Quattro anatomie](Media/Morfologia.mp4) · [Suoni](Media/Suoni.wav)

Il replay usa il motore Swift con seed 2026 e un giocatore automatico. Il tempo scorre a velocità doppia, con pause per le mutazioni. Il renderer CPU, la telecamera e le scritte servono alla diagnostica. Per rigenerarlo eseguire `Tools/Replay/record.sh` con Swift e FFmpeg con libass. Lo script sostituisce Media/Gameplay.mp4.

## Compilazione

Servono Xcode 16 o successivo, SDK iOS 18 o successivo e un iPhone con iOS 18 o successivo. Il requisito deriva da RealityKit LowLevelMesh. Non sono previste dipendenze esterne, credenziali integrate o servizi di gioco.

Dal checkout del ramo feature/first-ocean eseguire:

```sh
./Tools/check.sh
```

Con Xcode selezionato lo script prova anche la build Release per iOS generico senza firma. Per l'installazione locale aprire Genesis.xcodeproj, selezionare il target Genesis e il team personale in Signing & Capabilities. L'identificatore provvisorio it.cindrime.genesis può richiedere un suffisso univoco. Selezionare l'iPhone abbinato con modalità sviluppatore e avviare Run. Nessuna pubblicazione è necessaria.

Il pacchetto Swift nella radice serve ai test del nucleo indipendente. Aprire il progetto Xcode per l'app. Il ramo main contiene solo l'inizializzazione. Per scaricare il progetto eseguire `git clone -b feature/first-ocean https://github.com/Cindrime/Genesis.git` in una directory libera.

## Prima partita

Scegli Nuova vita e segui i semi verdi con il joystick sinistro. A quattro unità di biomassa puoi sviluppare pinne o sensori. Trascina la creatura nel laboratorio per esaminarla. Tieni premuto il mirino a distanza ravvicinata per colpire e usa la doppia freccia mentre nuoti per scattare. Le sorgenti rosse danneggiano. Una nuova partita sostituisce il salvataggio previa conferma.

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
