# Materiale della membrana sul simulatore iOS

[Campioni emessi dalla GPU del simulatore](ios-18.5.txt) · [Job completo](https://github.com/Cindrime/Genesis/actions/runs/50977569131/job/157377634681) · [Verifica della build](https://github.com/Cindrime/Genesis/actions/runs/50977569131/job/157377634994)

Il Mac Intel ha avviato il simulatore iPhone 14 Pro Max con iOS 18.5. Il processo Metal ha compilato ed eseguito un kernel che chiama la stessa funzione [mantleSample](../../App/Chromatophore.h) usata dal materiale [chromatophore](../../App/Lagoon.metal). Sono stati letti 30 campioni. Gli incrementi e le variazioni previsti sono stati verificati in Swift. La prova della scena completa si è invece arrestata dopo l’invio della prima posa.

## Lettura dei campioni

I tre canali di emissione sono lineari e possono superare 1. L’opacità è compresa fra 0 e 1. I valori sono arrotondati a tre cifre decimali e precedono composizione, tonemapping e illuminazione della scena. Si tratta di un punto della superficie, a una fase, una normale e una direzione di vista definite nel test.

| Segnale | Rosso | Verde | Blu | Opacità |
|---|---:|---:|---:|---:|
| Base | 0,023 | 0,520 | 0,444 | 0,440 |
| Aurora | 0,415 | 0,150 | 0,429 | 0,440 |
| Membrana terrestre | 0,026 | 0,668 | 0,570 | 0,610 |
| Mimetizzazione | 0,023 | 0,520 | 0,444 | 0,084 |
| Digestione | 0,518 | 1,060 | 0,519 | 0,250 |
| Cicatrice | 1,000 | 0,690 | 0,390 | 0,790 |
| Veleno | 0,676 | 1,090 | 0,065 | 0,440 |
| Febbre | 1,090 | 0,065 | 0,436 | 0,440 |

La lettura del segnale di digestione produce gli stessi quattro valori anche invertendo la coordinata della texture. La crescita dei polmoni e la variazione di emissione durante il respiro hanno controlli separati nella simulazione Swift. Il test Metal confronta il polmone fra due fasi e controlla il segnale di muta, il danno, l’attenuazione in profondità e la validità numerica dei tessuti.

## Confini della prova

Il [programma Swift](../../Tools/Release/MantleProbe.swift) e il [kernel di verifica](../../Tools/Release/MantleProbe.metal) sono esterni al target del gioco. Un processo su CoreSimulator esegue la funzione con coordinate fornite dal test. Non verifica la trasmissione degli attributi da LowLevelMesh al materiale, il disegno delle entità, la sovrapposizione delle trasparenze o gli altri materiali. La schermata del gioco non viene registrata da questo test.

Nel processo dell’app la [traccia di lancio](launch-trace.txt) arriva a First pose submitted. Lo [stack della terminazione](termination.txt) riporta SIGSEGV nel thread di rendering di CoreRE durante la preparazione dei buffer. La chiamata è successiva alla costruzione della scena. Questi dati non determinano la causa del difetto né l’esito su un telefono.

## Ripetizione su Mac

Con Xcode e il runtime richiesto installati, dalla radice del progetto e con le cartelle delle prove libere, eseguire il comando seguente.

```sh
GENESIS_RUNTIME=18.5 GENESIS_METAL_CHECK=1 GENESIS_CONTROLS=1 bash Tools/simulator.sh --suite
```

Il comando crea un simulatore temporaneo. GENESIS_RUNTIME accetta una versione esatta, earliest o latest. Il limite inferiore è iOS 18. La prova Metal tenta la lettura prima di avviare la scena. Il file DerivedData/metal-check.txt conserva il risultato anche in caso di errore della scena successiva. I sei controlli facoltativi avviano processi separati senza toccare un salvataggio esistente. Il comando termina con errore se il test Metal richiesto o una delle tappe dei capitoli fallisce.
