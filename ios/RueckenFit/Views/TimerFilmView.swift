import AVFoundation
import CoreImage
import SwiftUI
import UIKit

/// Video zur Ausführung, freigestellt: Der Fortschrittsbalken läuft dahinter durch.
/// Das Video läuft im Takt der Übung mit und zeigt die passende Seite.
struct TimerFilmView: UIViewRepresentable {
    let film: TimerFilm
    let workout: WorkoutTimer

    func makeUIView(context: Context) -> TimerFilmPlayerView {
        let view = TimerFilmPlayerView()
        view.workout = workout
        view.load(film)
        return view
    }

    func updateUIView(_ view: TimerFilmPlayerView, context: Context) {
        if view.film?.name != film.name { view.load(film) }
    }

    static func dismantleUIView(_ view: TimerFilmPlayerView, coordinator: ()) { view.stop() }
}

final class TimerFilmPlayerView: UIView {
    weak var workout: WorkoutTimer?
    private(set) var film: TimerFilm?

    private let player = AVPlayer()
    private var output: AVPlayerItemVideoOutput?
    private var link: CADisplayLink?
    private var segment = -1
    private var seeking = false
    private var flipped = false
    private let picture = CALayer()
    /// Ohne Farbumrechnung, damit die Deckkraft genau so bleibt, wie sie gespeichert ist
    private let context = CIContext(options: [.workingColorSpace: NSNull(), .cacheIntermediates: false])

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        backgroundColor = .clear
        picture.contentsGravity = .resizeAspect
        layer.addSublayer(picture)
        player.isMuted = true
        player.actionAtItemEnd = .none
        player.allowsExternalPlayback = false
        player.automaticallyWaitsToMinimizeStalling = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        picture.setAffineTransform(.identity)
        picture.frame = bounds
        if flipped { picture.setAffineTransform(CGAffineTransform(scaleX: -1, y: 1)) }
        CATransaction.commit()
    }

    func load(_ film: TimerFilm) {
        stop()
        self.film = film
        picture.contents = nil
        segment = -1
        seeking = false
        guard let url = Bundle.main.url(forResource: film.name, withExtension: "mp4")
                ?? Bundle.main.url(forResource: film.name, withExtension: "mp4", subdirectory: "Videos") else { return }
        let item = AVPlayerItem(url: url)
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        ])
        item.add(output)
        self.output = output
        player.replaceCurrentItem(with: item)
        let link = CADisplayLink(target: LinkTarget(self), selector: #selector(LinkTarget.tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 24, maximum: 60, preferred: 30)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        player.pause()
        player.replaceCurrentItem(with: nil)
        output = nil
    }

    /// Hält die Ansicht nicht fest, obwohl CADisplayLink sein Ziel festhält
    private final class LinkTarget: NSObject {
        weak var view: TimerFilmPlayerView?
        init(_ view: TimerFilmPlayerView) { self.view = view }
        @objc func tick() { view?.tick() }
    }

    private func seek(_ seconds: Double) {
        guard !seeking else { return }
        seeking = true
        let item = player.currentItem
        player.seek(to: CMTime(seconds: max(0, seconds), preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self, self.player.currentItem === item else { return }
                self.seeking = false
            }
        }
    }

    private func tick() {
        guard let film, let item = player.currentItem, item.status == .readyToPlay,
              let moment = workout?.moment(at: Date()) else { return }
        let now = player.currentTime().seconds
        let fresh = moment.index != segment
        segment = moment.index

        let flip = film.side != nil && moment.side != nil && moment.side != film.side
        if flip != flipped { flipped = flip; setNeedsLayout() }

        if UIAccessibility.isReduceMotionEnabled {
            if player.rate != 0 { player.pause() }
            if abs(now - film.still) > 0.1 { seek(film.still) }
        } else {
            var rate = 1.0
            let working = moment.kind == .work
            if film.reps > 0, moment.plan.mode == .reps {
                let one = film.duration / Double(film.reps)
                rate = min(4, max(0.25, one / Double(moment.plan.pace)))
                if working {
                    let target = (moment.elapsed / Double(moment.plan.pace)).truncatingRemainder(dividingBy: Double(film.reps)) * one
                    let off = abs(now - target)
                    if min(off, film.duration - off) > 0.3 { seek(min(film.duration - 0.05, target + 0.05)) }
                } else if fresh {
                    seek(0)
                }
            } else if let hold = film.hold, moment.plan.mode == .hold {
                if working {
                    if fresh { seek(min(hold.lowerBound, moment.elapsed)) }
                    else if now >= hold.upperBound - 0.07 { seek(hold.lowerBound) }
                } else if fresh {
                    seek(moment.kind == .ready || moment.kind == .sideSwitch ? 0 : hold.upperBound)
                }
            }
            if now >= film.duration - 0.05 { seek(0) }
            if moment.paused {
                if player.rate != 0 { player.pause() }
            } else if player.rate != Float(rate) {
                player.rate = Float(rate)
            }
        }
        draw(item)
    }

    /// Setzt Farbe (obere Hälfte) und Deckkraft (untere Hälfte) zusammen
    private func draw(_ item: AVPlayerItem) {
        guard let output else { return }
        let time = item.currentTime()
        guard output.hasNewPixelBuffer(forItemTime: time) || picture.contents == nil,
              let buffer = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil) else { return }
        let image = CIImage(cvPixelBuffer: buffer)
        let size = CGSize(width: image.extent.width, height: image.extent.height / 2)
        let area = CGRect(origin: .zero, size: size)
        // Core Image zählt von unten: die Farbe liegt in der oberen Hälfte
        let color = image.cropped(to: area.offsetBy(dx: 0, dy: size.height)).transformed(by: CGAffineTransform(translationX: 0, y: -size.height))
        let mask = image.cropped(to: area)
        let cut = color.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputMaskImageKey: mask,
            kCIInputBackgroundImageKey: CIImage(color: .clear).cropped(to: area),
        ])
        guard let result = context.createCGImage(cut, from: area) else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        picture.contents = result
        CATransaction.commit()
    }
}
