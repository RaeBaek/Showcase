//
//  SimilarMoviesReactNativePreview.swift
//  Showcase
//
//  Created by 백래훈 on 11/15/26.
//

import DetailDomain
import OSLog
import SwiftUI

struct SimilarMoviesReactNativePreview: View {
    enum Mode: String {
        case fresh
        case shared
    }

    struct Request: Identifiable {
        let startedAt = ContinuousClock.now
        var id: UUID { pagination.id }
        let mode: Mode
        let initialPage: SimilarMoviesPage
        let pagination: SimilarMoviesPagination
    }

    let request: Request
    private static let logger = Logger(subsystem: "com.raehoon.Showcase.app", category: "RNRuntime")
    @State private var reusedRuntime = false
    @State private var recordedFirstRowLayout = false

    init(request: Request) {
        self.request = request
    }

    var body: some View {
        ReactNativeSurface(
            moduleName: "SimilarMoviesPreview",
            initialProperties: [
                "movies": SimilarMoviesPagination.movieProperties(request.initialPage.items),
                "page": request.initialPage.page,
                "totalPages": request.initialPage.totalPages,
                "hasMore": request.pagination.hasMore,
                "requestID": request.id.uuidString
            ],
            reuseRuntime: request.mode == .shared,
            onRuntimeReady: { reusedRuntime = $0 }
        )
        .onReceive(NotificationCenter.default.publisher(for: .init("ShowcaseSimilarMoviesFirstRowLaidOut"))) { notification in
            guard notification.object as? String == request.id.uuidString,
                  !recordedFirstRowLayout else { return }

            let elapsed = request.startedAt.duration(to: .now).components
            let milliseconds = Double(elapsed.seconds) * 1_000 + Double(elapsed.attoseconds) / 1e15
            recordedFirstRowLayout = true
            Self.logger.notice("RN first row layout: mode=\(request.mode.rawValue, privacy: .public) reused=\(reusedRuntime, privacy: .public) elapsed_ms=\(milliseconds, privacy: .public)")
        }
    }
}
