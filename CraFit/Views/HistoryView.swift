import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                headerView
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                
                filterPicker
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                
                if viewModel.isEmpty {
                    emptyStateView
                } else {
                    historyList
                }
            }
        }
        .navigationTitle("History")
        .navigationBarHidden(true)
    }
    
    private var headerView: some View {
        HStack {
            Text("History")
                .font(CraFitFont.largeTitle.font)
                .foregroundColor(.primaryBackground)
            
            Spacer()
        }
    }
    
    private var filterPicker: some View {
        Picker("Filter", selection: $viewModel.selectedFilter) {
            ForEach(FilterOption.allCases, id: \.self) { filter in
                Text(filter.displayName).tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: viewModel.selectedFilter) { _, newValue in
            viewModel.selectFilter(newValue)
        }
    }
    
    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.historyItems) { item in
                    HistoryCard(item: item)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundColor(.primaryBackground.opacity(0.5))
                .padding(.bottom, 8)
            
            Text(viewModel.emptyMessage)
                .font(CraFitFont.headline.font)
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
}

#Preview {
    HistoryView()
}
