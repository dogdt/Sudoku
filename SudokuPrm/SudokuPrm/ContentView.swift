import SwiftUI
import AudioToolbox
import Combine

struct SudokuCell: Identifiable {
    var id = UUID()
    var row: Int
    var col: Int
    var val: Int
    var isFixed: Bool
    var isError: Bool = false
    var notes: Set<Int> = []
}

enum Difficulty: String, CaseIterable {
    case easy = "Dễ"
    case medium = "Vừa"
    case hard = "Khó"
    
    var holesToPunch: Int {
        switch self {
        case .easy: return 30
        case .medium: return 40
        case .hard: return 50
        }
    }
}

struct GameRecord: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var difficulty: String
    var time: Int
    var isWin: Bool
}

struct SudokuLogic {
    static func solve(_ board: inout [Int]) -> Bool {
        guard let idx = board.firstIndex(of: 0) else { return true }
        for num in (1...9).shuffled() {
            if checkValid(board, idx, num) {
                board[idx] = num
                if solve(&board) { return true }
                board[idx] = 0
            }
        }
        return false
    }
    
    static func countSolutions(_ board: inout [Int], count: inout Int) {
        if count >= 2 { return }
        guard let idx = board.firstIndex(of: 0) else {
            count += 1
            return
        }
        
        for num in 1...9 {
            if checkValid(board, idx, num) {
                board[idx] = num
                countSolutions(&board, count: &count)
                board[idx] = 0
            }
        }
    }
    
    static func checkValid(_ board: [Int], _ idx: Int, _ num: Int) -> Bool {
        let r = idx / 9, c = idx % 9
        for i in 0..<9 {
            if board[r * 9 + i] == num && (r * 9 + i) != idx { return false }
            if board[i * 9 + c] == num && (i * 9 + c) != idx { return false }
            let br = (r/3)*3 + i/3, bc = (c/3)*3 + i%3
            if board[br*9 + bc] == num && (br*9 + bc) != idx { return false }
        }
        return true
    }
}

struct ContentView: View {
    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 50) {
                    VStack(spacing: 10) {
                        Text("SUDOKU PRO")
                            .font(.system(size: 50, weight: .heavy, design: .rounded))
                            .foregroundColor(.blue)
                        Text("Chinh Phục Mọi Ô Số")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 50)
                    
                    Spacer()
                    
                    VStack(spacing: 20) {
                        NavigationLink(destination: SudokuGameView()) {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("Bắt đầu trò chơi")
                            }
                            .font(.headline).padding().frame(maxWidth: .infinity)
                            .background(Color.blue).foregroundColor(.white)
                            .cornerRadius(15).shadow(radius: 5)
                        }
                        
                        NavigationLink(destination: HistoryView()) {
                            HStack {
                                Image(systemName: "trophy.fill")
                                Text("Thành tích")
                            }
                            .font(.headline).padding().frame(maxWidth: .infinity)
                            .background(Color.orange).foregroundColor(.white)
                            .cornerRadius(15)
                        }
                        
                        NavigationLink(destination: InstructionsView()) {
                            HStack {
                                Image(systemName: "book.fill")
                                Text("Hướng dẫn")
                            }
                            .font(.headline).padding().frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.2)).foregroundColor(.primary)
                            .cornerRadius(15)
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct InstructionsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("CÁCH CHƠI SUDOKU").font(.largeTitle).bold().foregroundColor(.blue).padding(.bottom, 10)
                Group {
                    ruleRow(number: "1", text: "Điền các số từ 1 đến 9 vào các ô trống.")
                    ruleRow(number: "2", text: "Mỗi số chỉ xuất hiện 1 LẦN trong hàng dọc.")
                    ruleRow(number: "3", text: "Mỗi số chỉ xuất hiện 1 LẦN trong hàng ngang.")
                    ruleRow(number: "4", text: "Mỗi số chỉ xuất hiện 1 LẦN trong khối 3x3.")
                    ruleRow(number: "5", text: "Sai quá 3 lần sẽ bị tính thua cuộc.")
                }
            }.padding(30)
        }
        .navigationTitle("Hướng dẫn").navigationBarTitleDisplayMode(.inline)
    }
    
    private func ruleRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 15) {
            Text(number).font(.headline).foregroundColor(.white).frame(width: 30, height: 30).background(Color.blue).clipShape(Circle())
            Text(text).font(.body)
            Spacer()
        }
    }
}

