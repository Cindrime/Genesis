# Dalla cellula all’Apice

[![Organismo dopo la nona mutazione](../Portrait.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Portrait.mp4)

[Filmato MP4](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Awakening/Portrait.mp4) · [Cronologia delle 352 pose](poses.csv) · [Esecuzione iOS 18.6](https://github.com/Cindrime/Genesis/actions/runs/50993873986/job/157430595136)

Serie di immagini ARView.snapshot dal simulatore iPhone 14 Pro Max. Durata 22 secondi, 1920 × 886, H.264 senza audio. Si vede un singolo organismo, isolato dal resto della scena per esaminare ogni innesto. La camera arretra al quinto cambiamento. Gli organi nascono con la procedura di muta del gioco. Il numero di vertici passa da 1.836 a 9.738.

| Secondi | Osservazione |
|---|---|
| 0 | Cellula di origine |
| 2 | Prima coppia di pinne e ingresso in Adattamento |
| 4 | Tentacoli |
| 6 | Elettrociti |
| 8 | Sensori |
| 10 | Spinta a getto e ingresso in Predominio |
| 12 | Spine |
| 14 | Apparato rigenerativo |
| 16 | Carapace |
| 18 | Seconda coppia di tentacoli e Apice |
| 20 | Morso a vuoto e ritorno al nuoto |

Il [controllo Swift](../../../App/NativePortrait.swift) prepara 300 di biomassa e cinque prede già catturate. Esegue nove acquisti evolutivi con World.evolve e resta con 136 di massa. Usa Skin, la deformazione di Anatomy e lo shader Metal chromatophore. La scrittura dei vertici avviene sul buffer accessibile dalla CPU. Non viene eseguito il trasferimento asincrono con blit della scena completa. Il ciclo aspetta una cattura prima di calcolare la posa successiva. I 16 campioni per secondo simulato determinano la velocità di riproduzione. Il tempo effettivo di acquisizione è molto maggiore. Questa sequenza non misura le prestazioni e non riproduce l’intera partita.

## Controllo dei bordi

Nella [prima acquisizione](https://github.com/Cindrime/Genesis/actions/runs/50987631672/job/157410334763) la punta della coda finiva fuori campo. [Fotogramma 318 prima](original.jpg) · [Stessa posa dopo](../Portrait.jpg). La nuova camera si allontana dolcemente fra il decimo e l’undicesimo secondo. A ogni posa un controllo verifica che tutti i vertici proiettati rimangano entro il 90% della semialtezza e il 190% della semialtezza in orizzontale, su questo schermo largo.

| Controllo a 466 × 215 | Immagini distinte | Immagini sul bordo | Margine minimo |
|---|---:|---:|---:|
| [Prima versione](original.csv) | 352 | 122 | 0 px |
| [Seconda acquisizione](exposures.csv) | 352 | 0 | 19 px |
| [MP4 decodificato](playback.csv) | 352 | 0 | 19 px |

L’analisi usa una soglia di 72 su almeno un canale RGB a 8 bit per distinguere l’organismo dallo sfondo blu. Il margine è la distanza minima di quei pixel da uno dei quattro lati. Il controllo geometrico copre anche i tessuti scuri. L’analisi è specifica per questo sfondo.

## Ripetizione

Su Mac con Xcode e runtime iOS 18.6, partendo dalla radice del progetto con DerivedData libera, poi con Python 3, ffmpeg e ffprobe per la codifica.

```sh
GENESIS_RUNTIME=18.6 bash Tools/simulator.sh --portrait
python3 Tools/Release/portrait.py DerivedData/Checks/Portrait DerivedData/Film
```

Il file MP4 conserva l’ordine delle catture, senza fotogrammi interpolati. Impronta SHA-256 del filmato archiviato nel ramo di sviluppo, `38c1c889feb0254d78d5e7cdb76c23f7b39f221f5327bae71efb4250eb53fe52`.
