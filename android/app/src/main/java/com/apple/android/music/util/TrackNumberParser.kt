package com.apple.android.music.util

/**
 * Pure Kotlin helper for parsing ID3 / MediaStore track numbers cleanly.
 * Supports formats such as "102", "102/120", "05/12", and MediaStore TRACK integers.
 */
object TrackNumberParser {

    /**
     * Parses raw metadata strings like "102", "102/120", "01/10" into a positive integer.
     * Returns null for invalid, empty, or non-positive values.
     */
    fun parse(raw: String?): Int? {
        if (raw.isNullOrBlank()) return null
        val numberPart = raw.substringBefore("/").trim()
        val parsed = numberPart.toIntOrNull() ?: return null
        return if (parsed > 0) parsed else null
    }

    /**
     * Resolves track number from Android MediaStore fields.
     * Prefers [cdTrackNumber] (API 30+, exact string e.g. "102/120" or "1005"),
     * and falls back to legacy [mediaStoreTrack] (DTTT encoding where disc*1000 + track).
     */
    fun fromMediaStore(
        mediaStoreTrack: Int?,
        cdTrackNumber: String? = null
    ): Int? {
        parse(cdTrackNumber)?.let { return it }
        val legacy = mediaStoreTrack ?: return null
        if (legacy <= 0) return null
        return if (legacy >= 1000) {
            val decoded = legacy % 1000
            if (decoded > 0) decoded else legacy
        } else {
            legacy
        }
    }
}