struct HistoryView: View {
    @AppStorage("gameHistory") private var historyData: Data = Data()
    
    private var records: [GameRecord] {
        if let decoded = try? JSONDecoder().decode([GameRecord].self, from: historyData) {
            return decoded
        }
        return []
    }
    
    var body: some View {
        List {
            if records.isEmpty {
                Text("Chưa có thành tích nào. Hãy chơi ngay!").foregroundColor(.gray)
            } else {
                ForEach(records) { record in
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(record.date, style: .date).font(.caption).foregroundColor(.gray)
                            Text("Độ khó: \(record.difficulty)").font(.subheadline)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 5) {
                            Text(record.isWin ? "THẮNG" : "THUA")
                                .font(.headline)
                                .foregroundColor(record.isWin ? .green : .red)
                            Text(String(format: "%02d:%02d", record.time / 60, record.time % 60))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                    .padding(.vertical, 5)
                }
            }
        }
        .navigationTitle("Thành tích")
    }
}

struct SettingsView: View {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("isSoundEnabled") private var isSoundEnabled: Bool = true
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Giao diện")) { Toggle("Chế độ tối (Dark Mode)", isOn: $isDarkMode) }
                Section(header: Text("Âm thanh")) { Toggle("Âm thanh trò chơi", isOn: $isSoundEnabled) }
            }
            .navigationTitle("Cài đặt")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { dismiss() } } }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

struct SudokuGameView: View {
    @Environment(\.dismiss) var dismiss
    @State private var grid: [SudokuCell] = []
    @State private var solvedGrid: [Int] = []
    @State private var selectedIndex: Int? = nil
    @State private var difficulty: Difficulty = .medium
    @State private var isNotesMode = false
    
    @State private var showingSettings = false
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("isSoundEnabled") private var isSoundEnabled: Bool = true
    @AppStorage("gameHistory") private var historyData: Data = Data()
    
    @State private var isWon = false
    @State private var isLost = false
    @State private var isGenerating = true
    
    @State private var mistakes = 0
    let maxMistakes = 3
    
    @State private var timeElapsed = 0
    @State private var hintsUsed = 0
    let maxHints = 3
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @State private var showingAIPanel = false
    @State private var aiMessage = ""
    @State private var aiTargetIdx: Int? = nil
    @State private var aiTargetVal: Int? = nil

    func startNewGame() {
        isGenerating = true
        selectedIndex = nil
        isNotesMode = false
        showingAIPanel = false
        let targetHoles = difficulty.holesToPunch
        
        DispatchQueue.global(qos: .userInitiated).async {
            var nums = Array(repeating: 0, count: 81)
            
            if SudokuLogic.solve(&nums) {
                let answerKey = nums
                var puzzle = nums
                var holesPunched = 0
                
                let indicesToTry = Array(0..<81).shuffled()
                
                for idx in indicesToTry {
                    if holesPunched >= targetHoles { break }
                    
                    let backup = puzzle[idx]
                    puzzle[idx] = 0
                    
                    var solutionCount = 0
                    var tempPuzzle = puzzle
                    SudokuLogic.countSolutions(&tempPuzzle, count: &solutionCount)
                    
                    if solutionCount == 1 {
                        holesPunched += 1
                    } else {
                        puzzle[idx] = backup
                    }
                }
                
                let newGrid = (0..<81).map { i in
                    SudokuCell(row: i/9, col: i%9, val: puzzle[i], isFixed: puzzle[i] != 0)
                }
                
                DispatchQueue.main.async {
                    self.solvedGrid = answerKey
                    self.grid = newGrid
                    self.mistakes = 0
                    self.hintsUsed = 0
                    self.timeElapsed = 0
                    self.isWon = false
                    self.isLost = false
                    self.isGenerating = false
                }
            } else {
                DispatchQueue.main.async { self.startNewGame() }
            }
        }
    }
    
