package com.apple.android.music.data.local.room

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import com.apple.android.music.data.local.room.dao.AlbumDao
import com.apple.android.music.data.local.room.dao.ArtistDao
import com.apple.android.music.data.local.room.dao.PlaybackActivityDao
import com.apple.android.music.data.local.room.dao.PlaylistDao
import com.apple.android.music.data.local.room.dao.SongDao
import com.apple.android.music.data.local.room.entity.AlbumEntity
import com.apple.android.music.data.local.room.entity.ArtistEntity
import com.apple.android.music.data.local.room.entity.PlaybackActivityEntity
import com.apple.android.music.data.local.room.entity.PlaylistEntity
import com.apple.android.music.data.local.room.entity.PlaylistSongEntity
import com.apple.android.music.data.local.room.entity.SongEntity

/**
 * Room database for the music player app
 */
@Database(
    entities = [
        PlaylistEntity::class, 
        PlaylistSongEntity::class,
        SongEntity::class,
        AlbumEntity::class,
        ArtistEntity::class,
        PlaybackActivityEntity::class
    ],
    version = 4,
    exportSchema = false
)
abstract class MusicDatabase : RoomDatabase() {
    abstract fun playlistDao(): PlaylistDao
    abstract fun songDao(): SongDao
    abstract fun albumDao(): AlbumDao
    abstract fun artistDao(): ArtistDao
    abstract fun playbackActivityDao(): PlaybackActivityDao
    
    companion object {
        const val DATABASE_NAME = "music_player_db"

        val MIGRATION_3_4 = object : Migration(3, 4) {
            override fun migrate(db: SupportSQLiteDatabase) {
                db.execSQL("ALTER TABLE songs ADD COLUMN trackNumber INTEGER DEFAULT NULL")
            }
        }
    }
}
