import AppKit
import QuartzCore
import SwiftUI

/*
 * The wall display: a black screen with the bar across its middle, full
 * width, drawn as the BUSY Bar's black edition — glossy face in a thin metal
 * rim, controls along the top. Geometry matches simulator/index.html.
 *
 * Everything is measured in "4K pixels" (the simulator's units) and scaled
 * so that one LED is a whole number of device pixels: 118 LEDs plus a
 * one-LED rim either side span the screen, which on a 3840-wide display is
 * exactly 32 pixels per LED.
 */
/// Where the bar is shown: filling a screen, or as a floating window that
/// is just the device.
enum BarStyle { case wall, floating }

struct BarDisplayView: View {
    @ObservedObject var status: StatusModel
    let style: BarStyle
    @StateObject private var bar = BarModel()
    /// The full-screen display's layout, from the controls. Wide unless chosen.
    @AppStorage("wallLayout") private var wallLayout: BarLayout = .wide
    @Environment(\.displayScale) private var displayScale

    init(status: StatusModel, style: BarStyle = .wall) {
        _status = ObservedObject(wrappedValue: status)
        self.style = style
    }

    /// Looking after the wall's screen: the LEDs never stand still, moving a
    /// device pixel at a time through every position within an LED
    /// (BarGeometry.orbit). Read once a second.
    @State private var clock = Date().timeIntervalSince1970
    private let orbitTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let layout = style == .wall ? wallLayout : .wide
            let g = BarGeometry(size: geo.size, scale: displayScale, layout: layout)
            let orbit = style == .wall ? BarGeometry.orbit(at: clock, pitch: g.pitchPixels) : BarGeometry.Offset()
            let px = { (v: Int) -> CGFloat in CGFloat(v) / max(displayScale, 1) }
            // out of hours, with nothing going on: black, so an OLED's pixels are off
            let dark = style == .wall && status.wallDark
            ZStack(alignment: .topLeading) {
                if style == .wall {
                    Color.black
                    if layout == .wide { Spill(state: bar.state, g: g) }
                } else {
                    Color.clear
                }
                // the stacked layout is just the LEDs: small screens have their own bezel
                if layout == .wide {
                    DeviceBody(g: g, castsShadow: style == .wall)
                    // a camera on during the call: the tally, a light pipe in the channel along the top of the
                    // face, its reflection on the face below, and on the wall a wash on the wall above
                    let tally: TallyLight.Mode = !bar.camera.on ? .off : bar.state == .callMuted ? .steady : .breathing
                    if style == .wall { tallyPart(.wash, tally, g) }
                    tallyPart(.reflection, tally, g)
                    tallyPart(.pipe, tally, g)
                    RimShade(g: g)
                }
                // the wall's LEDs move inside the case on rounded corners, and rest when nothing's going on
                LEDPanelView(model: bar, pitchPixels: g.pitchPixels, layout: layout, rests: style == .wall, paused: dark,
                             cornerRadius: style == .wall && layout == .wide ? BarGeometry.fieldCorner * g.u : 0,
                             world: { [style] date in WorldClocks.shared.plan(for: style, at: date) })
                    .frame(width: g.field.width, height: g.field.height)
                    .offset(x: g.field.minX + px(orbit.x), y: g.field.minY + px(orbit.y))
            }
            .opacity(dark ? 0 : 1)
            .animation(.easeInOut(duration: 2), value: dark)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .background(style == .wall ? Color.black : Color.clear)
        .ignoresSafeArea()
        .onAppear { show(status.state, status.moment) }
        .onChange(of: status.state) { _, state in show(state, status.moment) }
        .onChange(of: status.moment) { _, moment in bar.moment = moment }
        .onChange(of: status.camera) { _, on in bar.update(status.state, cameraOn: on) }
        .onChange(of: status.cameraCue) { _, event in
            if let event { bar.cue(event.cue, cameraOn: status.camera) }
        }
        .onReceive(orbitTimer) { date in
            if style == .wall { clock = date.timeIntervalSince1970 }
        }
    }
}

extension BarDisplayView {
    private func show(_ state: BarState, _ moment: BarMoment?) {
        bar.moment = moment
        bar.update(state, cameraOn: status.camera)
    }

    /// One part of the camera's light, where BarGeometry puts it.
    private func tallyPart(_ part: TallyLight.Part, _ mode: TallyLight.Mode, _ g: BarGeometry) -> some View {
        let r = g.rect(part.rect.minX, part.rect.minY, part.rect.width, part.rect.height)
        return TallyLight(mode: mode, part: part, u: g.u)
            .frame(width: r.width, height: r.height)
            .offset(x: r.minX, y: r.minY)
    }
}

