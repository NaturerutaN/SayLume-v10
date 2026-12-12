import AVFoundation
import UIKit
import SwiftUI

struct MouthComparisonRow: View {
    let item: PracticeItem
    let camera: CameraController
    let isPlaying: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            FrontMouthCard(
                item: item,
                isPlaying: isPlaying,
                onToggle: onToggle
            )
            .frame(height: item.kind == .sentence ? 196 : 228)

            HStack(spacing: 10) {
                SideMouthCard(item: item, isPlaying: isPlaying)
                CameraTile(camera: camera)
            }
            .frame(height: 140)
        }
    }
}

struct FrontMouthCard: View {
    let item: PracticeItem
    let isPlaying: Bool
    let onToggle: () -> Void
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }

    var body: some View {
        ZStack {
            FloatingGlassSurface(
                shape: RoundedRectangle(cornerRadius: 28, style: .continuous),
                tint: SayLumeTheme.jade.opacity(0.035)
            )

            LocalMouthAnimationView(
                symbol: item.focusSound,
                kind: .front,
                isPlaying: isPlaying
            )

            if !isPlaying {
                VStack(spacing: 7) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(SayLumeTheme.cream)
                    Text(chinese ? "轻点播放" : "Tap to play")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.creamMuted)
                }
                .padding(14)
                .background(.black.opacity(0.34), in: Capsule())
            }

            LinearGradient(
                colors: [.black.opacity(0.18), .clear, .black.opacity(0.36)],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)

            VStack {
                HStack {
                    Label(chinese ? "正面视图" : "FRONT VIEW", systemImage: "face.smiling")
                        .font(.caption2.weight(.bold))
                        .tracking(0.7)
                        .foregroundStyle(SayLumeTheme.cream)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background {
                            Capsule().fill(.ultraThinMaterial)
                        }
                    Spacer()
                    Button(action: onToggle) {
                        Image(systemName: isPlaying ? "pause" : "play.fill")
                            .font(.system(size: 14, weight: .bold))
                            .frame(width: 42, height: 42)
                            .background {
                                Circle().fill(.ultraThinMaterial)
                            }
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .foregroundStyle(SayLumeTheme.cream)
                    .accessibilityLabel(
                        isPlaying
                            ? "Pause mouth animation"
                            : "Play mouth animation"
                    )
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.focusSound)
                        .font(.system(.title2, design: .default, weight: .bold))
                    Text(item.cue)
                        .font(.caption)
                        .foregroundStyle(SayLumeTheme.creamMuted)
                        .lineLimit(2)
                }
                .foregroundStyle(SayLumeTheme.cream)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                }
            }
            .padding(10)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.22), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(chinese ? "\(item.focusSound) 正面口型动画" : "Front mouth animation for \(item.focusSound)")
    }
}

