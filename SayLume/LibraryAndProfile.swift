import SwiftUI
import UIKit

struct SoundLibraryView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    private var sounds: [PracticeItem] { ContentLibrary.sounds(for: language) }
    @State private var query = ""
    private var visibleSounds: [PracticeItem] {
        guard !query.isEmpty else { return sounds }
        return sounds.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.phonetic.localizedCaseInsensitiveContains(query) ||
            $0.cue.localizedCaseInsensitiveContains(query)
        }
    }
    private let columns = [
        GridItem(.adaptive(minimum: 70, maximum: 96), spacing: 10)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(chinese ? "中文单音" : "English sounds")
                        .font(.system(.largeTitle, design: .default, weight: .bold))
                        .tracking(-1.3)
                    Text(chinese ? "从 \(sounds.count) 个带声调的音节中选一个" : "\(sounds.count) phonemes · choose one to practise.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(visibleSounds) { item in
                        NavigationLink {
                            GuidedPracticeView(item: item)
                        } label: {
                            VStack(spacing: 5) {
                                Text(item.title)
                                    .font(.system(.title2, design: .default, weight: .semibold))
                                    .foregroundStyle(SayLumeTheme.cream)
                                if item.phonetic != item.title {
                                    Text(item.phonetic)
                                        .font(.caption2)
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 68)
                            .background {
                                ContentSurface(
                                    shape: RoundedRectangle(cornerRadius: 19, style: .continuous),
                                    tint: Color.white.opacity(0.01)
                                )
                            }
                        }
                        .buttonStyle(SoftPressButtonStyle())
                    }
                }

                Text(chinese ? "选择一个音开始跟练。" : "Tap any sound to practise it.")
                    .font(.footnote)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .background(AmbientBackground())
        .navigationTitle(chinese ? "单音" : "Sounds")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .searchable(text: $query, prompt: Text(chinese ? "搜索单音或拼音" : "Search sounds or IPA"))
    }
}

