package com.apple.android.music.util

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class TrackNumberParserTest {

    @Test
    fun parse_handlesSimpleAndTotalFormats() {
        assertEquals(1, TrackNumberParser.parse("1"))
        assertEquals(5, TrackNumberParser.parse("05"))
        assertEquals(102, TrackNumberParser.parse("102"))
        assertEquals(102, TrackNumberParser.parse("102/120"))
        assertEquals(3, TrackNumberParser.parse(" 03 / 12 "))
        assertEquals(1050, TrackNumberParser.parse("1050"))
    }

    @Test
    fun parse_returnsNullForInvalidOrNonPositiveValues() {
        assertNull(TrackNumberParser.parse(null))
        assertNull(TrackNumberParser.parse(""))
        assertNull(TrackNumberParser.parse("   "))
        assertNull(TrackNumberParser.parse("0"))
        assertNull(TrackNumberParser.parse("0/12"))
        assertNull(TrackNumberParser.parse("-5"))
        assertNull(TrackNumberParser.parse("abc"))
    }

    @Test
    fun fromMediaStore_prefersCdTrackNumberOverLegacyTrack() {
        assertEquals(1005, TrackNumberParser.fromMediaStore(mediaStoreTrack = 1005, cdTrackNumber = "1005/1200"))
        assertEquals(102, TrackNumberParser.fromMediaStore(mediaStoreTrack = 0, cdTrackNumber = "102"))
    }

    @Test
    fun fromMediaStore_decodesLegacyDiscTrackFormat() {
        assertEquals(5, TrackNumberParser.fromMediaStore(mediaStoreTrack = 1005, cdTrackNumber = null))
        assertEquals(12, TrackNumberParser.fromMediaStore(mediaStoreTrack = 2012, cdTrackNumber = null))
        assertEquals(102, TrackNumberParser.fromMediaStore(mediaStoreTrack = 102, cdTrackNumber = null))
        assertNull(TrackNumberParser.fromMediaStore(mediaStoreTrack = 0, cdTrackNumber = null))
        assertNull(TrackNumberParser.fromMediaStore(mediaStoreTrack = null, cdTrackNumber = null))
    }
}
