import SwiftUI

/// A reusable list-of-values picker with built-in search.
struct ListOfValuesView: View {
    @Environment(\.theme) private var theme
    private let values: [LovValue]
    private let onSelect: (LovValue) -> Void
    
    @State private var query: String = ""
    
    init(values: [LovValue],
         onSelect: @escaping (LovValue) -> Void) {
        
        self.values = values
        self.onSelect = onSelect
    }
    
    private var filtered: [LovValue] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return values }
        return values.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            HStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(theme.textSecondary)
                    TextField("Search", text: $query)
                        .textFieldStyle(.plain)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("categories.searchField")
                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(theme.textSecondary)
                        }
                        .accessibilityLabel("Clear search")
                    }
                }
                .safeAreaPadding(.horizontal)
                .padding(.vertical)
                .background(.thinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 18.0)
                        .stroke(theme.separator, lineWidth: 1)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
            
            // List of values
            List(filtered, id: \.self) { value in
                Button {
                    onSelect(value)
                } label: {
                    HStack(alignment: .center, spacing: 10) {
                        Image(systemName: value.imageName ?? "")
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(value.color != nil ? Color(rgbaCsv: value.color ?? "") : theme.brandPrimary,
                                        in: Circle())
                        Text(value.name)
                            .foregroundStyle(.primary)
                            .font(.body)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .listStyle(.insetGrouped)
                        .listRowBackground(Color.blue)
            .scrollContentBackground(.hidden)
        }
        .background(theme.screenBackground.ignoresSafeArea())
        .padding(AppLayout.screenPadding)
    }
}

#Preview("ListOfValuesView: LovType") {
    
    let sample: [LovValue] = [
        LovValue(name: "Food"),
        LovValue(name: "Transport"),
        LovValue(name: "Utilities"),
        LovValue(name: "Entertainment")
    ]
    NavigationStack {
        ListOfValuesView(values: sample) { selected in
            print("Selected: \(selected.name)")
        }
    }
}
