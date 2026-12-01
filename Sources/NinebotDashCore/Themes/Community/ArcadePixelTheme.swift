import Foundation

// @ninebot-theme
// id: arcadepixel
// swiftCase: arcadePixel
// kotlinCase: ARCADE_PIXEL
// tier: community
// order: 1010
// name: 像素街机
// shortTag: 落日赛道
// subtitle: 落日赛道 · 机械里程窗 · 双向负荷
// description: 落日下的像素赛车与大字车速共用一块风挡。驾驶舱中的灯带显示驱动与回收，机械里程窗和电池显示行程与车辆余电，导航时地图与车速并排。
// author: NineUp
// appearance: dark
// brands: all
// screens: all
// entry: drawArcadePixelTheme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: false

private let arcadeViolet = rgba(95.0, 49.0, 244.0)
private let arcadeScreen = rgba(29.0, 29.0, 29.0)
private let arcadeOrange = rgba(230.0, 90.0, 55.0)
private let arcadeGold = rgba(255.0, 219.0, 51.0)
private let arcadeGreen = rgba(46.0, 191.0, 81.0)
private let arcadeBlue = rgba(70.0, 119.0, 255.0)
private let arcadeInk = rgba(20.0, 14.0, 31.0)
private let arcadeWhite = rgba(255.0, 255.0, 255.0)
private let arcadeCream = rgba(247.0, 235.0, 211.0)
private let arcadePrint = rgba(80.0, 55.0, 86.0)
private let arcadeBatteryInk = rgba(40.0, 86.0, 55.0)
private let arcadeLowBatteryInk = rgba(135.0, 59.0, 35.0)

private func arcadePalette() -> DashThemePalette {
    return DashThemePalette(
        isDark: true, bgPrimary: rgba(0.0, 0.0, 0.0), surfaceFill: arcadeScreen,
        surfaceStroke: rgba(121.0, 104.0, 169.0), trackFill: rgba(69.0, 58.0, 94.0),
        textPrimary: arcadeWhite, textSecondary: rgba(237.0, 230.0, 255.0),
        textMuted: rgba(205.0, 195.0, 231.0), accentPrimary: arcadeGold,
        accentSecondary: arcadeBlue, accentWarn: rgba(255.0, 179.0, 65.0),
        accentDanger: rgba(255.0, 103.0, 97.0), accentRegen: arcadeGreen
    )
}

// One five-bit row per scanline, seven rows per numeral. Draw contiguous runs at integral
// pixel coordinates so the digits stay crisp on both small panels and three-digit speeds.
private let arcadeDigitRows = [
    14, 27, 27, 27, 27, 27, 14,
    4, 12, 28, 12, 12, 12, 31,
    14, 27, 3, 6, 12, 24, 31,
    30, 3, 3, 14, 3, 3, 30,
    6, 14, 30, 22, 31, 6, 6,
    31, 24, 24, 30, 3, 3, 30,
    14, 24, 24, 30, 27, 27, 14,
    31, 3, 6, 6, 12, 12, 12,
    14, 27, 27, 14, 27, 27, 14,
    14, 27, 27, 15, 3, 3, 14
]
private let arcadeBitWeights = [16, 8, 4, 2, 1]

private func arcadeRect(_ canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}

private func arcadeDigit(_ canvas: DashCanvas, _ digit: Int, _ x: Double, _ y: Double, _ pixel: Double) {
    for row in 0..<7 {
        let mask = arcadeDigitRows[digit * 7 + row]
        var col = 0
        while col < 5 {
            let start = col
            while col < 5 && (mask / arcadeBitWeights[col]) % 2 == 1 {
                col += 1
            }
            if col > start {
                arcadeRect(canvas, x + toDouble(start) * pixel, y + toDouble(row) * pixel,
                           toDouble(col - start) * pixel, pixel, arcadeWhite)
            } else {
                col += 1
            }
        }
    }
}

// Five scanlines per glyph. Telemetry digits share a three-column cell so a
// changing value doesn't shift its units. Punctuation and wider letters use their own widths.
private struct ArcadeGlyph {
    let symbols: String
    let width: Int
    let rows: [Int]
}

private let arcadeGlyphs = [
    ArcadeGlyph(symbols: "0", width: 3, rows: [7, 5, 5, 5, 7]),
    ArcadeGlyph(symbols: "1", width: 3, rows: [2, 6, 2, 2, 7]),
    ArcadeGlyph(symbols: "2", width: 3, rows: [7, 1, 7, 4, 7]),
    ArcadeGlyph(symbols: "3", width: 3, rows: [7, 1, 7, 1, 7]),
    ArcadeGlyph(symbols: "4", width: 3, rows: [5, 5, 7, 1, 1]),
    ArcadeGlyph(symbols: "5", width: 3, rows: [7, 4, 7, 1, 7]),
    ArcadeGlyph(symbols: "6", width: 3, rows: [7, 4, 7, 5, 7]),
    ArcadeGlyph(symbols: "7", width: 3, rows: [7, 1, 2, 2, 2]),
    ArcadeGlyph(symbols: "8", width: 3, rows: [7, 5, 7, 5, 7]),
    ArcadeGlyph(symbols: "9", width: 3, rows: [7, 5, 7, 1, 7]),
    ArcadeGlyph(symbols: ".", width: 1, rows: [0, 0, 0, 0, 1]),
    ArcadeGlyph(symbols: "-", width: 3, rows: [0, 0, 7, 0, 0]),
    ArcadeGlyph(symbols: "+", width: 3, rows: [0, 2, 7, 2, 0]),
    ArcadeGlyph(symbols: "/", width: 3, rows: [1, 1, 2, 4, 4]),
    ArcadeGlyph(symbols: "%", width: 5, rows: [25, 26, 4, 11, 19]),
    ArcadeGlyph(symbols: "~", width: 4, rows: [0, 0, 5, 10, 0]),
    ArcadeGlyph(symbols: "°", width: 3, rows: [2, 5, 2, 0, 0]),
    ArcadeGlyph(symbols: " ", width: 2, rows: [0, 0, 0, 0, 0]),
    ArcadeGlyph(symbols: "Aa", width: 3, rows: [2, 5, 7, 5, 5]),
    ArcadeGlyph(symbols: "Bb", width: 3, rows: [6, 5, 6, 5, 6]),
    ArcadeGlyph(symbols: "Cc", width: 3, rows: [7, 4, 4, 4, 7]),
    ArcadeGlyph(symbols: "Gg", width: 4, rows: [7, 8, 11, 9, 7]),
    ArcadeGlyph(symbols: "Hh", width: 3, rows: [5, 5, 7, 5, 5]),
    ArcadeGlyph(symbols: "Kk", width: 3, rows: [5, 5, 6, 5, 5]),
    ArcadeGlyph(symbols: "Mm", width: 5, rows: [17, 27, 21, 17, 17]),
    ArcadeGlyph(symbols: "Rr", width: 4, rows: [14, 9, 14, 10, 9]),
    ArcadeGlyph(symbols: "Vv", width: 3, rows: [5, 5, 5, 5, 2]),
    ArcadeGlyph(symbols: "Ww", width: 5, rows: [17, 17, 21, 21, 10])
]
private let arcadeUnknownGlyph = ArcadeGlyph(symbols: "?", width: 3, rows: [7, 1, 2, 0, 2])

