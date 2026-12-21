# Scritture locali su disco

Dalla radice del progetto, con la toolchain Swift e Python 3, eseguire in una cartella temporanea.

```bash
work=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/Release/SaveTrials.swift -o "$work/saves"
swiftc -O -whole-module-optimization Core/*.swift Tools/SaveTiming/Pairs.swift -o "$work/pairs"
"$work/saves" > "$work/saves-10.csv"
"$work/pairs" > "$work/save-pairs-10.csv"
python3 Tools/SaveTiming/verify.py "$work"
python3 Tools/SaveTiming/verify.py
```

La prima prova salva ogni 120 passi, a ogni mutazione e alla morte su sedici semi. Al passo 3.600 forza il colpo fatale nelle partite ancora vive. Dopo ogni scrittura rilegge entrambi i file e confronta i byte. Alla morte elimina il principale nella cartella della prova e verifica che la sola copia concluda il ciclo.

La seconda prova confronta due cartelle per otto semi. Ogni 60 passi salva lo stesso stato tramite due percorsi, alternando quale viene provato prima. La colonna foreground_ns misura l’intera operazione bloccante. schedule_ns misura il tempo fra la richiesta e il ritorno immediato al chiamante. completion_ns include l’accodamento, il lavoro su disco e il rientro nel callback. Il controllo dei dati ricaricati avviene fuori dalla misura. Le durate di completamento includono i tempi di attesa dello scheduler.

Le due frequenze ravvicinate servono a raccogliere campioni. In partita l’intervallo ordinario è di 600 passi. Le scritture sincrone usate per pausa, muta e morte possono ancora incidere sulla fluidità. I numeri nei CSV provengono da Linux x86_64 con Swift 6.1.2 e altri test in esecuzione. Il confronto non descrive il costo di archiviazione di iOS, la potenza della GPU o i tempi di presentazione del display.
