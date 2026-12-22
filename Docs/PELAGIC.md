# La marea delle lanterne

## In immersione

- **Lanterne dorate**. Nuota nella stessa direzione del banco. Le larve restituiscono fino a 4,2 unità di energia al secondo anche agli animali vicini. Non forniscono biomassa. La scia può quindi tenere in vita anche un inseguitore.
- **Tempesta biologica**. I vortici viola trasportano spore che assorbono energia e spingono di lato. Attraversa la fascia solo se puoi raggiungere il cerchio chiaro. L'occhio si sposta insieme alla corrente e protegge dalle spore, lasciando attive le altre minacce. Ogni grado di carapace attenua la perdita.
- **Penombra**. Le insenature oscure e l'acqua profonda riducono la percezione degli animali. I sensori recuperano parte della portata del sonar, della ricerca dei semi e del rilevamento dei bersagli. Sensori e organi elettrici allargano l'alone di luce sotto il nuotatore.

L'avviso di marea cede spazio ai pericoli urgenti, alla carica dell'attacco e agli scontri con i titani.

## Simulazione e resa

Il campo in `Core/PelagicWeather.swift` dipende da tempo di simulazione e profondità. Ogni 72 secondi il transito cambia direzione e dopo quattro transiti ricomincia il ciclo. Non consuma numeri casuali e non aggiunge dati al salvataggio. La posizione del banco e del vortice resta fissa durante la pausa. L'effetto superficiale delle increspature, il battito delle pinne e lo scintillio seguono il tempo dello shader.

Il banco restituisce energia in un'ellisse con semiassi 4,1 e 2,45. La tempesta drena fino a 2,35 unità al secondo divise per `1 + 0,6 × carapace`. La forza è nulla fino al raggio 1,65, massima fra 2,75 e 4,5 e nulla oltre 6,25. Alla corrente ordinaria si aggiungono fino a 1,13 unità tangenziali e 0,22 radiali. La vista perde fino al 31% per la penombra e al 19% per le spore. I sensori dividono questa penalità per `1 + 1,65 × sensori`.

`App/PelagicStage.swift` e `App/Pelagic.metal` rappresentano il banco con una sola mesh procedurale di 43 larve, 17 in risparmio. Le coordinate UV codificano l'indice dell'individuo e la distanza dal muso. La deformazione sfasa il battito delle pinne e la flessione caudale. Per il vortice una superficie traslucida indica il rischio e un buffer riutilizzabile muove 144 spore, 52 in risparmio. La luce diffusa approssima tre metri di colonna d'acqua campionando 5 punti lungo la direzione di vista, 2 in risparmio. La profondità passata allo shader è arrotondata a 2 metri. L'oscuramento agisce sul fondale, lasciando leggibili cibo e segnali di pericolo.

Ogni colonia visibile campiona la stessa corrente del nuotatore. La direzione viene riportata nel sistema di riferimento della colonia e quantizzata a passi di 1/7. Il materiale è condiviso fra piantine simili. Gli aggiornamenti sono sfalsati ogni 6 fotogrammi, 3 in risparmio. La deformazione in `currentSway` cresce con il quadrato dell'altezza e mantiene fisse le radici.

## Scenari riproducibili

Usare `swift test --filter PelagicWeatherTests` per energia, inerzia, visibilità, geometria e continuità del salvataggio. Per il controllo visivo impostare `world.clock` e `world.tick = Int(world.clock * 60)`, energia a 55 e nessun titano attivo. Verificare entrambi i profili, l'orbita in modalità foto e la ripresa dopo la pausa.

| Secondi | Profondità | Posizione X,Z | Cosa osservare |
|---|---|---|---|
| 1 | 4 m | 0, 0 | Fasci animati, rilievi leggibili, piante ancorate |
| 20 | 4 m | 0, 0 | Lanterne in transito e recupero di energia |
| 52 | 4 m | 3, 0 | Spore viola, spinta e perdita di energia |
| 52 | 4 m | 0, 0 | Cerchio di riparo e assenza di drenaggio da spore |
| 1 | 4 m | 9, −5 | Confrontare cono di percezione e alone con e senza sensori |
| 1 | 124 m | 0, 0 | Fondale oscurato e luce organica. Usare un organismo resistente alla pressione |

Questi scenari descrivono risultati attesi. Il collaudo del rendering e le misure di prestazione richiedono l'esecuzione dell'app. I test del modulo Swift non misurano il costo Metal né certificano la resa grafica.
