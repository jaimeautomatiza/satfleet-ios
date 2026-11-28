//
//  ContentView.swift
//  SatFleet Live (iOS)
//
//  Pantalla principal: la web de SatFleet ocupando todo, y encima (cuando toca)
//  la pantalla de carga, la pantalla "Sin conexion" y el boton de recarga,
//  igual que en la app de Android.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = WebViewStore()

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.satfleetBackground
                .ignoresSafeArea()

            WebView(store: store)

            if !store.hasLoadedOnce && !store.isOffline {
                LoadingView()
            }

            if store.isOffline {
                OfflineView { store.retry() }
            } else if store.hasLoadedOnce {
                ReloadButton { store.reload() }
                    .padding(.leading, ReloadButtonLayout.left)
                    .padding(.bottom, ReloadButtonLayout.bottom)
            }
        }
    }
}

// MARK: - Pantalla de carga (mientras abre la web la primera vez)

struct LoadingView: View {
    // Mismos colores que la pantalla de carga de Android
    private let lavender = Color(red: 167.0/255, green: 139.0/255, blue: 250.0/255)
    private let gradient = LinearGradient(
        colors: [
            Color(red: 15.0/255, green: 15.0/255, blue: 30.0/255),
            Color(red: 22.0/255, green: 33.0/255, blue: 62.0/255),
            Color(red: 26.0/255, green: 10.0/255, blue: 46.0/255)
        ],
        startPoint: .bottomTrailing,
        endPoint: .topLeading
    )

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
                .accessibilityHidden(true)
            Text("SatFleet Live")
                .font(.system(size: 28, weight: .bold))
                .kerning(1.4)
                .foregroundStyle(Color.white)
                .padding(.top, 24)
            Text("Satellites, Rockets, Moon, Mars & Deep Space")
                .font(.system(size: 14))
                .foregroundStyle(lavender)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .padding(.horizontal, 24)
            ProgressView()
                .tint(lavender)
                .scaleEffect(1.2)
                .padding(.top, 32)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(gradient.ignoresSafeArea())
    }
}

// MARK: - Pantalla "Sin conexion"

struct OfflineView: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 64))
                .foregroundStyle(Color.satfleetPurple)

            Text(Texts.offlineTitle)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.white)
                .padding(.top, 24)

            Text(Texts.offlineMessage)
                .font(.system(size: 16))
                .foregroundStyle(Color.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.top, 12)
                .padding(.horizontal, 40)

            Button(action: onRetry) {
                Text(Texts.retry)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.satfleetPurple))
            }
            .padding(.top, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.satfleetBackground.ignoresSafeArea())
    }
}

// MARK: - Boton de recarga (abajo a la izquierda, como en Android)

/// Medidas del boton de recarga: LAS MISMAS que en la app de Android
/// (en puntos de iOS = dp de Android = px de la web).
enum ReloadButtonLayout {
    static let touch: CGFloat = 48    // zona que responde al dedo (igual que Android)
    static let size: CGFloat = 40     // boton que se ve, centrado dentro de esa zona
    static let corner: CGFloat = 16   // esquinas redondeadas (las mismas que el boton de Android)
    static let icon: CGFloat = 24     // tamano de la flecha
    static let left: CGFloat = 12     // margen izquierdo de la zona tactil (el boton se ve a 16)
    static let bottom: CGFloat = 32   // margen de abajo de la zona tactil (el boton se ve a 36)
    /// Lo que le decimos a la web (72): el mismo numero que le da la app de Android,
    /// para que Explore / Playback / Hazards queden a la misma distancia en las dos apps.
    static var topFromBottom: Int { Int(bottom + size) }
}

struct ReloadButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ReloadIcon()
                .fill(Color.white)
                .frame(width: ReloadButtonLayout.icon, height: ReloadButtonLayout.icon)
                .frame(width: ReloadButtonLayout.size, height: ReloadButtonLayout.size)
                // Misma forma y mismo gris que Android (#E6141414)
                .background(
                    RoundedRectangle(cornerRadius: ReloadButtonLayout.corner, style: .circular)
                        .fill(Color(red: 20/255, green: 20/255, blue: 20/255).opacity(230/255))
                )
                .frame(width: ReloadButtonLayout.touch, height: ReloadButtonLayout.touch)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Texts.reload)
    }
}

/// La flecha de recarga de Android (icono "refresh" de Material, el mismo dibujo
/// que ic_reload.xml), dibujada aqui para que se vea identica en las dos apps.
struct ReloadIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.midX - 12 * s
        let oy = rect.midY - 12 * s
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }

        var path = Path()
        path.move(to: p(17.65, 6.35))
        path.addCurve(to: p(12, 4), control1: p(16.2, 4.9), control2: p(14.21, 4))
        path.addCurve(to: p(4.01, 12), control1: p(7.58, 4), control2: p(4.01, 7.58))
        path.addCurve(to: p(12, 20), control1: p(4.01, 16.42), control2: p(7.58, 20))
        path.addCurve(to: p(19.73, 14), control1: p(15.73, 20), control2: p(18.84, 17.45))
        path.addLine(to: p(17.65, 14))
        path.addCurve(to: p(12, 18), control1: p(16.83, 16.33), control2: p(14.61, 18))
        path.addCurve(to: p(6, 12), control1: p(8.69, 18), control2: p(6, 15.31))
        path.addCurve(to: p(12, 6), control1: p(6, 8.69), control2: p(8.69, 6))
        path.addCurve(to: p(16.22, 7.78), control1: p(13.66, 6), control2: p(15.14, 6.69))
        path.addLine(to: p(13, 11))
        path.addLine(to: p(20, 11))
        path.addLine(to: p(20, 4))
        path.closeSubpath()
        return path
    }
}

// MARK: - Textos (en espanol si el aparato esta en espanol; si no, en ingles)

enum Texts {
    static let isSpanish = Locale.preferredLanguages.first?.lowercased().hasPrefix("es") ?? false

    static let offlineTitle = isSpanish ? "Sin conexión" : "No connection"
    static let offlineMessage = isSpanish
        ? "No se pudo cargar la página.\nVerifica tu conexión a Internet."
        : "The page could not be loaded.\nCheck your internet connection."
    static let retry = isSpanish ? "Reintentar" : "Retry"
    static let reload = isSpanish ? "Recargar página" : "Reload page"
    static let cancel = isSpanish ? "Cancelar" : "Cancel"
}
