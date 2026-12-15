package com.apple.android.music.domain.model

import android.net.Uri

/**
 * Domain model representing a song/track
 */
data class Song(
    val id: Long,
    val title: String,
    val artist: String,
    val album: String,
    val duration: Long,
    val uri: Uri,
    val albumId: Long,
    val albumArtUri: Uri?,
    val trackNumber: Int? = null
) {
    val durationFormatted: String
        get() {
            val minutes = (duration / 1000) / 60
            val seconds = (duration / 1000) % 60
            return String.format("%d:%02d", minutes, seconds)
        }
}
