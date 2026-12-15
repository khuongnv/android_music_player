package com.apple.android.music.domain.model

import org.junit.Assert.assertEquals
import org.junit.Test

class SongSortOrderTest {

    private data class FakeTrack(
        val id: Long,
        val title: String,
        val artist: String,
        val duration: Long,
        val trackNumber: Int?
    )

    private val sample = listOf(
        FakeTrack(1, "Tap 102 - Van Dich", "Halazy Audio", 180_000, 102),
        FakeTrack(2, "Tap 2 - Khoi Dau", "Halazy Audio", 240_000, 2),
        FakeTrack(3, "Tap 10 - Thuc Tinh", "Alpha Voice", 120_000, 10),
        FakeTrack(4, "B - No Track", "Beta Artist", 300_000, null),
        FakeTrack(5, "A - Zero Track", "Beta Artist", 90_000, 0)
    )

    private fun sortIds(order: SongSortOrder): List<Long> =
        order.sortBy(
            items = sample,
            title = { it.title },
            artist = { it.artist },
            duration = { it.duration },
            trackNumber = { it.trackNumber }
        ).map { it.id }

    @Test
    fun defaultOrder_isTrackAsc() {
        assertEquals(SongSortOrder.TRACK_ASC, SongSortOrder.DEFAULT)
        assertEquals(SongSortOrder.TRACK_ASC, SongSortOrder.fromNameOrDefault(null))
        assertEquals(SongSortOrder.TRACK_ASC, SongSortOrder.fromNameOrDefault("INVALID"))
        assertEquals(SongSortOrder.TITLE_DESC, SongSortOrder.fromNameOrDefault("TITLE_DESC"))
    }

    @Test
    fun trackAsc_ordersNumericallyAndPutsMissingAtBottom() {
        // Expected: track 2 (id=2), track 10 (id=3), track 102 (id=1), then missing sorted by title: A (id=5), B (id=4)
        assertEquals(listOf(2L, 3L, 1L, 5L, 4L), sortIds(SongSortOrder.TRACK_ASC))
    }

    @Test
    fun trackDesc_ordersNumericallyDescendingAndKeepsMissingAtBottom() {
        // Expected: track 102 (id=1), track 10 (id=3), track 2 (id=2), then missing sorted by title: A (id=5), B (id=4)
        assertEquals(listOf(1L, 3L, 2L, 5L, 4L), sortIds(SongSortOrder.TRACK_DESC))
    }

    @Test
    fun titleAscAndDesc_sortAlphabetically() {
        assertEquals(listOf(5L, 4L, 3L, 1L, 2L), sortIds(SongSortOrder.TITLE_ASC))
        assertEquals(listOf(2L, 1L, 3L, 4L, 5L), sortIds(SongSortOrder.TITLE_DESC))
    }

    @Test
    fun artistAsc_groupsByArtistThenTrackThenTitle() {
        // Alpha Voice (id=3), Beta Artist (id=5 A, id=4 B), Halazy Audio (id=2 track 2, id=1 track 102)
        assertEquals(listOf(3L, 5L, 4L, 2L, 1L), sortIds(SongSortOrder.ARTIST_ASC))
    }

    @Test
    fun durationDescAndAsc_sortByLength() {
        assertEquals(listOf(4L, 2L, 1L, 3L, 5L), sortIds(SongSortOrder.DURATION_DESC))
        assertEquals(listOf(5L, 3L, 1L, 2L, 4L), sortIds(SongSortOrder.DURATION_ASC))
    }
}
