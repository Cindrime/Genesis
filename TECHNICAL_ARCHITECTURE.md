# Architettura

Il target iPhone include le cartelle sincronizzate Core e App. SwiftPM compila separatamente Core e i test XCTest. Gli strumenti CLI sono esclusi dall'app.

- World applica gli input a passi fissi di 1/60 s e produce eventi. Il generatore congruenziale a 64 bit appartiene alla partita. Behavior distribuisce le decisioni dei 32 agenti su dodici passi e le opportunità di attacco su sei. Le collisioni sono a coppie, con impulso e inerzia. Prima di ampliare la popolazione misurare il costo quadratico.
- Evolution definisce i gradi e compone i tessuti. Anatomy costruisce anelli lungo curve deformate, triangoli e normali dalle tangenti locali. La posa usa fase, velocità di nuoto per stato, flessione residua e progresso del gesto. Il confronto dei tessuti identifica le nuove strutture da far crescere. Una nuova famiglia richiede aggiornamento delle tabelle, conseguenza simulata, geometria e migrazione del salvataggio.
- OceanRenderer usa ARView in modalità non AR e PerspectiveCamera. Un LowLevelMesh per organismo contiene posizione, normale e coordinate con codice del tessuto e parametro longitudinale. Il buffer degli indici rimane stabile finché anatomia e dettaglio non cambiano. L'eroe usa 20 × 14 intervalli, le forme lontane 10 × 7. Le pose degli altri organismi si aggiornano a fotogrammi alterni. Due soglie evitano cambi continui di dettaglio. Le particelle passano da 64 a 22 nel profilo ridotto.
- Lagoon.metal implementa emissione, trasparenza, bordi luminosi, attenuazione in profondità, caustiche, aloni e archi elettrici. La luce morbida è stilizzata nello shader. Le superfici trasparenti richiedono verifica dell'ordine di composizione su GPU.
- Game coordina CADisplayLink, ciclo di vita, autosalvataggio ogni 600 passi, pausa ed evoluzione. Genesis e Sonar gestiscono i controlli SwiftUI. L'interfaccia legge lo stato della partita. La sintesi a 44,1 kHz è separata dai nodi AVAudioEngine e dagli impulsi UIKit.
- Archive serializza il mondo in JSON versione 1, con stato del generatore, animali e risorse. Scrittura atomica in Documents/ocean-v1.json. UserDefaults conserva le preferenze. Non ci sono servizi remoti.

## Rischi di prestazione

Il lavoro su vertici avviene sulla CPU nel thread principale. Misurare in Release i tempi di simulazione, copia su GPU, rendering e aggiornamenti SwiftUI. Controllare anche il costo di creazione delle mesh, il numero di entità trasparenti, il picco di memoria nelle mutazioni e la temperatura. Se necessario raggruppare il particolato e spostare la deformazione su GPU conservando la versione Swift di riferimento.
