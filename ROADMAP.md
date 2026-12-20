# Roadmap

| Fase | Risultato osservato | Criterio ancora aperto |
|---|---|---|
| 0 · Fondamenta | Repository locale isolata, pacchetto Swift, XCTest e file Xcode | Permessi GitHub e apertura in Xcode |
| 1 · Prova tecnica | Mesh, pose, pinne e video diagnostico tramite Swift | Esame della stessa anatomia con materiali Metal |
| 2 · Giocabilità | Simulazione automatizzata da Origine ad Apice | Prova manuale di controllo e ritmo su iPhone |
| 3 · Contenuti | Otto famiglie, quattro fasi e sei archetipi nel codice Swift | Bilanciamento su più strategie e leggibilità degli avversari |
| 4 · Rifinitura | Campioni audio testati, icona generata e UI, camera, shader implementati | Verifica visiva, acustica e aptica nativa |
| 5 · Validazione | Suite portabile superata | Build firmata locale, stabilità e misure hardware |

## Ordine di ripresa

1. Eseguire Tools/check.sh su macOS con Xcode. Risolvere prima errori Swift, RealityKit, Metal e inclusione delle risorse.
2. Avviare sul dispositivo, esaminare nascita, pinne e transizione di fase. Verificare che gli organi non si stacchino a piena curvatura. Registrare filmati reali.
3. Provare le due configurazioni grafiche e documentare le misure secondo TEST_RESULTS.md. Correggere prima di ampliare il contenuto.
4. Appena disponibile il permesso di creazione, ricontrollare il nome esatto Cindrime/Genesis. In presenza di una repository esistente fermarsi. Altrimenti creare una destinazione privata vuota e trasferire i due rami distinti. Nessun merge o deploy.
