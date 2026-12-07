import SwiftUI

// MARK: - Graph

struct GraphModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var expression = "sin(x)"
    @State private var zoom: CGFloat = 1
    @State private var pan: CGPoint = .zero
    @State private var error = false

    var body: some View {
        ToolScreen(title: i18n.t("m_graph"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(i18n.t("g_expr"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    TextField("sin(x)", text: $expression)
                        .font(.system(size: 17, weight: .medium, design: .monospaced))
                        .foregroundColor(Theme.text)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.bg))
                    Hint(text: i18n.t("g_hint"))
                }
            }

            Panel(pad: 8) {
                Canvas { context, size in
                    draw(context, size)
                }
                .frame(height: 300)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.bg))
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            pan = CGPoint(x: value.translation.width, y: value.translation.height)
                        }
                )
                .simultaneousGesture(
                    MagnificationGesture()
                        .onChanged { value in
                            zoom = max(0.2, min(12, value))
                        }
                )
            }

            if error {
                EmptyNote(text: i18n.t("g_invalid"))
            }

            HStack(spacing: 10) {
                PillButton(title: i18n.t("g_reset"), tint: module.color, filled: false) {
                    zoom = 1
                    pan = .zero
                    expression = "sin(x)"
                    error = false
                }
                PillButton(title: i18n.t("g_autoscale"), tint: Theme.blue, filled: false) {
                    zoom = 1
                    pan = .zero
                }
            }

            Hint(text: i18n.t("g_drag"))
        }
        .onChange(of: expression) { _ in
            error = Expr.eval(expression, x: 0) == nil && Expr.eval(expression, x: 1) == nil
        }
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let centerX = size.width / 2 + pan.x
        let centerY = size.height / 2 + pan.y
        let unit = min(size.width, size.height) / 10 * zoom

        var grid = Path()
        var i = -20
        while i <= 20 {
            let x = centerX + CGFloat(i) * unit
            let y = centerY + CGFloat(i) * unit
            if x >= 0 && x <= size.width {
                grid.move(to: CGPoint(x: x, y: 0))
                grid.addLine(to: CGPoint(x: x, y: size.height))
            }
            if y >= 0 && y <= size.height {
                grid.move(to: CGPoint(x: 0, y: y))
                grid.addLine(to: CGPoint(x: size.width, y: y))
            }
            i += 1
        }
        context.stroke(grid, with: .color(Theme.line.opacity(0.55)), lineWidth: 0.6)

        var axes = Path()
        axes.move(to: CGPoint(x: 0, y: centerY))
        axes.addLine(to: CGPoint(x: size.width, y: centerY))
        axes.move(to: CGPoint(x: centerX, y: 0))
        axes.addLine(to: CGPoint(x: centerX, y: size.height))
        context.stroke(axes, with: .color(Theme.dim.opacity(0.8)), lineWidth: 1)

        var path = Path()
        var started = false
        var px: CGFloat = 0
        while px <= size.width {
            let xVal = Double((px - centerX) / unit)
            if let yVal = Expr.eval(expression, x: xVal) {
                let py = centerY - CGFloat(yVal) * unit
                if py.isFinite && py > -5000 && py < 5000 {
                    let point = CGPoint(x: px, y: py)
                    if started {
                        path.addLine(to: point)
                    } else {
                        path.move(to: point)
                        started = true
                    }
                }
            } else {
                started = false
            }
            px += 1
        }
        context.stroke(path, with: .color(module.color), lineWidth: 2)
    }
}

// MARK: - Calculator

