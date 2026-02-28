import SwiftUI

// MARK: - SCREEN 6 · ANALYTICS
// FIX: AnalyticsChart geometry computed inline — no ForEach inside GeometryReader
// ═══════════════════════════════════════════════════════
struct AnalyticsView: View {
    @EnvironmentObject var app:   AppState
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            ScrollView(showsIndicators:false) {
                VStack(spacing:0) {
                    HStack {
                        Button(action:{ withAnimation { app.screen = .dashboard }}) {
                            Image(systemName:"chevron.left")
                                .foregroundColor(.mtMuted).font(.system(size:18,weight:.medium))
                        }
                        Spacer()
                        Text("Analysis")
                            .font(.system(size:16,weight:.bold,design:.monospaced))
                            .foregroundColor(.mtText).tracking(2)
                        Spacer()
                        Color.clear.frame(width: 18)
                    }
                    .padding(.horizontal,24).padding(.top,20).padding(.bottom,8)
                    if !app.sessions.isEmpty {
                        Text("Patterns based on \(app.sessions.count) sessions")
                            .font(.system(size:11, weight:.light, design:.monospaced))
                            .foregroundColor(.mtMuted)
                            .frame(maxWidth:.infinity).padding(.bottom,12)
                    }

                    if app.sessions.isEmpty {
                        EmptyAnalyticsView()
                    } else {
                        if let s = app.sessions.last {
                            SnapshotCard(session:s)
                                .padding(.horizontal,24)
                                .opacity(appeared ? 1:0).animation(.easeOut(duration:0.5).delay(0.1),value:appeared)
                        }
                        if app.sessions.count >= 2 {
                            VStack(spacing:14) {
                                AChart(title:"Reaction Speed",   subtitle:"ms · lower = better",
                                       values:app.sessions.map(\.reactionAvg),
                                       color:.mtAccentB, lowerBetter:true, unit:"ms")
                                AChart(title:"Memory Score",     subtitle:"% · higher = better",
                                       values:app.sessions.map{$0.memoryScore*100},
                                       color:.mtAccentP, lowerBetter:false, unit:"%")
                                AChart(title:"Focus Accuracy",   subtitle:"% · higher = better",
                                       values:app.sessions.map{$0.focusAccuracy*100},
                                       color:.mtAccentY, lowerBetter:false, unit:"%")
                                AChart(title:"Clarity Score",    subtitle:"composite 0–100",
                                       values:app.sessions.map(\.clarityScore),
                                       color:.mtAccentG, lowerBetter:false, unit:"")
                            }
                            .padding(.horizontal,24).padding(.top,18)
                            .opacity(appeared ? 1:0).animation(.easeOut(duration:0.5).delay(0.3),value:appeared)

                            CorrelationPanel()
                                .padding(.horizontal,24).padding(.top,18)
                                .opacity(appeared ? 1:0).animation(.easeOut(duration:0.5).delay(0.5),value:appeared)

                            InsightPanel()
                                .padding(.horizontal,24).padding(.top,14)
                                .opacity(appeared ? 1:0).animation(.easeOut(duration:0.5).delay(0.7),value:appeared)
                            
                            ComparisonPanel()
                                .padding(.horizontal,24).padding(.top,14)
                                .opacity(appeared ? 1:0).animation(.easeOut(duration:0.5).delay(0.9),value:appeared)
                        }
                    }

                    Button(action:{ withAnimation { app.screen = .intro }}) {
                        HStack(spacing:8) {
                            Image(systemName:"play.fill").font(.system(size:12))
                            Text("Start New Session")
                                .font(.system(size:14,weight:.semibold,design:.monospaced)).tracking(0.5)
                        }
                        .foregroundColor(.mtBg).frame(maxWidth:.infinity).frame(height:50)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius:12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal,24).padding(.top,28).padding(.bottom,50)
                }
            }
        }
        .onAppear {
            appeared = true
        }
    }
}

