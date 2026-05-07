//
//  SearchViewModel.swift
//  location-notifier
//
//  Created by Max on 2026-03-21.
//

import SwiftUI
import MapKit

@Observable
class SearchViewModel {
    var partialSearchText = ""
    var showResults = true
    let searchCompletionManager = SearchCompletionManager()

    var fullSearchText = ""
    let searchManager = SearchManager()

    var completionTitles: [String] { searchCompletionManager.resultsTitles }
    var searchResults: [SearchableMapItem] { searchManager.results }

    func submitPartialSearch() {
        searchCompletionManager.completeSearch(query: partialSearchText)
        showResults = true
    }

    func selectCompletion(_ title: String) {
        fullSearchText = title
        showResults = false
    }

    func clearPartialSearch() {
        withAnimation(.easeInOut(duration: 0.2)) {
            partialSearchText = ""
        }
    }

    func performFullSearch(region: MKCoordinateRegion? = nil, completion: @escaping ([SearchableMapItem]) -> Void = { _ in }) {
        searchManager.search(query: fullSearchText, region: region, completion: completion)
    }
}
