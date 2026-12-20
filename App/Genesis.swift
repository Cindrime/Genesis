import SwiftUI

@main
struct GenesisApp: App {
    var body: some Scene { WindowGroup { Console() } }
}

struct Glass: ButtonStyle {
    var active = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size:14,weight:.semibold,design:.rounded))
            .padding(.horizontal,18).frame(minHeight:43)
            .foregroundStyle(active ? Color.black : Color.white)
            .background(active ? Color.mint : Color.white.opacity(0.1),in:Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.2)))
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
    }
}
struct Console: View {
    @StateObject private var game = Game()
    @Environment(\.scenePhase) private var lifecycle
    @State private var replace = false
    @State private var chosen = Gene.fin
    @State private var knob = CGSize.zero
    @State private var attacking = false
    private var w: World { game.world }
    private var dna: DNA { w.player.dna }
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            OceanView(game:game).ignoresSafeArea().allowsHitTesting(false)
            switch game.screen {
            case .menu: menu
            case .swim: hud
            case .pause: settings
            case .genes: evolution
            case .lost: ending
            case .molt:
                VStack { Spacer(); Text(dna.title.uppercased()).tracking(5).padding(24) }
            }
            if let error = game.error {
                Text(error).font(.caption).padding().background(.black,in:RoundedRectangle(cornerRadius:12))
            }
        }
        .font(.system(.body,design:.rounded)).foregroundStyle(.white)
        .preferredColorScheme(.dark).statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .buttonStyle(Glass())
        .onChange(of:lifecycle) { _,phase in if phase != .active { game.pause() } }
        .confirmationDialog("Sostituire la partita salvata?",isPresented:$replace) {
            Button("Nuova vita",role:.destructive) { game.start(fresh:true) }
        }
    }
    var menu: some View {
        HStack {
            VStack(alignment:.leading,spacing:13) {
                Text("GENESIS").font(.system(size:54,weight:.thin)).tracking(8)
                Text("ARTIFICIAL EVOLUTION").font(.caption.bold()).tracking(5).foregroundStyle(.mint)
                Spacer().frame(height:12)
                if game.saved { Button("Continua   ·   "+dna.title) { game.start(fresh:false) }.buttonStyle(Glass(active:true)) }
                Button("Nuova vita") {
                    if game.saved { replace = true } else { game.start(fresh:true) }
                }.buttonStyle(Glass(active:!game.saved))
                Text("Assimila i semi verdi. Evita le correnti rosse.\nTieni premuto il morso per cacciare.")
                    .font(.footnote).foregroundStyle(.white.opacity(0.76))
            }
            Spacer()
        }.padding(.horizontal,35)
    }
    func bar(_ value: Float,_ color: Color,_ label: String) -> some View {
        HStack {
            Image(systemName:label).font(.caption).frame(width:16)
            Capsule().fill(.white.opacity(0.16)).frame(width:116,height:6)
                .overlay(alignment:.leading){ Capsule().fill(color).frame(width:CGFloat(value)*1.16) }
        }.foregroundStyle(color)
    }
    var hud: some View {
        VStack {
            HStack(spacing:18) {
                VStack(alignment:.leading,spacing:5) {
                    bar(w.player.hp,.pink,"heart.fill")
                    bar(w.player.energy,.mint,"bolt.fill")
                }
                Text(dna.title).font(.caption.bold())
                Spacer()
                if w.threats { Image(systemName:"exclamationmark.triangle.fill").foregroundStyle(.orange) }
                Button {
                    game.input = Input()
                    game.orbit = 0
                    game.screen = .genes
                } label: { Label("Evolvi  ·  \(w.mass)",systemImage:"sparkles") }
                Button { game.pause() } label: { Image(systemName:"pause.fill") }
            }
            if dna.total == 0 && w.mass < 4 { Text("Prima mutazione   \(w.mass) / 4").font(.caption) }
            Spacer()
            HStack(alignment:.bottom,spacing:18) {
                Circle().fill(.white.opacity(0.075)).overlay(Circle().stroke(.white.opacity(0.24)))
                    .frame(width:128,height:128)
                    .overlay(Circle().fill(.mint.opacity(0.52)).frame(width:54).offset(knob))
                    .contentShape(Circle())
                    .gesture(DragGesture(minimumDistance:0,coordinateSpace:.local).onChanged { d in
                        let v = V(Float(d.location.x-64),Float(d.location.y-64)).limited(46)
                        knob = CGSize(width:CGFloat(v.x),height:CGFloat(v.y))
                        game.input.move = v/46
                    }.onEnded { _ in knob = .zero; game.input.move = .zero })
                Spacer()
                Button { game.input.dash = true } label: {
                    Image(systemName:"forward.fill").font(.title2).frame(width:30,height:62)
                }.opacity(w.player.rest > 0 ? 0.42 : 1)
                Image(systemName:dna[.volt] > 0 ? "bolt.fill" : "scope").font(.largeTitle)
                    .frame(width:92,height:92).background(.mint.opacity(attacking ? 0.63 : 0.19),in:Circle())
                    .overlay(Circle().stroke(.mint)).contentShape(Circle())
                    .gesture(DragGesture(minimumDistance:0).onChanged { _ in
                        attacking = true; game.input.attack = true
                    }.onEnded { _ in attacking = false; game.input.attack = false })
            }
        }.padding(.horizontal,12).padding(.vertical,16)
            .onDisappear { knob = .zero; attacking = false; game.input = Input() }
    }
    var evolution: some View {
        GeometryReader { geo in
            HStack {
                VStack(alignment:.leading) {
                    Button("‹   Ritorna") { game.screen = .swim }
                    Spacer()
                    Text(dna.title).font(.title2)
                    Text("Trascina per ruotare").font(.caption).foregroundStyle(.mint)
                }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
                    .gesture(DragGesture().onChanged { game.orbit = Float($0.translation.width)*0.018 })
                ScrollView {
                    VStack(alignment:.leading,spacing:10) {
                        Text("BIOMASSA   \(w.mass)     /     PREDE   \(w.kills)").font(.caption.bold()).tracking(2).foregroundStyle(.mint)
                        LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:6) {
                            ForEach(Gene.allCases,id:\.self) { g in
                                Button { chosen = g } label: {
                                    HStack {
                                        Text(g.name).minimumScaleFactor(0.7).lineLimit(1)
                                        Spacer()
                                        Text("\(dna.ranks[g.rawValue])/2").font(.caption2)
                                    }
                                }.buttonStyle(Glass(active:chosen == g))
                            }
                        }
                        Text(chosen.effect).font(.footnote)
                        let cost = dna.price(chosen)
                        let capped = dna[chosen] >= 2
                        let locked = w.kills < w.requiredKills
                        let title = capped ? "Massimo sviluppo" : locked ? "Catture richieste   \(w.requiredKills)" : "Muta   ·   \(cost)"
                        let ready = !capped && !locked && w.mass >= cost
                        Button(title) { game.evolve(chosen) }.buttonStyle(Glass(active:ready)).disabled(!ready)
                    }.padding()
                }.frame(width:geo.size.width*0.52).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:26))
            }
        }.padding(.vertical,14)
    }
    var settings: some View {
        VStack(spacing:14) {
            Text("PAUSA").tracking(6)
            Toggle("Dettagli elevati · 60 / 30 Hz",isOn:$game.high)
            Toggle("Audio",isOn:$game.audio)
            Toggle("Feedback aptico",isOn:$game.haptics)
            HStack {
                Button("Menu") { game.screen = .menu }
                Button("Riprendi") { game.screen = .swim }.buttonStyle(Glass(active:true))
            }
        }.padding(24).frame(width:365).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:28))
    }
    var ending: some View {
        VStack(spacing:16) {
            Text("FINE DEL CICLO").tracking(4)
            Text("\(dna.title)   ·   \(w.kills) prede   ·   \(Int(w.clock)) s")
            Button("Rinasci") { game.start(fresh:true) }.buttonStyle(Glass(active:true))
        }.padding(30).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:28))
    }
}
