// Builds app icon and splash images from the brand sources in design/brand/.
//
// Usage (from the project root):  swift tool/brand_assets.swift
//
// Inputs
//   design/brand/icon_dark.jpg     reference icon on the graphite background
//   design/brand/mark_magenta.jpg  the same symbol on a flat #FF00FF background
// The icon itself is rebuilt from the keyed symbol so it fills more of the
// tile and stays readable at small sizes.
// Outputs (assets/brand/)
//   icon.png                 1024x1024 opaque icon (iOS, legacy Android)
//   icon_foreground.png      1024x1024 transparent, symbol inside the
//                            Android adaptive-icon safe zone
//   splash_logo.png          1024x1024 transparent, symbol for the launch
//                            screen (iOS, Android < 12)
//   splash_logo_android12.png 1152x1152 transparent, symbol inside the
//                            Android 12+ splash circle
import AppKit
import CoreGraphics
import Foundation

let srcDir = "design/brand"
let outDir = "assets/brand"

func load(_ path: String) -> CGImage {
  guard let image = NSImage(contentsOfFile: path),
    let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
  else { fatalError("Cannot read \(path)") }
  return cg
}

func save(_ image: CGImage, _ path: String) {
  let rep = NSBitmapImageRep(cgImage: image)
  guard let data = rep.representation(using: .png, properties: [:]) else {
    fatalError("Cannot encode \(path)")
  }
  try! data.write(to: URL(fileURLWithPath: path))
  print("wrote \(path) (\(image.width)x\(image.height))")
}

func rgbaContext(_ w: Int, _ h: Int) -> CGContext {
  CGContext(
    data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
    space: CGColorSpace(name: CGColorSpace.sRGB)!,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}

/// Removes the flat magenta background, keeping soft anti-aliased edges, and
/// crops to the symbol's bounding box.
func keyOutMagenta(_ source: CGImage) -> CGImage {
  let w = source.width, h = source.height
  let ctx = rgbaContext(w, h)
  ctx.draw(source, in: CGRect(x: 0, y: 0, width: w, height: h))
  let p = ctx.data!.bindMemory(to: UInt8.self, capacity: w * h * 4)
  var minX = w, minY = h, maxX = 0, maxY = 0
  for y in 0..<h {
    for x in 0..<w {
      let i = (y * w + x) * 4
      let r = Double(p[i]), g = Double(p[i + 1]), b = Double(p[i + 2])
      // How much of the pixel is magenta: high red and blue, no green.
      let magenta = max(0, min(r, b) - g) / 255
      let alpha = max(0, min(1, 1 - (magenta - 0.15) / 0.7))
      if alpha <= 0.01 {
        p[i] = 0; p[i + 1] = 0; p[i + 2] = 0; p[i + 3] = 0
        continue
      }
      // Un-mix the magenta from edge pixels, then store premultiplied.
      let fg = { (c: Double, bg: Double) -> Double in
        min(255, max(0, (c - (1 - alpha) * bg) / alpha))
      }
      p[i] = UInt8(fg(r, 255) * alpha)
      p[i + 1] = UInt8(fg(g, 0) * alpha)
      p[i + 2] = UInt8(fg(b, 255) * alpha)
      p[i + 3] = UInt8(alpha * 255)
      if alpha > 0.5 {
        minX = min(minX, x); maxX = max(maxX, x)
        minY = min(minY, y); maxY = max(maxY, y)
      }
    }
  }
  let full = ctx.makeImage()!
  return full.cropping(
    to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))!
}

/// Centres [symbol] on a transparent square canvas so that its bounding box
/// diagonal fits within [diameter] (a fraction of the canvas side).
func place(_ symbol: CGImage, canvas: Int, diameter: Double) -> CGImage {
  let ctx = rgbaContext(canvas, canvas)
  ctx.interpolationQuality = .high
  let sw = Double(symbol.width), sh = Double(symbol.height)
  let scale = diameter * Double(canvas) / (sw * sw + sh * sh).squareRoot()
  let dw = sw * scale, dh = sh * scale
  ctx.draw(
    symbol,
    in: CGRect(
      x: (Double(canvas) - dw) / 2, y: (Double(canvas) - dh) / 2, width: dw,
      height: dh))
  return ctx.makeImage()!
}

/// Draws [source] onto an opaque graphite square (iOS icons must not have
/// alpha).
func onGraphite(_ source: CGImage, size: Int) -> CGImage {
  let ctx = rgbaContext(size, size)
  ctx.setFillColor(red: 14 / 255, green: 15 / 255, blue: 17 / 255, alpha: 1)
  ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
  ctx.interpolationQuality = .high
  ctx.draw(source, in: CGRect(x: 0, y: 0, width: size, height: size))
  return ctx.makeImage()!
}

try! FileManager.default.createDirectory(
  atPath: outDir, withIntermediateDirectories: true)

let mark = keyOutMagenta(load("\(srcDir)/mark_magenta.jpg"))
// Full icon: symbol large on graphite; iOS rounds the corners itself.
save(
  onGraphite(place(mark, canvas: 1024, diameter: 0.86), size: 1024),
  "\(outDir)/icon.png")
// Adaptive icon: 108dp canvas, launchers may mask everything outside a
// 66dp circle, so the symbol's diagonal stays within ~60% of the side.
save(place(mark, canvas: 1024, diameter: 0.60), "\(outDir)/icon_foreground.png")
// Launch screen logo: shown at its natural size, centred.
save(place(mark, canvas: 1024, diameter: 0.80), "\(outDir)/splash_logo.png")
// Android 12+: 1152px canvas, only the central circle (2/3) is visible.
save(
  place(mark, canvas: 1152, diameter: 0.62), "\(outDir)/splash_logo_android12.png")
