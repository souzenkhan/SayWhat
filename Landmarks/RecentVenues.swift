import SwiftUI
import Foundation

private struct VenueItem: Identifiable {
    let name: String
    let lastVisited: Date?
    let isSaved: Bool

    var id: String { name }

    var visitDescription: String {
        guard let date = lastVisited else {
            return "New venue"
        }

        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full

        return "Visited " + formatter.localizedString(
            for: date,
            relativeTo: Date()
        )
    }
}

struct RecentVenues: View {

    @State private var searchText = ""
    @State private var showAllRecent = false
    @State private var showAllSaved = false
    @State private var selectedSuggestion = ""

    // Sample venue data for UI development
    private let venues: [VenueItem] = [
        VenueItem(
            name: "City Museum",
            lastVisited: Calendar.current.date(
                byAdding: .day, value: -1, to: Date()
            ),
            isSaved: false
        ),
        VenueItem(
            name: "Starlight Cinema",
            lastVisited: Calendar.current.date(
                byAdding: .day, value: -3, to: Date()
            ),
            isSaved: false
        ),
        VenueItem(
            name: "Riverside Amphitheater",
            lastVisited: Calendar.current.date(
                byAdding: .day, value: -35, to: Date()
            ),
            isSaved: true
        )
    ]

    // Search across available venues
    private var filteredVenues: [VenueItem] {
        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if query.isEmpty {
            return venues
        }

        return venues.filter {
            $0.name.localizedCaseInsensitiveContains(query)
        }
    }

    // Sort the five most recent venues by visit time.
    // Sort remaining venues alphabetically.
    private var recentVenues: [VenueItem] {
        let sorted = venues
            .filter { !$0.isSaved && $0.lastVisited != nil }
            .sorted {
                ($0.lastVisited ?? .distantPast) >
                ($1.lastVisited ?? .distantPast)
            }

        let topFive = Array(sorted.prefix(5))

        let remaining = sorted.dropFirst(5).sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name)
                == .orderedAscending
        }

        let ordered = topFive + remaining

        return ordered.filter { venue in
            filteredVenues.contains { $0.id == venue.id }
        }
    }

    // Sort saved venues alphabetically
    private var savedVenues: [VenueItem] {
        filteredVenues
            .filter { $0.isSaved }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name)
                    == .orderedAscending
            }
    }

    // Sort new venues alphabetically
    private var newVenues: [VenueItem] {
        filteredVenues
            .filter { $0.lastVisited == nil && !$0.isSaved }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name)
                    == .orderedAscending
            }
    }

    var body: some View {
        VStack(spacing: 0) {

            // Top bar
            HStack {
                Image(systemName: "ear")
                    .font(.title3)
                    .foregroundColor(AppTheme.blue)

                Spacer()

                NavigationLink(destination: About()) {
                    Text("Say What?")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.blue)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.08))
                        .cornerRadius(8)
                }

                Spacer()

                Image(systemName: "gearshape")
                    .font(.title3)
                    .foregroundColor(AppTheme.blue)
            }
            .padding()
            .background(Color.white)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    // Recent Venues heading
                    sectionHeader(
                        title: "Recent Venues",
                        expanded: showAllRecent
                    ) {
                        showAllRecent.toggle()
                    }

                    // Search bar
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(AppTheme.blue)

                        TextField(
                            "Search recent or new venues",
                            text: $searchText
                        )
                        .font(.body)
                        .foregroundColor(AppTheme.text)
                        .disableAutocorrection(true)

                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                                selectedSuggestion = ""
                            }) {
                                Image(
                                    systemName: "xmark.circle.fill"
                                )
                                .foregroundColor(.gray)
                            }
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                Color.gray.opacity(0.25),
                                lineWidth: 1
                            )
                    )

                    // Autocomplete suggestions
                    if searchText != selectedSuggestion &&
                        !searchText.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty &&
                        !filteredVenues.isEmpty {

                        VStack(alignment: .leading, spacing: 10) {

                            Text("SUGGESTED VENUES")
                                .font(.caption)
                                .foregroundColor(AppTheme.blue)

                            ForEach(filteredVenues.prefix(5)) { venue in
                                Button(action: {
                                    selectedSuggestion = venue.name
                                    searchText = venue.name
                                }) {
                                    HStack {
                                        Text(venue.name)
                                            .foregroundColor(
                                                AppTheme.text
                                            )

                                        Text(
                                            venue.isSaved
                                                ? "· Saved"
                                                : venue.lastVisited != nil
                                                    ? "· Recent"
                                                    : "· New"
                                        )
                                        .foregroundColor(.gray)

                                        Spacer()
                                    }
                                    .font(.body)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(14)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .background(
                            AppTheme.blue.opacity(0.04)
                        )
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    Color.gray.opacity(0.20),
                                    lineWidth: 1
                                )
                        )
                    }

                    // Recent venue cards
                    ForEach(
                        showAllRecent || !searchText.isEmpty
                            ? recentVenues
                            : Array(recentVenues.prefix(5))
                    ) { venue in
                        venueCard(venue)
                    }

                    // Saved Venues section
                    if !savedVenues.isEmpty {
                        sectionHeader(
                            title: "Saved Venues",
                            expanded: showAllSaved
                        ) {
                            showAllSaved.toggle()
                        }
                        .padding(.top, 4)

                        ForEach(
                            showAllSaved || !searchText.isEmpty
                                ? savedVenues
                                : Array(savedVenues.prefix(3))
                        ) { venue in
                            venueCard(venue)
                        }
                    }

                    // New venues
                    if !newVenues.isEmpty {
                        Text("New Venues")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.text)

                        ForEach(newVenues) { venue in
                            venueCard(venue)
                        }
                    }

                    // Empty search state
                    if filteredVenues.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.largeTitle)
                                .foregroundColor(AppTheme.blue)

                            Text("No venues found")
                                .font(.headline)
                                .foregroundColor(AppTheme.text)

                            Text("Try searching for another venue.")
                                .font(.body)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                    }

                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
            .background(AppTheme.background)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )

            BottomNavBar(selectedTab: .home)
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
    }

    // Reusable section heading
    private func sectionHeader(
        title: String,
        expanded: Bool,
        action: @escaping () -> Void
    ) -> some View {

        HStack {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.text)

            Spacer()

            Button(action: action) {
                Text(expanded ? "Show Less" : "View All")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.blue)
            }
        }
    }

    // Reusable venue card
    private func venueCard(
        _ venue: VenueItem
    ) -> some View {

        HStack(spacing: 12) {

            // Venue name
            Text(venue.name)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.text)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            // Visit history
            HStack(spacing: 8) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.text)

                Text(venue.visitDescription)
                    .font(.subheadline)
                    .foregroundColor(AppTheme.text)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )

            Image(systemName: "chevron.right")
                .font(.subheadline)
                .foregroundColor(AppTheme.blue)
                .accessibilityHidden(true)
        }
        .padding(24)
        .frame(minHeight: 150)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    Color.gray.opacity(0.30),
                    lineWidth: 1
                )
        )
        .accessibilityElement(children: .combine)
    }
}

struct RecentVenues_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            RecentVenues()
                .environmentObject(AppState())
                .environmentObject(AudioManager())
        }
    }
}