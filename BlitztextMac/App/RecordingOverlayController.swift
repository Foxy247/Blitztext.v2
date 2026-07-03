import AppKit
import SwiftUI

@MainActor
final class RecordingOverlayController {
    private var panel: NSPanel?
    private var hostingController: NSHostingController<RecordingOverlayView>?

    func update(status: MenuBarStatus, appState: AppState) {
        switch status {
        case .recording:
            show(appState: appState)
        default:
            hide()
        }
    }

    private func show(appState: AppState) {
        let panel = ensurePanel(appState: appState)
        position(panel)

        if !panel.isVisible {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.14
                panel.animator().alphaValue = 1
            }
        }
    }

    private func hide() {
        guard let panel, panel.isVisible else { return }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.12
            panel.animator().alphaValue = 0
        } completionHandler: {
            panel.orderOut(nil)
            panel.alphaValue = 1
        }
    }

    private func ensurePanel(appState: AppState) -> NSPanel {
        if let panel {
            return panel
        }

        let contentView = RecordingOverlayView(appState: appState)
        let hostingController = NSHostingController(rootView: contentView)
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 284, height: 74),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.contentViewController = hostingController
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true

        self.panel = panel
        self.hostingController = hostingController
        return panel
    }

    private func position(_ panel: NSPanel) {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }

        let visibleFrame = screen.visibleFrame
        let size = panel.frame.size
        let origin = NSPoint(
            x: visibleFrame.midX - (size.width / 2),
            y: visibleFrame.minY + 34
        )

        panel.setFrameOrigin(origin)
    }
}

struct RecordingOverlayView: View {
    @Bindable var appState: AppState
    @State private var isPulsing = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0 / 30.0)) { _ in
            if let workflow = appState.activeWorkflow, workflow.isRecording {
                HStack(spacing: 12) {
                    recordingDot

                    VStack(alignment: .leading, spacing: 4) {
                        Text(appState.displayName(for: workflow.type))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        WaveformView(
                            audioLevel: workflow.audioLevel,
                            isRecording: true,
                            accentColor: .red
                        )
                        .frame(width: 128, height: 28)
                        .clipped()
                    }

                    Spacer(minLength: 0)

                    Button {
                        workflow.stop()
                    } label: {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.primary.opacity(0.72))
                            .frame(width: 28, height: 28)
                            .background(
                                Circle()
                                    .fill(Color.primary.opacity(0.07))
                            )
                            .overlay(
                                Circle()
                                    .strokeBorder(Color.primary.opacity(0.1), lineWidth: 0.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .help("Aufnahme stoppen")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(width: 284, height: 74)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                )
                .contentShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.72).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }

    private var recordingDot: some View {
        ZStack {
            Circle()
                .fill(Color.red.opacity(isPulsing ? 0.16 : 0.08))
                .frame(width: 28, height: 28)
                .scaleEffect(isPulsing ? 1.08 : 0.94)

            Circle()
                .fill(Color.red)
                .frame(width: 9, height: 9)
                .opacity(isPulsing ? 1 : 0.7)
        }
        .frame(width: 30, height: 30)
    }
}