struct SideMouthCard: View {
    let item: PracticeItem
    let isPlaying: Bool
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }

    var body: some View {
        ZStack {
            ContentSurface(
                shape: RoundedRectangle(cornerRadius: 22, style: .continuous),
                tint: SayLumeTheme.amber.opacity(0.025)
            )

            LocalMouthAnimationView(
                symbol: item.focusSound,
                kind: .side,
                isPlaying: isPlaying
            )

            VStack {
                HStack {
                    Text(chinese ? "侧面 · 舌位" : "SIDE · TONGUE")
                        .font(.caption2.weight(.bold))
                        .tracking(0.6)
                        .foregroundStyle(SayLumeTheme.cream.opacity(0.85))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background {
                            Capsule().fill(.ultraThinMaterial)
                        }
                    Spacer()
                }
                Spacer()
            }
            .padding(9)

            if !isPlaying {
                Image(systemName: "pause.circle")
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(SayLumeTheme.cream.opacity(0.78))
                    .allowsHitTesting(false)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(chinese ? "\(item.focusSound) 侧面舌位动画" : "Side tongue animation for \(item.focusSound)")
    }
}

struct CameraTile: View {
    let camera: CameraController
    @AppStorage("lab.language") private var language = LabTarget.defaultLanguage
    private var chinese: Bool { language == "中文" }

    var body: some View {
        ZStack {
            ContentSurface(
                shape: RoundedRectangle(cornerRadius: 22, style: .continuous),
                tint: SayLumeTheme.jade.opacity(0.025)
            )
            if camera.isReady {
                CameraPreview(session: camera.session)
            } else {
                VStack(spacing: 5) {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 25, weight: .light))
                    Text(camera.permissionDenied ? (chinese ? "摄像头未开启" : "Camera off") : (chinese ? "摄像头" : "Camera"))
                        .font(.caption2)
                    if camera.permissionDenied {
                        Button(chinese ? "打开设置" : "Settings") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                            UIApplication.shared.open(url)
                        }
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(SayLumeTheme.amber)
                    }
                }
                .foregroundStyle(SayLumeTheme.creamMuted)
            }
            VStack {
                Spacer()
                Text(chinese ? "你 · 摄像头" : "YOU · CAMERA")
                    .font(.caption2.weight(.bold))
                    .tracking(0.5)
                    .foregroundStyle(SayLumeTheme.cream.opacity(0.84))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .padding(9)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .frame(maxWidth: .infinity)
        .accessibilityLabel(chinese ? "你的前置摄像头" : "Your front camera")
    }
}

struct MirrorPractice: View {
    let item: PracticeItem
    let chinese: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scene
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var camera = CameraController()
    @State private var playing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(chinese ? "口型示范" : "MOUTH MODEL")
                                .font(.caption2.weight(.bold))
                                .tracking(1)
                                .foregroundStyle(SayLumeTheme.jade)
                            Spacer()
                            Text("/\(item.focusSound)/")
                                .font(.system(.caption, design: .monospaced, weight: .bold))
                                .foregroundStyle(SayLumeTheme.creamMuted)
                        }
                        Text(item.title)
                            .font(.system(.largeTitle, design: .default, weight: .bold))
                            .tracking(-1.4)
                        Text(LocalizedStringKey(item.cue))
                            .font(.subheadline)
                            .foregroundStyle(SayLumeTheme.creamMuted)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        FloatingGlassSurface(
                            shape: RoundedRectangle(cornerRadius: 26, style: .continuous),
                            tint: SayLumeTheme.jade.opacity(0.03)
                        )
                    }

                    MouthComparisonRow(item: item, camera: camera, isPlaying: playing) {
                        playing.toggle()
                    }

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "eye")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(SayLumeTheme.amber)
                            .frame(width: 36, height: 36)
                            .background(SayLumeTheme.amber.opacity(0.10), in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(chinese ? "观察重点" : "What to watch")
                                .font(.subheadline.weight(.semibold))
                            Text(chinese ? "对照正视图和侧视图，看嘴唇何时合拢、何时张开。回到跟练再录一遍。" :
                                    "Compare when the lips close and open. Return to practice to try it yourself.")
                                .font(.caption)
                                .foregroundStyle(SayLumeTheme.creamMuted)
                                .lineSpacing(2)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(15)
                    .background {
                        ContentSurface(
                            shape: RoundedRectangle(cornerRadius: 21, style: .continuous),
                            tint: SayLumeTheme.amber.opacity(0.025)
                        )
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 26)
            }
            .background(AmbientBackground())
            .navigationTitle(chinese ? "口型对照" : "Mouth cues")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(chinese ? "完成" : "Done") { dismiss() }
                }
            }
        }
        .onAppear { playing = !reduceMotion; camera.requestAndStart() }
        .onChange(of:scene) { _,state in
            if state == .background { camera.stop() }
            else if state == .active { camera.requestAndStart() }
        }
        .onDisappear { camera.stop() }
    }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewSurface {
        let view = CameraPreviewSurface()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: CameraPreviewSurface, context: Context) {
        uiView.previewLayer.session = session
    }
}

final class CameraPreviewSurface: UIView {
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }
}