    func analyzeBoardWithAI() {
        guard !isWon && !isLost && !isGenerating else { return }
        if isSoundEnabled { AudioServicesPlaySystemSound(1004) }
        
        let currentBoard = grid.map { $0.val }
        
        for i in 0..<81 {
            if currentBoard[i] == 0 {
                var possible = [Int]()
                for num in 1...9 {
                    if SudokuLogic.checkValid(currentBoard, i, num) {
                        possible.append(num)
                    }
                }
                
                if possible.count == 1 {
                    let val = possible[0]
                    let row = (i / 9) + 1
                    let col = (i % 9) + 1
                    aiTargetIdx = i
                    aiTargetVal = val
                    
                    aiMessage = """
                    🔍 Kỹ thuật Naked Single:
                    Tại ô [Hàng \(row), Cột \(col)], tất cả các số khác đều bị chặn.
                    👉 KHẲNG ĐỊNH: Số duy nhất có thể điền là \(val).
                    """
                    showingAIPanel = true
                    selectedIndex = i
                    return
                }
            }
        }
        
        let target = selectedIndex ?? grid.firstIndex(where: { $0.val == 0 }) ?? 0
        let val = solvedGrid[target]
        let row = (target / 9) + 1
        let col = (target % 9) + 1
        aiTargetIdx = target
        aiTargetVal = val
        
        aiMessage = """
        💡 Gợi ý bước ngoặt:
        Thử tập trung vào ô ở [Hàng \(row), Cột \(col)]. Xâu chuỗi logic sâu sẽ chỉ ra đáp án của nó là số \(val).
        """
        showingAIPanel = true
        selectedIndex = target
    }
    
    func applyAIHint() {
        guard let idx = aiTargetIdx, let val = aiTargetVal else { return }
        grid[idx].val = val
        grid[idx].isError = false
        grid[idx].isFixed = true
        grid[idx].notes.removeAll()
        if isSoundEnabled { AudioServicesPlaySystemSound(1001) }
        showingAIPanel = false
        checkWinCondition()
    }
    
    func enterNum(_ number: Int) {
        guard let idx = selectedIndex else { return }
        if grid.isEmpty || grid[idx].isFixed { return }
        if isSoundEnabled { AudioServicesPlaySystemSound(1104) }
        
        if isNotesMode && number != 0 {
            if grid[idx].notes.contains(number) {
                grid[idx].notes.remove(number)
            } else {
                grid[idx].notes.insert(number)
            }
            grid[idx].val = 0
        } else {
            grid[idx].val = number
            grid[idx].notes.removeAll()
            grid[idx].isError = false
            
            if number != 0 {
                let currentBoard = grid.map { $0.val }
                if !SudokuLogic.checkValid(currentBoard, idx, number) {
                    grid[idx].isError = true
                    mistakes += 1
                    if mistakes >= maxMistakes {
                        isLost = true
                        showingAIPanel = false
                        saveGameRecord(isWin: false)
                    }
                }
            }
            if !isLost { checkWinCondition() }
        }
    }
    
    func checkWinCondition() {
        let isBoardFull = !grid.contains(where: { $0.val == 0 })
        let hasNoError = !grid.contains(where: { $0.isError })
        if isBoardFull && hasNoError {
            isWon = true
            showingAIPanel = false
            saveGameRecord(isWin: true)
        }
    }
    
    func saveGameRecord(isWin: Bool) {
        var records: [GameRecord] = []
        if let decoded = try? JSONDecoder().decode([GameRecord].self, from: historyData) { records = decoded }
        let newRecord = GameRecord(date: Date(), difficulty: difficulty.rawValue, time: timeElapsed, isWin: isWin)
        records.insert(newRecord, at: 0)
        if let encoded = try? JSONEncoder().encode(records) { historyData = encoded }
    }

