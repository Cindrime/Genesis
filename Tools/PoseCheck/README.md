# Confronto binario delle pose

Eseguire dalla radice con Git, tar, Python 3 e il compilatore Swift nel PATH. Serve il commit di riferimento nella cronologia locale.

```sh
python3 Tools/PoseCheck/check.py
python3 Tools/PoseCheck/check.py --candidate HEAD
python3 Tools/PoseCheck/check.py --baseline 155202c --candidate 155202c
```

Per impostazione predefinita lo script confronta il codice Core di `155202c` con una copia di Core presente sul disco, incluse le modifiche locali. Il secondo comando usa l’ultimo commit. Il terzo ricompila la stessa revisione per entrambi i ruoli. Ogni esecuzione avvia sempre due processi separati per il riferimento e un terzo per il candidato, tutti compilati con Swift in modalità `-O -whole-module-optimization`.

## Copertura

- 45 forme, ognuna ai due livelli di dettaglio. La matrice contiene Origine, quindici gradi successivi con ciascuna delle due specializzazioni delle pinne, le otto corone finali e sei archetipi della fauna. Alcune forme iniziali coincidono prima della seconda mutazione delle pinne.
- Ogni mesh fornisce lo stato iniziale e 28 pose senza ricreare le molle fra i passi. Le sequenze coprono tutti i nove movimenti, intervalli da 1/120 a 1/15 s, cambi di verso e di intensità, campioni duplicati, ritorno indietro e un intervallo da 180 ms.
- Le mutazioni passano da World.evolve con biomassa e catture predisposte per il test. Il campione applica il germogliamento alle sole parti nuove, varia la lesione alle pinne e usa Grasp nelle forme con tentacoli. La presa si alterna tra sinistra e destra, davanti nella mesh ridotta e dietro in quella dettagliata.

## Criterio

Il confronto riguarda tutti i bit dei tre Float di posizione, tre di normale e due di coordinate UV per vertice. I byte di allineamento di SIMD3 non hanno significato geometrico e vengono esclusi. La topologia UInt32 è trasmessa all’inizio di ogni mesh e ricontrollata localmente in ogni posa. I campioni passano attraverso pipe senza salvare i buffer su disco. Un componente non finito, un indice fuori intervallo o una discrepanza dei dati interrompe il test.

Il controllo negativo inverte un singolo bit per volta su ciascuno degli otto componenti del primo vertice e sul primo indice. Il confronto deve segnalare tutte e nove le alterazioni. La prima differenza tra le revisioni riporta forma, posa, campo, posizione nel buffer e parole esadecimali.

Il risultato riguarda soltanto la matrice provata sullo stesso compilatore e sulla stessa architettura. Restano separati i test visivi, il costo del rendering e la verifica su iPhone. I tempi stampati includono compilazione e trasferimento dei dati di prova.
