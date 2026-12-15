import Foundation
import MediaPlayer
import AVFoundation
import UIKit
import UniformTypeIdentifiers

public class LocalAudioScanner {
    public static let shared = LocalAudioScanner()
    
    private init() {}
    
    // MARK: - Lưu ảnh bìa (Cover Art) vào thư mục Caches
    private func saveArtworkToCache(data: Data, id: String) -> URL? {
        guard let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        let artDir = cacheDir.appendingPathComponent("Artworks", isDirectory: true)
        if !FileManager.default.fileExists(atPath: artDir.path) {
            try? FileManager.default.createDirectory(at: artDir, withIntermediateDirectories: true)
        }
        let safeId = id.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? UUID().uuidString
        let fileURL = artDir.appendingPathComponent("\(safeId).jpg")
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Lỗi lưu ảnh bìa vào cache: \(error)")
            return nil
        }
    }

    // MARK: - Trích xuất ID3 / iTunes Track Number
    private func parseTrackNumber(_ raw: String?) -> Int? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return nil
        }
        let firstPart = raw.split(separator: "/").first.map { String($0).trimmingCharacters(in: .whitespaces) } ?? raw
        guard let num = Int(firstPart), num > 0 else { return nil }
        return num
    }

    private func extractTrackNumber(from asset: AVURLAsset) async -> Int? {
        guard let metadata = try? await asset.load(.metadata) else { return nil }

        for item in metadata {
            if item.identifier == .id3MetadataTrackNumber {
                if let strVal = try? await item.load(.stringValue), let parsed = parseTrackNumber(strVal) {
                    return parsed
                }
                if let numVal = try? await item.load(.numberValue), numVal.intValue > 0 {
                    return numVal.intValue
                }
            } else if item.identifier == .iTunesMetadataTrackNumber {
                if let data = try? await item.load(.dataValue), data.count >= 4 {
                    // MP4/M4A trkn atom: bytes 2..3 store big-endian UInt16 track number
                    let track = (Int(data[2]) << 8) | Int(data[3])
                    if track > 0 { return track }
                }
                if let numVal = try? await item.load(.numberValue), numVal.intValue > 0 {
                    return numVal.intValue
                }
                if let strVal = try? await item.load(.stringValue), let parsed = parseTrackNumber(strVal) {
                    return parsed
                }
            } else if let keyStr = item.key as? String {
                let lowerKey = keyStr.lowercased()
                if lowerKey == "trck" || lowerKey == "tracknumber" || lowerKey == "track" {
                    if let strVal = try? await item.load(.stringValue), let parsed = parseTrackNumber(strVal) {
                        return parsed
                    }
                    if let numVal = try? await item.load(.numberValue), numVal.intValue > 0 {
                        return numVal.intValue
                    }
                }
            }
        }
        return nil
    }
    
    // MARK: - 1. Cấp quyền truy cập Thư viện Apple Music của máy
    public func requestMediaPermissionIfNeeded() async -> Bool {
        let status = MPMediaLibrary.authorizationStatus()
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                MPMediaLibrary.requestAuthorization { newStatus in
                    continuation.resume(returning: newStatus == .authorized)
                }
            }
        default:
            return false
        }
    }
    
    // MARK: - 2. Nhập file nhạc từ ứng dụng Tệp (Files / iCloud / Downloads)
    public func importAudioFiles(from urls: [URL]) async -> Int {
        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return 0
        }
        
        var importedCount = 0
        for sourceURL in urls {
            let shouldStopAccessing = sourceURL.startAccessingSecurityScopedResource()
            defer {
                if shouldStopAccessing {
                    sourceURL.stopAccessingSecurityScopedResource()
                }
            }
            
            let destURL = documentsURL.appendingPathComponent(sourceURL.lastPathComponent)
            do {
                if FileManager.default.fileExists(atPath: destURL.path) {
                    try FileManager.default.removeItem(at: destURL)
                }
                try FileManager.default.copyItem(at: sourceURL, to: destURL)
                importedCount += 1
            } catch {
                print("Lỗi sao chép tệp âm thanh: \(error)")
            }
        }
        return importedCount
    }
    
    // MARK: - 3. Quét tệp từ thư mục Documents (hỗ trợ kéo thả qua iTunes / Files)
    public func scanDocumentsDirectory() async -> [Song] {
        var songs: [Song] = []
        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return songs
        }
        
        let supportedExtensions = ["mp3", "m4a", "flac", "wav", "aac", "alac", "aiff", "ogg"]
        let fileManager = FileManager.default
        
        guard let enumerator = fileManager.enumerator(
            at: documentsURL,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return songs }
        
        var targetURLs: [URL] = []
        while let fileURL = enumerator.nextObject() as? URL {
            targetURLs.append(fileURL)
        }
        
        for fileURL in targetURLs {
            guard supportedExtensions.contains(fileURL.pathExtension.lowercased()) else { continue }
            
            let asset = AVURLAsset(url: fileURL)
            let durationValue = try? await asset.load(.duration)
            var durationSeconds = CMTimeGetSeconds(durationValue ?? .zero)
            if durationSeconds.isNaN || durationSeconds <= 0 {
                durationSeconds = 180.0
            }
            
            // Bỏ qua các hiệu ứng âm thanh quá ngắn (< 3 giây)
            if durationSeconds > 0 && durationSeconds < 3.0 { continue }
            
            var title = fileURL.deletingPathExtension().lastPathComponent
            var artist = "Không xác định"
            var album = "Tệp ngoại tuyến"
            var artworkURL: URL? = nil
            
            if let metadata = try? await asset.load(.commonMetadata) {
                for item in metadata {
                    guard let commonKey = item.commonKey?.rawValue else { continue }
                    
                    if commonKey == "title", let value = try? await item.load(.stringValue), !value.isEmpty {
                        title = value
                    } else if commonKey == "artist", let value = try? await item.load(.stringValue), !value.isEmpty {
                        artist = value
                    } else if commonKey == "albumName", let value = try? await item.load(.stringValue), !value.isEmpty {
                        album = value
                    } else if commonKey == AVMetadataKey.commonKeyArtwork.rawValue || commonKey == "artwork" {
                        if let artData = try? await item.load(.dataValue) {
                            artworkURL = saveArtworkToCache(data: artData, id: fileURL.lastPathComponent)
                        }
                    }
                }
            }
            
            let trackNumber = await extractTrackNumber(from: asset)

            let song = Song(
                id: fileURL.path,
                title: title,
                artist: artist,
                album: album,
                duration: durationSeconds,
                fileURL: fileURL,
                artworkURL: artworkURL,
                trackNumber: trackNumber
            )
            songs.append(song)
        }
        
        return songs
    }
    
    // MARK: - 4. Quét nhạc từ Thư viện Apple Music của máy (MPMediaQuery)
    public func scanNativeMediaLibrary() async -> [Song] {
        var songs: [Song] = []
        
        let isAuthorized = await requestMediaPermissionIfNeeded()
        guard isAuthorized else {
            print("Chưa được cấp quyền truy cập Apple Media Library.")
            return songs
        }
        
        let query = MPMediaQuery.songs()
        guard let items = query.items else { return songs }
        
        for item in items {
            // Chỉ lấy các bài hát ngoại tuyến có assetURL phát được
            guard let url = item.assetURL else { continue }
            
            var artworkURL: URL? = nil
            if let artwork = item.artwork,
               let img = artwork.image(at: CGSize(width: 400, height: 400)),
               let data = img.jpegData(compressionQuality: 0.8) {
                artworkURL = saveArtworkToCache(data: data, id: "media_\(item.persistentID)")
            }
            
            let trackNum = item.albumTrackNumber > 0 ? item.albumTrackNumber : nil
            let song = Song(
                id: String(item.persistentID),
                title: item.title ?? "Không tên",
                artist: item.artist ?? "Không xác định",
                album: item.albumTitle ?? "Không xác định",
                duration: item.playbackDuration > 0 ? item.playbackDuration : 180.0,
                fileURL: url,
                artworkURL: artworkURL,
                trackNumber: trackNum
            )
            songs.append(song)
        }
        
        return songs
    }
}
