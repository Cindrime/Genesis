# Due modi di nuotare · 0.4.0

[Guarda Getto · 5,7 s](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Metamorphosis/Jet.mp4) · [Guarda Vela · 14,4 s](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Metamorphosis/Sail.mp4) · [Confronta le traiettorie](../../TEST_RESULTS.md)

L’esperimento parte dalla stessa creatura con un solo grado di pinne. Sposta il cursore nel laboratorio per vedere come cambierà il corpo. Finché osservi la crescita restano disponibili 32 unità di biomassa. Confermare la seconda mutazione ne costa 11.

| Forma attuale | A metà della crescita |
|---|---|
| ![Una coppia di pinne](before.jpg) | ![Getto al 50%](half.jpg) |
| **Getto** · Seconda coppia stretta, più spinta nello scatto | **Vela** · Superficie più ampia, virata più rapida |
| ![Getto in laboratorio](jet.jpg) | ![Vela in laboratorio](sail.jpg) |
| ![Getto dopo la muta](jetSwim.jpg) | ![Vela dopo la muta](sailSwim.jpg) |

Il salvataggio automatico al termine della muta contiene 21 unità. Nelle immagini del nuoto il contatore è già a 22. Le prove quantitative di movimento si svolgono a parte, senza cibo o altri organismi.

## Una crescita interrotta

In una prova separata la sedicesima mutazione sviluppa la rigenerazione. Il test salva esplicitamente, chiude l’app e la riapre. Il pulsante indica il 25% e la creatura conserva il suo involucro traslucido.

![La crisalide nel menu al riavvio](restored.jpg)

| Prima della chiusura | Ripresa |
|---|---|
| ![Germoglio](bud.jpg) | ![Crescita in corso](growing.jpg) |
| **Ultima parte della muta** | **Ritorno nella Culla** |
| ![Fase avanzata](lastMolt.jpg) | ![Creatura di Apice](mature.jpg) |

## Provenienza

[Sessione Apple 50729238988](https://github.com/Cindrime/Genesis/actions/runs/50729238988) sulla revisione 366a60a. App Debug in esecuzione nel simulatore di iPhone 14 Pro Max. Per ripetere il percorso usare `Tools/simulator.sh --fins` con Xcode. La prova imposta la qualità alta per Getto e ridotta per Vela. I comandi sono automatici e l’avanzamento si ferma durante le acquisizioni statiche.

Le registrazioni simctl sono senza audio, ruotate in orizzontale e convertite in H.264 a 1560 × 720 con cadenza di esportazione a 30 fotogrammi al secondo. Le attese sono conservate. La durata dei video dipende anche dal simulatore e non misura la velocità delle due forme. Le immagini sono acquisizioni JPEG a 2796 × 1290. Restano da verificare tocco, tempi e fluidità sul telefono fisico.