private func arcadeGlyph(_ symbol: String) -> ArcadeGlyph {
    for glyph in arcadeGlyphs {
        if glyph.symbols.contains(symbol) {
            return glyph
        }
    }
    return arcadeUnknownGlyph
}

private func arcadeTextWidth(_ text: String, _ pixel: Double) -> Double {
    var columns = 0
    for symbol in text {
        columns += arcadeGlyph("\(symbol)").width + 1
    }
    return toDouble(iMax(0, columns - 1)) * pixel
}

// Supply an integer pixel size. Group adjacent lit cells into one horizontal run.
private func arcadeText(_ canvas: DashCanvas, _ text: String, _ x: Double, _ y: Double, _ pixel: Double, _ color: DashColor) {
    var left = toDouble(roundInt(x))
    let top = toDouble(roundInt(y))
    for symbol in text {
        let glyph = arcadeGlyph("\(symbol)")
        for row in 0..<5 {
            let mask = glyph.rows[row]
            var col = 0
            while col < glyph.width {
                let start = col
                while col < glyph.width && (mask / arcadeBitWeights[5 - glyph.width + col]) % 2 == 1 {
                    col += 1
                }
                if col > start {
                    arcadeRect(canvas, left + toDouble(start) * pixel, top + toDouble(row) * pixel,
                               toDouble(col - start) * pixel, pixel, color)
                } else {
                    col += 1
                }
            }
        }
        left += toDouble(glyph.width + 1) * pixel
    }
}

private func arcadeSpeed(_ canvas: DashCanvas, _ speed: Int, _ face: DashRect, _ hasReading: Bool) {
    if !hasReading {
        let p = dMax(1.0, toDouble(floorInt(dMin(face.height / 7.0, face.width / 11.0))))
        arcadeRect(canvas, face.midX - 5.5 * p, face.midY - 0.5 * p, 5.0 * p, p, arcadeWhite)
        arcadeRect(canvas, face.midX + 0.5 * p, face.midY - 0.5 * p, 5.0 * p, p, arcadeWhite)
        return
    }
    let count = strLen("\(speed)")
    let columns = count * 6 - 1
    let pixel = dMax(1.0, toDouble(floorInt(dMin(face.height / 7.0, face.width / toDouble(columns)))))
    let x = toDouble(roundInt(face.midX - toDouble(columns) * pixel * 0.5))
    let y = toDouble(roundInt(face.midY - 3.5 * pixel))
    var number = speed
    for i in 0..<count {
        let dx = toDouble(count - 1 - i) * 6.0 * pixel
        arcadeDigit(canvas, number % 10, x + dx, y, pixel)
        number = number / 10
    }
}

private let arcadeFarPeaks = [6, 8, 5, 7, 3, 5, 4, 7, 10, 8, 12, 7, 9, 5, 6, 3, 6, 9, 6, 12, 10]
private let arcadeNearPeaks = [9, 7, 8, 5, 6, 2, 4, 2, 3, 1, 3, 6, 4, 2, 1, 2, 5, 3, 6, 3, 5]

// Trace the mountain tops in steps, batching each entire ridge into one fill.
private func arcadeRidge(_ canvas: DashCanvas, _ r: DashRect, _ peaks: [Int], _ base: Double, _ scale: Double, _ cell: Double, _ color: DashColor) {
    let path = DashPath()
    path.moveTo(r.minX, r.maxY)
    let steps = ceilInt(r.width / cell)
    for i in 0..<steps {
        let x = toDouble(i) * cell
        let pos = x / r.width * toDouble(peaks.count - 1)
        let index = iMin(floorInt(pos), peaks.count - 2)
        let between = pos - toDouble(index)
        let height = toDouble(peaks[index]) + toDouble(peaks[index + 1] - peaks[index]) * between
        let y = cell * toDouble(roundInt((base - scale * height) / cell))
        path.lineTo(r.minX + x, y)
        path.lineTo(dMin(r.maxX, r.minX + x + cell), y)
    }
    path.lineTo(r.maxX, r.maxY)
    path.close()
    canvas.fillPath(path: path, color: color)
}

private let arcadeSunWidths = [4, 7, 9, 10, 11, 12, 12, 13, 13, 13, 13, 12, 12, 11, 10, 9, 7, 4]

private func arcadeSun(_ canvas: DashCanvas, _ x: Double, _ y: Double, _ px: Double) {
    let yellow = rgba(255.0, 218.0, 118.0)
    let peach = rgba(255.0, 154.0, 85.0)
    let coral = rgba(249.0, 101.0, 91.0)
    for i in 0..<arcadeSunWidths.count {
        // The cuts widen near the horizon, exposing the dusk behind the sun.
        if i != 8 && i != 11 && i != 13 && i != 15 && i != 16 {
            let half = toDouble(arcadeSunWidths[i]) * px
            let tint = i < 6 ? yellow : (i < 11 ? peach : coral)
            arcadeRect(canvas, x - half, y + toDouble(i) * px * 1.5, 2.0 * half, px * 1.5, tint)
        }
    }
}

private func arcadeRaceway(_ canvas: DashCanvas, _ r: DashRect, _ horizon: Double, _ pixel: Double) {
    let rows = 28
    let asphalt = rgba(43.0, 39.0, 66.0)
    let darkAsphalt = rgba(38.0, 34.0, 62.0)
    let pink = rgba(233.0, 110.0, 119.0)
    let pearl = rgba(242.0, 195.0, 181.0)
    let paint = rgba(195.0, 177.0, 195.0)
    let gravel = rgba(65.0, 43.0, 103.0)
    let scrub = rgba(78.0, 47.0, 112.0)
    for i in 0..<rows {
        let t = toDouble(i) / toDouble(rows)
        let y = toDouble(roundInt(horizon + (r.maxY - horizon) * t))
        let nextY = toDouble(roundInt(horizon + (r.maxY - horizon) * toDouble(i + 1) / toDouble(rows)))
        let h = nextY - y
        let bend = (1.0 - t) * (0.12 - 0.50 * t)
        let centre = r.minX + r.width * 0.76 + r.height * bend
        let half = 2.0 * pixel + r.height * 1.14 * t
        let shoulder = dMax(pixel, toDouble(roundInt(half * 0.064)))
        let stripe = i < 3 || (i >= 5 && i < 8) || (i >= 12 && i < 18)
        arcadeRect(canvas, r.minX, y, r.width, h, stripe ? gravel : scrub)
        arcadeRect(canvas, centre - half - shoulder, y, 2.0 * (half + shoulder), h, stripe ? pink : pearl)
        arcadeRect(canvas, centre - half, y, 2.0 * half, h, stripe ? asphalt : darkAsphalt)
        if stripe || i >= 23 {
            let mark = dMax(pixel, half * 0.024)
            arcadeRect(canvas, centre - half * 0.55, y, mark, h, paint)
            arcadeRect(canvas, centre + half * 0.55, y, mark, h, paint)
        }
    }
}

