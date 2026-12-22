# Anteprima interattiva del Vivaio

Dalla radice del progetto, con Swift 6 e Python 3.10 o successivo, genera il frammento per il lettore e controllalo con un verificatore indipendente.

```sh
Tools/Vivaio/export.sh > /tmp/genesis-vivaio.html
python3 Tools/Vivaio/verify.py /tmp/genesis-vivaio.html
```

Il frammento incorpora un grafo di stati calcolato da Incubator con i primi 512 seed. Eco usa 64 sequenze e Corrente conserva solo configurazioni iniziali distinte. Ogni tocco segue un arco prodotto da Swift. Il controllo Python ricostruisce le adiacenze geometriche e verifica la risolvibilità, la soglia degli otto tocchi, le risposte corrette ed errate e la resa delle tre varietà.

È uno strumento di prova per il lettore. Non è incluso nella build iOS. Non raccoglie dati, non contatta servizi esterni e non può effettuare acquisti. Mostra la ricompensa al termine della prova senza attribuirla al salvataggio. Nella partita iOS occorre toccare Assimila e nuotare per 25 secondi per riprovare.
