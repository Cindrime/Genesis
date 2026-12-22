# Menu e camera oscura

## Menu

Trascina sulla creatura per ruotarla, tocca due volte per azzerare l’angolo. La forma corrisponde al DNA della partita. La rosetta circostante nasce da due corone intrecciate di 55 e 34 fronde. Il loro movimento combina deformazione Metal, rotazione lenta e particelle luminose. Con la riduzione del movimento attiva l’elica e il fondale ornamentale si fermano. Il profilo economico riduce i bagliori mobili da 89 a 43.

Le scelte iniziali dipendono dallo stato del salvataggio. Oltre alla continuazione normale sono previste la ripresa della muta o della schiusa, la successione e la consultazione del nido estinto. L’apertura di una nuova partita sopra una esistente richiede conferma.

## Inquadratura

Da **Pausa → Fotocamera** trascina in orizzontale per orbitare, in verticale per inclinare la camera. Il pulsante con il mirino a destra alterna centro, terzo sinistro e terzo destro. La composizione segue l’angolo e lo zoom conservando la distanza durante il cambio di inclinazione. I tre punti di vista predefiniti e il pulsante di ripristino riportano la composizione al centro. La simulazione resta ferma.

Lo scatto salva il fotogramma RealityKit senza griglia, indicatori o pulsanti. Puoi esportare subito l’originale oppure aprire la camera oscura con l’icona dei filtri, visibile a destra dopo lo scatto.

## Camera oscura

Scegli una resa fra Naturale, Notte, Ambra, Corallo e Argento. Regola l’esposizione fra −1,5 e +1,5 EV. Tocca la foto per fissare il punto nitido e regola la sfocatura. L’effetto usa una maschera radiale centrata sul tocco. Non ricostruisce la profondità fisica dai pixel.

La prova a schermo ha il lato lungo limitato a 1024 pixel. **Crea copia** rielabora lo scatto originale alla risoluzione di partenza, mantenendo proporzioni e inquadratura. **Esporta copia** apre la condivisione di sistema. Tornando alla fotocamera resta disponibile il file originale. Gli scatti temporanei sono soggetti alla pulizia di PhotoVault al successivo avvio dopo 24 ore.

## Tecnica e controlli

PhotoRig calcola elevazione, distanza e traslazione laterale sul piano della camera. FilmRecipe converte il punto di fuoco dalle coordinate normalizzate SwiftUI al sistema Core Image. FilmDeveloper serializza il lavoro fuori dal thread principale. FilmSession annulla le richieste superate e pubblica soltanto l’elaborazione ancora selezionata.

FilmTests verifica orbita, distanze, terzi, limiti, colori, fuoco e geometria. Il capitolo di debug --genesis-check --chapter-19 include menu, rotazione, inquadrature, acquisizione, due prove, copia monocromatica, ripristino e controlli idrofonici. La copia è confrontata con l’originale per dimensioni, variazione cromatica e luminosità. I test su Swift Linux non verificano il rendering di RealityKit, Metal e Core Image.
