import Foundation
import SwiftUI

struct MiamiEntryScreen: View {
    @StateObject private var loader: MiamiWebLoader

    init(loader: MiamiWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            MiamiWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                MiamiProgressIndicator(value: percent)
            case .failure(let err):
                MiamiErrorIndicator(err: err)
            case .noConnection:
                MiamiOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct MiamiProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            MiamiLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct MiamiErrorIndicator: View {
    let err: String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct MiamiOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
