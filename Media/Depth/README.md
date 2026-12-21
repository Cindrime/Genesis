# Le profondità di Genesis

Immagini di SwiftUI e RealityKit in esecuzione nel simulatore di iPhone 14 Pro Max. La prova imposta partite con seed 2026, le serializza e le ripristina. Ogni inquadratura è indipendente. Le immagini PNG di simctl sono state orientate in orizzontale e codificate in JPEG, 2796 × 1290. La banda nera a sinistra è il ritaglio simulato per la fotocamera.

## Segnali e pericoli

| Madre delle Spore · 44 m | Leviatano · 85 m |
|---|---|
| ![Foresta Sinaptica](mother.jpg) | ![Fosse Cremisi](leviathan.jpg) |
| Attesa · 123 m | Affondo · 123 m |
| ![Traiettoria prevista](warning.jpg) | ![Divoratore in movimento](devourer.jpg) |
| L’Antico · 164 m | Ultimo innesto · Rigenerazione |
| ![Santuario](ancient.jpg) | ![Crisalide](lastMolt.jpg) |

## Una muta interrotta

[Prova nativa ef4d129](https://github.com/Cindrime/Genesis/actions/runs/50727673708). Il processo viene chiuso al 26% della trasformazione e riaperto sullo stesso simulatore. Il menu presenta il modello adulto. Scegliendo Continua, la muta riprende dalla crescita salvata.

| Prima della chiusura | Menu al riavvio |
|---|---|
| ![Primo quarto](bud.jpg) | ![Ripristino](restored.jpg) |
| Ripresa della muta | Ritorno al nuoto |
| ![Germinazione](growing.jpg) | ![Creatura completa](mature.jpg) |

## Otto impronte

Nel laboratorio tutte le famiglie hanno due gradi. Ogni creatura è nata dalla scelta di un primo organo diverso.

| Ali di marea | Braccia nastriformi |
|---|---|
| ![Pinne](fin.jpg) | ![Tentacoli](tendril.jpg) |
| Raggiera | Scudo lunare |
| ![Spine](thorn.jpg) | ![Carapace](shell.jpg) |
| Archi di plasma | Velo notturno |
| ![Elettrociti](volt.jpg) | ![Mimetismo](veil.jpg) |
| Antenne a ventaglio | Rosetta vitale |
| ![Sensori](antenna.jpg) | ![Rigenerazione](repair.jpg) |

## Confronti animati su CPU

[Otto crescite simultanee](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Depth/Crowns.mp4) · 7 secondi a metà velocità. In alto pinne, tentacoli, spine e carapace. In basso elettrociti, mimetismo, sensori e rigenerazione. Tutte le creature ottengono come ultimo innesto il secondo grado di rigenerazione.

[Presa al rallentatore](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Depth/Grasp.mp4) · 4 secondi a un decimo della velocità. In alto le curve libere, in basso i bracci seguono la preda davanti, di lato e dietro.

![Confronto fra tentacoli liberi e agganciati](Grasp.png)

Entrambi i filmati usano proiezione ortografica e colori diagnostici senza audio. Per rigenerarli eseguire `Tools/Inspect/record.sh` con Swift e FFmpeg. Per ripetere le scene in RealityKit usare `Tools/simulator.sh --deep` con Xcode.

## Confronti di controllo

Le [prime immagini](https://github.com/Cindrime/Genesis/actions/runs/50725201900) mostravano [il velo sotto il suggerimento](Checks/earlyVeil.jpg) e [una crisalide abbagliante](Checks/earlyMolt.jpg). Alla [seconda prova](https://github.com/Cindrime/Genesis/actions/runs/50726488309) la selezione del laboratorio e il suggerimento sono cambiati. [Prova con testo ingrandito](Checks/largeText.jpg). Nella [crisalide senza bagliore centrale](Checks/hiddenMolt.jpg) il corpo risultava ancora invisibile.

Il controllo locale `python3 Tools/checkImages.py` cerca i pigmenti e i riflessi del corpo in un ritaglio centrale e la selezione verde nella griglia. Questi indicatori sono calibrati sulle pose di questa galleria. Qualsiasi modifica a camera, colore o impaginazione richiede un nuovo controllo visivo.
