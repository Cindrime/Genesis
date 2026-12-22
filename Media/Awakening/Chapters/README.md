# Nove capitoli nel simulatore iOS

[Filmati di Awakening](../README.md) · [Acquisti e prove gratuite](../../Vivaio/README.md) · [Registro completo](steps.txt)

App SwiftUI su iPhone 14 Pro Max simulato. La configurazione diagnostica usa la grafica Swift su CPU. Le immagini provengono da simctl, orientate in orizzontale e ridotte a 1456 × 672. Le scene sono preparate per collaudare funzionalità specifiche. I report acustici misurano il mix e la posizione del suono. Le prove del rendering RealityKit e Metal restano separate.

[Prima serie, 53 tappe](https://github.com/Cindrime/Genesis/actions/runs/50970605743/job/157354785886) · [Seconda serie, 34 tappe](https://github.com/Cindrime/Genesis/actions/runs/50971337897/job/157357213341)

Gli 87 rapporti di steps.txt riportano lo stato misurato al momento della cattura. Qui sono mostrate quattro immagini per capitolo. Per ogni prova iOS acquisisce un PNG dopo il segnale di scena pronta. In 1.1, healed e drift risultano identici. La posa viene ripetuta con due profili diversi, ma la vista diagnostica continua a usare la stessa mesh del giocatore.

## 1.1 · Tessuti

Boccone, recisione, ricrescita e cicatrice. 9 verifiche.

| | |
|---|---|
| ![swallow](swallow.jpg) | ![cut](cut.jpg) |
| ![budLeft](budLeft.jpg) | ![healed](healed.jpg) |

## 1.2 · Acque profonde

Passaggio del gigante, banco luminoso, vortice e oscurità. 10 verifiche.

| | |
|---|---|
| ![pilgrim](pilgrim.jpg) | ![lanterns](lanterns.jpg) |
| ![vortex](vortex.jpg) | ![midnightSea](midnightSea.jpg) |

## 1.3 · Genoma

Specializzazioni, muta e due sinergie. 8 verifiche.

| | |
|---|---|
| ![geneBranches](geneBranches.jpg) | ![geneBloom](geneBloom.jpg) |
| ![geneWhip](geneWhip.jpg) | ![geneTurbine](geneTurbine.jpg) |

## 1.4 · Caccia

Mira, presa del predatore, schivata e lesione della pinna. 16 verifiche.

| | |
|---|---|
| ![huntAim](huntAim.jpg) | ![huntCaught](huntCaught.jpg) |
| ![huntPerfect](huntPerfect.jpg) | ![huntFin](huntFin.jpg) |

## 1.5 · Rete trofica

Caccia, scarsità, ritorno e difese della popolazione. 10 verifiche.

| | |
|---|---|
| ![webHunt](webHunt.jpg) | ![webScarcity](webScarcity.jpg) |
| ![webReturn](webReturn.jpg) | ![webShell](webShell.jpg) |

## 1.6 · Generazioni

Eredità, uova pronte, schiusa e ramo precedente. 10 verifiche.

| | |
|---|---|
| ![novelGene](novelGene.jpg) | ![ripeClutch](ripeClutch.jpg) |
| ![hatching](hatching.jpg) | ![familyTree](familyTree.jpg) |

## 1.7 · Titani

Branchia, centro sicuro, primo dono e quattro innesti. 7 verifiche.

| | |
|---|---|
| ![fireGills](fireGills.jpg) | ![safeEye](safeEye.jpg) |
| ![goldenGift](goldenGift.jpg) | ![fourGrafts](fourGrafts.jpg) |

## 1.8 · Province

Fioritura, sbiancamento, estinzione e registro. 4 verifiche.

| | |
|---|---|
| ![amberGarden](amberGarden.jpg) | ![blanched](blanched.jpg) |
| ![lastPulse](lastPulse.jpg) | ![extinctionLedger](extinctionLedger.jpg) |

## 1.9 · Camera e suono

Inquadratura, angolo basso, filtro ambra e stampa in argento. 13 verifiche.

| | |
|---|---|
| ![leftThird](leftThird.jpg) | ![lowAngle](lowAngle.jpg) |
| ![amberProof](amberProof.jpg) | ![silverPrint](silverPrint.jpg) |

[JPEG prodotto dalla camera nel simulatore](silver-print.jpg)

## Correzioni dopo la prima acquisizione

Le verifiche iniziali controllavano la presenza dell’embrione e il centro del bersaglio. I margini visibili erano insufficienti. Dopo il controllo delle schermate ho corretto l’orbita dell’albero e la distanza diagnostica del titano. Il test della branchia tiene conto anche del raggio.

| Prima | Dopo |
|---|---|
| ![Primo uovo vicino ai sensori](ripeClutch-before.jpg) | ![Tre uova alla nuova distanza](ripeClutch.jpg) |
| ![Anello della branchia tagliato](fireGills-before.jpg) | ![Bersaglio con margine](fireGills.jpg) |

## Cosa è stato misurato

- Tessuti. La perdita del braccio sinistro passa dal 100% al 53,5% e poi a zero. La cicatrice rimane su 35 vertici. La posa di contatto registra quattro collisioni con il mantello.
- Ambiente. Nel vortice la penalità è 2,35 energia al secondo, nell’occhio è zero. Nella grotta il raggio visivo cresce da 4,49 a 9,74 con il doppio sensore.
- Genoma. Il controllo attraversa i due rami alternativi e acquista 48 specializzazioni distinte. Le cinque sinergie producono ciascuna due organi.
- Discendenza. La prova continua dalla prima deposizione alla morte, riparte dal salvataggio e attraversa la schiusa. Il discendente raccoglie la prima massa con il proprio corpo.
- Fotografia. Il controllo confronta due immagini campionate su una griglia da 48 × 24, verifica la differenza dall’originale e la cromaticità della stampa in argento. Il mix audio cambia direzione fra il predatore a destra e quello a sinistra.
