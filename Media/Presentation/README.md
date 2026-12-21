# Stirpe e risalita · 0.8

[Le cinque forme nel diario](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/History.mp4) · [La risalita da 164 m](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Presentation/Ascent.mp4) · [JPEG della fotocamera](photograph.jpg)

## Dalla prima cellula alle Ali di marea

La galleria ricostruisce la sequenza della partita in pausa. Il cursore permette di scegliere tutti e diciassette gli stati della stirpe completa. Queste cinque tappe mostrano gli ingressi nelle quattro fasi e l’impronta finale.

| Origine · 0 | Adattamento · 1 |
|---|---|
| ![La prima cellula](origin08.jpg) | ![Le prime pinne](first08.jpg) |
| **Predominio · 5** | **Apice · 9** |
| ![I primi elettrociti](middle08.jpg) | ![Pinne di secondo grado](apex08.jpg) |

![Corona Ali di marea · 16 gradi](crest08.jpg)

## Il diario sopravvive alla chiusura del gioco

| Ultima muta, prima della chiusura | Dopo la riapertura |
|---|---|
| ![Muta in corso](bud.jpg) | ![Ripresa dal salvataggio](restored.jpg) |
| **Crescita** | **Forma completa** |
| ![La corona si apre](growing.jpg) | ![La creatura torna a nuotare](mature.jpg) |

## Fotografia

| Griglia dei terzi | Comandi dopo lo scatto |
|---|---|
| ![Inquadratura di profilo](viewfinder.jpg) | ![Il comando di condivisione è disponibile](exported.jpg) |

Il file qui sotto proviene dalla vista RealityKit, prima della sovrapposizione dei comandi. Tocca l’immagine per aprire il JPEG.

[![Immagine esportata dall’app](photograph.jpg)](photograph.jpg)

## Risalire senza riserve

Lo stato iniziale deriva dalla simulazione Swift del seed 2033 con Vela e mimetismo al passo 6.574. Guarda la freccia sotto le barre e i petali verdi attorno al seme. Il pilota delle prove automatiche mantiene la risalita, attende 300 ms e segue il suggerimento a ogni passo finché è presente. Non usa attacco o scatto. La prova in app osserva i primi tre secondi. Il [confronto dei 272 percorsi completi](../../TEST_RESULTS.md) usa un altro protocollo, con arrivo nella Culla e continuazione in esplorazione libera.

| Partenza con energia zero | Dopo tre secondi di simulazione |
|---|---|
| ![Testo standard](compass.jpg) | ![Testo standard dopo la raccolta](replenish.jpg) |
| ![Testo molto grande](compassXXXL.jpg) | ![Testo molto grande dopo la raccolta](replenishXXXL.jpg) |
| ![Prima categoria di accessibilità](compassAX.jpg) | ![Prima categoria di accessibilità dopo la raccolta](replenishAX.jpg) |

<details>
<summary>Confronta la prima acquisizione e la correzione</summary>

Nella prima verifica il suggerimento nascondeva l’energia e l’avviso dell’Antico risultava incompleto con il testo accessibile. Le schermate di sinistra provengono dal commit 243b43b. A destra il commit 176c447 mostra lo stesso stato della partita.

| Prima | Dopo |
|---|---|
| ![Barre coperte](prior.jpg) | ![Freccia sotto le barre](compass.jpg) |
| ![Avviso troncato](priorAX.jpg) | ![Avviso completo](compassAX.jpg) |

</details>

## Confrontare i comandi

| Formato di sistema | Diario | Laboratorio | Fotocamera |
|---|---|---|---|
| Large | [Apri](journal08.jpg) | [Apri](lab08.jpg) | [Apri](viewfinder.jpg) |
| XXXL | [Apri](journal08XXXL.jpg) | [Apri](lab08XXXL.jpg) | [Apri](viewfinderXXXL.jpg) |
| Accessibility Medium | [Apri](journal08AX.jpg) | [Apri](lab08AX.jpg) | [Apri](viewfinderAX.jpg) |

## Origine dei materiali

La [verifica Apple](https://github.com/Cindrime/Genesis/actions/runs/50741356241) esegue il commit 243b43b su simulatore di iPhone 14 Pro Max. Le scene di muta hanno una sequenza di mutazioni predisposta. Le immagini e la registrazione della risalita provengono dalla [verifica delle correzioni](https://github.com/Cindrime/Genesis/actions/runs/50746006880) sul commit 176c447, dopo aver spostato la guida sotto le barre. Lo stato della risalita proviene da una partita separata. Il pilota usa i comandi del gioco senza generare eventi touch di sistema. La prova controlla il contenuto del JPEG e non attiva la condivisione verso altre app.

Le schermate simctl sono state ruotate in orizzontale e convertite in JPEG. La foto è il file originale. Il filmato della stirpe apre con due secondi della schermata Origine. Seguono i primi diciassette secondi della registrazione che inizia già alle prime pinne. Il filmato della risalita conserva l’intera ripresa. Entrambi sono muti e includono le attese tra le schermate. Il formato di consegna è H.264, 1560 × 720, 30 fotogrammi al secondo. Questi dati non misurano le prestazioni sul telefono.
