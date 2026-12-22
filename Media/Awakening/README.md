# Awakening · una vita intera

[Guarda il gameplay in RealityKit e Metal](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Native.mp4) · [Le dodici tappe e i limiti della registrazione](RealityKit/README.md)

[![La riva sotto le due lune](Native.jpg)](RealityKit/README.md)

Simulatore iPhone 14 Pro Max con iOS 18.6, vista 3D a risoluzione ridotta. Montaggio di 54 secondi senza audio da scenari pilotati, dalla nascita alla sfida con l’Alfa.

[Nove mutazioni in RealityKit e Metal · 22 secondi](Portrait/README.md)

[![Il primo mattino](FullCycle.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/FullCycle.mp4)

[Apri l’MP4 con audio](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/FullCycle.mp4) · [Ascolta il montaggio stereo dell’idrofono](Hydrophone.m4a)

La partita parte dal seed 2026 con un organismo appena nato. Un pilota invia gli input alla simulazione Swift. La registrazione accorcia gli spostamenti, conserva l’ordine degli eventi e chiude con una breve orbita sul nido. Le immagini e le scritte usano il [renderer di verifica su CPU](../../Tools/Playback/README.md). Il filmato documenta la simulazione e le geometrie procedurali. La resa RealityKit, gli shader Metal e l’interfaccia iOS vanno confrontati separatamente.

| Tempo | Evento |
|---|---|
| 00:03 | Prime pinne e presa dei tentacoli |
| 00:08 | Scarica bioelettrica |
| 00:15 | Madre delle Spore |
| 00:21 | Leviatano |
| 00:25 | Divoratore Abissale |
| 00:30 | L’Antico |
| 00:35 | Ritorno alla Culla |
| 00:38 | Emersione sotto le due lune |
| 00:46 | Primi passi |
| 00:52 | Sfida del nido |

La versione aggiornata applica alla membrana il segnale di digestione corretto, mantenendo lo stesso percorso. Il rapporto del pilota è in [route.txt](route.txt). La cadenza impostata per l’esportazione video non misura le prestazioni dell’app.

## L’app su iOS Simulator

[Apri i nove capitoli precedenti](Chapters/README.md) · [Passa al Vivaio](../Vivaio/README.md)

[![Emersione](Awakening.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Awakening.mp4)

[Emersione e sfida dell’Alfa · 26,5 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Awakening.mp4) · [Prima muta · 14,2 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Metamorfosi.mp4)

Sono riprese dell’app nel simulatore iPhone 14 Pro Max con SwiftUI e rendering Swift su CPU. La [prova](https://github.com/Cindrime/Genesis/actions/runs/50962216613/job/157327150278) usa comandi pilotati e registra con simctl. La prima mutazione parte da una nuova vita, poi un incontro preparato permette di osservare il combattimento. La traversata inizia da un salvataggio di prova all’Apice. Il pilota completa l’emersione, ottiene i tre adattamenti, sconfigge l’Alfa e protegge il nido.

Le registrazioni sono senza audio, ruotate in orizzontale e ridotte a 1560 × 720. Tutti i 265 e 142 fotogrammi acquisiti sono stati mantenuti nell’ordine originale, a 10 fotogrammi al secondo per la visione accelerata. I tempi di registrazione originali erano rispettivamente 75,48 e 34,84 secondi. I video non misurano le prestazioni del telefono né mostrano la resa di RealityKit.

[Rapporti delle dodici tappe](Simulator/steps.txt) · [Schermate](Simulator/) · [Gesti e prima partita](Journey/README.md) · [Negozio e prove di crescita](../Vivaio/README.md)
