# Controllo dell’avvio a freddo

Dopo `Tools/Release/journey.sh`, eseguire `python3 Tools/ColdLaunch/check.py DerivedData/Checks/Journey`. In alternativa usare la cartella estratta dall’artefatto Genesis-Journey. Servono FFmpeg e FFprobe. La procedura analizza le acquisizioni PNG originali dello specifico simulatore iPhone 14 Pro Max. Le foto JPEG della documentazione sono compresse e ruotate per la lettura.

XCUITest acquisisce le schermate complete tramite XCUIScreen, con i controlli dell’app. Il test esige sei schermate e cerca la luce del primo organismo in quattro regioni che evitano i pulsanti. Dopo la rotazione in orizzontale, per ogni regione misura i pixel con verde ≥ 154, blu ≥ 139, verde meno rosso > 46 e blu meno rosso > 32 su 255. La soglia di 750 pixel è prudente rispetto alle migliaia osservate nella fotocamera e nel laboratorio nella prima prova. Un riflesso, una creatura diversa o una nuova tavolozza potrebbero cambiare il risultato. Verificare anche a vista i margini, il diario e l’intera sequenza.

Il controllo dell’app durante il caricamento è indipendente. Usa la scena RealityKit senza i controlli e cerca una zona luminosa di qualunque tinta, perché alla riapertura il DNA può avere già una corona. L’app non salva quelle miniature e non legge lo schermo del telefono.