// A leaning palm on the verge sets off the road without moving behind the readout.
private func arcadePalm(_ canvas: DashCanvas, _ x: Double, _ ground: Double, _ p: Double) {
    let shadow = rgba(48.0, 35.0, 77.0)
    let light = rgba(91.0, 56.0, 103.0)
    canvas.save()
    canvas.translate(dx: toDouble(roundInt(x)), dy: toDouble(roundInt(ground)))
    canvas.scale(sx: p, sy: p)
    arcadeRect(canvas, -1.0, -6.0, 3.0, 6.0, shadow)
    arcadeRect(canvas, 0.0, -10.0, 2.0, 4.0, shadow)
    arcadeRect(canvas, -1.0, -13.0, 2.0, 4.0, shadow)
    arcadeRect(canvas, -2.0, -15.0, 2.0, 3.0, shadow)
    arcadeRect(canvas, -5.0, -16.0, 9.0, 2.0, shadow)
    arcadeRect(canvas, -8.0, -15.0, 4.0, 1.0, shadow)
    arcadeRect(canvas, -10.0, -14.0, 3.0, 1.0, shadow)
    arcadeRect(canvas, -6.0, -18.0, 3.0, 2.0, shadow)
    arcadeRect(canvas, -8.0, -19.0, 3.0, 1.0, light)
    arcadeRect(canvas, 1.0, -17.0, 3.0, 2.0, shadow)
    arcadeRect(canvas, 3.0, -18.0, 5.0, 1.0, light)
    arcadeRect(canvas, 4.0, -15.0, 4.0, 1.0, shadow)
    arcadeRect(canvas, 7.0, -14.0, 2.0, 2.0, shadow)
    arcadeRect(canvas, -6.0, -14.0, 4.0, 1.0, shadow)
    arcadeRect(canvas, -7.0, -13.0, 2.0, 3.0, shadow)
    arcadeRect(canvas, 0.0, -15.0, 3.0, 2.0, shadow)
    arcadeRect(canvas, 2.0, -13.0, 2.0, 3.0, shadow)
    canvas.restore()
}

// This original sprite uses a forty-pixel-wide grid. Its rear wing, cabin glass,
// paired tail lamps and exposed tires stay distinct down to a two-pixel scale.
private func arcadeRacer(_ canvas: DashCanvas, _ centre: Double, _ bottom: Double, _ p: Double) {
    let ink = rgba(22.0, 18.0, 38.0)
    let tire = rgba(34.0, 28.0, 51.0)
    let red = rgba(203.0, 56.0, 74.0)
    let orange = rgba(246.0, 105.0, 67.0)
    let gold = rgba(255.0, 169.0, 98.0)
    let steel = rgba(112.0, 101.0, 145.0)
    let glass = rgba(62.0, 154.0, 192.0)
    let glint = rgba(157.0, 236.0, 226.0)
    canvas.save()
    canvas.translate(dx: toDouble(roundInt(centre - 20.0 * p)), dy: toDouble(roundInt(bottom - 18.0 * p)))
    canvas.scale(sx: p, sy: p)
    arcadeRect(canvas, 3.0, 16.0, 34.0, 2.0, rgba(29.0, 23.0, 48.0))
    arcadeRect(canvas, 10.0, 2.0, 20.0, 6.0, ink)
    arcadeRect(canvas, 13.0, 0.0, 14.0, 1.0, gold)
    arcadeRect(canvas, 11.0, 1.0, 18.0, 1.0, orange)
    arcadeRect(canvas, 12.0, 2.0, 16.0, 1.0, glint)
    arcadeRect(canvas, 11.0, 3.0, 18.0, 1.0, glass)
    arcadeRect(canvas, 10.0, 4.0, 20.0, 2.0, glass)
    arcadeRect(canvas, 12.0, 3.0, 3.0, 1.0, glint)
    arcadeRect(canvas, 11.0, 4.0, 2.0, 1.0, glint)
    arcadeRect(canvas, 20.0, 3.0, 2.0, 3.0, rgba(45.0, 112.0, 157.0))
    arcadeRect(canvas, 7.0, 6.0, 26.0, 4.0, orange)
    arcadeRect(canvas, 11.0, 6.0, 18.0, 1.0, red)
    arcadeRect(canvas, 15.0, 7.0, 10.0, 2.0, ink)
    arcadeRect(canvas, 16.0, 7.0, 8.0, 1.0, steel)
    for side in 0..<2 {
        let x = toDouble(side) * 30.0
        arcadeRect(canvas, 2.0 + x, 10.0, 6.0, 7.0, ink)
        arcadeRect(canvas, 3.0 + x, 14.0, 4.0, 3.0, tire)
        arcadeRect(canvas, 4.0 + x, 7.0, 4.0, 4.0, red)
        arcadeRect(canvas, 5.0 + x, 7.0, 3.0, 1.0, gold)
    }
    arcadeRect(canvas, 3.0, 9.0, 34.0, 5.0, orange)
    arcadeRect(canvas, 7.0, 14.0, 26.0, 2.0, red)
    arcadeRect(canvas, 7.0, 16.0, 26.0, 1.0, ink)
    arcadeRect(canvas, 3.0, 10.0, 34.0, 3.0, ink)
    arcadeRect(canvas, 7.0, 13.0, 26.0, 1.0, gold)
    arcadeRect(canvas, 11.0, 14.0, 18.0, 1.0, tire)
    arcadeRect(canvas, 17.0, 11.0, 6.0, 1.0, steel)
    for side in 0..<2 {
        let lamp = 5.0 + toDouble(side) * 23.0
        arcadeRect(canvas, lamp, 10.0, 7.0, 2.0, rgba(247.0, 61.0, 85.0))
        arcadeRect(canvas, lamp + 1.0, 10.0, 5.0, 1.0, rgba(255.0, 208.0, 145.0))
        arcadeRect(canvas, lamp + 3.0, 10.0, 1.0, 2.0, red)
        let mount = 7.0 + toDouble(side) * 23.0
        arcadeRect(canvas, mount, 7.0, 3.0, 2.0, ink)
        arcadeRect(canvas, mount + 1.0, 7.0, 1.0, 1.0, steel)
        arcadeRect(canvas, 10.0 + toDouble(side) * 16.0, 15.0, 4.0, 1.0, steel)
    }
    arcadeRect(canvas, 2.0, 6.0, 36.0, 1.0, red)
    arcadeRect(canvas, 2.0, 5.0, 36.0, 1.0, gold)
    arcadeRect(canvas, 1.0, 5.0, 2.0, 3.0, red)
    arcadeRect(canvas, 37.0, 5.0, 2.0, 3.0, red)
    canvas.restore()
}

