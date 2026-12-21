# Controllo dell’avvio a freddo

Su macOS `Tools/Release/journey.sh` compila il lettore CoreGraphics Region.swift con Xcode, analizza le regioni dopo il controllo delle due copie e registra il risultato in light.txt. Un gruppo di immagini insufficiente o una regione sotto soglia fa fallire la prova. Per ripetere la verifica con un secondo decodificatore, eseguire `python3 Tools/ColdLaunch/check.py DerivedData/Checks/Journey`. In alternativa usare la cartella estratta dall’artefatto Genesis-Journey. Servono FFmpeg e FFprobe. La procedura analizza le acquisizioni PNG originali dello specifico simulatore iPhone 14 Pro Max. Le foto JPEG della documentazione sono compresse e ruotate per la lettura.

XCUITest acquisisce le schermate complete tramite XCUIScreen, con i controlli dell’app. Il test legge le sei schermate iniziali e, nella prova estesa, tre nuove catture prima del gesto, al termine dello scorrimento e nella seconda vista dei tentacoli. Cerca la luce del primo organismo in quattro regioni che evitano i pulsanti. Dopo la rotazione in orizzontale, per ogni regione misura i pixel con verde ≥ 154, blu ≥ 139, verde meno rosso > 46 e blu meno rosso > 32 su 255. Il secondo conteggio cerca la tinta più satura della membrana iniziale con rosso < 94, verde ≥ 132, blu ≥ 119 e differenza verde meno blu tra −7 e 50 inclusi. Servono almeno 750 pixel per ciascun conteggio indipendente. Nella serie 6379b16 due organismi blu superavano il controllo di luminosità con 879 e 2.091 pixel. Con il secondo criterio rimangono rispettivamente 33 e zero pixel compatibili con la membrana del protagonista. Un riflesso, una creatura diversa o una nuova tavolozza potrebbero cambiare il risultato. Verificare anche a vista i margini, il diario e l’intera sequenza.

Il controllo dell’app durante il caricamento è indipendente. Usa la scena RealityKit senza i controlli e cerca una zona luminosa di qualunque tinta, perché alla riapertura il DNA può avere già una corona. L’app non salva quelle miniature e non legge lo schermo del telefono.

## Estratto della muta

`python3 Tools/ColdLaunch/clip.py DerivedData/Checks/Recovery.mp4 estratto.mp4` individua i periodi di attività nel filmato originale del simulatore e accorcia le attese di acquisizione. Il percorso di uscita deve essere libero. La procedura riporta in secondi gli intervalli mantenuti. Ruota la ripresa in orizzontale, la riduce a 1560 × 720 e la ricodifica in H.264 senza audio. Controllare le transizioni a vista prima di conservare un estratto. La frequenza del file esportato è una proprietà della codifica video.

## Continuità della muta

`python3 Tools/ColdLaunch/continuity.py Media/Candidate/Recovery.mp4` legge tutti i fotogrammi della sequenza di recupero con Ali di marea. Accetta anche la registrazione verticale grezza Recovery.mp4 del simulatore. Verifica che il numero di immagini decodificate coincida con quello dichiarato nel contenitore. Per la sola analisi ignora gli intervalli temporali originali.

Il controllo riduce l’immagine orizzontale a 312 × 144, ritaglia una regione di 162 × 86 a partire da (89, 32) e applica il criterio di luminosità della prima immersione. Segnala ogni fotogramma con meno di 50 pixel luminosi. La tinta di Apice varia con la corona e il filtro per la membrana iniziale non è adatto. Il test è specifico per questa registrazione e questa corona. I fotogrammi sono numerati da zero. L’onda, i petali e altre creature possono coprire un’assenza. Esaminare a vista il passaggio anche se il conteggio supera la soglia.

Il primo controllo negativo è riproducibile nell’archivio Git. L’estratto b3bc9b9 segnala 169 e 170 su 273. La registrazione grezza del simulatore per 339b53f, conservata temporaneamente in Actions, segnala 893 e 894 su 1.209.

```sh
work=$(mktemp -d)
git show b3bc9b9:Media/Candidate/Recovery.mp4 > "$work/prima.mp4"
python3 Tools/ColdLaunch/continuity.py "$work/prima.mp4"
```


Per il filmato di 4607b38, clip.py ha inizialmente conservato 37,4 secondi. Il movimento dei materiali durante l’attesa del simulatore ha trattenuto una lunga pausa. Per replicare l’estratto di 9,6 secondi applicare anche questo taglio sul primo montaggio a 30 fotogrammi al secondo. La convalida include comunque ogni fotogramma originale prima dei tagli.

```sh
ffmpeg -i estratto.mp4 -vf "select='lt(n,174)+gte(n,1008)',setpts=N/30/TB" -c:v libx264 -preset fast -crf 14 -pix_fmt yuv420p -movflags +faststart -an finale.mp4
python3 Tools/ColdLaunch/continuity.py finale.mp4
```
