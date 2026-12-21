# Titani · Due risposte alla stessa onda

[Nuota a destra](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Escape.mp4) · [Resta al centro](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Stay.mp4) · [Ascolta l’Antico](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Ancient.wav) · [Ascolta il Divoratore](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Titans/Lunge.wav)

A 164 m l’Antico si prepara a emettere un impulso. Osserva il conto alla rovescia, il bordo tratteggiato e il sonar in alto a destra. Quando il cerchio diventa rosso, il centro della creatura deve trovarsi fuori dal campo.

| Avviso a 2,1 s | Durante l’onda |
|---|---|
| ![Prima prova al centro](waveAim.jpg) | ![Senza comandi la salute scende sotto 99](waveHit.jpg) |
| ![Stesso stato ricaricato](waveRetry.jpg) | ![Nuotando a destra la salute rimane a 100](waveClear.jpg) |

| Quiete | Due minacce insieme |
|---|---|
| ![Segnale azzurro di quiete](stillWater.jpg) | ![L’Assalitore prepara la scarica mentre l’Antico prepara l’onda](twinWarnings.jpg) |

| Attesa del Divoratore | Affondo |
|---|---|
| ![Rotta prevista e avviso ambra](lungeAim.jpg) | ![Il cerchio rosso segue il Divoratore](lungeHit.jpg) |

| Foresta Sinaptica | Fosse Cremisi |
|---|---|
| ![Area verde di recupero della Madre delle Spore](spores.jpg) | ![Il Leviatano crea un vortice](vortex.jpg) |

## Come sono state raccolte le prove

La [sessione con Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50738593985) esegue il commit 648c947. Il simulatore di iPhone 14 Pro Max usa la build Debug dell’app. Per ripetere la prova esegui `Tools/simulator.sh --titans` dalla radice del progetto. Ogni scena di partenza viene preparata nel gioco e riletta dall’archivio. Nella prova dell’onda il mondo riparte dal passo 605 senza fauna o cibo. I controlli automatici applicano il comando a destra dopo 18 passi dalla ripresa, per 76 passi, senza scatto. Dal passo 771 si verifica il risultato con l’onda ancora attiva.

Le dieci schermate provengono dai PNG di simctl ruotati e convertiti in JPEG. I due filmati originali a cadenza variabile sono ruotati e ricodificati in H.264 a 1560 × 720, 30 fotogrammi al secondo. La simulazione si ferma per la cattura delle schermate, anche alla fine di ciascuna clip. Il tempo del filmato non misura la durata esatta dell’avviso o la fluidità su telefono.

I video sono muti. I WAV mono a 44,1 kHz sono esportazioni separate del sintetizzatore Swift prima del mixer. L’Antico emette due note discendenti, il Divoratore tre ascendenti. [Risultati e limiti delle prove](../../TEST_RESULTS.md)