// MARK: - SnapshotCard
struct SnapshotCard: View {
    let session: SessionResult
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {
                VStack(alignment:.leading,spacing:2) {
                    Text("LATEST SESSION")
                        .font(.system(size:8,weight:.semibold,design:.monospaced))
                        .foregroundColor(.mtMuted).tracking(2)
                    Text(DateFormatter.localizedString(from:session.date,dateStyle:.medium,timeStyle:.short))
                        .font(.system(size:11,design:.monospaced)).foregroundColor(.mtMuted)
                }
                Spacer()
                VStack(alignment:.trailing,spacing:2) {
                    Text("\(Int(session.clarityScore))")
                        .font(.system(size:28,weight:.thin,design:.monospaced)).foregroundColor(.mtAccentG)
                    Text("clarity").font(.system(size:9,design:.monospaced)).foregroundColor(.mtMuted).tracking(1)
                }
            }
            HStack(spacing:0) {
                SMet(label:"Reaction",value:"\(Int(session.reactionAvg))ms",sub:"best \(Int(session.reactionBest))ms",color:.mtAccentB)
                Divider().background(Color.mtBorder).frame(height:38)
                SMet(label:"Memory", value:"Lv \(session.memoryLevelsCompleted)",sub:"\(Int(session.memoryScore*100))%",color:.mtAccentP)
                Divider().background(Color.mtBorder).frame(height:38)
                SMet(label:"Focus",  value:"\(Int(session.focusAccuracy*100))%",sub:"\(session.focusFalseTaps) false",color:.mtAccentY)
            }
            HStack(spacing:8) {
                TagPill(text:session.sleepTag.rawValue,  icon:"moon.zzz.fill",  color:.mtAccentB)
                TagPill(text:session.stressTag.rawValue, icon:"waveform.path.ecg",color:.mtAccentP)
                TagPill(text:session.timeOfDay.rawValue, icon:"clock.fill",     color:.mtAccentY)
            }
        }
        .padding(18).background(Color.mtSurface)
        .clipShape(RoundedRectangle(cornerRadius:16))
        .overlay(RoundedRectangle(cornerRadius:16).stroke(Color.mtAccentG.opacity(0.14),lineWidth:1))
    }
}

// MARK: - SMet
struct SMet: View {
    let label,value,sub:String; let color:Color
    var body: some View {
        VStack(spacing:4){
            Text(value).font(.system(size:16,weight:.semibold,design:.monospaced)).foregroundColor(color)
            Text(label).font(.system(size:9,weight:.semibold,design:.monospaced)).foregroundColor(.mtText)
            Text(sub).font(.system(size:8,design:.monospaced)).foregroundColor(.mtMuted)
        }.frame(maxWidth:.infinity)
    }
}

// MARK: - TagPill
struct TagPill: View {
    let text,icon:String; let color:Color
    var body: some View {
        Label(text,systemImage:icon)
            .font(.system(size:10,design:.monospaced)).foregroundColor(color)
            .padding(.horizontal,10).padding(.vertical,5)
            .background(color.opacity(0.1)).clipShape(Capsule())
    }
}

// MARK: - AChart (Analytics Chart — FIX: no ForEach inside Canvas / GeometryReader)
struct AChart: View {
    let title,subtitle: String
    let values: [Double]
    let color: Color; let lowerBetter: Bool; let unit: String