/// The rim's shadow across the top of the light pipe: drawn over it, lit or
/// not (black on the channel's black when it's off), and never breathing.
private struct RimShade: View {
    let g: BarGeometry

    var body: some View {
        let p = BarGeometry.tallyPipe, r = g.rect(p.minX, p.minY, p.width, p.height)
        RoundedRectangle(cornerRadius: TallyLightView.corner * g.u)
            .fill(LinearGradient(stops: [
                .init(color: .black.opacity(0.32), location: 0),
                .init(color: .black.opacity(0.08), location: 0.25),
                .init(color: .black.opacity(0), location: 0.38)
            ], startPoint: .top, endPoint: .bottom))
            .frame(width: r.width, height: r.height)
            .offset(x: r.minX, y: r.minY)
            .allowsHitTesting(false)
    }
}

/*
 * The camera's tally light, green as the light beside a Mac's camera, while
 * a camera's on during the call. From 2.11 it runs along the top of the face
 * (2.10's was the sensor notch, 180 x 18, too small to see across a room), in
 * three parts, each a view where BarGeometry puts it: a light pipe in the
 * channel under the control strip, its reflection on the glossy face below,
 * and on the wall, a wash on the wall above the case. They fade in and out
 * together over 0.9 s, and breathe together — full to a third and back, one
 * breath every 4 s, never blinking — or hold steady while you're muted, when
 * the slashed mic flashes. Core Animation runs it all in the window server,
 * so it never wakes the LED panel. Each part is the same top to bottom (the pipe's gradient, the
 * glows' ellipses), so it draws the same whichever way a layer's y runs; the
 * rim's shade across the pipe's top is SwiftUI's (RimShade). (The stacked
 * layout has no case: there the tally is a dot in the LEDs,
 * BarEngine.drawStackedTally.)
 */
struct TallyLight: NSViewRepresentable {
    enum Mode: Equatable { case off, breathing, steady }
    /// The light pipe in the channel, its reflection on the face below, or the wash on the wall above.
    enum Part {
        case pipe, reflection, wash
        /// Where it goes, in 4K pixels from the top-left of the case.
        var rect: CGRect {
            switch self {
            case .pipe: return BarGeometry.tallyPipe
            case .reflection: return BarGeometry.tallyReflection
            case .wash: return BarGeometry.tallyWash
            }
        }
    }
    let mode: Mode
    let part: Part
    /// Points per 4K pixel (BarGeometry.u).
    let u: CGFloat

    func makeNSView(context: Context) -> TallyLightView { TallyLightView(part: part) }
    func updateNSView(_ view: TallyLightView, context: Context) { view.show(mode, u: u) }
}

final class TallyLightView: NSView {
    /// Fades in and out; `pulse` inside it breathes; what's lit is inside that.
    private let glow = CALayer()
    private let pulse = CALayer()
    /// The pipe's glow, cast from a rounded rectangle (the pipe only).
    private let halo = CALayer()
    /// The pipe's light, or the reflection's or the wash's ellipse.
    private let light = CAGradientLayer()
    private let part: TallyLight.Part
    private var mode: TallyLight.Mode = .off
    /// Points per 4K pixel.
    private var u: CGFloat = 0
    static let breath: CFTimeInterval = 4, fade: CFTimeInterval = 0.9, low: Float = 0.3
    /// The pipe's corners, in 4K pixels.
    static let corner: CGFloat = 10

