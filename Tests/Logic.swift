import Foundation

@main struct Check {
    static func main() {
        let suite = "MieTests." + UUID().uuidString
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        precondition(Holiday.preferred(d, month: 12) == .christmas)
        d.set("spring", forKey: "holiday")
        precondition(Holiday.preferred(d, month: 12) == .spring)
        var motion = Motion()
        for (t, act) in [(0.0,Act.greet), (1.86,.shower), (4.12,.hop), (5.98,.encore), (8.24,.greet)] {
            motion.tick(at: t, distance: 60, reduce: false)
            precondition(motion.current == act)
            let pose = motion.pose(at: t + 0.72, reduce: false)
            precondition((pose.effect != nil) == act.particles)
            if act == .hop { precondition(pose.lift > 25) }
        }
        motion.tick(at: 8.27, distance: 121, reduce: false)
        precondition(motion.current == .greet)
        motion.tick(at: 8.30, distance: 150, reduce: false)
        precondition(motion.current == nil)
        motion.tick(at: 8.5, distance: 5, reduce: false)
        precondition(motion.current == .shower)
        motion.tick(at: 8.6, distance: 5, reduce: true)
        precondition(motion.current == nil)
        motion.begin(.shower, at: 10)
        motion.tick(at: 11, distance: 500, reduce: false)
        precondition(motion.pose(at: 11, reduce: false).effect == 1)
        motion.tick(at: 12.3, distance: 500, reduce: false)
        precondition(motion.current == nil)
        let screen = CGRect(x: -1280, y: 32, width: 1280, height: 800)
        precondition(Placement.clamp(CGPoint(x: -1600, y: 1460), to: screen) == CGPoint(x: -1205, y: 708))
        print("PASS • costumes, loop, hover, click, reduced motion, placement")
    }
}