    var body: some View {
        VStack(spacing: 15) {
            headerView
            
            Picker("Độ khó", selection: $difficulty) {
                ForEach(Difficulty.allCases, id: \.self) { diff in Text(diff.rawValue).tag(diff) }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal, 30)
            .onChange(of: difficulty) { _ in startNewGame() }
            .disabled(isGenerating)
            
            boardView
            
            Spacer()
            
            if isWon || isLost {
                gameOverPanel
            } else if showingAIPanel {
                aiExplanationPanel
            } else {
                VStack(spacing: 5) {
                    keyboardView
                    actionButtons
                }
            }
        }
        .navigationTitle("")
        .navigationBarHidden(true)
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .onAppear { if grid.isEmpty { startNewGame() } }
        .onReceive(timer) { _ in
            if !isGenerating && !isWon && !isLost && !showingAIPanel { timeElapsed += 1 }
        }
    }
    
    private var headerView: some View {
        HStack {
            HStack(spacing: 15) {
                Button(action: { dismiss() }) {
                    Image(systemName: "house.fill").font(.title2).foregroundColor(.blue)
                }
                
                Button(action: { showingSettings = true }) {
                    Image(systemName: "gearshape.fill").font(.title2).foregroundColor(.gray)
                }
            }
            Spacer()
            Text(String(format: "%02d:%02d", timeElapsed / 60, timeElapsed % 60))
                .font(.system(.title3, design: .monospaced)).bold()
            Spacer()
            Text("Lỗi: \(mistakes)/\(maxMistakes)")
                .font(.headline)
                .foregroundColor(mistakes >= maxMistakes ? .red : .primary)
        }
        .padding(.horizontal, 30).padding(.top, 10)
    }
    