private func drawArcadeRacingScreen(_ canvas: DashCanvas, _ r: DashRect, _ ctx: DashThemeContext) {
    let p = dMax(1.0, toDouble(roundInt(mPx(ctx.metrics, 2.0))))
    canvas.save()
    canvas.clipRect(rect: r)
    let night = rgba(31.0, 23.0, 64.0)
    let dusk = rgba(106.0, 64.0, 127.0)
    let horizonGlow = rgba(216.0, 116.0, 133.0)
    let horizon = toDouble(roundInt(r.minY + r.height * 0.60))
    let sky = DashRect(x: r.minX, y: r.minY, width: r.width, height: horizon - r.minY)
    canvas.fillLinearGradient(rect: sky, x1: r.minX, y1: r.minY, x2: r.minX, y2: horizon,
                              colors: [night, dusk, horizonGlow], locations: [0.0, 0.56, 1.0])
    let sunP = dMax(1.0, toDouble(roundInt(dMin(r.height * 0.023, r.width * 0.009))))
    let sunX = toDouble(roundInt(r.minX + r.width * 0.64))
    let star = rgba(181.0, 148.0, 184.0)
    arcadeRect(canvas, r.minX + r.width * 0.49, r.minY + r.height * 0.14, p, p, star)
    arcadeRect(canvas, r.minX + r.width * 0.61, r.minY + r.height * 0.27, p, p, star)
    arcadeRect(canvas, r.minX + r.width * 0.85, r.minY + r.height * 0.20, p, p, star)
    arcadeSun(canvas, sunX, dMax(r.minY + p, horizon - 23.0 * sunP), sunP)
    let cell = dMax(2.0, toDouble(roundInt(r.height / 66.0)))
    arcadeRidge(canvas, sky, arcadeFarPeaks, horizon + 2.0 * cell, r.height * 0.018, cell, rgba(108.0, 71.0, 147.0))
    arcadeRidge(canvas, sky, arcadeNearPeaks, horizon + cell, r.height * 0.022, cell, rgba(60.0, 43.0, 100.0))
    arcadeRaceway(canvas, r, horizon, p)
    let palmP = dMax(1.0, toDouble(floorInt(r.height * 0.020)))
    arcadePalm(canvas, r.minX + r.width * 0.94, horizon + r.height * 0.068, palmP)
    arcadePalm(canvas, r.minX + r.width * 0.61, horizon + r.height * 0.015, dMax(1.0, palmP - 1.0))

    // Darken the landscape under the real readings while leaving the track and the car clear.
    let veil = rgba(23.0, 18.0, 47.0)
    canvas.fillLinearGradient(rect: r, x1: r.minX, y1: r.midY, x2: r.maxX, y2: r.midY,
                              colors: [veil, withAlpha(veil, 0.84), withAlpha(veil, 0.0)], locations: [0.0, 0.29, 0.62])
    let carP = dMax(1.0, toDouble(roundInt(dMin(r.height * 0.025, r.width * 0.012))))
    arcadeRacer(canvas, r.minX + r.width * 0.76, r.maxY - 2.0 * p, carP)

    let waitingForGPS = ctx.s.telemetrySource == TelemetrySource.gpsIMU && !ctx.s.hasGPSFix && !ctx.s.isSimulated
    let readout = DashRect(x: r.minX + r.width * 0.025, y: r.minY + r.height * 0.055,
                           width: r.width * 0.44, height: r.height * 0.69)
    arcadeSpeed(canvas, iMax(0, roundInt(ctx.s.speedKmh)), readout, !waitingForGPS)
    let unitPixel = dMax(2.0, toDouble(roundInt(r.height * 0.020)))
    arcadeText(canvas, "KM/H", readout.midX - arcadeTextWidth("KM/H", unitPixel) * 0.5,
               r.minY + r.height * 0.80, unitPixel, arcadeGold)
    canvas.restore()
}

private func arcadeDisc(_ canvas: DashCanvas, _ x: Double, _ y: Double, _ p: Double, _ color: DashColor) {
    arcadeRect(canvas, x + p, y, 4.0 * p, 6.0 * p, arcadeInk)
    arcadeRect(canvas, x, y + p, 6.0 * p, 4.0 * p, arcadeInk)
    arcadeRect(canvas, x + p, y + p, 4.0 * p, 4.0 * p, color)
    arcadeRect(canvas, x + 2.0 * p, y + p, 2.0 * p, p, mixColor(color, arcadeWhite, 0.65))
}

private func arcadeChecker(_ canvas: DashCanvas, _ x: Double, _ y: Double, _ p: Double, _ sourceColor: DashColor) {
    for row in 0..<2 {
        for col in 0..<6 {
            if (row + col) % 2 == 0 {
                let ink = col == 5 ? sourceColor : arcadeInk
                arcadeRect(canvas, x + toDouble(col) * p, y + toDouble(row) * p, p, p, ink)
            }
        }
    }
}

