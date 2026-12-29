import AppKit
import Nucleo
import SwiftUI

enum Paleta {
    static let nombres = ["azul", "verde", "naranja", "morado", "rojo", "turquesa", "rosa", "amarillo", "marron", "gris"]
    /// El nombre que se enseña en el menú, en el idioma de la app. Los de `nombres` son fijos porque se guardan.
    static func nombreVisible(_ c: String) -> String {
        switch c {
        case "azul": String(localized: "Azul")
        case "verde": String(localized: "Verde")
        case "naranja": String(localized: "Naranja")
        case "morado": String(localized: "Morado")
        case "rojo": String(localized: "Rojo")
        case "turquesa": String(localized: "Turquesa")
        case "rosa": String(localized: "Rosa")
        case "amarillo": String(localized: "Amarillo")
        case "marron": String(localized: "Marrón")
        case "gris": String(localized: "Gris")
        default: c.capitalized
        }
    }
    static func color(_ n: String) -> Color {
        switch n {
        case "verde": .green
        case "naranja": .orange
        case "morado": .purple
        case "rojo": .red
        case "turquesa": .teal
        case "rosa": .pink
        case "amarillo": .yellow
        case "marron": .brown
        case "gris": .gray
        default: .blue
        }
    }
}

/// Lo que se ve en la barra de menús. Se dibuja como una sola imagen de ancho fijo:
/// así no se mueve al cambiar los números. La pausa se añade al cuadrado para que la app siga siendo reconocible.
struct Barra: Equatable {
    var enPausa: Bool
    var texto: String
    /// Texto que reserva el ancho. Con un mensaje, es el propio mensaje.
    var molde: String

    static let reposo = Barra(texto: "", molde: "")

    init(texto: String, molde: String, enPausa: Bool = false) {
        self.texto = texto; self.molde = molde; self.enPausa = enPausa
    }

    @MainActor init(_ e: Estado) {
        let s = e.activa
        let enPausa = s?.enPausa == true || s?.suspendida == true
        if let m = e.mensaje {
            self.init(texto: m, molde: m, enPausa: enPausa)
        } else if let s {
            let reloj = Formato.relojSesion(s, e.ahora)
            let horas = reloj.count { $0 == ":" } == 2
            self.init(texto: reloj, molde: (reloj.hasPrefix("+") ? "+" : "") + (horas ? "0:00:00" : "00:00"), enPausa: enPausa)
        } else { self = .reposo }
    }

    static var fuente: NSFont { NSFont.monospacedDigitSystemFont(ofSize: NSFont.menuBarFont(ofSize: 0).pointSize, weight: .regular) }
    static let anchoIcono: CGFloat = 18

    var ancho: CGFloat {
        molde.isEmpty ? Self.anchoIcono : sangria + ceil((molde as NSString).size(withAttributes: [.font: Self.fuente]).width)
    }
    private var simbolos: [String] { ["square.inset.filled"] + (enPausa ? ["pause.fill"] : []) }
    private var sangria: CGFloat { CGFloat(simbolos.count) * Self.anchoIcono + 5 }

    var imagen: NSImage {
        let alto: CGFloat = 18
        let i = NSImage(size: NSSize(width: ancho, height: alto), flipped: false) { _ in
            let conf = NSImage.SymbolConfiguration(pointSize: 14, weight: .regular)
            for (indice, simbolo) in simbolos.enumerated() {
                guard let s = NSImage(systemSymbolName: simbolo, accessibilityDescription: nil)?.withSymbolConfiguration(conf) else { continue }
                let x = CGFloat(indice) * Self.anchoIcono + (Self.anchoIcono - s.size.width) / 2
                s.draw(at: NSPoint(x: x, y: (alto - s.size.height) / 2),
                       from: .zero, operation: .sourceOver, fraction: 1)
            }
            let t = texto as NSString
            let attr: [NSAttributedString.Key: Any] = [.font: Self.fuente, .foregroundColor: NSColor.black]
            t.draw(at: NSPoint(x: sangria, y: (alto - t.size(withAttributes: attr).height) / 2), withAttributes: attr)
            return true
        }
        i.isTemplate = true // macOS lo pinta claro u oscuro según la barra
        return i
    }
}
