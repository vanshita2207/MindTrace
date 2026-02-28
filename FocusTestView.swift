import SwiftUI

// MARK: - SCREEN 5 · FOCUS TEST
// FIX: Timer stored in class wrapper to allow proper invalidation on disappear
// ═══════════════════════════════════════════════════════
final class FocusTimerBox: ObservableObject {
    var game: Timer?
    var spawn: Timer?
    var miss: Timer?
    func invalidateAll() { game?.invalidate(); spawn?.invalidate(); miss?.invalidate() }
}

struct FocusTestView: View {
    @EnvironmentObject var app:   AppState
    @StateObject private var timerBox = FocusTimerBox()

    enum Phase { case intro, active, complete }
    @State private var phase:         Phase = .intro
    @State private var timeLeft:      Double = 45
    @State private var symbols:       [FSym] = []
    @State private var hits           = 0
    @State private var misses         = 0
    @State private var falseTaps      = 0
    @State private var responseTimes: [Double] = []
    @State private var appearTimes:   [UUID:Date] = [:]
    @State private var totalTargets   = 0
    @State private var flashGreen     = false
    @State private var flashRedF      = false

    struct FSym: Identifiable {
        let id = UUID(); let glyph: String; let isTarget: Bool
        let x,y,size: CGFloat; let color: Color
    }

    let targets     = ["●","◉","⬤"]
    let distractors = ["▲","■","◆","★","✦","⬡","◇","▽"]

    var accuracy: Double { Double(hits) / Double(max(hits+falseTaps,1)) }
    var hitRate:  Double { totalTargets==0 ? 0 : Double(hits)/Double(totalTargets) }
    var avgRT:    Double { responseTimes.avg() }

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            if flashGreen { Color.mtAccentG.opacity(0.09).ignoresSafeArea().allowsHitTesting(false) }
            if flashRedF  { Color.mtAccentR.opacity(0.09).ignoresSafeArea().allowsHitTesting(false) }