private func drawArcadeSpeedometer(_ canvas: DashCanvas, _ r: DashRect, _ ctx: DashThemeContext) {
    let m = ctx.metrics
    let p = dMax(1.0, toDouble(roundInt(mPx(m, 3.0))))
    let x = r.minX + 2.0 * p
    let y = r.minY + 2.0 * p
    let w = r.width - 4.0 * p
    let h = r.height - 4.0 * p
    let header = mHy(m, 29.0)

    // Stepped cabinet corners, top lightbox, and recessed CRT face.
    arcadeRect(canvas, x + 2.0 * p, y, w - 4.0 * p, h, arcadeInk)
    arcadeRect(canvas, x, y + 2.0 * p, w, h - 4.0 * p, arcadeInk)
    arcadeRect(canvas, x + p, y + 2.0 * p, w - 2.0 * p, h - 5.0 * p, arcadeOrange)
    arcadeRect(canvas, x + 2.0 * p, y + p, w - 4.0 * p, header, arcadeWhite)
    let headerY = y + p + header * 0.5
    let src = sourceIndicator(s: ctx.s, darkStyle: false)
    arcadeChecker(canvas, x + 4.0 * p, headerY - p, p, src.color)
    canvas.drawText(text: src.label, x: x + 12.0 * p, y: headerY, size: mSp(m, 16.0), weight: DashFontWeight.heavy,
                    color: arcadeInk, align: DashTextAlign.left)
    canvas.drawText(text: snapshotClockText(ctx.s), x: x + w - 5.0 * p, y: headerY, size: mSp(m, 20.0),
                    weight: DashFontWeight.heavy, color: arcadeInk, align: DashTextAlign.right, monoDigits: true)
    if w > 21.0 * mSp(m, 16.0) {
        // Racing stripes screened onto the white marquee between the live source and clock.
        for i in 0..<3 {
            let stripeX = r.midX + toDouble(i - 1) * 4.0 * p
            let stripe = i == 0 ? arcadeOrange : (i == 1 ? arcadeGold : arcadeBlue)
            arcadeRect(canvas, stripeX + p, headerY - 2.0 * p, 2.0 * p, 2.0 * p, stripe)
            arcadeRect(canvas, stripeX, headerY, 2.0 * p, 2.0 * p, stripe)
        }
    }
    let screenTop = y + header + 4.0 * p
    arcadeRect(canvas, x + 3.0 * p, y + header + 2.0 * p, w - 6.0 * p, p, mixColor(arcadeOrange, arcadeGold, 0.45))
    let screenH = h - header - 17.0 * p
    // Narrow the rails as navigation docks alongside the machine.
    let rail = toDouble(roundInt(dMin(8.0 * p, w * 0.045)))
    let face = DashRect(x: x + rail, y: screenTop, width: w - 2.0 * rail, height: screenH)
    canvas.fillRect(rect: face.insetBy(dx: -p, dy: -p), color: arcadeInk)
    drawArcadeRacingScreen(canvas, face, ctx)

    // Molded side rails and a stepped front lip make the entire shell a single machine.
    let rim = mixColor(arcadeOrange, arcadeGold, 0.50)
    let deepRed = rgba(159.0, 48.0, 35.0)
    arcadeRect(canvas, x + 2.0 * p, face.y, 2.0 * p, face.height, rim)
    arcadeRect(canvas, x + w - 4.0 * p, face.y, 2.0 * p, face.height, deepRed)
    let deckY = face.maxY + 2.0 * p
    arcadeRect(canvas, x + 2.0 * p, deckY, w - 4.0 * p, p, rim)
    arcadeRect(canvas, x + 2.0 * p, y + h - 4.0 * p, w - 4.0 * p, 2.0 * p, deepRed)
    // Anchor the controls to the shelf. The joystick can overlap only the glass's left corner.
    let knobP = dMax(1.0, toDouble(roundInt(dMin(1.7 * p, face.width * 0.012))))
    let keyP = dMax(1.0, toDouble(roundInt(dMin(1.45 * p, face.width * 0.010))))
    let stemX = face.minX + 5.0 * knobP
    arcadeRect(canvas, stemX - 4.0 * knobP, deckY + 5.0 * p, 8.0 * knobP, 2.0 * p, arcadeInk)
    arcadeRect(canvas, stemX - knobP, deckY - 2.0 * p, 2.0 * knobP, 7.0 * p, arcadeInk)
    arcadeRect(canvas, stemX, deckY, p, 4.0 * p, arcadeWhite)
    arcadeDisc(canvas, stemX - 3.0 * knobP, deckY - 6.0 * knobP, knobP, rgba(249.0, 49.0, 64.0))
    arcadeDisc(canvas, face.maxX - 15.0 * keyP, deckY - p, keyP, arcadeBlue)
    arcadeDisc(canvas, face.maxX - 7.0 * keyP, deckY - 2.0 * p, keyP, arcadeGold)
}

private func arcadeFittedPixel(_ text: String, _ width: Double, _ height: Double) -> Double {
    return dMax(1.0, toDouble(floorInt(dMin(height / 5.0, width / dMax(1.0, arcadeTextWidth(text, 1.0))))))
}

private func arcadeNotchedPlate(_ canvas: DashCanvas, _ r: DashRect, _ step: Double, _ color: DashColor) {
    arcadeRect(canvas, r.minX + 2.0 * step, r.minY, r.width - 4.0 * step, r.height, color)
    arcadeRect(canvas, r.minX + step, r.minY + step, r.width - 2.0 * step, r.height - 2.0 * step, color)
    arcadeRect(canvas, r.minX, r.minY + 2.0 * step, r.width, r.height - 4.0 * step, color)
}

private func arcadeLabel(_ canvas: DashCanvas, _ text: String, _ x: Double, _ y: Double, _ size: Double, _ color: DashColor) {
    canvas.drawText(text: text, x: x, y: y, size: size, weight: DashFontWeight.bold, color: color, align: DashTextAlign.left)
}

private func drawArcadeCockpitShell(_ canvas: DashCanvas, _ r: DashRect, _ split: Double, _ p: Double) {
    // The two instruments sit on one stepped metal fascia below the windshield.
    arcadeNotchedPlate(canvas, r, 3.0 * p, arcadeInk)
    let face = r.insetBy(dx: 2.0 * p, dy: 2.0 * p)
    arcadeNotchedPlate(canvas, face, 2.0 * p, rgba(35.0, 24.0, 58.0))
    let breakX = toDouble(roundInt(split))
    canvas.save()
    canvas.clipRect(rect: DashRect(x: breakX, y: face.minY, width: face.maxX - breakX, height: face.height))
    arcadeNotchedPlate(canvas, face, 2.0 * p, arcadeCream)
    canvas.restore()
    let lip = arcadeOrange
    arcadeRect(canvas, face.minX + 4.0 * p, face.minY, breakX - face.minX - 4.0 * p, 2.0 * p, lip)
    for i in 0..<4 {
        arcadeRect(canvas, breakX + toDouble(i) * 2.0 * p, face.minY + toDouble(i) * p, 2.0 * p, 2.0 * p, lip)
    }
    arcadeRect(canvas, breakX + 8.0 * p, face.minY + 4.0 * p, face.maxX - breakX - 12.0 * p, p, lip)
    arcadeRect(canvas, face.minX + 4.0 * p, face.maxY - p, face.width - 8.0 * p, p, rgba(100.0, 62.0, 119.0))
}