struct WordLibraryView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private var words: [PracticeItem] { ContentLibrary.words(for: language) }
    @State private var query = ""
    private var visibleWords: [PracticeItem] {
        guard !query.isEmpty else { return words }
        return words.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.phonetic.localizedCaseInsensitiveContains(query) ||
            $0.cue.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(chinese ? "中文词语" : "English words")
                        .font(.system(.largeTitle, design: .default, weight: .bold))
                        .tracking(-1.3)
                    Text(chinese ? "从 \(words.count) 个中文词语中选一个跟练" : "\(words.count) words · tap one to watch its mouth model.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                .padding(.bottom, 8)

                ForEach(visibleWords) { item in
                    NavigationLink {
                        GuidedPracticeView(item: item)
                    } label: {
                        HStack(alignment: .center, spacing: 14) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(chinese ? item.title : item.title.capitalized)
                                    .font(.system(.title2, design: .default, weight: .semibold))
                                    .tracking(-0.6)
                                    .foregroundStyle(SayLumeTheme.cream)
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Text(item.phonetic)
                                        .font(.system(.footnote, design: .default, weight: .medium))
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                    Text("·")
                                        .foregroundStyle(SayLumeTheme.cream.opacity(0.28))
                                    Text(LocalizedStringKey(item.cue))
                                        .font(.footnote)
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                }
                            }
                            Spacer(minLength: 12)
                            Text(model.isPractised(item) ? (chinese ? "已练习" : "Practised") : (chinese ? "新内容" : "New"))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(
                                    model.isPractised(item)
                                        ? SayLumeTheme.amber
                                        : SayLumeTheme.cream.opacity(0.54)
                                )
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(
                                    (model.isPractised(item) ? SayLumeTheme.amber : SayLumeTheme.cream)
                                        .opacity(0.075),
                                    in: Capsule()
                                )
                        }
                        .frame(
                            minHeight: dynamicTypeSize.isAccessibilitySize ? 92 : 76,
                            alignment: .leading
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background {
                            ContentSurface(
                                shape: RoundedRectangle(cornerRadius: 21, style: .continuous),
                                tint: Color.white.opacity(0.01)
                            )
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .accessibilityLabel(
                        "\(item.title), \(item.phonetic), \(item.cue), \(model.isPractised(item) ? (chinese ? "已练习" : "Practised") : (chinese ? "新内容" : "New"))"
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .background(AmbientBackground())
        .navigationTitle(chinese ? "词语" : "Words")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .searchable(text: $query, prompt: Text(chinese ? "搜索词语或拼音" : "Search words or IPA"))
    }
}

struct SentenceLibraryView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    private var sentences: [PracticeItem] { ContentLibrary.sentences(for: language) }
    @State private var query = ""
    private var visibleSentences: [PracticeItem] {
        guard !query.isEmpty else { return sentences }
        return sentences.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.phonetic.localizedCaseInsensitiveContains(query) ||
            $0.cue.localizedCaseInsensitiveContains(query)
        }
    }
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(chinese ? "中文句子" : "English phrases")
                        .font(.system(.largeTitle, design: .default, weight: .bold))
                        .tracking(-1.3)
                    Text(chinese ? "从 \(sentences.count) 个中文句子中选一句" : "\(sentences.count) lines · choose a rhythm to copy.")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 4)

                ForEach(visibleSentences) { item in
                    NavigationLink {
                        GuidedPracticeView(item: item)
                    } label: {
                        ContentCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(item.kind == .sentence ? sentenceLength(item.title) : "")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                    Spacer()
                                    Text(modeName(item.mode))
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(SayLumeTheme.amber)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 6)
                                        .background(SayLumeTheme.amber.opacity(0.10), in: Capsule())
                                }
                                Text(item.title)
                                    .font(.system(.title3, design: .default, weight: .semibold))
                                    .tracking(-0.3)
                                    .foregroundStyle(SayLumeTheme.cream)
                                    .multilineTextAlignment(.leading)
                                HStack {
                                    Text(LocalizedStringKey(item.cue))
                                        .font(.caption)
                                        .foregroundStyle(SayLumeTheme.creamMuted)
                                    Spacer()
                                    Text(modeSymbol(item.mode))
                                        .font(.title3.weight(.semibold))
                                        .foregroundStyle(SayLumeTheme.jade)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationTitle(chinese ? "句子" : "Sentences")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .searchable(text: $query, prompt: Text(chinese ? "搜索句子或拼音" : "Search phrases or IPA"))
    }

    private func sentenceLength(_ title: String) -> String {
        if chinese { return "\(title.count) 个字" }
        let count = title.split(whereSeparator: { $0.isWhitespace }).count
        return "\(count) words"
    }

    private func modeSymbol(_ mode: PitchMode) -> String {
        switch mode {
        case .ask: return "↗"
        case .turn: return "↗↘"
        default: return "↘"
        }
    }

    private func modeName(_ mode: PitchMode) -> String {
        switch mode {
        case .ask: return chinese ? "升调" : "RISE"
        case .turn: return chinese ? "转调" : "TURN"
        default: return chinese ? "降调" : "FALL"
        }
    }
}

