import AppKit

private func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255)/255, green: CGFloat((hex >> 8) & 255)/255,
            blue: CGFloat(hex & 255)/255, alpha: 1)
}

enum Confetti {
    private static func pill(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: CGFloat, _ c: Int) {
        color(c).setFill()
        NSBezierPath(roundedRect: .init(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r).fill()
    }

    private static func coin(_ angle: Double, _ ctx: CGContext) {
        let width = abs(cos(angle))
        pill(-11 * width - 2, -11, 22 * width + 4, 22, 12, 0xc66c11)
        ctx.translateBy(x: 2 * sin(angle), y: 0)
        ctx.scaleBy(x: max(0.03, width), y: 1)
        let disk = NSBezierPath(ovalIn: .init(x: -11, y: -11, width: 22, height: 22))
        NSGradient(starting: color(0xffad21), ending: color(0xfff49c))?.draw(in: disk, angle: 75)
        color(0xe7951a).setStroke()
        NSBezierPath(ovalIn: .init(x: -8.7, y: -8.7, width: 17.4, height: 17.4)).stroke()
        let mark = NSBezierPath()
        for (x,y,u,v) in [(-4,5,0,0),(4,5,0,0),(0,0,0,-5),(-3,0,3,0),(-3,-3,3,-3)] {
            mark.move(to: .init(x: x, y: y))
            mark.line(to: .init(x: u, y: v))
        }
        mark.lineWidth = 1.8
        mark.lineCapStyle = .round
        color(0xa15a0b).setStroke()
        mark.stroke()
    }

    private static func present(_ green: Bool) {
        let paper = green ? 0x087f60 : 0xc7313c
        let lid = green ? 0x1fa47c : 0xef4852
        let ribbon = 0xffdc77
        pill(-10,-10,20,17,2,paper)
        pill(-11,3,22,6,1.6,lid)
        pill(-2,-10,4,19,0.6,ribbon)
        color(ribbon).setStroke()
        for side in [-1,1] {
            let loop = NSBezierPath(ovalIn: .init(x: side < 0 ? -7 : 0, y: 8, width: 7, height: 5))
            loop.lineWidth = 2.2
            loop.stroke()
        }
    }

    private static func star(_ snow: Bool, _ ctx: CGContext) {
        let p = NSBezierPath()
        for _ in 0..<(snow ? 3 : 2) {
            p.move(to: .init(x: -5,y: 0))
            p.line(to: .init(x: 5,y: 0))
            if snow {
                for s in [-1.0,1.0] {
                    p.move(to: .init(x: s*4,y: 1.6))
                    p.line(to: .init(x: s*2,y: 0))
                    p.line(to: .init(x: s*4,y: -1.6))
                }
            }
            var rotation = AffineTransform()
            rotation.rotate(byDegrees: snow ? 60 : 90)
            p.transform(using: rotation)
        }
        p.lineCapStyle = .round
        p.lineWidth = snow ? 1.4 : 2.1
        color(snow ? 0xf4fdff : 0xffeb88).setStroke()
        p.stroke()
    }

    static func draw(holiday: Holiday, age: Double, ctx: CGContext) {
        let winter = holiday == .christmas
        ctx.setShadow(offset: .init(width: 0, height: -1), blur: 2,
                      color: color(winter ? 0x43879b : 0xbb6100).withAlphaComponent(0.45).cgColor)
        for i in 0..<14 {
            let k = Double(i)
            let t = age - 0.26 - k * 0.031
            guard t > 0, t < 1.55 else { continue }
            let rise = [178.0,157,102,118,52,41,138,144,82,67,45,59,99,89][i]
            let range = [69.0,92,122,139,154,151,108,125,102,84,77,127,57,64][i]
            let velocity = sqrt(2 * 1070 * rise)
            let landing = (velocity + sqrt(velocity*velocity + 2 * 1070 * 67)) / 1070
            let bounce = max(0,t - landing)
            guard bounce < 0.30 else { continue }
            let h = t < landing ? 67 + velocity*t - 535*t*t : max(0,bounce*(138-550*bounce))
            let x = 41 + range * (min(t,landing) + 0.25*bounce) / landing
            ctx.saveGState()
            ctx.translateBy(x: i % 2 == 0 ? -x : x, y: 25+h)
            ctx.setAlpha(min(1, min(t*14,(0.30-bounce)*6)))
            let scale = 0.88 + 0.18*sin(k*2.12)
            ctx.scaleBy(x: scale, y: scale)
            ctx.rotate(by: 0.35*sin(k+t*7))
            if winter && i % 3 == 1 { star(true,ctx) }
            else if winter { present(i % 2 == 0) }
            else { coin((t - velocity/1070)*9 + 0.6*cos(k),ctx) }
            ctx.restoreGState()
        }
        for i in 0..<23 {
            let k = Double(i)
            let t = (age - 0.3 - (k*0.257).truncatingRemainder(dividingBy: 0.72)) / 1.15
            guard t > 0, t < 1 else { continue }
            ctx.saveGState()
            let x = (i % 2 == 0 ? -1.0 : 1.0) * (69 + abs(sin(k*4.35))*130 + cos(t*6)*12)
            let y = winter ? 286 - t*252 : 80 + sin(t*3.45)*(90 + sin(k)*79)
            ctx.translateBy(x: x, y: y)
            ctx.rotate(by: k + 2*t)
            ctx.setAlpha(sin(t * .pi))
            star(winter,ctx)
            ctx.restoreGState()
        }
    }
}