// Five short return lamps to the left of the neutral notch, eleven rising drive lamps to its right.
private func drawArcadeLoadMeter(_ canvas: DashCanvas, _ r: DashRect, _ fraction: Double, _ p: Double) {
    let pitch = r.width / 16.0
    let zeroX = r.minX + 5.0 * pitch
    let count = fraction < 0.0 ? 5 : 11
    let lit = ceilInt(dClamp(dAbs(fraction), 0.0, 1.0) * toDouble(count))
    let base = toDouble(roundInt(r.maxY - 2.0 * p))
    for i in 0..<16 {
        let negative = i < 5
        let away = negative ? 5 - i : i - 4
        let height = toDouble(roundInt(r.height * (0.24 + 0.72 * toDouble(away) / (negative ? 9.0 : 11.0)) / p)) * p
        let active = away <= lit && (negative ? fraction < 0.0 : fraction > 0.0)
        let ramp = negative ? rgba(84.0, 218.0, 166.0) : (away < 7 ? arcadeGold : (away < 10 ? rgba(255.0, 165.0, 74.0) : arcadeOrange))
        let body = active ? ramp : (negative ? rgba(53.0, 74.0, 76.0) : rgba(92.0, 66.0, 80.0))
        let cap = active ? mixColor(body, arcadeWhite, 0.48) : mixColor(body, arcadeWhite, 0.17)
        let x = toDouble(roundInt(r.minX + pitch * toDouble(i)))
        let w = dMax(p, toDouble(floorInt(pitch - 2.0 * p)))
        // One stair in every lens makes the bank read as a rising wedge even while coasting.
        arcadeRect(canvas, x + p, base - height, w - p, p, cap)
        arcadeRect(canvas, x, base - height + p, w, height - p, body)
    }
    arcadeRect(canvas, zeroX - 2.0 * p, base - 4.0 * p, p, 6.0 * p, rgba(243.0, 228.0, 207.0))
}

private func drawArcadeWheelHub(_ canvas: DashCanvas, _ x: Double, _ y: Double, _ p: Double, _ accent: DashColor) {
    let tread = rgba(103.0, 105.0, 139.0)
    let alloy = rgba(182.0, 185.0, 209.0)
    let dark = rgba(17.0, 16.0, 34.0)
    arcadeRect(canvas, x + 4.0 * p, y, 6.0 * p, 14.0 * p, dark)
    arcadeRect(canvas, x + 2.0 * p, y + p, 10.0 * p, 12.0 * p, dark)
    arcadeRect(canvas, x, y + 4.0 * p, 14.0 * p, 6.0 * p, dark)
    arcadeRect(canvas, x + p, y + 2.0 * p, 12.0 * p, 10.0 * p, dark)
    arcadeRect(canvas, x + 4.0 * p, y, 6.0 * p, p, tread)
    arcadeRect(canvas, x + p, y + 4.0 * p, p, 5.0 * p, tread)
    arcadeRect(canvas, x + 5.0 * p, y + 3.0 * p, 4.0 * p, 8.0 * p, alloy)
    arcadeRect(canvas, x + 3.0 * p, y + 5.0 * p, 8.0 * p, 4.0 * p, alloy)
    arcadeRect(canvas, x + 4.0 * p, y + 4.0 * p, 6.0 * p, 6.0 * p, tread)
    arcadeRect(canvas, x + 5.0 * p, y + 5.0 * p, 4.0 * p, 4.0 * p, dark)
    arcadeRect(canvas, x + 6.0 * p, y + 6.0 * p, 2.0 * p, 2.0 * p, accent)
}

private func drawArcadeWheel(_ canvas: DashCanvas, _ r: DashRect, _ wheel: String, _ pressure: Double?, _ temperature: Double?, _ ctx: DashThemeContext, _ pal: DashThemePalette) {
    if pressure == nil && temperature == nil {
        return
    }
    // Match the pressure and temperature thresholds of the shared TPMS widget.
    let bar = pressure ?? 2.4
    let degrees = temperature ?? 25.0
    var alert = ""
    if degrees >= 62.0 {
        alert = "高温"
    } else if bar < 1.85 {
        alert = "低压"
    } else if bar > 3.10 {
        alert = "高压"
    } else if degrees >= 52.0 {
        alert = "高温"
    }
    let critical = bar < 1.55 || bar > 3.35 || degrees >= 62.0
    let ink = critical ? pal.accentDanger : (alert == "" ? pal.textSecondary : pal.accentWarn)
    let p = dMax(1.0, toDouble(floorInt(dMin(r.width * 0.17, r.height * 0.78) / 14.0)))
    drawArcadeWheelHub(canvas, r.minX, r.midY - 7.0 * p, p, ink)
    let x = r.minX + 17.0 * p
    let labelSize = dMax(9.0, mSp(ctx.metrics, 13.0))
    arcadeLabel(canvas, "\(wheel)\(alert)", x, r.minY + r.height * 0.24, labelSize, ink)
    let y = r.minY + r.height * 0.72
    var tempX = x
    if let value = pressure {
        let size = dClamp(mSp(ctx.metrics, 16.0), 11.0, 16.0)
        let valueText = fmt1(value)
        canvas.drawText(text: valueText, x: x, y: y, size: size, weight: DashFontWeight.heavy,
                        color: ink, align: DashTextAlign.left, monoDigits: true)
        let unitX = x + toDouble(strLen(valueText)) * size * 0.65
        canvas.drawText(text: "bar", x: unitX, y: y, size: labelSize, weight: DashFontWeight.medium,
                        color: pal.textMuted, align: DashTextAlign.left)
        tempX = unitX + 2.05 * labelSize
    }
    if let value = temperature {
        canvas.drawText(text: "\(fmt0(value))°C", x: tempX, y: y, size: labelSize, weight: DashFontWeight.semibold,
                        color: ink, align: DashTextAlign.left, monoDigits: true)
    }
}

private func drawArcadeMotor(_ canvas: DashCanvas, _ r: DashRect, _ ctx: DashThemeContext, _ pal: DashThemePalette) {
    let s = ctx.s
    let watts = s.vehiclePowerWatts
    let tires = hasPriorityTirePressure(ctx)
    let p = dMax(1.0, toDouble(roundInt(mPx(ctx.metrics, 2.0))))
    var value = "--"
    var fraction = 0.0
    if let power = watts {
        value = fmt0(power)
        fraction = ctx.power.outputFrac - ctx.power.regenFrac
    } else if s.hasGPSFix || s.isSimulated || dAbs(s.longitudinalG) > 0.0 {
        value = dAbs(s.longitudinalG) < 0.03 ? "0.00" : fmtSigned2(s.longitudinalG)
        if s.longitudinalG > 0.03 {
            fraction = ctx.fx.loadOutFrac
        } else if s.longitudinalG < -0.03 {
            fraction = -ctx.fx.loadRegenFrac
        }
    }
    let unit = watts != nil ? "W" : "G"
    let tint = fraction < 0.0 ? rgba(84.0, 218.0, 166.0) : arcadeGold
    let pad = dMax(4.0 * p, r.width * 0.038)
    let readX = r.minX + pad
    let baseline = r.minY + r.height * (tires ? 0.35 : 0.42)
    let pixel = arcadeFittedPixel(value, r.width * 0.55, r.height * (tires ? 0.20 : 0.24))
    let unitP = dMax(2.0, toDouble(roundInt(pixel * 0.56)))
    arcadeText(canvas, value, readX, baseline - 5.0 * pixel, pixel, arcadeWhite)
    let unitX = readX + arcadeTextWidth(value, pixel) + 2.0 * p
    arcadeText(canvas, unit, unitX, baseline - 5.0 * unitP, unitP, tint)
    let mode = watts != nil ? (fraction < 0.0 ? "回收" : "电机") : (fraction < 0.0 ? "减速" : (fraction > 0.0 ? "加速" : "加速度"))
    let end = r.maxX - pad
    let captionX = unitX + arcadeTextWidth(unit, unitP) + 4.0 * p
    arcadeLabel(canvas, mode, captionX, baseline - 2.5 * unitP, dMax(9.0, mSp(ctx.metrics, 14.0)), pal.textMuted)
    let meter = DashRect(x: readX, y: baseline + 2.0 * p, width: end - readX, height: r.height * (tires ? 0.26 : 0.38))
    drawArcadeLoadMeter(canvas, meter, fraction, p)
    if tires {
        let tp = ctx.effectiveTires
        let rowY = r.minY + r.height * 0.70
        let rowH = r.height * 0.25
        let axleW = (end - readX) * 0.5
        let front = DashRect(x: readX, y: rowY, width: axleW, height: rowH)
        let rear = DashRect(x: readX + axleW, y: rowY, width: axleW, height: rowH)
        drawArcadeWheel(canvas, front, "前轮", tp.frontPressureBar, tp.frontTemperatureC, ctx, pal)
        drawArcadeWheel(canvas, rear, "后轮", tp.rearPressureBar, tp.rearTemperatureC, ctx, pal)
    }
}