    init(part: TallyLight.Part) {
        self.part = part
        super.init(frame: .zero)
        wantsLayer = true
        layer?.masksToBounds = false
        glow.opacity = 0
        glow.masksToBounds = false
        pulse.masksToBounds = false
        switch part {
        case .pipe:
            // a light pipe: brightest along its middle, falling away evenly to its edges
            let stops: [UInt32] = [0x2CC75D, 0x4CEE82, 0xC6FFD8, 0x4CEE82, 0x2CC75D]
            light.colors = stops.map { Self.srgb($0) }
            light.locations = [0, 0.25, 0.5, 0.75, 1]
            light.startPoint = CGPoint(x: 0.5, y: 0)
            light.endPoint = CGPoint(x: 0.5, y: 1)
            light.masksToBounds = true
            halo.backgroundColor = Self.green(1)
            halo.shadowColor = Self.green(1)
            halo.shadowOpacity = 1
            halo.shadowOffset = .zero
            pulse.addSublayer(halo)
        case .reflection, .wash:
            // an ellipse filling the view, from its middle
            let peak: CGFloat = part == .reflection ? 0.34 : 0.22
            light.type = .radial
            light.colors = [Self.green(peak), Self.green(peak * 0.36), Self.green(0)]
            light.locations = [0, 0.5, 1]
            light.startPoint = CGPoint(x: 0.5, y: 0.5)
            light.endPoint = CGPoint(x: 1, y: 1)
        }
        pulse.addSublayer(light)
        glow.addSublayer(pulse)
        layer?.addSublayer(glow)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }       // double-clicks reach the bar

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        glow.frame = bounds
        pulse.frame = bounds
        light.frame = bounds
        if part == .pipe {
            // (a rounded rectangle's corners may be at most half its sides)
            let r = min(Self.corner * u, bounds.width / 2, bounds.height / 2)
            light.cornerRadius = r
            halo.frame = bounds
            halo.cornerRadius = r
            halo.shadowRadius = 22 * u
            halo.shadowPath = CGPath(roundedRect: bounds, cornerWidth: r, cornerHeight: r, transform: nil)
        }
        CATransaction.commit()
    }

    func show(_ next: TallyLight.Mode, u: CGFloat) {
        if u != self.u {
            self.u = u
            needsLayout = true
        }
        guard next != mode else { return }
        let was = mode
        mode = next

        // in or out
        if (was == .off) != (next == .off) {
            let to: Float = next == .off ? 0 : 1
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = glow.presentation()?.opacity ?? glow.opacity
            fade.toValue = to
            fade.duration = Self.fade
            fade.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            glow.opacity = to
            glow.add(fade, forKey: "fade")
        }
        // breathing, or steady
        if next == .breathing {
            let breathe = CABasicAnimation(keyPath: "opacity")
            breathe.fromValue = 1
            breathe.toValue = Self.low
            breathe.duration = Self.breath / 2
            breathe.autoreverses = true
            breathe.repeatCount = .infinity
            breathe.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            // The pipe, its reflection and the wash are told together, so they start together. Coming on,
            // they also keep a 4-second beat (the fade in hides where in the breath it starts); unmuting,
            // they start at full, where the steady light was, with no jump.
            if was == .off {
                let now = pulse.convertTime(CACurrentMediaTime(), from: nil)
                breathe.beginTime = now - now.truncatingRemainder(dividingBy: Self.breath)
            }
            pulse.add(breathe, forKey: "breathe")
        } else if next == .steady {
            pulse.removeAnimation(forKey: "breathe")
        }
        // off: it keeps breathing as the light fades out
    }

    private static func green(_ alpha: CGFloat) -> CGColor {
        NSColor(srgbRed: 0.224, green: 0.894, blue: 0.435, alpha: alpha).cgColor
    }

    private static func srgb(_ hex: UInt32) -> CGColor {
        NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1).cgColor
    }
}

/// The glow the bar throws onto the wall around it, in the state's colour.
private struct Spill: View {
    let state: BarState
    let g: BarGeometry

    var body: some View {
        let r = g.rect(384, -125, 3072, 874)
        Ellipse()
            .fill(colour)
            .frame(width: r.width, height: r.height)
            .blur(radius: 100 * g.u)
            .opacity(0.12)
            .offset(x: r.minX, y: r.minY)
            .animation(.easeInOut(duration: 0.6), value: state)
    }

    private var colour: Color { state.colour }
}

/// The BUSY Bar's black edition, after the bezel art in its firmware.
private struct DeviceBody: View {
    let g: BarGeometry
    /// Off in a floating window, which casts its own shadow.
    let castsShadow: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            // controls along the top, behind the case
            part(330, -40, 360, 46) { knob }
            part(1330, -22, 1180, 28) {
                Rectangle().fill(LinearGradient(colors: [grey(0x141516), grey(0x0B0B0C)], startPoint: .top, endPoint: .bottom))
            }
            part(1290, -40, 1260, 26) {
                RoundedRectangle(cornerRadius: 8 * g.u)
                    .fill(LinearGradient(colors: [grey(0x3B3E42), grey(0x26282B), grey(0x1C1D20)],
                                         startPoint: .top, endPoint: .bottom))
            }
            part(3050, -18, 70, 24) {
                UnevenRoundedRectangle(topLeadingRadius: 6 * g.u, topTrailingRadius: 6 * g.u)
                    .fill(LinearGradient(colors: [grey(0x1B1C1E), grey(0x2E3033), grey(0x18191B)],
                                         startPoint: .leading, endPoint: .trailing))
            }
            part(3150, -40, 360, 46) { knurledKnob }

