//
//  HomeSectionView.swift
//  HomePresentation
//
//  Created by 백래훈 on 10/26/25.
//

import SwiftUI
import HomeDomain
import Localization
import Kingfisher

struct SectionView<T: HomeDisplayable>: View {
    let title: String
    let items: [T]
    let onRetry: (() -> Void)?
    var headerAction: (title: String, action: () -> Void)? = nil
    let onItemAppear: ((T) -> Void)?
    let onItemTap: ((T) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.title3.bold())
                if let headerAction {
                    Spacer()
                    Button(headerAction.title, action: headerAction.action)
                        .font(.subheadline)
                        .tint(.white)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(items) { item in
                        LazyVStack(alignment: .leading, spacing: 6) {
                            RoundedRectangle(cornerRadius: 12)
                                .overlay {
                                    if let imageURL = item.imageURL {
                                        KFImage(imageURL)
                                            .resizable()
                                            .placeholder {
                                                Color.black.opacity(0.7)
                                                ProgressView()
                                            }
                                            .onFailure { error in
                                                print("이미지 로드 실패: \(error.localizedDescription)")
                                            }
                                            .scaledToFill()
                                    } else {
                                        ZStack {
                                            Color.gray.opacity(0.5)
                                            Image(systemName: "film.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 60, height: 60)
                                                .foregroundStyle(.gray)
                                        }
                                    }
                                }
                                .frame(width: 120, height: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Text(item.displayTitle)
                                .lineLimit(1)
                                .font(.subheadline).bold()
                                .frame(width: 120, alignment: .leading)
                        }
                        .onAppear {
                            onItemAppear?(item) // item이 보일 때 마다 트리거
                        }
                        .onTapGesture {
                            onItemTap?(item)
                        }
                    }
                }
                .padding(.trailing, 16)
            }
            if let onRetry {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.Home.loadMoreFailed)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Button(L10n.Error.errorRetry, action: onRetry)
                        .font(.footnote)
                }
            }
        }
    }
}
