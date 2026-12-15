package com.apple.android.music.domain.model

/**
 * Sorting options for the Songs library screen.
 * Defaults to [TRACK_ASC] (ID3 Track Number ascending).
 */
enum class SongSortOrder(
    val displayName: String,
    val shortLabel: String
) {
    TRACK_ASC("Track ID (Tăng dần)", "Track ↑"),
    TRACK_DESC("Track ID (Giảm dần)", "Track ↓"),
    TITLE_ASC("Tên bài hát (A → Z)", "Tên A-Z"),
    TITLE_DESC("Tên bài hát (Z → A)", "Tên Z-A"),
    ARTIST_ASC("Nghệ sĩ (A → Z)", "Nghệ sĩ"),
    DURATION_DESC("Thời lượng (Dài → Ngắn)", "Dài nhất"),
    DURATION_ASC("Thời lượng (Ngắn → Dài)", "Ngắn nhất");

    fun sort(songs: List<Song>): List<Song> = sortBy(
        items = songs,
        title = { it.title },
        artist = { it.artist },
        duration = { it.duration },
        trackNumber = { it.trackNumber }
    )

    fun <T> sortBy(
        items: List<T>,
        title: (T) -> String,
        artist: (T) -> String,
        duration: (T) -> Long,
        trackNumber: (T) -> Int?
    ): List<T> {
        return when (this) {
            TRACK_ASC -> items.sortedWith(
                compareBy<T>(
                    { trackNumber(it) == null || (trackNumber(it) ?: 0) <= 0 },
                    { trackNumber(it) ?: Int.MAX_VALUE },
                    { title(it).lowercase() }
                )
            )
            TRACK_DESC -> items.sortedWith(
                compareBy<T> { trackNumber(it) == null || (trackNumber(it) ?: 0) <= 0 }
                    .thenByDescending { trackNumber(it) ?: Int.MIN_VALUE }
                    .thenBy { title(it).lowercase() }
            )
            TITLE_ASC -> items.sortedWith(
                compareBy<T>(
                    { title(it).lowercase() },
                    { trackNumber(it) == null || (trackNumber(it) ?: 0) <= 0 },
                    { trackNumber(it) ?: Int.MAX_VALUE }
                )
            )
            TITLE_DESC -> items.sortedWith(
                compareByDescending<T> { title(it).lowercase() }
                    .thenBy { trackNumber(it) == null || (trackNumber(it) ?: 0) <= 0 }
                    .thenBy { trackNumber(it) ?: Int.MAX_VALUE }
            )
            ARTIST_ASC -> items.sortedWith(
                compareBy<T>(
                    { artist(it).lowercase() },
                    { trackNumber(it) == null || (trackNumber(it) ?: 0) <= 0 },
                    { trackNumber(it) ?: Int.MAX_VALUE },
                    { title(it).lowercase() }
                )
            )
            DURATION_DESC -> items.sortedWith(
                compareByDescending<T> { duration(it) }
                    .thenBy { title(it).lowercase() }
            )
            DURATION_ASC -> items.sortedWith(
                compareBy<T> { duration(it) }
                    .thenBy { title(it).lowercase() }
            )
        }
    }

    companion object {
        val DEFAULT: SongSortOrder = TRACK_ASC

        fun fromNameOrDefault(raw: String?): SongSortOrder {
            if (raw.isNullOrBlank()) return DEFAULT
            return entries.firstOrNull { it.name == raw } ?: DEFAULT
        }
    }
}
