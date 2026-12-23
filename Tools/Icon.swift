import AppKit

// Store the PNG representations directly in a multi-resolution macOS icon.
func chunk(_ type: String, _ bytes: Data) -> Data {
    let length = UInt32(bytes.count+8).bigEndian
    return Data(type.utf8) + withUnsafeBytes(of: length) { Data($0) } + bytes
}

let spring = NSImage(contentsOfFile: "Assets/spring.png")!
spring.size = .init(width: 1200,height:384)
var icons = Data()
for (kind,size) in [("icp4",16),("icp5",32),("icp6",64),("ic07",128),("ic08",256),("ic09",512),("ic10",1024)] {
    let rep = NSBitmapImageRep(bitmapDataPlanes:nil, pixelsWide:size, pixelsHigh:size,
                               bitsPerSample:8, samplesPerPixel:4, hasAlpha:true, isPlanar:false,
                               colorSpaceName:.deviceRGB, bytesPerRow:0, bitsPerPixel:0)!
    NSGraphicsContext.saveGraphicsState()
    let gc = NSGraphicsContext(bitmapImageRep:rep)!
    NSGraphicsContext.current = gc
    gc.imageInterpolation = .high
    gc.cgContext.scaleBy(x:Double(size)/320, y:Double(size)/320)
    let cut = NSBezierPath(roundedRect:.init(x:15,y:15,width:290,height:290),xRadius:66,yRadius:66)
    cut.addClip()
    NSGradient(starting:NSColor(srgbRed:0.97,green:0.68,blue:0.33,alpha:1),
               ending:NSColor(srgbRed:1,green:0.94,blue:0.78,alpha:1))!.draw(in:cut,angle:90)
    spring.draw(in:.init(x:10,y:-89,width:300,height:384),from:.init(x:0,y:0,width:300,height:384),
                operation:.sourceOver,fraction:1)
    gc.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()
    let png = rep.representation(using:.png,properties:[:])!
    icons.append(chunk(kind,png))
    if size == 128 { try png.write(to:URL(fileURLWithPath:"build/icon-preview.png")) }
}
try chunk("icns",icons).write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
