//
//  SearchManager.swift
//  location-notifier
//
//  Created by Max on 2026-03-21.
//

import SwiftUI
import MapKit
import OSLog

@Observable
class SearchManager {
    var results: [SearchableMapItem] = []

    func search(query: String, region: MKCoordinateRegion? = nil, completion: @escaping ([SearchableMapItem]) -> Void = { _ in }) {
        Log.search.debug("Performing search: \"\(query)\"")
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = query
        if let region { searchRequest.region = region }

        let search = MKLocalSearch(request: searchRequest)
        search.start { [weak self] response, error in
            guard let self, let response else {
                Log.search.error("Search failed for \"\(query)\": \(error?.localizedDescription ?? "Unknown")")
                return
            }
            self.results = response.mapItems.map { SearchableMapItem(item: $0) }
            Log.search.info("Search for \"\(query)\" returned \(self.results.count) results")
            completion(self.results)
        }
    }
}

@Observable
class SearchCompletionManager: NSObject, MKLocalSearchCompleterDelegate {
    let searchCompleter = MKLocalSearchCompleter()
    var results: [SearchableCompletionItem] = []
    var resultsTitles: [String] {
        return results.map(\.item.title)
    }

    @ObservationIgnored private var completionContinuation: AsyncStream<[SearchableCompletionItem]>.Continuation?
    @ObservationIgnored private(set) lazy var completions: AsyncStream<[SearchableCompletionItem]> = {
        AsyncStream { continuation in
            self.completionContinuation = continuation
        }
    }()

    override init() {
        super.init()
        self.searchCompleter.delegate = self
    }

    func completeSearch(query: String) {
        self.searchCompleter.queryFragment = query
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        let items = completer.results.map { SearchableCompletionItem(item: $0) }
        self.results = items
        completionContinuation?.yield(items)
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        Log.search.error("Search completion error: \(error.localizedDescription)")
    }
}
