# Dalla laguna alle due lune

[Esplora i capitoli in RealityKit](Chapters/README.md) · [Nove mutazioni isolate](../Portrait/README.md)

[![La prima pozza sotto le due lune](../Native.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Native.mp4)

[Apri il filmato](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Native.mp4) · [12 verifiche di gioco](steps.txt) · [Acquisizione](https://github.com/Cindrime/Genesis/actions/runs/50995014208/job/157434297548) · [Intervalli del montaggio](edit.csv)

Due registrazioni dello schermo di iPhone 14 Pro Max simulato con iOS 18.6. Build c5af52d, Debug ottimizzata, interfaccia SwiftUI a risoluzione piena. La vista RealityKit misura un terzo dello schermo per lato prima dell’ingrandimento. I materiali Metal, le geometrie procedurali, gli effetti, il movimento, il controllo degli avversari e il mondo sono quelli del gioco.

Il pilota automatico invia i comandi. La partita inizia dal seed 2026. La prova della caccia usa una scena specifica. Il passaggio successivo comincia da una vita all’Apice pronta a emergere. Per l’intero percorso evolutivo dal primo nutriente con lo stesso salvataggio, vedi [il replay della simulazione](../README.md).

| Secondo | Immagine | Stato verificato |
|---|---|---|
| 0 | [Menu](warmup.jpg) e [nascita](spawn20.jpg) | La membrana ha superato il controllo di luminosità. Massa iniziale zero |
| 4,67 | [Cibo](forage20.jpg) | Quattro unità di massa, salute 100 |
| 8,59 | [Laboratorio](lab20.jpg) | Anteprima delle pinne |
| 12 | [Muta](fin20.jpg) | Primo grado, spese quattro unità |
| 16,09 | [Caccia](strike20.jpg) | Comando di attacco verso la preda |
| 20,34 | [Apice](passage20.jpg) e [riva](land20.jpg) | Passaggio al mondo terrestre |
| 26,59 | [Raccolta](fruit20.jpg) | Tre frutti e primo adattamento disponibile |
| 30,75 | [Polmoni](lungs20.jpg) | Primo grado terrestre |
| 36,42 | [Arti](legs20.jpg) | Secondo grado terrestre |
| 42,42 | [Scheletro](bone20.jpg) | Terzo grado terrestre |
| 46,75 | [Alfa e nido](roots20.jpg) | Alfa sconfitto, nido conquistato, 14 frutti, salute circa 94. Il salvataggio conserva la posizione e il grado terrestre |

Il montaggio accorcia le attese del simulatore. I due file H.264 prodotti da simctl contenevano 2.676 e 4.218 fotogrammi. Le undici finestre scelte conservano 651 immagini in ordine, orientate in orizzontale senza interpolazione, a 12 fotogrammi per secondo di riproduzione, senza audio. Totale 54,25 secondi a 1678 × 774. Il tempo di riproduzione non misura la velocità del dispositivo.

La verifica fotogramma per fotogramma mostra una breve scomparsa del corpo a metà della muta e un ritardo nella comparsa dell’ambiente terrestre. In particolare il fotogramma 161 mostra un anello vuoto. Il filmato conserva il difetto. I tentativi successivi sono nel [registro Apple](../../../Docs/APPLE_CHECKS.md).

## Ripetere la cattura

Su Mac con Xcode e iOS 18.6 installato, dalla radice del progetto e con DerivedData libera.

```sh
GENESIS_RUNTIME=18.6 GENESIS_COMPACT=1 bash Tools/simulator.sh --chapter-20
```

Le registrazioni e i rapporti vengono scritti in DerivedData/Checks. Gli indici in edit.csv sono a base zero e inclusivi e valgono soltanto per le due registrazioni dell’esecuzione indicata sopra. L’impronta SHA-256 di Native.mp4 è `564b732b72048cd7f0353e52c29105521552e4447854e07f613634a93d7309b9`.
