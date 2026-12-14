import SwiftUI

struct CardsTabView: View {
    @EnvironmentObject var store: AppStore
    @State private var segment = 0
    @State private var reviewing = false
    @State private var adding = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    dueCard
                    stats
                    Picker("Nhóm thẻ", selection: $segment) {
                        Text("Theo chủ đề").tag(0)
                        Text("Thẻ của tôi").tag(1)
                        Text("Yêu thích").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.top, 4)
                    switch segment {
                    case 0: decks
                    case 1: myCards
                    default: favorites
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Thẻ từ")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        adding = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Theme.blue700))
                    }
                    .accessibilityIdentifier("add-card")
                }
            }
            .sheet(isPresented: $adding) {
                AddCardSheet().environmentObject(store)
            }
            .fullScreenCover(isPresented: $reviewing) {
                FlashcardSessionView(words: store.dueWords, mode: .review).environmentObject(store)
            }
        }
    }

    private var dueCard: some View {
        let due = store.dueWords.count
        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Cần ôn hôm nay")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color.white.opacity(0.9))
                Text("\(due) thẻ")
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundColor(.white)
                Text(due == 0 ? "Bạn đã ôn hết thẻ đến hạn 🎉" : "Ôn đúng lúc giúp nhớ lâu hơn")
                    .font(.system(size: 13))
                    .foregroundColor(Color.white.opacity(0.9))
            }
            Spacer()
            Button(due == 0 ? "Xong" : "Ôn tập ngay") { reviewing = true }
                .buttonStyle(SoftButtonStyle(foreground: Theme.orange700, height: 44))
                .frame(width: 128)
                .disabled(due == 0)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "FFA329"), Color(hex: "EE7A0A")], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .padding(.top, 6)
    }

    private var stats: some View {
        let total = store.progress.cards.count
        let mastered = store.masteredCount
        return HStack(spacing: 10) {
            stat("\(total)", "Đã học", Theme.blue700)
            stat("\(mastered)", "Thuộc lòng", Theme.green700)
            stat("\(total - mastered)", "Đang học", Theme.orange700)
        }
    }

    private func stat(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 22, weight: .heavy)).foregroundColor(color)
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cardStyle(radius: 18)
    }

    @ViewBuilder
    private var decks: some View {
        let unlocked = store.content.topics.filter { store.isLevelUnlocked($0.level) }
        if unlocked.isEmpty {
            InfoCard(emoji: "🗂️", title: "Chưa có bộ thẻ", message: "Học bài đầu tiên để tạo bộ thẻ.")
        }
        ForEach(unlocked) { topic in
            NavigationLink {
                DeckView(title: topic.title, words: topic.allWords)
            } label: {
                DeckRow(topic: topic)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var myCards: some View {
        if store.progress.customWords.isEmpty {
            InfoCard(emoji: "📝", title: "Chưa có thẻ riêng", message: "Bấm dấu + để tự thêm từ bạn muốn nhớ.")
        } else {
            ForEach(store.progress.customWords) { word in
                WordRow(word: word, onDelete: { store.removeCustomWord(word.id) })
            }
        }
    }

    @ViewBuilder
    private var favorites: some View {
        let favs = store.learnedWords.filter { store.cardState($0.id)?.favorite == true }
        if favs.isEmpty {
            InfoCard(emoji: "⭐", title: "Chưa có thẻ yêu thích", message: "Bấm ngôi sao ở một thẻ để thêm vào đây.")
        } else {
            ForEach(favs) { word in WordRow(word: word) }
        }
    }
}

struct DeckRow: View {
    @EnvironmentObject var store: AppStore
    let topic: Topic

    var body: some View {
        let words = topic.allWords
        let states = words.compactMap { store.cardState($0.id) }
        let mastered = states.filter { $0.box >= 3 }.count
        let learning = states.count - mastered
        let total = max(words.count, 1)
        HStack(spacing: 14) {
            EmojiTile(emoji: topic.emoji, tint: topic.tint, size: 50)
            VStack(alignment: .leading, spacing: 6) {
                Text(topic.title)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text("\(states.count)/\(words.count) thẻ đã học · \(topic.level)")
                    .font(.system(size: 12.5))
                    .foregroundColor(Theme.muted)
                GeometryReader { geo in
                    HStack(spacing: 0) {
                        Rectangle().fill(Theme.green500).frame(width: geo.size.width * CGFloat(mastered) / CGFloat(total))
                        Rectangle().fill(Theme.orange500).frame(width: geo.size.width * CGFloat(learning) / CGFloat(total))
                        Rectangle().fill(Theme.line)
                    }
                    .clipShape(Capsule())
                }
                .frame(height: 6)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Theme.faint)
        }
        .padding(14)
        .cardStyle()
    }
}

struct WordRow: View {
    @EnvironmentObject var store: AppStore
    let word: Word
    var onDelete: (() -> Void)?

    var body: some View {
        let state = store.cardState(word.id)
        HStack(spacing: 12) {
            Text(word.emoji).font(.system(size: 26)).frame(width: 40)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(word.en).font(.system(size: 16, weight: .heavy)).foregroundColor(Theme.ink)
                    if !word.ipa.isEmpty {
                        Text(word.ipa).font(.system(size: 12.5)).foregroundColor(Theme.faint)
                    }
                }
                Text(word.vi).font(.system(size: 13.5)).foregroundColor(Theme.muted).lineLimit(1)
            }
            Spacer(minLength: 4)
            statusTag(state)
            SpeakButton(text: word.en, size: 34)
            if state != nil {
                Button {
                    store.toggleFavorite(word.id)
                } label: {
                    Image(systemName: state?.favorite == true ? "star.fill" : "star")
                        .foregroundColor(state?.favorite == true ? Theme.gold : Theme.faint)
                }
                .buttonStyle(.plain)
            }
            if let onDelete = onDelete {
                Button(action: onDelete) {
                    Image(systemName: "trash").foregroundColor(Theme.red500)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .cardStyle(radius: 18)
    }

    @ViewBuilder
    private func statusTag(_ state: CardState?) -> some View {
        let info: (String, Color) = {
            guard let s = state else { return ("Mới", Theme.faint) }
            return s.box >= 3 ? ("Thuộc", Theme.green700) : ("Đang học", Theme.orange700)
        }()
        Text(info.0)
            .font(.system(size: 11, weight: .heavy))
            .foregroundColor(info.1)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Capsule().fill(info.1.opacity(0.12)))
    }
}

struct DeckView: View {
    @EnvironmentObject var store: AppStore
    let title: String
    let words: [Word]
    @State private var studying = false

    var body: some View {
        let learned = words.filter { store.cardState($0.id) != nil }
        ScrollView {
            VStack(spacing: 10) {
                Button(learned.isEmpty ? "Học bài để mở bộ thẻ" : "Ôn bộ này (\(learned.count) thẻ)") { studying = true }
                    .buttonStyle(ChunkyButtonStyle.blue.enabled(!learned.isEmpty))
                    .disabled(learned.isEmpty)
                    .padding(.bottom, 6)
                ForEach(words) { word in WordRow(word: word) }
            }
            .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $studying) {
            FlashcardSessionView(words: learned, mode: .deck).environmentObject(store)
        }
    }
}

struct AddCardSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var english = ""
    @State private var meaning = ""

    private var canSave: Bool {
        !english.trimmingCharacters(in: .whitespaces).isEmpty && !meaning.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Từ tiếng Anh")) {
                    TextField("Ví dụ: sunset", text: $english)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section(header: Text("Nghĩa tiếng Việt")) {
                    TextField("Ví dụ: hoàng hôn", text: $meaning)
                }
                Section {
                    Button {
                        store.speak(english)
                    } label: {
                        Label("Nghe thử phát âm", systemImage: "speaker.wave.2.fill")
                    }
                    .disabled(english.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle("Thêm thẻ mới")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        store.addCustomWord(en: english, vi: meaning)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
