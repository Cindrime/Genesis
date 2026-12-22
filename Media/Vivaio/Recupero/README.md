# Effetti di Azzurra e Corallina

[Prova iOS completata](https://github.com/Cindrime/Genesis/actions/runs/50973060025/job/157362885064) · [Tabella delle dosi](../../../Docs/VIVAIO.md) · [Corrente gratuita](../Corrente/README.md)

Simulatore iPhone 14 Pro Max, app Release 20. Prova isolata nel Vivaio, senza il fondale 3D. Prezzi fittizi e acquisti locali con StoreKitTest. Le sei schermate XCUIScreen sono state ridotte a 1456 × 672.

La prova parte con una creatura dotata di tentacoli, 68 energia, 87 salute, una lesione sinistra del 50% e una destra del 12,5%. La massa iniziale è zero. Il codice di prova prepara queste condizioni solo al primo avvio.

## Energia

![Prima dose di Azzurra disponibile nel catalogo](EnergyPreview.jpg)

La richiesta simulata richiede l’autorizzazione. Il test controlla che la dose non sia accessibile e che Acquista lasci il posto ad Aggiorna stato. Passa a Corallina e controlla che l’avviso rimanga legato ad Azzurra. Infine torna alla prima scheda e approva l’acquisto in StoreKitTest.

![Richiesta in corso](Pending.jpg)
![Dopo la dose, massa 4 ed energia recuperata 32](EnergyGain.jpg)

## Cura

La prima dose di Corallina aggiunge 4 massa, ripristina 13 salute e ripara 25 punti percentuali del tentacolo sinistro e 12,5 del destro. L’anteprima successiva prevede soltanto la riparazione del restante 25% a sinistra.

![Anteprima senza la conferma della scheda precedente](HealingPreview.jpg)
![Effetti ottenuti e anteprima aggiornata](HealingGain.jpg)

## Riapertura

Il test chiude e riapre il processo. Controlla che sia rimasta la massa totale di 8, che Azzurra indichi il pieno recupero e che la previsione di Corallina mostri ancora il 25% a sinistra. Entrambe le colture restano acquistate e nessuna prima dose può essere riscossa due volte.

![Recupero conservato dopo la riapertura](RecoverySaved.jpg)
