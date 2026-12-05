import AppKit

// ZXQ Cut's original geometric artwork. All marks are constructed here from paths;
// no upstream artwork, stock images, third-party logos or bundled font files are used.
let root = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : FileManager.default.currentDirectoryPath)
let fm = FileManager.default
let demoOnly = CommandLine.arguments.contains("--demo-only")
let brand = root.appendingPathComponent("design/brand")
let docs = root.appendingPathComponent("docs/brand")
try fm.createDirectory(at: brand, withIntermediateDirectories: true)
try fm.createDirectory(at: docs, withIntermediateDirectories: true)

func color(_ hex: String) -> NSColor {
    let n = UInt32(hex, radix: 16)!
    return NSColor(srgbRed: CGFloat((n >> 16) & 255) / 255, green: CGFloat((n >> 8) & 255) / 255,
                   blue: CGFloat(n & 255) / 255, alpha: 1)
}
let sea = color("123C3A"), paper = color("F2F1E8"), berry = color("A6506B"), mint = color("91B5A5")
func rect(_ box: CGRect, _ fill: NSColor, radius: CGFloat = 0) {
    fill.setFill()
    NSBezierPath(roundedRect: box, xRadius: radius, yRadius: radius).fill()
}
func polygon(_ points: [CGPoint], _ fill: NSColor) {
    let path = NSBezierPath(); path.move(to: points[0])
    for p in points.dropFirst() { path.line(to: p) }; path.close(); fill.setFill(); path.fill()
}
func text(_ value: String, _ point: CGPoint, size: CGFloat, color: NSColor, weight: NSFont.Weight = .regular, mono: Bool = false) {
    let font = mono ? NSFont.monospacedSystemFont(ofSize: size, weight: weight) : NSFont.systemFont(ofSize: size, weight: weight)
    (value as NSString).draw(at: point, withAttributes: [.font: font, .foregroundColor: color])
}
func mark() {
    // The broken upper/lower rails and central crossing suggest both Z and an edit splice.
    rect(CGRect(x: 100, y: 100, width: 824, height: 824), sea, radius: 184)
    polygon([CGPoint(x:270,y:270),CGPoint(x:754,y:270),CGPoint(x:754,y:382),CGPoint(x:426,y:382),CGPoint(x:270,y:490)], paper)
    polygon([CGPoint(x:270,y:642),CGPoint(x:598,y:642),CGPoint(x:754,y:534),CGPoint(x:754,y:754),CGPoint(x:270,y:754)], paper)
    polygon([CGPoint(x:300,y:594),CGPoint(x:610,y:388),CGPoint(x:724,y:388),CGPoint(x:414,y:594)], mint)
    polygon([CGPoint(x:300,y:430),CGPoint(x:414,y:430),CGPoint(x:724,y:636),CGPoint(x:610,y:636)], berry)
    // An interruption at the crossing makes the rails visibly interlace at small sizes.
    polygon([CGPoint(x:438,y:502),CGPoint(x:486,y:470),CGPoint(x:570,y:526),CGPoint(x:522,y:558)], sea)
}
func render(_ width: Int, _ height: Int, to path: URL, draw: () -> Void) throws {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width,pixelsHigh:height,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    // Use top-left coordinates for both this renderer and the editable SVG.
    let transform = NSAffineTransform(); transform.translateX(by: 0, yBy: CGFloat(height)); transform.scaleX(by: 1,yBy: -1); transform.concat()
    draw()
    NSGraphicsContext.restoreGraphicsState()
    try bitmap.representation(using: .png, properties: [:])!.write(to:path)
}
func label(_ value: String, x: CGFloat, y: CGFloat, size: CGFloat, color: NSColor, weight: NSFont.Weight = .regular, mono: Bool = false) {
    NSGraphicsContext.saveGraphicsState()
    let t=NSAffineTransform();t.translateX(by:x,yBy:y+size*1.2);t.scaleX(by:1,yBy:-1);t.concat()
    text(value,.zero,size:size,color:color,weight:weight,mono:mono)
    NSGraphicsContext.restoreGraphicsState()
}
if !demoOnly {
let icon = docs.appendingPathComponent("icon.png")
try render(1024,1024,to:icon){mark()}
let set = root.appendingPathComponent("Editroom/Assets.xcassets/AppIcon.appiconset")
for n in [16,32,128,256,512] {
    for scale in [1,2] {
        try render(n*scale,n*scale,to:set.appendingPathComponent("icon_\(n)x\(n)@\(scale)x.png")) {
            let t=NSAffineTransform(); t.scale(by:CGFloat(n*scale)/1024);t.concat();mark()
        }
    }
}
let svg = """
<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<title>ZXQ Cut — interlaced edit rails</title>
<rect x="100" y="100" width="824" height="824" rx="184" fill="#123C3A"/>
<path d="M270 270H754V382H426L270 490Z M270 642H598L754 534V754H270Z" fill="#F2F1E8"/>
<path d="M300 594L610 388H724L414 594Z" fill="#91B5A5"/>
<path d="M300 430H414L724 636H610Z" fill="#A6506B"/>
<path d="M438 502L486 470L570 526L522 558Z" fill="#123C3A"/>
</svg>
"""
try svg.write(to:brand.appendingPathComponent("icon.svg"),atomically:true,encoding:.utf8)
try render(1280,640,to:docs.appendingPathComponent("social-preview.png")) {
    rect(CGRect(x:0,y:0,width:1280,height:640),paper)
    rect(CGRect(x:0,y:0,width:22,height:640),sea)
    label("ZXQ CUT",x:72,y:64,size:24,color:sea,weight:.semibold,mono:true)
    label("Give every frame",x:72,y:184,size:64,color:sea,weight:.semibold)
    label("its place.",x:72,y:258,size:64,color:sea,weight:.semibold)
    label("Video editing · Your choice of AI provider",x:76,y:426,size:22,color:sea)
    label("INDEPENDENT EDITROOM DERIVATIVE  /  MIT",x:76,y:552,size:14,color:sea,mono:true)
    NSGraphicsContext.saveGraphicsState()
    let t=NSAffineTransform(); t.translateX(by:770,yBy:110);t.scale(by:0.44);t.concat();mark()
    NSGraphicsContext.restoreGraphicsState()
    for (i,w) in [120,200,90,150].enumerated() {
        rect(CGRect(x:80+i*142,y:497,width:w/2+60,height:8),i==2 ? berry : mint,radius:2)
    }
}
}
// Procedural stills for real UI screenshots. No people, music or external media.
let samples=root.appendingPathComponent("build/brand-media")
try fm.createDirectory(at:samples,withIntermediateDirectories:true)
for index in 0..<3 {
    try render(1280,720,to:samples.appendingPathComponent("Study-\(index+1).png")) {
        rect(CGRect(x:0,y:0,width:1280,height:720),[paper,sea,color("E3D7CD")][index])
        let foreground=index==1 ? paper : sea
        for i in 0..<5 {
            let x=CGFloat(110+i*215),y=CGFloat(160+(i%2)*110)
            rect(CGRect(x:x,y:y,width:146,height:320-CGFloat(index*28)),i==2 ? berry : foreground,radius:2)
            rect(CGRect(x:x+28,y:y+32,width:90,height:28),mint)
        }
        label("TIME STUDY / 0\(index+1)",x:110,y:70,size:26,color:foreground,mono:true)
        label("ZXQ CUT — PROCEDURAL DEMO",x:110,y:630,size:18,color:foreground,mono:true)
    }
}
print(demoOnly ? "Generated procedural demo stills" : "Generated original icon, editable SVG, social artwork and procedural demo stills")