// Individual odometer wheels retain their positions as the distance rolls over.
private func drawArcadeOdometer(_ canvas: DashCanvas, _ r: DashRect, _ ctx: DashThemeContext, _ p: Double) {
    let text = fmt1(ctx.s.displayedTripDistanceKm)
    var drumText = text
    while strLen(drumText) < 6 {
        drumText = "0\(drumText)"
    }
    let leading = strLen(drumText) - strLen(text)
    let numberOfWheels = strLen(drumText) - 1
    let label = ctx.s.usesVehicleTripDistance ? "原车里程" : "本次里程"
    arcadeLabel(canvas, label, r.minX, r.minY + r.height * 0.13, mSp(ctx.metrics, 16.0), arcadePrint)
    let rim = DashRect(x: r.minX, y: r.minY + r.height * 0.31, width: r.width * 0.83, height: r.height * 0.65)
    arcadeNotchedPlate(canvas, rim, p, rgba(124.0, 95.0, 103.0))
    let face = rim.insetBy(dx: p, dy: p)
    arcadeNotchedPlate(canvas, face, p, arcadeInk)
    let dotSpace = 4.0 * p
    let pitch = (face.width - 4.0 * p - dotSpace) / toDouble(numberOfWheels)
    let wheelY = face.minY + 2.0 * p
    let wheelH = face.height - 4.0 * p
    let digitP = arcadeFittedPixel("8", pitch - 4.0 * p, wheelH * 0.77)
    var x = face.minX + 2.0 * p
    var index = 0
    var decimal = false
    for character in drumText {
        let glyph = "\(character)"
        if glyph == "." {
            arcadeRect(canvas, x, wheelY + wheelH * 0.79, 2.0 * p, 2.0 * p, arcadeCream)
            x += dotSpace
            decimal = true
        } else {
            let w = pitch - p
            let upper = decimal ? rgba(255.0, 219.0, 151.0) : rgba(67.0, 58.0, 73.0)
            let lower = decimal ? rgba(220.0, 168.0, 107.0) : rgba(46.0, 41.0, 55.0)
            arcadeRect(canvas, x, wheelY, w, wheelH * 0.5, upper)
            arcadeRect(canvas, x, wheelY + wheelH * 0.5, w, wheelH * 0.5, lower)
            arcadeRect(canvas, x, wheelY, w, p, decimal ? arcadeCream : rgba(111.0, 94.0, 116.0))
            let ink = decimal ? arcadeInk : (index < leading ? rgba(158.0, 146.0, 159.0) : arcadeCream)
            arcadeText(canvas, glyph, x + (w - 3.0 * digitP) * 0.5, wheelY + (wheelH - 5.0 * digitP) * 0.5, digitP, ink)
            x += pitch
            index += 1
        }
    }
    let unitX = rim.maxX + 3.0 * p
    let unitP = arcadeFittedPixel("KM", r.maxX - unitX, dMax(10.0, wheelH * 0.37))
    arcadeText(canvas, "KM", unitX, rim.midY + digitP * 2.5 - 5.0 * unitP, unitP, arcadePrint)
}

private func drawArcadePack(_ canvas: DashCanvas, _ r: DashRect, _ percent: Int, _ estimated: Bool, _ source: String, _ p: Double) {
    let low = percent <= 15
    let edge = low ? arcadeLowBatteryInk : arcadeBatteryInk
    let lit = low ? rgba(254.0, 141.0, 98.0) : rgba(117.0, 229.0, 115.0)
    let shade = low ? rgba(185.0, 86.0, 68.0) : rgba(39.0, 146.0, 78.0)
    let pack = DashRect(x: r.minX, y: r.minY, width: r.width * 0.55, height: r.height)
    arcadeRect(canvas, pack.maxX - p, pack.minY + pack.height * 0.28, 4.0 * p, pack.height * 0.44, edge)
    arcadeNotchedPlate(canvas, pack, p, edge)
    let well = pack.insetBy(dx: 2.0 * p, dy: 2.0 * p)
    arcadeNotchedPlate(canvas, well, p, rgba(29.0, 53.0, 50.0))
    let pitch = (well.width - 3.0 * p) / 8.0
    let top = well.minY + 1.5 * p
    let height = well.height - 3.0 * p
    for i in 0..<8 {
        let x = well.minX + 2.0 * p + toDouble(i) * pitch
        let w = pitch - p
        arcadeRect(canvas, x, top, w, height, rgba(58.0, 81.0, 73.0))
        let fraction = dClamp(toDouble(percent) * 0.08 - toDouble(i), 0.0, 1.0)
        if fraction > 0.0 {
            let filled = dMin(w, dMax(1.0, toDouble(roundInt(w * fraction))))
            arcadeRect(canvas, x, top, filled, height, shade)
            arcadeRect(canvas, x, top, filled, height * 0.63, lit)
        }
    }
    let text = estimated ? "~\(percent)%" : "\(percent)%"
    let x = pack.maxX + 7.0 * p
    let pixel = arcadeFittedPixel(text, r.maxX - x, r.height * 0.74)
    let textTop = r.midY - 2.5 * pixel
    arcadeText(canvas, text, x, textTop, pixel, edge)
    if !source.isEmpty {
        let size = dMax(8.5, 6.5 * p)
        arcadeLabel(canvas, source, x, textTop - size * 0.70, size, edge)
    }
}