            VStack(spacing:170) {
                NavBar(title:"FOCUS TEST", back:{
                    timerBox.invalidateAll(); app.screen = .memory
                })

                switch phase {
                case .intro:   focusIntro
                case .active:  focusActive
                case .complete: focusComplete
                }
            }
        }
        .onDisappear { timerBox.invalidateAll() }
    }

    // ── Intro ──
    var focusIntro: some View {
        VStack(spacing:100) {
            Spacer()
            
            Text("FOCUS TEST").font(.system(size: 20, weight: .bold, design:.monospaced)).foregroundColor(.white).tracking(2)
            
            Text("Tap only filled circles\nIgnore all other shapes")
                .font(.system(size: 16,weight:.light,design:.monospaced)).foregroundColor(.mtMuted)
                .tracking(0.5).multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button(action:{
                DispatchQueue.main.asyncAfter(deadline:.now()+0.6) { startTest() }
            }) {
                Text("Start Test")
                    .font(.system(size:18,weight:.semibold,design:.monospaced)).tracking(1)
                .foregroundColor(.mtBg)
                .frame(maxWidth:.infinity)
                .frame(height:54)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius:14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                )
            }
            .padding(.horizontal,32)
            Spacer()
        }
    }

    // ── Active ──
    var focusActive: some View {
        VStack(spacing:0) {
            // Stats bar
            HStack(spacing:0) {
                FStat(label:"HITS",   value:"\(hits)",              color:.mtAccentG)
                Divider().background(Color.mtBorder).frame(height:28)
                FStat(label:"MISS",   value:"\(misses)",            color:.mtAccentR)
                Divider().background(Color.mtBorder).frame(height:28)
                FStat(label:"FALSE",  value:"\(falseTaps)",         color:.mtAccentY)
                Divider().background(Color.mtBorder).frame(height:28)
                FStat(label:"ACC",    value:"\(Int(accuracy*100))%",color:.mtAccentB)
            }
            .padding(.vertical,10).background(Color.mtSurface)
            .clipShape(RoundedRectangle(cornerRadius:10))
            .overlay(RoundedRectangle(cornerRadius:10).stroke(Color.mtBorder,lineWidth:1))
            .padding(.horizontal,16).padding(.top,8)

            // Timer bar
            GeometryReader { g in
                ZStack(alignment:.leading) {
                    Capsule().fill(Color.mtBorder).frame(height:3)
                    Capsule()
                        .fill(LinearGradient(
                            colors: timeLeft>15 ? [.mtAccentG,.mtAccentB]:[.mtAccentR,.mtAccentY],
                            startPoint:.leading, endPoint:.trailing))
                        .frame(width:g.size.width * CGFloat(timeLeft/45), height:3)
                        .animation(.linear(duration:0.9), value:timeLeft)
                }
            }
            .frame(height:3).padding(.horizontal,16).padding(.top,5)

            // Symbol field
            GeometryReader { g in
                ZStack {
                    ForEach(symbols) { s in
                        Text(s.glyph).font(.system(size:s.size)).foregroundColor(s.color)
                            .position(x:s.x*g.size.width, y:s.y*g.size.height)
                            .onTapGesture { handleSymTap(s) }
                    }
                }
            }
        }
    }

    // ── Complete ──
    var focusComplete: some View {
        VStack(spacing:32) {
            Spacer()
            
            VStack(spacing:12) {
                Text("COMPLETE")
                    .font(.system(size:20,weight:.bold,design:.monospaced)).foregroundColor(.white).tracking(2)
                Text("\(Int(accuracy*100))% Accuracy")
                    .font(.system(size:16,design:.monospaced)).foregroundColor(.mtMuted)
            }
            
            HStack(spacing:14) {
                VStack(spacing:8) {
                    Text("\(hits)").font(.system(size:32,weight:.thin,design:.monospaced)).foregroundColor(.white)
                    Text("HITS").font(.system(size:11,weight:.semibold,design:.monospaced)).foregroundColor(.mtMuted).tracking(1)
                }
                .frame(maxWidth:.infinity).padding(.vertical,20).background(Color.mtSurface)
                .clipShape(RoundedRectangle(cornerRadius:12))
                .overlay(RoundedRectangle(cornerRadius:12).stroke(Color.mtBorder,lineWidth:1))
                
                VStack(spacing:8) {
                    Text("\(Int(avgRT))").font(.system(size:32,weight:.thin,design:.monospaced)).foregroundColor(Color(hex: "#7B68EE"))
                    Text("AVG MS").font(.system(size:11,weight:.semibold,design:.monospaced)).foregroundColor(.mtMuted).tracking(1)
                }
                .frame(maxWidth:.infinity).padding(.vertical,20).background(Color.mtSurface)
                .clipShape(RoundedRectangle(cornerRadius:12))
                .overlay(RoundedRectangle(cornerRadius:12).stroke(Color.mtBorder,lineWidth:1))
            }
            .padding(.horizontal,24)
            
            Button(action:saveAndContinue) {
                Text("View Results")
                    .font(.system(size:18,weight:.semibold,design:.monospaced)).tracking(1)
                .foregroundColor(.mtBg).frame(maxWidth:.infinity).frame(height:54)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius:14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                )
            }
            .padding(.horizontal,24)
            Spacer()
        }
    }

    // ── Logic ──
    func startTest() {
        phase = .active
        timeLeft = 45
        spawn()
        timerBox.game = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            DispatchQueue.main.async {
                timeLeft = max(0, timeLeft-1)
                if timeLeft <= 0 { endTest() }
            }
        }
        timerBox.spawn = Timer.scheduledTimer(withTimeInterval: 1.9, repeats: true) { _ in
            DispatchQueue.main.async { spawn() }
        }
        timerBox.miss = Timer.scheduledTimer(withTimeInterval: 2.6, repeats: true) { _ in
            DispatchQueue.main.async { countMissed() }
        }
    }

    func spawn() {
        var batch:[FSym]=[]
        let tc = Int.random(in:3...5); let dc = Int.random(in:5...8)
        totalTargets += tc
        for _ in 0..<tc {
            let s=FSym(glyph:targets.randomElement()!, isTarget:true,
                       x:CGFloat.random(in:0.08...0.92), y:CGFloat.random(in:0.1...0.9),
                       size:CGFloat.random(in:30...42), color:.mtAccentY)
            batch.append(s); appearTimes[s.id]=Date()
        }
        for _ in 0..<dc {
            batch.append(FSym(glyph:distractors.randomElement()!, isTarget:false,
                              x:CGFloat.random(in:0.08...0.92), y:CGFloat.random(in:0.1...0.9),
                              size:CGFloat.random(in:20...32), color:.mtMuted))
        }
        withAnimation(.easeIn(duration:0.18)) { symbols = batch.shuffled() }
    }

    func countMissed() {
        let m = symbols.filter{$0.isTarget}.count
        misses += m
    }

    func handleSymTap(_ s: FSym) {
        if s.isTarget {
            if let t = appearTimes[s.id] {
                responseTimes.append(Date().timeIntervalSince(t)*1000)
                appearTimes.removeValue(forKey:s.id)
            }
            hits += 1
            flashGreen = true
            DispatchQueue.main.asyncAfter(deadline:.now()+0.12) { flashGreen=false }
        } else {
            falseTaps += 1
            flashRedF = true
            DispatchQueue.main.asyncAfter(deadline:.now()+0.12) { flashRedF=false }
        }
        withAnimation(.easeOut(duration:0.12)) { symbols.removeAll{$0.id==s.id} }
    }

    func endTest() {
        timerBox.invalidateAll(); symbols=[]
        phase = .complete
    }

    func saveAndContinue() {
        app.pendingFocusHits          = hits
        app.pendingFocusMisses        = misses
        app.pendingFocusFalseTaps     = falseTaps
        app.pendingFocusResponseTimes = responseTimes
        app.commitSession()
        withAnimation { app.screen = .analytics }
    }
}

// MARK: - FStat
struct FStat: View {
    let label,value: String; let color: Color
    var body: some View {
        VStack(spacing:2) {
            Text(value).font(.system(size:18,weight:.bold,design:.monospaced)).foregroundColor(color)
            Text(label).font(.system(size:10,weight:.semibold,design:.monospaced)).foregroundColor(.mtMuted).tracking(1)
        }.frame(maxWidth:.infinity)
    }
}

// MARK: - FResCard
struct FResCard: View {
    let label,value,sub: String; let color: Color
    var body: some View {
        VStack(spacing:6) {
            Text(value).font(.system(size:26,weight:.thin,design:.monospaced)).foregroundColor(color)
            Text(label).font(.system(size:13,weight:.semibold,design:.monospaced)).foregroundColor(.mtText)
            Text(sub).font(.system(size:11,design:.monospaced)).foregroundColor(.mtMuted)
        }
        .frame(maxWidth:.infinity).padding(.vertical,14).background(Color.mtSurface)
        .clipShape(RoundedRectangle(cornerRadius:12))
        .overlay(RoundedRectangle(cornerRadius:12).stroke(color.opacity(0.2),lineWidth:1))
    }
}

#Preview{
FocusTestView()
}