struct ProgressScreen: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(chinese ? "练习进度" : "Progress")
                    .font(.system(.largeTitle, design: .default, weight: .bold))
                    .tracking(-1.2)
                Text(chinese ? "\(model.learnerName)的练习记录" : "Small, steady changes for \(model.learnerName).")
                    .font(.subheadline)
                    .foregroundStyle(SayLumeTheme.creamMuted)

                ContentCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(chinese ? "本周" : "This week")
                            .font(.headline)
                        progressRow(
                            chinese ? "单音" : "Sounds",
                            value: min(1, Double(model.weeklyCount(for: .sound)) / 20),
                            label: chinese ? "\(model.weeklyCount(for: .sound)) 遍" : "\(model.weeklyCount(for: .sound)) takes"
                        )
                        progressRow(
                            chinese ? "词语" : "Words",
                            value: min(1, Double(model.weeklyCount(for: .word)) / 20),
                            label: chinese ? "\(model.weeklyCount(for: .word)) 遍" : "\(model.weeklyCount(for: .word)) takes"
                        )
                        progressRow(
                            chinese ? "句子" : "Sentences",
                            value: min(1, Double(model.weeklyCount(for: .sentence)) / 20),
                            label: chinese ? "\(model.weeklyCount(for: .sentence)) 遍" : "\(model.weeklyCount(for: .sentence)) takes"
                        )
                    }
                }

                ContentCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(
                            weeklyTotal == 0
                                ? (chinese ? "第一次练习会显示在这里" : "Your first takes will appear here")
                                : weeklyHeadline
                        )
                            .font(.title3.weight(.semibold))
                        Text(
                            weeklyTotal == 0
                                ? (chinese ? "录一次单音、词语或句子。SayLume 会把练习天数和本周次数保存在这台设备上。" : "Record a sound, word or sentence. SayLume will keep the practice days and weekly counts on this device.")
                                : weeklyDetail
                        )
                            .font(.body)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                            .lineSpacing(3)
                    }
                }

                HStack {
                    Text(chinese ? "本月练习了 \(model.practiceDaysThisMonth) 天" : "\(model.practiceDaysThisMonth) practice days this month")
                        .font(.subheadline)
                        .foregroundStyle(SayLumeTheme.creamMuted)

                }
                .padding(.horizontal, 2)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationBarHidden(true)
    }

    private func progressRow(_ title: String, value: Double, label: String) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(LocalizedStringKey(title))
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text(label)
                            .font(.caption)
                    }
                    .foregroundStyle(SayLumeTheme.creamMuted)
                    progressBar(value)
                }
            } else {
                HStack(spacing: 10) {
                    Text(LocalizedStringKey(title))
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .frame(width: 62, alignment: .leading)
                    progressBar(value)
                    Text(label)
                        .font(.caption2)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .frame(width: 46, alignment: .trailing)
                }
            }
        }
        .frame(minHeight: 30)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            chinese
                ? "\(title)，\(Int((value * 100).rounded()))%"
                : "\(title), \(Int((value * 100).rounded())) percent"
        )
        .accessibilityValue(label)
    }

    private func progressBar(_ value: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.10))
                Capsule()
                    .fill(SayLumeTheme.amber)
                    .frame(width: proxy.size.width * CGFloat(value))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }

    private var weeklyTotal: Int {
        model.weeklyTotal
    }

    private var weeklyHeadline: String {
        let sound = model.weeklyCount(for: .sound)
        let word = model.weeklyCount(for: .word)
        let sentence = model.weeklyCount(for: .sentence)
        let leader = max(sound, max(word, sentence))
        let focus: String
        if leader == sentence && sentence > 0 {
            focus = "sentences"
        } else if leader == word && word > 0 {
            focus = "words"
        } else {
            focus = "sounds"
        }
        if chinese {
            let kind = focus == "sentences" ? "句子" : focus == "words" ? "单词和单字" : "单音"
            return "本周练习了 \(weeklyTotal) 遍，主要练的是\(kind)。"
        }
        return "\(weeklyTotal) takes this week · mostly \(focus)"
    }

    private var weeklyDetail: String {
        let days = model.practiceDaysThisMonth
        if chinese { return "每次先练一个地方。下次打开练习册，还可以再练同一个音。" }
        if days <= 1 {
            return "A first practice day is on the board. Come back tomorrow for a second one — short, regular takes add up."
        }
        return "\(days) practice days this month. SayLume keeps the counts on this device and never scores pronunciation accuracy."
    }
}

struct AlbumScreen: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        if dynamicTypeSize.isAccessibilitySize {
            return [GridItem(.flexible())]
        }
        return [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(chinese ? "练习册" : "Album")
                    .font(.system(.largeTitle, design: .default, weight: .bold))
                    .tracking(-1.2)
                Text(
                    model.practiceRecords.isEmpty
                        ? (chinese ? "练过的内容会收在这里。" : "Your practised sounds will collect here.")
                        : (chinese ? "已经练过 \(entries.count) 项内容。" : "\(entries.count) sounds and lines you have worked on.")
                )
                    .font(.subheadline)
                    .foregroundStyle(SayLumeTheme.creamMuted)

                if entries.isEmpty {
                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "还没有练习记录" : "Nothing collected yet")
                                .font(.title3.weight(.semibold))
                            Text(chinese ? "完成一次跟练后，对应的单音、词语或句子会出现在这里。" : "Finish a practice take and its sound, word or sentence will appear here. Album is built from your real practice takes on this device.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(entries, id: \.item.id) { entry in
                            NavigationLink(value: entry.item) {
                                albumCard(entry)
                            }
                            .buttonStyle(SoftPressButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(AmbientBackground())
        .navigationBarHidden(true)
    }

    private struct Entry {
        let item: PracticeItem
        let takes: Int
        let lastDate: Date
    }

    private var entries: [Entry] {
        let currentIDs = Set(ContentLibrary.items(for: language).map(\.id))
        return model.recentPractisedItems.filter { currentIDs.contains($0.item.id) }.map {
            Entry(item: $0.item, takes: $0.takes, lastDate: $0.lastDate)
        }
    }

    private func albumCard(_ entry: Entry) -> some View {
        let tintColor = tint(for: entry.item.kind)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(entry.item.title)
                    .font(
                        entry.item.kind == .sentence
                            ? Font.system(.title2, design: .default, weight: .bold)
                            : Font.system(.largeTitle, design: .default, weight: .bold)
                    )
                    .tracking(-1.6)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
            Spacer(minLength: 4)
            Text(entry.item.kind == .sentence ? (chinese ? "句子练习" : "sentence line") : entry.item.cue)
                .font(.caption)
                .lineLimit(2)
                .foregroundStyle(SayLumeTheme.creamMuted)
            HStack(spacing: 6) {
                Text(chinese ? "练习 \(entry.takes) 遍" : "\(entry.takes) take\(entry.takes == 1 ? "" : "s")")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(SayLumeTheme.amber)
                Spacer()
                Text(entry.lastDate.formatted(.dateTime.month(.abbreviated).day()))
                    .font(.caption2)
                    .foregroundStyle(SayLumeTheme.creamMuted)
            }
        }
        .foregroundStyle(SayLumeTheme.cream)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 178, alignment: .leading)
        .background {
            ContentSurface(
                shape: RoundedRectangle(cornerRadius: 20, style: .continuous),
                tint: tintColor.opacity(0.20)
            )
        }
    }

    private func tint(for kind: PracticeKind) -> Color {
        switch kind {
        case .sound: return Color(red: 0.40, green: 0.24, blue: 0.18)
        case .word: return Color(red: 0.18, green: 0.27, blue: 0.32)
        case .sentence: return Color(red: 0.26, green: 0.19, blue: 0.30)
        }
    }
}