private func drawArcadeTripDetail(_ canvas: DashCanvas, _ r: DashRect, _ label: String, _ value: String, _ unit: String, _ ctx: DashThemeContext, _ p: Double) {
    let size = mSp(ctx.metrics, 16.0)
    let start = r.minX + size * toDouble(strLen(label)) + 3.0 * p
    let width = r.maxX - start - 2.0 * p
    let pixel = arcadeFittedPixel(value, width - arcadeTextWidth(unit, 1.0), r.height * 0.55)
    let unitTarget = dMax(2.0, toDouble(roundInt(mPx(ctx.metrics, 2.2))))
    let unitP = dMin(unitTarget, arcadeFittedPixel(unit, width - arcadeTextWidth(value, pixel), r.height))
    let bottom = r.midY + 2.5 * pixel
    arcadeLabel(canvas, label, r.minX, r.midY, size, arcadePrint)
    arcadeText(canvas, value, start, bottom - 5.0 * pixel, pixel, arcadeInk)
    arcadeText(canvas, unit, start + arcadeTextWidth(value, pixel) + 2.0 * p, bottom - 5.0 * unitP, unitP, arcadePrint)
}

private func drawArcadeTripInstruments(_ canvas: DashCanvas, _ rect: DashRect, _ ctx: DashThemeContext) {
    let p = dMax(1.0, toDouble(roundInt(mPx(ctx.metrics, 2.0))))
    let r = rect.insetBy(dx: 4.0 * p, dy: 3.0 * p)
    let odometer = DashRect(x: r.minX, y: r.minY, width: r.width, height: r.height * 0.48)
    drawArcadeOdometer(canvas, odometer, ctx, p)
    let battery = ctx.battery
    let range = ctx.s.vehicleRangeKm ?? -1.0
    let hasRange = range >= 0.0 && range < 6553.5
    let source = battery.tag == "BMS" || battery.tag == "小哈" ? battery.tag : ""
    if let percent = battery.percent {
        let hasDetail = hasRange || battery.voltageText != nil
        let y = hasDetail ? 0.57 : 0.64
        let pack = DashRect(x: r.minX, y: r.minY + r.height * y, width: r.width, height: r.height * 0.195)
        drawArcadePack(canvas, pack, percent, battery.isEstimated, source, p)
    }
    if hasRange || battery.voltageText != nil {
        let rowY = battery.percent != nil ? 0.81 : 0.62
        let split = hasRange && battery.voltageText != nil ? r.midX : r.maxX
        let detail = DashRect(x: r.minX, y: r.minY + r.height * rowY, width: split - r.minX, height: r.height * 0.185)
        if hasRange {
            drawArcadeTripDetail(canvas, detail, "续航", fmt1(range), "KM", ctx, p)
        }
        if let voltage = battery.voltageText {
            let x = hasRange ? split + 2.0 * p : r.minX
            let slot = DashRect(x: x, y: detail.y, width: r.maxX - x, height: detail.height)
            let labelSize = mSp(ctx.metrics, 16.0)
            let valueX = slot.minX + 2.0 * labelSize + 3.0 * p
            let fit = (slot.maxX - valueX) / (0.70 * toDouble(strLen(voltage)))
            let valueSize = dMin(fit, dMin(slot.height * 0.86, mSp(ctx.metrics, 22.0)))
            arcadeLabel(canvas, "电压", slot.minX, slot.midY, labelSize, arcadePrint)
            canvas.drawText(text: voltage, x: valueX, y: slot.midY, size: valueSize, weight: DashFontWeight.heavy,
                            color: arcadeInk, align: DashTextAlign.left, monoDigits: true)
            if battery.percent == nil && !source.isEmpty {
                let size = dMax(8.5, 6.5 * p)
                arcadeLabel(canvas, source, slot.minX, slot.minY - size * 0.55, size, arcadeBatteryInk)
            }
        }
    } else if battery.percent == nil && ctx.s.avgSpeedKmh > 0.0 {
        // A small printed dial marks the GPS-only trip statistic.
        let y = r.minY + r.height * 0.72
        let x = r.minX + p
        let g = dMax(1.0, toDouble(roundInt(mPx(ctx.metrics, 3.0))))
        arcadeRect(canvas, x + 3.0 * g, y - 4.0 * g, 7.0 * g, g, arcadePrint)
        arcadeRect(canvas, x + g, y - 3.0 * g, 2.0 * g, g, arcadePrint)
        arcadeRect(canvas, x + 10.0 * g, y - 3.0 * g, 2.0 * g, g, arcadePrint)
        arcadeRect(canvas, x, y - 2.0 * g, g, 5.0 * g, arcadePrint)
        arcadeRect(canvas, x + 12.0 * g, y - 2.0 * g, g, 5.0 * g, arcadePrint)
        for i in 0..<4 {
            arcadeRect(canvas, x + toDouble(6 + i) * g, y + toDouble(2 - i) * g, 2.0 * g, g, arcadeOrange)
        }
        let start = x + 16.0 * g
        let detail = DashRect(x: start, y: y - r.height * 0.16, width: r.maxX - start, height: r.height * 0.32)
        drawArcadeTripDetail(canvas, detail, "均速", fmt1(ctx.s.avgSpeedKmh), "KM/H", ctx, p)
    }
}

public func drawArcadePixelTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey: "arcadepixel", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let pal = arcadePalette()
    let full = DashRect(x: 0.0, y: 0.0, width: ctx.screen.width, height: ctx.screen.height)
    canvas.fillRect(rect: full, color: pal.bgPrimary)
    canvas.save()
    canvas.clipOutKeepouts()
    canvas.fillRect(rect: full, color: arcadeViolet)

    drawNavViewportWidget(canvas: canvas, slot: stage.navSlot, slideOffsetX: stage.navSlideOffsetX, ctx: ctx,
                          pal: pal, frameStyle: NavFrameStyle.seamlessVignette)
    drawArcadeSpeedometer(canvas, stage.upperHeroSlot.rect, ctx)

    let mid = stage.midLoadSlot.rect
    let left = dMax(mid.minX, stage.lowerLeftSlot.rect.minX)
    let right = dMin(mid.maxX, stage.lowerRightSlot.rect.maxX)
    let deck = DashRect(x: left, y: mid.minY, width: right - left, height: stage.lowerLeftSlot.rect.maxY - mid.minY)
    let p = dMax(1.0, toDouble(roundInt(mPx(ctx.metrics, 2.0))))
    let inset = deck.insetBy(dx: 4.0 * p, dy: 3.0 * p)
    let split = inset.minX + inset.width * 0.52
    drawArcadeCockpitShell(canvas, deck, split, p)
    let motor = DashRect(x: inset.minX, y: inset.minY, width: split - inset.minX, height: inset.height)
    let trip = DashRect(x: split + 2.0 * p, y: inset.minY, width: inset.maxX - split - 2.0 * p, height: inset.height)
    drawArcadeMotor(canvas, motor, ctx, pal)
    drawArcadeTripInstruments(canvas, trip, ctx)
    canvas.restore()
}