    var latest: Double { values.last ?? 0 }
    var prev:   Double { values.count >= 2 ? values[values.count-2] : latest }
    var trend:  Double { prev==0 ? 0 : ((latest-prev)/abs(prev))*100 }
    var improving: Bool { lowerBetter ? trend < -2 : trend > 2 }
    var stable:    Bool { abs(trend) <= 2 }
    var trendLbl:  String { stable ? "Stable" : (improving ? "Improving" : "Declining") }

    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            HStack {
                VStack(alignment:.leading,spacing:2) {
                    Text(title).font(.system(size:13,weight:.semibold,design:.monospaced)).foregroundColor(.mtText)
                    Text(subtitle).font(.system(size:9,design:.monospaced)).foregroundColor(.mtMuted).tracking(0.5)
                }
                Spacer()
                VStack(alignment:.trailing,spacing:2) {
                    HStack(spacing:4) {
                        Image(systemName: stable ? "minus":(improving ? "arrow.up.right":"arrow.down.right"))
                            .font(.system(size:9))
                        Text(trendLbl).font(.system(size:9,weight:.semibold,design:.monospaced))
                    }
                    .foregroundColor(stable ? .mtMuted:(improving ? .mtAccentG:.mtAccentR))
                    Text("\(String(format:"%.0f",latest))\(unit)")
                        .font(.system(size:16,weight:.thin,design:.monospaced)).foregroundColor(color)
                }
            }
            // FIX: chart drawn in a single Canvas call — no ForEach inside GeometryReader
            Canvas { ctx, size in
                guard values.count > 1 else { return }
                let w=size.width; let h=size.height
                let mn=values.min()!; let mx=values.max()!
                let range = mx-mn < 1 ? 1.0 : mx-mn
                let step = w/CGFloat(values.count-1)

                func pt(_ i:Int)->CGPoint {
                    CGPoint(x: CGFloat(i)*step,
                            y: h - CGFloat((values[i]-mn)/range)*h*0.82 - h*0.09)
                }

                // Grid lines
                for i in 0..<4 {
                    var gl=Path()
                    let y=h*CGFloat(i)/3
                    gl.move(to:CGPoint(x:0,y:y)); gl.addLine(to:CGPoint(x:w,y:y))
                    ctx.stroke(gl, with:.color(.mtBorder.opacity(0.4)), lineWidth:0.5)
                }

                // Fill path
                var fill=Path()
                fill.move(to:CGPoint(x:0,y:h))
                fill.addLine(to:pt(0))
                for i in 1..<values.count {
                    let p0=pt(i-1); let p1=pt(i)
                    fill.addCurve(to:p1,
                                  control1:CGPoint(x:p0.x+step*0.45,y:p0.y),
                                  control2:CGPoint(x:p1.x-step*0.45,y:p1.y))
                }
                fill.addLine(to:CGPoint(x:w,y:h)); fill.closeSubpath()
                ctx.fill(fill, with:.linearGradient(
                    Gradient(colors:[color.opacity(0.28),color.opacity(0.0)]),
                    startPoint:CGPoint(x:0,y:0), endPoint:CGPoint(x:0,y:h)))

                // Stroke
                var line=Path()
                line.move(to:pt(0))
                for i in 1..<values.count {
                    let p0=pt(i-1); let p1=pt(i)
                    line.addCurve(to:p1,
                                  control1:CGPoint(x:p0.x+step*0.45,y:p0.y),
                                  control2:CGPoint(x:p1.x-step*0.45,y:p1.y))
                }
                ctx.stroke(line, with:.color(color),
                           style:StrokeStyle(lineWidth:2,lineCap:.round,lineJoin:.round))

                // Dots
                for i in 0..<values.count {
                    let p=pt(i); let r:CGFloat = i==values.count-1 ? 5:3
                    ctx.fill(Path(ellipseIn:CGRect(x:p.x-r,y:p.y-r,width:r*2,height:r*2)),
                             with:.color(i==values.count-1 ? color : color.opacity(0.5)))
                }
            }
            .frame(height:72).clipped()
        }
        .padding(16).background(Color.mtSurface)
        .clipShape(RoundedRectangle(cornerRadius:14))
        .overlay(RoundedRectangle(cornerRadius:14).stroke(color.opacity(0.12),lineWidth:1))
    }
}

// MARK: - CorrelationPanel
struct CorrelationPanel: View {
    @EnvironmentObject var app:AppState
    var gSleep:Double { avg(app.sessions.filter{$0.sleepTag == .good}.map(\.clarityScore)) }
    var pSleep:Double { avg(app.sessions.filter{$0.sleepTag == .poor}.map(\.clarityScore)) }
    var lStr:Double   { avg(app.sessions.filter{$0.stressTag == .low}.map(\.clarityScore)) }
    var hStr:Double   { avg(app.sessions.filter{$0.stressTag == .high}.map(\.clarityScore)) }
    func avg(_ a:[Double])->Double { a.isEmpty ? 0:a.avg() }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            Text("CONTEXT CORRELATIONS")
                .font(.system(size:8,weight:.semibold,design:.monospaced)).foregroundColor(.mtMuted).tracking(2)
            CorrBar(label:"Sleep: Good vs Poor",  leftLbl:"Good",leftVal:gSleep,rightLbl:"Poor",rightVal:pSleep,max:100)
            CorrBar(label:"Stress: Low vs High",  leftLbl:"Low", leftVal:lStr, rightLbl:"High",rightVal:hStr, max:100)
        }
        .padding(16).background(Color.mtSurface)
        .clipShape(RoundedRectangle(cornerRadius:14))
        .overlay(RoundedRectangle(cornerRadius:14).stroke(Color.mtBorder,lineWidth:1))
    }
}

