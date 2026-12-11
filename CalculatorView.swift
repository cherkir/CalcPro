import SwiftUI

struct CalculatorView: View {
    @State private var display = "0"
    @State private var expression = ""
    @State private var stored: Double? = nil
    @State private var operation: String? = nil
    @State private var startNew = false
    @State private var history: [String] = []
    @State private var showHistory = false
    @State private var degrees = true

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)
    private let rows: [[String]] = [
        ["AC", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["⌫", "0", ".", "="]
    ]

    var body: some View {
        ZStack {
            Color(red: 0.045, green: 0.055, blue: 0.085).ignoresSafeArea()
            VStack(spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CALCPRO").font(.caption.bold()).tracking(3).foregroundStyle(.cyan)
                        Text("Калькулятор").font(.title2.bold()).foregroundStyle(.white)
                    }
                    Spacer()
                    Button { showHistory = true } label: {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.title3).foregroundStyle(.white)
                            .padding(12).background(.white.opacity(0.09), in: Circle())
                    }
                }
                Spacer(minLength: 10)
                VStack(alignment: .trailing, spacing: 12) {
                    Text(expression).font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.45)).lineLimit(1).minimumScaleFactor(0.6)
                    Text(display).font(.system(size: 54, weight: .light, design: .rounded))
                        .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.35)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }.padding(.horizontal, 8)
                HStack(spacing: 10) {
                    scientificButton("sin") { unary("sin") }
                    scientificButton("cos") { unary("cos") }
                    scientificButton("tan") { unary("tan") }
                    scientificButton("√") { unary("sqrt") }
                    scientificButton("x²") { unary("square") }
                }
                HStack(spacing: 10) {
                    scientificButton("ln") { unary("ln") }
                    scientificButton("log") { unary("log") }
                    scientificButton("π") { display = String(Double.pi); startNew = true }
                    scientificButton("e") { display = String(M_E); startNew = true }
                    scientificButton(degrees ? "DEG" : "RAD") { degrees.toggle() }
                }
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(rows.flatMap{$0}, id: \.self) { key in
                        Button { tap(key) } label: {
                            Text(key).font(.system(size: 25, weight: .medium, design: .rounded))
                                .frame(maxWidth: .infinity).frame(height: 66)
                                .foregroundStyle(buttonText(key))
                                .background(buttonColor(key), in: RoundedRectangle(cornerRadius: 22))
                        }
                    }
                }
            }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showHistory) {
            NavigationStack {
                List {
                    if history.isEmpty { Text("История пока пуста").foregroundStyle(.secondary) }
                    ForEach(Array(history.enumerated()), id: \.offset) { _, item in
                        Text(item).font(.system(.body, design: .rounded))
                    }
                }
                .navigationTitle("История")
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Готово") { showHistory = false } } }
            }.presentationDetents([.medium, .large])
        }
    }

    func scientificButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity).frame(height: 42)
                .foregroundStyle(.cyan)
                .background(Color.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    func buttonColor(_ key: String) -> Color {
        if ["÷","×","−","+","="].contains(key) { return Color.cyan }
        if ["AC","±","%","⌫"].contains(key) { return Color(red: 0.20, green: 0.24, blue: 0.31) }
        return Color(red: 0.12, green: 0.15, blue: 0.21)
    }
    func buttonText(_ key: String) -> Color {
        ["÷","×","−","+","="].contains(key) ? .black : .white
    }

    func tap(_ key: String) {
        if key == "AC" { display = "0"; expression = ""; stored = nil; operation = nil; startNew = false; return }
        if key == "⌫" {
            if !startNew { display = display.count > 1 ? String(display.dropLast()) : "0" }
            return
        }
        if key == "±" { if let n = Double(display) { display = format(-n) }; return }
        if key == "%" { if let n = Double(display) { display = format(n / 100) }; return }
        if ["+","−","×","÷"].contains(key) {
            stored = Double(display); operation = key; expression = "\(display) \(key)"; startNew = true; return
        }
        if key == "=" {
            guard let a = stored, let b = Double(display), let op = operation else { return }
            let result: Double
            switch op {
            case "+": result = a + b
            case "−": result = a - b
            case "×": result = a * b
            default: result = b == 0 ? .nan : a / b
            }
            let answer = result.isFinite ? format(result) : "Ошибка"
            history.insert("\(format(a)) \(op) \(format(b)) = \(answer)", at: 0)
            expression = "\(format(a)) \(op) \(format(b)) ="
            display = answer; stored = nil; operation = nil; startNew = true; return
        }
        if key == "." {
            if startNew { display = "0."; startNew = false }
            else if !display.contains(".") { display += "." }
            return
        }
        if startNew || display == "0" { display = key; startNew = false }
        else if display.count < 14 { display += key }
    }

    func unary(_ fn: String) {
        guard let x = Double(display) else { return }
        var y = x
        switch fn {
        case "sin": y = sin(degrees ? x * .pi / 180 : x)
        case "cos": y = cos(degrees ? x * .pi / 180 : x)
        case "tan": y = tan(degrees ? x * .pi / 180 : x)
        case "sqrt": y = x >= 0 ? sqrt(x) : .nan
        case "square": y = x * x
        case "ln": y = x > 0 ? log(x) : .nan
        case "log": y = x > 0 ? log10(x) : .nan
        default: break
        }
        expression = "\(fn)(\(display))"
        display = y.isFinite ? format(y) : "Ошибка"
        startNew = true
    }

    func format(_ value: Double) -> String {
        if !value.isFinite { return "Ошибка" }
        if abs(value) < 1e-10 { return "0" }
        if value.rounded() == value && abs(value) < 1e15 { return String(Int64(value)) }
        return String(format: "%.10g", value)
    }
}
