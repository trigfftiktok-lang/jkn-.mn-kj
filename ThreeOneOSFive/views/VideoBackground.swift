import AVFoundation
import SwiftUI
import UIKit

/// Full-screen, muted, continuously looping background video without playback controls.
struct AppVideoBackground: UIViewRepresentable {
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> VideoBackgroundView {
        let view = VideoBackgroundView()
        guard let url = Bundle.main.url(forResource: "ASTRA_Background", withExtension: "mp4") else {
            return view
        }

        let player = AVPlayer(url: url)
        player.isMuted = true
        player.actionAtItemEnd = .none
        context.coordinator.player = player
        context.coordinator.attachLoop(to: player)
        view.player = player
        player.play()
        return view
    }

    func updateUIView(_ uiView: VideoBackgroundView, context: Context) {
        guard let player = uiView.player else { return }
        if player.timeControlStatus != .playing {
            player.play()
        }
    }

    static func dismantleUIView(_ uiView: VideoBackgroundView, coordinator: Coordinator) {
        coordinator.stop()
        uiView.player = nil
    }

    final class Coordinator {
        var player: AVPlayer?
        private var loopObserver: NSObjectProtocol?

        func attachLoop(to player: AVPlayer) {
            loopObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: player.currentItem,
                queue: .main
            ) { [weak player] _ in
                player?.seek(to: .zero) { _ in
                    player?.play()
                }
            }
        }

        func stop() {
            if let loopObserver {
                NotificationCenter.default.removeObserver(loopObserver)
                self.loopObserver = nil
            }
            player?.pause()
            player = nil
        }
    }
}

final class VideoBackgroundView: UIView {
    var player: AVPlayer? {
        didSet {
            playerLayer.player = player
        }
    }

    private let playerLayer = AVPlayerLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        playerLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(playerLayer)
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = bounds
    }
}
