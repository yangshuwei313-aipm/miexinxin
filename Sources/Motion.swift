import Foundation
import CoreGraphics

enum Holiday: String, CaseIterable {
    case spring, christmas
    var title: String { self == .spring ? "新年 · 醒狮拜年" : "圣诞 · 铃儿响叮当" }
    var special: String { self == .spring ? "撒金币" : "派礼物" }
    static func preferred(_ defaults: UserDefaults, month: Int) -> Self {
        defaults.string(forKey: "holiday").flatMap(Self.init(rawValue:))
            ?? (month == 12 ? .christmas : .spring)
    }
}

enum Act: Int {
    case greet, shower, hop, encore
    var particles: Bool { self == .shower || self == .encore }
    var seconds: Double { particles ? 2.25 : 1.85 }
    var next: Act { Act(rawValue: (rawValue + 1) % 4)! }
}

struct Motion {
    private(set) var current: Act?
    private var next = Act.greet
    private var start = 0.0
    private var single = false
    private var near = false

    mutating func begin(_ action: Act, at time: Double, once: Bool = true) {
        current = action
        next = action.next
        start = time
        single = once
    }

    mutating func tick(at time: Double, distance: Double, reduce: Bool) {
        if distance > 134 { near = false }
        if !near && distance < 115 {
            near = true
            if current == nil && !reduce { begin(next, at: time, once: false) }
        }
        if let action = current {
            if (!near || reduce) && !single { current = nil }
            else if time - start >= action.seconds {
                if single { current = nil } else { begin(next, at: time, once: false) }
            }
        }
    }

    func pose(at time: Double, reduce: Bool) -> Pose {
        let age = max(0, time - start)
        var result = Pose()
        if !reduce {
            result.lift = 0.95 * (1 - cos(time * 2.5))
            if time.truncatingRemainder(dividingBy: 4.1) < 0.15 { result.index = 1 }
        }
        guard let act = current else { return result }
        if act.particles {
            result.index = age < 0.28 ? 2 : age < 1.20 ? 3 : age < 1.53 ? 1 : 0
            result.effect = reduce ? nil : age
        } else if act == .hop {
            let t = min(1, max(0, (age - 0.36) / 0.76))
            if !reduce { result.lift = 4 * t * (1 - t) * 28 }
            result.index = age < 0.36 ? 2 : t < 1 ? 3 : age < 1.32 ? 1 : 0
        } else {
            let sequence = [0, 1, 2, 2, 1, 2, 2, 1, 0, 0]
            result.index = sequence[min(sequence.count - 1, Int(age / 0.185))]
            if !reduce { result.lift = max(0, 3 * sin(age * 7)) }
        }
        return result
    }
}

struct Pose: Equatable {
    var index = 0
    var lift = 0.0
    var effect: Double?
}

enum Placement {
    static func clamp(_ point: CGPoint, to frame: CGRect) -> CGPoint {
        CGPoint(x: min(frame.maxX - 75, max(frame.minX + 75, point.x)),
                y: min(frame.maxY - 124, max(frame.minY + 96, point.y)))
    }
}