    private var boardView: some View {
        ZStack {
            if isGenerating {
                ProgressView("Đang tạo thuật toán...")
                    .padding().background(Color(UIColor.systemBackground).opacity(0.9))
                    .cornerRadius(10).shadow(radius: 10).zIndex(1)
            }
            
            VStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { blockRow in
                    HStack(spacing: 2) {
                        ForEach(0..<3, id: \.self) { blockCol in
                            sudokuBlock(blockRow: blockRow, blockCol: blockCol)
                        }
                    }
                }
            }
            .padding(2).background(Color.primary).border(Color.primary, width: 2).padding(.horizontal, 10)
        }
    }
    
    private func sudokuBlock(blockRow: Int, blockCol: Int) -> some View {
        VStack(spacing: 1) {
            ForEach(0..<3, id: \.self) { innerRow in
                HStack(spacing: 1) {
                    ForEach(0..<3, id: \.self) { innerCol in
                        let row = blockRow * 3 + innerRow
                        let col = blockCol * 3 + innerCol
                        let idx = row * 9 + col
                        if idx < grid.count {
                            cellView(cell: grid[idx], idx: idx)
                        } else {
                            Color.clear
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
    }
    
    private func cellView(cell: SudokuCell, idx: Int) -> some View {
        let isSelected = selectedIndex == idx
        let isHighlight = selectedIndex != nil && grid[selectedIndex!].val != 0 && grid[selectedIndex!].val == cell.val
        
        let bgColor: Color = isSelected ? .yellow.opacity(0.5) : (isHighlight ? .blue.opacity(0.15) : (cell.isFixed ? Color(UIColor.systemGray5) : Color(UIColor.systemBackground)))
        let textColor = cell.isError ? Color.red : (cell.isFixed ? Color.primary : Color.blue)
        
        return ZStack {
            Rectangle().fill(bgColor)
            if cell.val != 0 {
                Text("\(cell.val)").font(.title2).bold().foregroundColor(textColor)
            } else if !cell.notes.isEmpty {
                notesGridView(notes: cell.notes)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .onTapGesture {
            if !showingAIPanel { selectedIndex = idx }
        }
    }
    
    private func notesGridView(notes: Set<Int>) -> some View {
        VStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { c in
                        let num = r * 3 + c + 1
                        Text(notes.contains(num) ? "\(num)" : " ")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
        .padding(1)
    }
    
    private var keyboardView: some View {
        VStack(spacing: 8) {
            HStack { ForEach(1...5, id: \.self) { n in btn(n) } }
            HStack {
                ForEach(6...9, id: \.self) { n in btn(n) }
                Button(action: { enterNum(0) }) {
                    Image(systemName: "eraser.fill").font(.title2).frame(width: 50, height: 50)
                        .background(Color.red.opacity(0.15)).foregroundColor(.red).cornerRadius(8)
                }
            }
        }
        .padding(.bottom, 5).disabled(isGenerating)
    }
    
    private func btn(_ n: Int) -> some View {
        Button("\(n)") { enterNum(n) }
            .font(.title2).bold().frame(width: 50, height: 50)
            .background(Color.blue.opacity(0.1)).cornerRadius(8)
    }
    
    private var actionButtons: some View {
        HStack(spacing: 15) {
            Button(action: { isNotesMode.toggle() }) {
                VStack {
                    Image(systemName: isNotesMode ? "pencil.circle.fill" : "pencil.circle").font(.title3)
                    Text("Ghi chú").font(.caption2).bold()
                }
                .frame(width: 70, height: 50)
                .background(isNotesMode ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isNotesMode ? .white : .primary).cornerRadius(10)
            }
            .disabled(isGenerating)
            
            Button(action: { analyzeBoardWithAI() }) {
                HStack {
                    Image(systemName: "brain.head.profile")
                    Text("AI GỢI Ý")
                }
                .font(.headline).bold().frame(maxWidth: .infinity).frame(height: 50)
                .background(Color.purple).foregroundColor(.white).cornerRadius(10)
            }
            .disabled(isGenerating)
            
            Button(action: { startNewGame() }) {
                Image(systemName: "arrow.clockwise")
                    .font(.title2).frame(width: 60, height: 50)
                    .background(Color.gray.opacity(0.2)).cornerRadius(10)
            }
            .disabled(isGenerating)
        }
        .padding(.horizontal, 20).padding(.bottom, 15)
    }
    
    private var aiExplanationPanel: some View {
        VStack(spacing: 15) {
            HStack {
                Image(systemName: "brain.head.profile").font(.title2)
                Text("AI PHÂN TÍCH").font(.headline).bold()
            }.foregroundColor(.purple)
            
            Text(aiMessage).font(.subheadline).multilineTextAlignment(.leading).padding(.horizontal)
            
            HStack(spacing: 20) {
                Button("Đã hiểu") { showingAIPanel = false }
                    .font(.subheadline).bold().padding().frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.2)).cornerRadius(10)
                
                Button("Điền giúp tôi") { applyAIHint() }
                    .font(.subheadline).bold().padding().frame(maxWidth: .infinity)
                    .background(Color.purple).foregroundColor(.white).cornerRadius(10)
            }
        }
        .padding().background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(15).shadow(radius: 5).padding(.horizontal, 20).padding(.bottom, 20)
    }
    
    private var gameOverPanel: some View {
        VStack(spacing: 15) {
            Text(isWon ? "🎉 CHÚC MỪNG CHIẾN THẮNG!" : "💀 GAME OVER!")
                .font(.title2).bold().foregroundColor(isWon ? .green : .red)
            
            Text(isWon ? "Hoàn thành mức \(difficulty.rawValue) trong \(String(format: "%02d:%02d", timeElapsed / 60, timeElapsed % 60))." : "Bạn đã điền sai quá \(maxMistakes) lần.")
                .font(.subheadline).foregroundColor(.primary)
            VStack(spacing: 10) {
                Button(action: { startNewGame() }) {
                    Text("CHƠI LẠI TỪ ĐẦU")
                        .font(.headline).padding().frame(maxWidth: .infinity)
                        .background(isWon ? Color.green : Color.red)
                        .foregroundColor(.white).cornerRadius(10)
                }
                
                Button(action: { dismiss() }) {
                    Text("VỀ MÀN HÌNH CHÍNH")
                        .font(.headline).padding().frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary).cornerRadius(10)
                }
            }
            .padding(.horizontal, 40)
        }
        .padding().background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(15).shadow(radius: 5).padding(.horizontal, 20).padding(.bottom, 20)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView() }
}
