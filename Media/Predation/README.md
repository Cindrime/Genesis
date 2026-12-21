# Predazione · Genesis 0.6

[Entrambe le scene a metà velocità](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Predation.mp4) · [Schivata a 300 ms](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Evade.mp4) · [Contrattacco del Guardiano](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Predation/Counter.mp4) · [Dati e limiti](../../TEST_RESULTS.md)

Le scene provengono dal simulatore di iPhone 14 Pro Max. La prova Debug prepara un incontro ripetibile, ferma il gioco per acquisire le schermate e usa i comandi del gioco per la schivata e il morso. I due filmati singoli sono privi di audio e conservano le attese del simulatore. Il montaggio di 10,47 secondi antepone una schermata a ogni incontro, riproduce le azioni a metà velocità e taglia le attese finali. La cattura del contrattacco inizia a colpo appena avvenuto. Il momento precedente proviene dalla schermata del fianco. La velocità di acquisizione non misura la fluidità su telefono.

## L’Assalitore

La larva si trova a 2,6 unità dall’Assalitore. La mira resta fissa per 550 ms. Nel primo tentativo il giocatore rimane fermo. Nel secondo lo scatto verso destra parte dopo 18 passi, pari a 300 ms di simulazione.

| [Fascio iniziale](https://github.com/Cindrime/Genesis/actions/runs/50735852040) | [Fascio corretto](https://github.com/Cindrime/Genesis/actions/runs/50736560048) |
|---|---|
| ![Primo settore ampio](wide.jpg) | ![Mira stretta sulla larva](sector.jpg) |
| Senza comando | Con scatto laterale |
| ![Barra della salute dopo il colpo](struck.jpg) | ![Barra piena dopo la schivata](evaded.jpg) |

## Guardiano e sorgente

A parità di distanza e salute, il Guardiano ruota di un quarto di giro fra le due prove. Le spine si trovano ora sul percorso del morso. Il bordo ambra sul pulsante avverte del rischio. La prova del contrattacco parte con 14 punti salute e termina con la [causa della sconfitta](counterLoss.jpg).

| Testa esposta | Fianco protetto |
|---|---|
| ![Attacco frontale](headOn.jpg) | ![Attacco fra le spine](flank.jpg) |
| Sorgente sulla rotta | Centro dentro l’anello |
| ![Previsione della traiettoria](approach.jpg) | ![Avviso per uscire](burn.jpg) |

## Il giocatore nel banco

Il seed 2026 viene osservato per 1.800 passi senza input e ripristinando a ogni passo energia e salute. La fotocamera e la fauna rispondono alla nuova simulazione. La forma turchese al centro è il giocatore. Le due colonne confrontano l’esito di due partite iniziate nelle stesse condizioni.

| [0.5](../Population/README.md) | 0.6 |
|---|---|
| ![Foresta a 48 metri nella 0.5](../Population/forestScene.jpg) | ![Foresta nella 0.6](forestContact.jpg) |
| ![Abisso a 132 metri nella 0.5](../Population/deepScene.jpg) | ![Abisso nella 0.6](deepContact.jpg) |

## Riproduzione

Esegui `Tools/simulator.sh --contact` su macOS con Xcode. La sequenza e le condizioni sono in [ContactCheck](../../App/ContactCheck.swift) e [SimulatorCheck](../../App/SimulatorCheck.swift). I file della prova sono in DerivedData/Checks. La rotazione di 90° in senso antiorario orienta le catture del simulatore per la lettura orizzontale. I due video singoli sono ricodificati in H.264 a 1560 × 720 con cadenza di consegna di 30 fotogrammi al secondo, conservando il tempo originale. Le schermate sono JPEG a 2796 × 1290.
