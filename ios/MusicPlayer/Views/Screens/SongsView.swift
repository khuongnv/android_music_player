import SwiftUI

public struct SongsView: View {
    var songs: [Song]
    @ObservedObject var playerService = AudioPlayerService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText: String = ""
    @AppStorage("songs_sort_order") private var sortOptionRaw: String = SortOption.trackAsc.rawValue
    
    private var sortOption: SortOption {
        SortOption(rawValue: sortOptionRaw) ?? .trackAsc
    }
    
    private var sortOptionBinding: Binding<SortOption> {
        Binding(
            get: { SortOption(rawValue: sortOptionRaw) ?? .trackAsc },
            set: { sortOptionRaw = $0.rawValue }
        )
    }
    
    public enum SortOption: String, CaseIterable, Identifiable {
        case trackAsc = "TRACK_ASC"
        case trackDesc = "TRACK_DESC"
        case titleAsc = "TITLE_ASC"
        case titleDesc = "TITLE_DESC"
        case artistAsc = "ARTIST_ASC"
        case durationDesc = "DURATION_DESC"
        case durationAsc = "DURATION_ASC"
        
        public var id: String { rawValue }
        
        public var displayName: String {
            switch self {
            case .trackAsc: return "Track ID (Tăng dần)"
            case .trackDesc: return "Track ID (Giảm dần)"
            case .titleAsc: return "Tên bài hát (A → Z)"
            case .titleDesc: return "Tên bài hát (Z → A)"
            case .artistAsc: return "Nghệ sĩ (A → Z)"
            case .durationDesc: return "Thời lượng (Dài → Ngắn)"
            case .durationAsc: return "Thời lượng (Ngắn → Dài)"
            }
        }
        
        public var shortLabel: String {
            switch self {
            case .trackAsc: return "Track ↑"
            case .trackDesc: return "Track ↓"
            case .titleAsc: return "Tên A-Z"
            case .titleDesc: return "Tên Z-A"
            case .artistAsc: return "Nghệ sĩ"
            case .durationDesc: return "Dài nhất"
            case .durationAsc: return "Ngắn nhất"
            }
        }
    }
    
    private var filteredSongs: [Song] {
        var result = songs
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.artist.localizedCaseInsensitiveContains(searchText) ||
                $0.album.localizedCaseInsensitiveContains(searchText) ||
                ($0.trackNumber.map { String($0).contains(searchText) } ?? false)
            }
        }
        switch sortOption {
        case .trackAsc:
            result.sort { lhs, rhs in
                let lt = (lhs.trackNumber ?? 0) > 0 ? lhs.trackNumber! : Int.max
                let rt = (rhs.trackNumber ?? 0) > 0 ? rhs.trackNumber! : Int.max
                if lt != rt { return lt < rt }
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            }
        case .trackDesc:
            result.sort { lhs, rhs in
                let lHas = (lhs.trackNumber ?? 0) > 0
                let rHas = (rhs.trackNumber ?? 0) > 0
                if lHas != rHas { return lHas }
                if lHas && rHas && lhs.trackNumber! != rhs.trackNumber! {
                    return lhs.trackNumber! > rhs.trackNumber!
                }
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            }
        case .titleAsc:
            result.sort { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .titleDesc:
            result.sort { $0.title.localizedStandardCompare($1.title) == .orderedDescending }
        case .artistAsc:
            result.sort { lhs, rhs in
                let cmp = lhs.artist.localizedStandardCompare(rhs.artist)
                if cmp != .orderedSame { return cmp == .orderedAscending }
                let lt = (lhs.trackNumber ?? 0) > 0 ? lhs.trackNumber! : Int.max
                let rt = (rhs.trackNumber ?? 0) > 0 ? rhs.trackNumber! : Int.max
                if lt != rt { return lt < rt }
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            }
        case .durationDesc:
            result.sort { $0.duration > $1.duration }
        case .durationAsc:
            result.sort { $0.duration < $1.duration }
        }
        return result
    }
    
    public var body: some View {
        ZStack {
            ColorTokens.amoledBlack.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header Shuffle & Sort Controls
                HStack {
                    Button(action: {
                        if !filteredSongs.isEmpty {
                            playerService.shuffleEnabled = true
                            playerService.play(songs: filteredSongs.shuffled())
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "shuffle")
                            Text("Trộn bài")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(ColorTokens.primaryAccent)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                    }
                    
                    Spacer()
                    
                    Menu {
                        Picker("Sắp xếp", selection: sortOptionBinding) {
                            ForEach(SortOption.allCases) { opt in
                                Text(opt.displayName).tag(opt)
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.arrow.down")
                            Text(sortOption.shortLabel)
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(ColorTokens.primaryAccent)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                
                // Songs List
                List {
                    ForEach(filteredSongs) { song in
                        let isCurrent = playerService.currentSong?.id == song.id
                        HStack(spacing: 14) {
                            SongArtworkView(artworkURL: song.artworkURL, size: 44, cornerRadius: 8, iconSize: 20)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(song.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(isCurrent ? ColorTokens.primaryAccent : ColorTokens.textPrimary)
                                    .lineLimit(1)
                                
                                Group {
                                    if let track = song.trackNumber, track > 0 {
                                        Text("#\(track)")
                                            .font(.system(size: 13, weight: .medium).monospacedDigit())
                                            .foregroundColor(isCurrent ? ColorTokens.primaryAccent.opacity(0.85) : ColorTokens.textSecondary)
                                        + Text(" • \(song.artist)")
                                            .font(.system(size: 13))
                                            .foregroundColor(ColorTokens.textSecondary)
                                    } else {
                                        Text(song.artist)
                                            .font(.system(size: 13))
                                            .foregroundColor(ColorTokens.textSecondary)
                                    }
                                }
                                .lineLimit(1)
                            }
                            
                            Spacer()
                            
                            Text(formatDuration(song.duration))
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(ColorTokens.textSecondary)
                        }
                        .listRowBackground(ColorTokens.amoledBlack)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let idx = filteredSongs.firstIndex(of: song) {
                                playerService.play(songs: filteredSongs, startIndex: idx)
                                StorageManager.shared.recordPlayback(song: song, position: 0)
                            }
                        }
                    }
                    
                    // Padding khoảng trống dưới cùng
                    Spacer()
                        .frame(height: 120)
                        .listRowBackground(Color.clear)
                }
                .listStyle(.plain)
                .background(ColorTokens.amoledBlack)
                .searchable(text: $searchText, prompt: "Tìm bài hát, nghệ sĩ...")
            }
        }
        .navigationTitle("Bài hát (\(songs.count))")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                        Text("Thư viện")
                    }
                    .foregroundColor(ColorTokens.primaryAccent)
                }
            }
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let m = Int(duration) / 60
        let s = Int(duration) % 60
        return String(format: "%d:%02d", m, s)
    }
}