// MARK: - CorrBar (FIX: CorrBar uses GeometryReader correctly — inner views sized by proportion)
struct CorrBar: View {
    let label:String
    let leftLbl:String;  let leftVal:Double
    let rightLbl:String; let rightVal:Double
    let max:Double
    var body: some View {
        VStack(alignment:.leading,spacing:5) {
            Text(label).font(.system(size:10,design:.monospaced)).foregroundColor(.mtMuted)
            GeometryReader { g in
                let tw = g.size.width
                HStack(spacing:4) {
                    // Left label
                    Text(leftLbl).font(.system(size:8,design:.monospaced)).foregroundColor(.mtAccentG)
                        .frame(width:28,alignment:.leading)
                    // Left bar
                    ZStack(alignment:.leading) {
                        Capsule().fill(Color.mtBorder).frame(height:6)
                        Capsule().fill(Color.mtAccentG)
                            .frame(width:(tw-80)*CGFloat(leftVal/max)*0.5, height:6)
                    }
                    // Right bar
                    ZStack(alignment:.leading) {
                        Capsule().fill(Color.mtBorder).frame(height:6)
                        Capsule().fill(Color.mtAccentR)
                            .frame(width:(tw-80)*CGFloat(rightVal/max)*0.5, height:6)
                    }
                    Text(rightLbl).font(.system(size:8,design:.monospaced)).foregroundColor(.mtAccentR)
                        .frame(width:28,alignment:.trailing)
                }
            }
            .frame(height:14)
            HStack {
                Text("\(Int(leftVal))").font(.system(size:9,weight:.semibold,design:.monospaced)).foregroundColor(.mtAccentG)
                Spacer()
                Text("\(Int(rightVal))").font(.system(size:9,weight:.semibold,design:.monospaced)).foregroundColor(.mtAccentR)
            }
        }
    }
}

// MARK: - InsightPanel (insights computed from app.sessions - mornings, sleep, stress, drift)
struct InsightPanel: View {
    @EnvironmentObject var app:AppState
    var insights:[(icon:String,text:String,color:Color)] {
        var r:[(String,String,Color)]=[]
        let ss=app.sessions
        guard ss.count>=3 else {
            return [("info.circle","Complete 3+ sessions to unlock pattern insights.",.mtMuted)]
        }
        let gSl=ss.filter{$0.sleepTag == .good};  let pSl=ss.filter{$0.sleepTag == .poor}
        if gSl.count>=2,pSl.count>=2 {
            let d=gSl.map(\.clarityScore).avg()-pSl.map(\.clarityScore).avg()
            if d>5 { r.append(("moon.zzz.fill","Good sleep boosts clarity by ~\(Int(d)) points on average.",.mtAccentG)) }
        }
        let hSt=ss.filter{$0.stressTag == .high}; let lSt=ss.filter{$0.stressTag == .low}
        if hSt.count>=2,lSt.count>=2 {
            let dv=hSt.map(\.reactionVariability).avg()-lSt.map(\.reactionVariability).avg()
            if dv>10 { r.append(("waveform.path.ecg","High stress adds ~\(Int(dv))ms to reaction variability.",.mtAccentY)) }
        }
        let mo=ss.filter{$0.timeOfDay == .morning}; let ev=ss.filter{$0.timeOfDay == .evening}
        if mo.count>=2,ev.count>=2 {
            let mc=mo.map(\.clarityScore).avg(); let ec=ev.map(\.clarityScore).avg()
            let mVar=mo.map(\.reactionVariability).avg(); let eVar=ev.map(\.reactionVariability).avg()
            if mc>ec+5 { r.append(("sunrise.fill","Mornings were most consistent. \(Int(mc-ec)) pts higher clarity and more stable during memory sessions.",.mtAccentB)) }
            else if mVar<eVar-15 { r.append(("sunrise.fill","Mornings were most consistent — lower reaction variability.",.mtAccentB)) }
            else if ec>mc+5 { r.append(("moon.fill","Evening sessions show stronger performance — night owl.",.mtAccentP)) }
        }
        let poorSleepWithDrift=ss.filter{$0.sleepTag == .poor && $0.focusMeanDrift != nil}
        let goodSleepWithDrift=ss.filter{$0.sleepTag == .good && $0.focusMeanDrift != nil}
        if poorSleepWithDrift.count>=1, goodSleepWithDrift.count>=1 {
            let pd=poorSleepWithDrift.compactMap(\.focusMeanDrift).avg()
            let gd=goodSleepWithDrift.compactMap(\.focusMeanDrift).avg()
            if pd>gd+3 { r.append(("moon.zzz.fill","High drift after poor sleep. Your stability shows higher variability when sleep was poor.",.mtAccentY)) }
        }
        if ss.count>=7 {
            let rc=Array(ss.suffix(3)).map(\.clarityScore).avg()
            let pc=Array(ss.dropLast(3).suffix(3)).map(\.clarityScore).avg()
            if rc>pc+3 { r.append(("arrow.up.right.circle.fill","Clarity trending upward over the past 3 days.",.mtAccentG)) }
            else if rc<pc-3 { r.append(("arrow.down.right.circle.fill","Clarity has dipped recently. Rest may help.",.mtAccentY)) }
        }
        return r.isEmpty ? [("chart.bar.doc.horizontal","Keep logging. Patterns emerge with more data.",.mtMuted)] : r
    }
    var body: some View {
        VStack(alignment:.leading,spacing:11) {
            Text("PATTERN INSIGHTS")
                .font(.system(size:8,weight:.semibold,design:.monospaced)).foregroundColor(.mtMuted).tracking(2)
            ForEach(Array(insights.enumerated()),id:\.0) { _,ins in
                HStack(alignment:.top,spacing:11) {
                    Image(systemName:ins.icon).font(.system(size:14)).foregroundColor(ins.color)
                        .frame(width:22).padding(.top,1)
                    Text(ins.text)
                        .font(.system(size:12,weight:.light,design:.serif))
                        .foregroundColor(.mtText).fixedSize(horizontal:false,vertical:true)
                }
                .padding(13).background(Color.mtSurface)
                .clipShape(RoundedRectangle(cornerRadius:12))
                .overlay(RoundedRectangle(cornerRadius:12).stroke(ins.color.opacity(0.14),lineWidth:1))
            }
        }
    }
}

