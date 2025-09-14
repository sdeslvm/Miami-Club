import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Современный экран загрузки

struct MiamiLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Градиентный фон
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0f2027"),
                        Color(hex: "#2c5364"),
                        Color(hex: "#00d2ff"),
                        Color(hex: "#3a7bd5")
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 36) {
                    Spacer()
                    // Крупный процент загрузки с неоновым свечением
                    Text("\(progressPercentage)%")
                        .font(.system(size: geo.size.width * 0.18, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#00fff0"), Color(hex: "#3a7bd5"), Color.white],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: Color(hex: "#00fff0").opacity(0.7), radius: 16, y: 0)
                        .shadow(color: Color.white.opacity(0.3), radius: 8, y: 0)
                        .scaleEffect(pulse ? 1.04 : 0.96)
                        .animation(
                            Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }

                    // Прогресс-бар
                    MiamiProgressBar(value: progress)
                        .frame(width: geo.size.width * 0.6, height: 14)
                        .padding(.top, 8)

                    // Текст "Loading..." в современном стиле
                    Text("Loading...")
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .shadow(color: Color.black.opacity(0.25), radius: 2, y: 1)
                        .padding(.top, 8)

                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct MiamiBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#0f2027"),
                Color(hex: "#2c5364"),
                Color(hex: "#00d2ff"),
                Color(hex: "#3a7bd5")
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct MiamiProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -1.0
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        GeometryReader { geometry in
            let width = CGFloat(value) * geometry.size.width
            let height = geometry.size.height

            ZStack(alignment: .leading) {
                // Фон трека
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#232526"),
                                Color(hex: "#414345")
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: height)
                    .shadow(color: Color.black.opacity(0.4), radius: 8, y: 4)

                // Прогресс-бар с неоновым градиентом
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00fff0"),
                                Color(hex: "#3a7bd5"),
                                Color(hex: "#00d2ff"),
                                Color(hex: "#43cea2")
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: width, height: height)
                    .scaleEffect(pulseScale)
                    .shadow(color: Color(hex: "#00fff0").opacity(0.5), radius: 10, y: 0)
                    .shadow(color: Color(hex: "#3a7bd5").opacity(0.3), radius: 16, y: 0)

                // Анимированный блеск
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.7),
                                Color.white.opacity(0.0)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: width * 0.32, height: height)
                    .offset(x: shimmerOffset * width)
                    .clipped()
                    .frame(width: width, height: height)
            }
            .animation(.easeInOut(duration: 0.3), value: value)
            .onAppear {
                withAnimation(Animation.linear(duration: 1.8).repeatForever(autoreverses: false)) {
                    shimmerOffset = 1.2
                }
                withAnimation(Animation.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) {
                    pulseScale = 1.07
                }
            }
        }
    }
}

// MARK: - Превью

#Preview("Modern Loading") {
    MiamiLoadingOverlay(progress: 0.42)
}

#Preview("Modern Loading Horizontal") {
    MiamiLoadingOverlay(progress: 0.42)
        .previewInterfaceOrientation(.landscapeRight)
}
