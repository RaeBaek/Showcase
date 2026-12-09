//
//  MovieCatalogView.swift
//  Showcase
//

import SwiftUI

import HomeDomain
import NavigationInterface

struct MovieCatalogFilters {
    enum SortOrder: String {
        case original
        case releaseDate
        case rating
    }

    var sortOrder: SortOrder = .original
    var ratedSevenOrHigher = false

    func apply(to movies: [PopularMovieEntity]) -> [PopularMovieEntity] {
        let filtered = ratedSevenOrHigher ? movies.filter { ($0.voteAverage ?? 0) >= 7 } : movies

        switch sortOrder {
        case .original:
            return filtered
        case .releaseDate:
            return filtered.sorted { ($0.releaseDate ?? "") > ($1.releaseDate ?? "") }
        case .rating:
            return filtered.sorted { ($0.voteAverage ?? -Double.infinity) > ($1.voteAverage ?? -Double.infinity) }
        }
    }
}

struct MovieCatalogView: View {
    let movies: [PopularMovieEntity]
    @State private var filters = MovieCatalogFilters()
    @State private var showsFilterEditor = false

    var body: some View {
        let visibleMovies = filters.apply(to: movies)

        List(visibleMovies) { movie in
            if let movieID = Int32(exactly: movie.id) {
                NavigationLink(value: Route.movieDetail(id: movieID)) {
                    movieRow(movie)
                }
            } else {
                movieRow(movie)
            }
        }
        .overlay {
            if visibleMovies.isEmpty {
                ContentUnavailableView("조건에 맞는 영화가 없어요", systemImage: "film")
            }
        }
        .navigationTitle("영화 목록")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("정렬·필터") {
                    showsFilterEditor = true
                }
            }
        }
        .sheet(isPresented: $showsFilterEditor) {
            ReactNativeSurface(
                moduleName: "MovieFiltersEditor",
                initialProperties: [
                    "sortOrder": filters.sortOrder.rawValue,
                    "ratedSevenOrHigher": filters.ratedSevenOrHigher
                ]
            )
            .presentationDragIndicator(.visible)
            .presentationBackground(Color(white: 22.0 / 255.0))
        }
    }

    private func movieRow(_ movie: PopularMovieEntity) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(movie.title ?? movie.originalTitle ?? "제목 없음")
            HStack {
                if let releaseDate = movie.releaseDate, !releaseDate.isEmpty {
                    Text(releaseDate)
                }
                if let rating = movie.voteAverage {
                    Text("평점 \(rating, format: .number.precision(.fractionLength(1)))")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }
}
