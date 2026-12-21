# Ritorno dal Santuario · 0.9

[Guarda la risalita](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Profiles/Return09.mp4) · [Misure complete](../../TEST_RESULTS.md) · [Verifica Xcode](https://github.com/Cindrime/Genesis/actions/runs/50749418052)

## Stessa partita, stesso istante

Il pilota carica la partita con seme 2033, blocca la simulazione al passo 6.574 e cambia la preferenza grafica. Rimangono attivi sei organismi. Il Cacciatore a sinistra del giocatore passa alla geometria più leggera. La creatura controllata mantiene tutti gli organi. Le pose continuano a respirare durante le schermate.

| Dettagli elevati · 23.323 vertici | Risparmio · 19.409 vertici |
|---|---|
| ![Santuario a dettaglio alto](perfHigh.jpg) | ![Santuario in risparmio](perfLow.jpg) |

## Entrare nella galleria e tornare in mare

Nella galleria restano 3.900 vertici per la forma con le prime pinne. Alla riapertura della fotocamera tornano sei geometrie per un totale di 19.409 vertici. Nel passaggio al nuoto e al profilo alto tornano i 23.323 iniziali.

| Prima forma adattata | Ritorno alla forma attuale |
|---|---|
| ![Galleria 3D alle prime pinne](perfGallery.jpg) | ![Inquadratura di profilo](perfPhoto.jpg) |
| **Ripresa a energia zero** | **Raccolta dopo circa 3 s di gioco** |
| ![Ritorno al Santuario](perfBack.jpg) | ![Riserve ripristinate nell’Abisso Silente](perfRise.jpg) |

## Cadenza

![Letture brevi dei due profili nel simulatore](perfReport.jpg)

Il simulatore ha popolato le due distribuzioni. Le misure includono solo brevi segmenti di prova in Debug. I due profili sono indicati come sessioni brevi. L’acquisizione automatica si posiziona in fondo a Opzioni. Il testo del [rapporto di prova](intervals.txt) proviene dall’app. La condivisione dal foglio di sistema resta da provare su iPhone.

## Origine dei materiali

Acquisizioni da simctl su simulatore di iPhone 14 Pro Max al commit a1ef3f3. Il filmato è una registrazione continua senza audio di circa 6,37 secondi. Comprende le attese del simulatore e i comandi automatici. È stato ruotato e ricodificato in H.264 a 1560 × 720 con 30 fotogrammi al secondo per la riproduzione. Le schermate sono ruotate e convertite in JPEG. La frequenza del file video non misura le prestazioni dell’app. I [conteggi](scene.csv) coprono le mesh delle creature abilitate dalla scena. Sono esclusi fondali, titani, particelle e altri effetti.
