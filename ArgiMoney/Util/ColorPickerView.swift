//
//  ColorPickerView.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 03/11/2026.
//

import Foundation
import SwiftUI

struct ColorPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Binding var selectedColor: String
    let symbol: String
    var usedColorsList: [String] = []
    
    @State private var pickerColor: Color
    @State private var showPickerColor: Bool = false
    
    @State private var colors: [String] = []
    
    init(selectedColor: Binding<String>, symbol: String, usedColorsList: [String] = []) {
        self._selectedColor = selectedColor
        self.symbol = symbol
        self.usedColorsList = usedColorsList
        self._pickerColor = State(initialValue: Color(rgbaCsv: selectedColor.wrappedValue))
    }
    
    func getUsedColors() -> [String]? {
        let unique = Array(Set(usedColorsList.filter { !$0.isEmpty }))
        let filtered = unique.filter { $0 != selectedColor }
        return filtered.isEmpty ? nil : filtered
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppLayout.sectionSpacing) {
                    Image(systemName: symbol)
                        .foregroundStyle(theme.onBrandPrimary)
                        .frame(width: 80, height: 80)
                        .background(Color(rgbaCsv: selectedColor), in: Circle())
                        .padding(AppLayout.screenPadding)
                    
                    ColorPicker("Custom Color", selection: $pickerColor, supportsOpacity: false)
                        .padding(.horizontal)
                        .onChange(of: pickerColor) { _, newValue in
                            let newColor = pickerColor.toRGBAcsv()
                            if !colors.contains(newColor) {
                                colors.insert(newColor, at: 0)
                            }
                            selectedColor = newColor
                        }
                    
                    if let usedColors = getUsedColors(), !usedColors.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Used colors")
                                .font(.subheadline)
                                .foregroundStyle(theme.textSecondary)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: AppLayout.gridSpacing) {
                                ForEach(usedColors, id: \.self) { color in
                                    Button {
                                        selectedColor = color
                                    } label: {
                                        Circle()
                                            .fill(Color(rgbaCsv: color))
                                            .frame(width: 44, height: 44)
                                            .overlay {
                                                if selectedColor == color {
                                                    Circle()
                                                        .strokeBorder(theme.brandPrimary, lineWidth: 3)
                                                }
                                            }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Divider()
                        .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        
                        Text("Suggested colors")
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: AppLayout.gridSpacing) {
                            ForEach(colors, id: \.self) { color in
                                Button {
                                    selectedColor = color
                                } label: {
                                    Circle()
                                    
                                        .fill(Color(rgbaCsv: color))
                                        .frame(width: 44, height: 44)
                                        .overlay {
                                            if selectedColor == color {
                                                Circle()
                                                    .strokeBorder(theme.brandPrimary, lineWidth: 3)
                                            }
                                        }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom)
                }
                .padding(AppLayout.screenPadding)
            }
            .background(theme.screenBackground.ignoresSafeArea())
            .navigationTitle("Choose Color")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                pickerColor = Color(rgbaCsv: selectedColor)
                if colors.isEmpty {
                    colors = theme.suggestedCategoryColors
                }
            }
        }
    }
}