            // the case: a thin metal rim around a glossy black face
            part(0, 0, 3840, 624) {
                RoundedRectangle(cornerRadius: 96 * g.u)
                    .fill(LinearGradient(stops: [
                        .init(color: grey(0x5B5F63), location: 0),
                        .init(color: grey(0x34373A), location: 0.06),
                        .init(color: grey(0x222427), location: 0.5),
                        .init(color: grey(0x17181A), location: 0.94),
                        .init(color: grey(0x3A3D40), location: 1)
                    ], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black.opacity(castsShadow ? 0.65 : 0), radius: 40 * g.u, y: 30 * g.u)
            }
            part(10, 10, 3820, 604) {
                RoundedRectangle(cornerRadius: 86 * g.u)
                    .fill(Color.black)
                    .overlay(
                        RoundedRectangle(cornerRadius: 86 * g.u)
                            .fill(LinearGradient(stops: [
                                .init(color: .white.opacity(0.07), location: 0),
                                .init(color: .white.opacity(0), location: 0.32),
                                .init(color: .white.opacity(0), location: 0.8),
                                .init(color: .white.opacity(0.025), location: 1)
                            ], startPoint: .top, endPoint: .bottom))
                    )
            }
            // the channel along the top of the face, under the control strip, where the camera's light sits
            // (TallyLight): the rim shades its top, its floor falls away into black, its ends into shadow,
            // and its bottom lip catches the light
            let c = BarGeometry.channel
            part(c.minX, c.minY, c.width, c.height) {
                let shape = UnevenRoundedRectangle(bottomLeadingRadius: 14 * g.u, bottomTrailingRadius: 14 * g.u)
                shape
                    .fill(LinearGradient(stops: [
                        .init(color: .black, location: 0),
                        .init(color: grey(0x060607), location: 0.45),
                        .init(color: grey(0x0F0F11), location: 1)
                    ], startPoint: .top, endPoint: .bottom))
                    .overlay(shape.fill(LinearGradient(colors: [.black.opacity(0.95), .black.opacity(0)],
                                                       startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.45))))
                    .overlay(shape.fill(LinearGradient(stops: [
                        .init(color: .black.opacity(0.8), location: 0),
                        .init(color: .black.opacity(0), location: 8 / c.width),
                        .init(color: .black.opacity(0), location: 1 - 8 / c.width),
                        .init(color: .black.opacity(0.8), location: 1)
                    ], startPoint: .leading, endPoint: .trailing)))
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Color.white.opacity(0.09))
                            .frame(height: 1.5 * g.u)
                            .padding(.horizontal, 14 * g.u)
                    }
            }
        }
    }

    private func part<Content: View>(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat,
                                     @ViewBuilder _ content: () -> Content) -> some View {
        let r = g.rect(x, y, w, h)
        return content().frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
    }

    private var knob: some View {
        UnevenRoundedRectangle(topLeadingRadius: 14 * g.u, topTrailingRadius: 14 * g.u)
            .fill(LinearGradient(stops: [
                .init(color: grey(0x141517), location: 0),
                .init(color: grey(0x34373B), location: 0.24),
                .init(color: grey(0x26282B), location: 0.46),
                .init(color: grey(0x161719), location: 0.78),
                .init(color: grey(0x0F1011), location: 1)
            ], startPoint: .leading, endPoint: .trailing))
            .overlay(alignment: .top) {
                UnevenRoundedRectangle(topLeadingRadius: 14 * g.u, topTrailingRadius: 14 * g.u)
                    .fill(LinearGradient(colors: [grey(0x2A2C2F), grey(0x4A4D51), grey(0x2C2E31), grey(0x1C1D1F)],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(height: 7 * g.u)
            }
    }

    private var knurledKnob: some View {
        knob.overlay {
            HStack(spacing: 5 * g.u) {
                ForEach(0..<26, id: \.self) { _ in
                    Rectangle().fill(grey(0x2F3135).opacity(0.8)).frame(width: 9 * g.u)
                }
            }
            .padding(.top, 7 * g.u)
            .clipped()
        }
    }

    private func grey(_ hex: UInt32) -> Color {
        Color(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
              blue: Double(hex & 0xFF) / 255, opacity: 1)
    }
}