struct GrownUpsView: View {
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false
    private var chinese: Bool { language == "中文" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(chinese ? "家长与陪同者" : "For grown-ups")
                        .font(.system(.largeTitle, design: .default, weight: .bold))
                        .tracking(-1.2)

                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "\(model.learnerName) · \(model.age) 岁" : model.profileSummary)
                                .font(.headline)
                            Text(
                                model.practiceRecords.isEmpty
                                    ? (chinese ? "还没有录音记录。\(model.learnerName) 可以从今天页选择一个单音、词语或句子开始。" : "No takes recorded yet. \(model.learnerName) can start with a sound, a word or a sentence from Today.")
                                    : (chinese ? "\(model.learnerName) 本周练习了 \(model.weeklyTotal) 遍，本机累计 \(model.practiceRecords.count) 条记录。对照时每次只看一个变化。" : "\(model.learnerName) has \(model.weeklyTotal) takes this week and \(model.practiceRecords.count) in total on this device. Look for one change at a time when comparing turns.")
                            )
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "关于口型视图" : "About the mouth views")
                                .font(.headline)
                            Text(chinese ? "先看口型示范，再尝试同样的声音。录音和对照都在本机完成。" : "Watch the mouth example, then try the same sound. Recording and comparison work on this device.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    ContentCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(chinese ? "观察重点" : "What to notice")
                                .font(.headline)
                            Text(chinese ? "正视图显示嘴唇动作，侧视图帮助观察舌头位置。" : "The front view shows lip movements. The side drawing is an illustration of the example.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    ContentCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(chinese ? "声音与隐私" : "Audio & privacy")
                                .font(.headline)
                            Text(chinese ? "当前练习可回放最近两遍录音。离开或切换练习后会移除录音，只保留练习进度。" : "Replay the two most recent turns during this exercise. Recordings are removed when you leave or switch exercises. Progress stores your practice history.")
                                .font(.body)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(3)
                        }
                    }

                    Button {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                        UIApplication.shared.open(url)
                    } label: {
                        Label(chinese ? "麦克风与摄像头设置" : "Microphone & camera settings", systemImage: "gearshape.fill")
                    }
                    .buttonStyle(SecondaryActionButtonStyle())

                    Button(chinese ? "重置设置" : "Reset setup") {
                        showResetConfirmation = true
                    }
                    .buttonStyle(SecondaryActionButtonStyle())
                }
                .padding(20)
            }
            .background(AmbientBackground())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(chinese ? "完成" : "Done") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog(
                Text(chinese ? "清除本机资料和首次设置状态？" : "Clear the local profile and onboarding state?"),
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button(chinese ? "重置设置" : "Reset setup", role: .destructive) {
                    model.resetSetup()
                    dismiss()
                }
                Button(chinese ? "取消" : "Cancel", role: .cancel) {}
            }
        }
    }
}
