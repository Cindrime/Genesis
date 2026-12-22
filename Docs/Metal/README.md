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

## Prime immagini RealityKit

[Simulatore iOS 18.6](https://github.com/Cindrime/Genesis/actions/runs/50982589037/job/157393971999) · [Valori Metal](ios-18.6.txt) · [Traccia della scena completa](termination-18.6.txt)

![Cellula di origine con membrana e nucleo, posa statica in RealityKit](skin.jpg)

La versione 6e9db85 ha prodotto sei scatti indipendenti con ARView.snapshot sul simulatore di iPhone 14 Pro Max. Ogni scatto misura 2796 × 1290 pixel. La cellula sopra usa la stessa topologia, gli stessi attributi e lo stesso shader della partita. Una sola posa a 0,3 secondi, con scrittura diretta nella mesh. Il test del kernel su iOS 18.6 ha prodotto un file identico a quello della prima esecuzione su iOS 18.5.

| Scena isolata | Riscontro visivo su iOS 18.6 |
|---|---|
| Vista vuota | Sfondo uniforme RGB 4, 12, 31 |
| Piano SimpleMaterial e piano UnlitMaterial | Sagome presenti ma centro nero in entrambi i casi, malgrado il colore ciano impostato |
| [Fondale](custom.jpg) | Piano con venature acquatiche visibili |
| [Origine](skin.jpg) | Membrana, nucleo e coda riconoscibili |
| [Origine senza HDR, profondità di campo e ombre di contatto](lean.jpg) | Corpo presente anche in questa configurazione |

Nel lancio successivo la scena del gioco si arresta nel thread di rendering. La traccia di CoreRE include perFrameAlloc e fillConstantBuffer. Le immagini isolate confermano che l’app può visualizzare una singola creatura su questo simulatore. Rimangono da esaminare le interazioni tra più materiali, modificatori della geometria e aggiornamenti continui delle pose.

Con GENESIS_CONTROLS=2 si confrontano la corolla con e senza movimento, una particella, una sorgente, il fondale con la creatura, il menu in quattro configurazioni e il mare. I controlli sono statici e non scrivono nella partita.

## Dal materiale alla scena

- La [sequenza di 352 pose](../../Media/Awakening/Portrait/README.md) verifica il cambio di topologia con il materiale reale in una scena statica attorno alla creatura.
- Il [filmato di Awakening](../../Media/Awakening/RealityKit/README.md) attraversa dodici verifiche nella scena del gioco, incluse le tre trasformazioni terrestri. La vista ha un terzo della larghezza e dell’altezza del simulatore. Il livello SwiftUI occupa l’intero schermo.
- Le prove della Faglia hanno confermato le prime sette scene nel gruppo di test. Un successivo lancio indipendente ha prodotto [un arresto nel trasferimento dei parametri di CoreRE](transfer-18.6.txt), dopo la prima posa e prima della conferma della prima luce. Non è possibile attribuirlo con certezza a una causa specifica. Su 18.5 un’esecuzione differente si è interrotta durante [l’inizializzazione del riverbero](audio-18.5.txt).
- L’esistenza del video è una verifica di quella esecuzione. Non dimostra la ripetibilità a risoluzione piena o le prestazioni su hardware fisico.