struct CalcModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var input = ""
    @State private var result = ""
    @State private var history: [(String, String)] = []
    @State private var error = false

    private let rows: [[String]] = [
        ["sin", "cos", "tan", "ln"],
        ["√", "x²", "x^", "π"],
        ["7", "8", "9", "÷"],
        ["4", "5", "6", "×"],
        ["1", "2", "3", "−"],
        ["0", ".", "(", ")"],
        ["C", "⌫", "Ans", "+"]
    ]

    var body: some View {
        ToolScreen(title: i18n.t("m_calc"), tint: module.color) {
            Panel {
                VStack(alignment: .trailing, spacing: 8) {
                    Text(input.isEmpty ? i18n.t("c_expr") : input)
                        .font(.system(size: 18, weight: .medium, design: .monospaced))
                        .foregroundColor(input.isEmpty ? Theme.dim : Theme.text)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)

                    Text(error ? i18n.t("c_error") : (result.isEmpty ? " " : result))
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(error ? Theme.pink : module.color)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(minHeight: 110)
            }

            VStack(spacing: 8) {
                ForEach(rows.indices, id: \.self) { r in
                    HStack(spacing: 8) {
                        ForEach(rows[r], id: \.self) { key in
                            Button {
                                tap(key)
                            } label: {
                                Text(key)
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundColor(color(for: key))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(background(for: key))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                PillButton(title: "=", tint: module.color) { evaluate() }
                PillButton(title: i18n.t("c_clear"), tint: Theme.blue, filled: false) {
                    input = ""
                    result = ""
                    error = false
                }
            }

            if !history.isEmpty {
                Panel {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(i18n.t("c_hist"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.dim)
                        ForEach(history.indices.reversed(), id: \.self) { i in
                            Button {
                                input = history[i].0
                                result = history[i].1
                            } label: {
                                HStack {
                                    Text(history[i].0)
                                        .font(.system(size: 13, design: .monospaced))
                                        .foregroundColor(Theme.dim)
                                    Spacer()
                                    Text("= \(history[i].1)")
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(Theme.text)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func color(for key: String) -> Color {
        if ["÷", "×", "−", "+", "="].contains(key) { return module.color }
        if ["C", "⌫"].contains(key) { return Theme.pink }
        if key.count > 1 && !key.allSatisfy({ $0.isNumber }) { return Theme.dim }
        return Theme.text
    }

    private func background(for key: String) -> Color {
        if ["÷", "×", "−", "+"].contains(key) { return module.color.opacity(0.14) }
        if ["C", "⌫"].contains(key) { return Theme.pink.opacity(0.12) }
        return Theme.card2
    }

    private func tap(_ key: String) {
        error = false
        switch key {
        case "C":
            input = ""
            result = ""
        case "⌫":
            if !input.isEmpty { input.removeLast() }
        case "=":
            evaluate()
        case "√":
            input += "sqrt("
        case "x²":
            input += "^2"
        case "x^":
            input += "^"
        case "π":
            input += "pi"
        case "÷":
            input += "/"
        case "×":
            input += "*"
        case "−":
            input += "-"
        case "Ans":
            input += result.isEmpty ? "0" : result
        case "sin", "cos", "tan", "ln":
            input += key + "("
        default:
            input += key
        }
    }

    private func evaluate() {
        guard !input.isEmpty else { return }
        if let v = Expr.eval(input) {
            let text = abs(v) >= 1e9 || (abs(v) < 1e-6 && v != 0)
                ? String(format: "%.6e", v)
                : String(format: "%.10g", v)
            result = text
            history.append((input, text))
            if history.count > 20 { history.removeFirst() }
            error = false
        } else {
            error = true
            result = ""
        }
    }
}

// MARK: - Stopwatch / countdown

struct TimerModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n

    @State private var running = false
    @State private var elapsed: Double = 0
    @State private var laps: [Double] = []
    @State private var ticker = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    @State private var lastTick = Date()

    @State private var minutes: Double = 1
    @State private var countingDown = false
    @State private var remaining: Double = 60
    @State private var finished = false

    var body: some View {
        ToolScreen(title: i18n.t("m_timer"), tint: module.color) {
            Panel {
                VStack(spacing: 12) {
                    Text(i18n.t("t_stopwatch"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    Text(Fmt.duration(elapsed))
                        .font(.system(size: 46, weight: .bold, design: .rounded))
                        .foregroundColor(module.color)
                        .monospacedDigit()
                    HStack(spacing: 10) {
                        PillButton(title: i18n.t(running ? "t_pause" : (elapsed > 0 ? "t_resume" : "t_start")),
                                   tint: module.color) {
                            if running {
                                running = false
                            } else {
                                lastTick = Date()
                                running = true
                            }
                        }
                        PillButton(title: i18n.t("t_lap"), tint: Theme.blue, filled: false) {
                            laps.append(elapsed)
                        }
                    }
                    PillButton(title: i18n.t("t_reset"), tint: Theme.pink, filled: false) {
                        running = false
                        elapsed = 0
                        laps = []
                    }
                }
            }

            if !laps.isEmpty {
                Panel {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(i18n.t("t_laps"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.dim)
                        ForEach(laps.indices.reversed(), id: \.self) { i in
                            HStack {
                                Text("#\(i + 1)")
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundColor(Theme.dim)
                                Spacer()
                                Text(Fmt.duration(laps[i]))
                                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                                    .foregroundColor(Theme.text)
                            }
                        }
                    }
                }
            }

            Panel {
                VStack(spacing: 12) {
                    Text(i18n.t("t_countdown"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    Text(Fmt.duration(remaining))
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(finished ? Theme.amber : Theme.text)
                        .monospacedDigit()
                    HStack {
                        Text("\(Int(minutes)) \(i18n.t("t_min"))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.dim)
                        Slider(value: $minutes, in: 0.5 ... 60, step: 0.5)
                            .accentColor(module.color)
                            .onChange(of: minutes) { v in
                                if !countingDown { remaining = v * 60 }
                            }
                    }
                    if finished {
                        Text(i18n.t("t_done"))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Theme.amber)
                    }
                    HStack(spacing: 10) {
                        PillButton(title: i18n.t(countingDown ? "t_pause" : "t_start"), tint: Theme.blue) {
                            if countingDown {
                                countingDown = false
                            } else {
                                if remaining <= 0 { remaining = minutes * 60 }
                                finished = false
                                lastTick = Date()
                                countingDown = true
                            }
                        }
                        PillButton(title: i18n.t("t_reset"), tint: Theme.pink, filled: false) {
                            countingDown = false
                            finished = false
                            remaining = minutes * 60
                        }
                    }
                }
            }
        }
        .onReceive(ticker) { now in
            let dt = now.timeIntervalSince(lastTick)
            lastTick = now
            guard dt > 0, dt < 1 else { return }
            if running { elapsed += dt }
            if countingDown {
                remaining -= dt
                if remaining <= 0 {
                    remaining = 0
                    countingDown = false
                    finished = true
                }
            }
        }
    }
}
