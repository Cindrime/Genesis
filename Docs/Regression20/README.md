# Regressione estesa · 2.0

Comando `bash Tools/regression.sh`, Swift 6.1.2 su Linux. Esecuzione sul codice 8ae50c7. I sei CSV coincidono byte per byte con la prima esecuzione della candidata in questa sessione. Si tratta di simulazioni automatizzate. Il tempo indicato in passi è tempo di gioco. Queste serie non misurano le prestazioni grafiche o la difficoltà per un giocatore umano.

| Registro | Dati verificati |
|---|---|
| [Prime vite](hatch.csv) | 128 seed da 2026 a 2153. Al sesto secondo, salute 100 e almeno 4 massa |
| [Apice](apex.csv) | 36 raggiungimenti su 36 |
| [Rientro](return.csv) | 35 rientri su 36. Un Assalitore ha ucciso la creatura sul seed 2029, percorso 2 |
| [Continuità](endless.csv) | 34 sopravvivenze su 36 dopo 36.000 passi. Oltre alla perdita sul seed 2029, una sorgente termica ha ucciso la creatura sul seed 2034, percorso 0 |
| [Anatomia](morphology.csv) | 8.748 genomi per livello di dettaglio, 157.464 pose |
| [Mute](molts.csv) | 47.385 transizioni campionate sui sedici gradi di base |

I tre gruppi di spedizioni riusano gli stessi dodici seed e tre strategie. I risultati non sono indipendenti. La verifica controlla la coerenza della simulazione fra le tre durate, i requisiti di Apice e la persistenza dopo il ripristino. Una morte coerente con la simulazione è un esito valido. La verifica aggiuntiva degli innesti ha coperto 111 combinazioni e 21.534 pose.

Per ricontrollare i file dalla radice del progetto eseguire `python3 Tools/validate.py Docs/Regression20`.
