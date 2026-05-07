//
//  SearchView.swift
//  location-notifier
//
//  Created by Max on 2026-03-21.
//

import SwiftUI

struct SearchView: View {
    @Bindable var searchViewModel: SearchViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .font(.body)

                TextField("Search for places", text: $searchViewModel.partialSearchText)
                    .textFieldStyle(.plain)
                    .submitLabel(.search)
                    .onSubmit {
                        searchViewModel.submitPartialSearch()
                    }

                if !searchViewModel.partialSearchText.isEmpty {
                    Button {
                        searchViewModel.clearPartialSearch()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .padding(10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.vertical, 8)

            // MARK: - Results
            if searchViewModel.showResults && !searchViewModel.completionTitles.isEmpty {
                Divider()
                    .padding(.horizontal, 8)

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(searchViewModel.completionTitles.enumerated()), id: \.element) { index, item in
                            Button {
                                searchViewModel.selectCompletion(item)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundStyle(.red)
                                        .font(.callout)
                                        .frame(width: 24)

                                    Text(item)
                                        .foregroundStyle(.primary)
                                        .font(.body)
                                        .lineLimit(1)

                                    Spacer()
                                }
                                .padding(.vertical, 11)
                                .padding(.horizontal, 16)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < searchViewModel.completionTitles.count - 1 {
                                Divider()
                                    .padding(.leading, 52)
                            }
                        }
                    }
                }
                .frame(maxHeight: 250)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(.horizontal)
    }
}