// MARK: - Comparison Analytics (local percentiles vs your own history)

struct ComparisonPanel: View {
    @EnvironmentObject var app: AppState

    private var latest: SessionResult? { app.sessions.last }

    private var reactionPercentile: Int? {
        percentile(for: \.reactionAvg, lowerIsBetter: true)
    }
    private var memoryPercentile: Int? {
        percentile(for: \.memoryScore, lowerIsBetter: false)
    }
    private var focusPercentile: Int? {
        percentile(for: \.focusAccuracy, lowerIsBetter: false)
    }

    var body: some View {
        guard app.sessions.count >= 1, latest != nil else {
            return AnyView(EmptyView())
        }
        return AnyView(
            VStack(alignment: .leading, spacing: 10) {
                Text("RELATIVE PERFORMANCE")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.mtMuted)
                    .tracking(2)
                if let rp = reactionPercentile {
                    Text("Today your reaction speed is faster than about \(rp)% of your previous MindTrace sessions.")
                        .font(.system(size: 15, weight: .light, design: .serif))
                        .foregroundColor(.mtText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let mp = memoryPercentile {
                    Text("Your memory accuracy is stronger than about \(mp)% of your own recent check-ins.")
                        .font(.system(size: 15, weight: .light, design: .serif))
                        .foregroundColor(.mtText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let fp = focusPercentile {
                    Text("Focus consistency today is higher than roughly \(fp)% of your sessions so far.")
                        .font(.system(size: 15, weight: .light, design: .serif))
                        .foregroundColor(.mtText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(16)
            .background(Color.mtSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.mtBorder, lineWidth: 1))
        )
    }

    private func percentile(for keyPath: KeyPath<SessionResult, Double>, lowerIsBetter: Bool) -> Int? {
        guard app.sessions.count >= 2, let latest = latest else { return 100 }
        let values = app.sessions.map { $0[keyPath: keyPath] }
        guard let latestValue = values.last else { return nil }

        let sorted = lowerIsBetter ? values.sorted() : values.sorted(by: >)
        guard let index = sorted.firstIndex(of: latestValue) else { return nil }
        let rank = Double(index)
        let n = Double(sorted.count)
        let percentile = Int(((n - rank - 1) / max(n - 1, 1)) * 100)
        return max(0, min(100, percentile))
    }
}

// MARK: - EmptyAnalyticsView
struct EmptyAnalyticsView: View {
    @EnvironmentObject var app:AppState
    var body: some View {
        VStack(spacing:22) {
            Spacer(minLength:60)
            Image(systemName:"chart.line.uptrend.xyaxis")
                .font(.system(size:50,weight:.thin)).foregroundColor(.mtBorder)
            Text("No sessions yet")
                .font(.system(size:20,weight:.thin,design:.monospaced)).foregroundColor(.mtMuted).tracking(2)
            Text("Complete your first daily check-in\nto begin tracking your baseline.")
                .font(.system(size:12,design:.monospaced)).foregroundColor(.mtMuted).multilineTextAlignment(.center)
            Button(action:{ withAnimation { app.screen = .intro }}) {
                Text("Start First Session")
                    .font(.system(size:14,weight:.semibold,design:.monospaced))
                    .foregroundColor(.mtBg).padding(.horizontal,32).padding(.vertical,14)
                    .background(Color.mtAccentG).clipShape(Capsule())
            }
            Spacer(minLength:60)
        }
    }
}
