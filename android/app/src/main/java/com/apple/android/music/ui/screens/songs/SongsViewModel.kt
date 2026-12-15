package com.apple.android.music.ui.screens.songs

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.apple.android.music.domain.model.Song
import com.apple.android.music.domain.model.SongSortOrder
import com.apple.android.music.domain.repository.SettingsRepository
import com.apple.android.music.domain.usecase.GetSongsUseCase
import com.apple.android.music.player.MusicServiceConnection
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class SongsViewModel @Inject constructor(
    getSongsUseCase: GetSongsUseCase,
    private val settingsRepository: SettingsRepository,
    private val musicServiceConnection: MusicServiceConnection
) : ViewModel() {

    private val _searchQuery = MutableStateFlow("")

    val songsState: StateFlow<SongsUiState> = combine(
        getSongsUseCase(),
        settingsRepository.songSortOrder,
        _searchQuery
    ) { songs, sortOrder, query ->
        val filtered = if (query.isEmpty()) songs else {
            songs.filter {
                it.title.contains(query, ignoreCase = true) ||
                it.artist.contains(query, ignoreCase = true) ||
                (it.trackNumber?.toString()?.contains(query) == true)
            }
        }
        val sorted = sortOrder.sort(filtered)
        SongsUiState(
            songs = sorted,
            sortOrder = sortOrder,
            isLoading = false
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = SongsUiState(isLoading = true)
    )

    val currentSong = musicServiceConnection.currentSong
    val isPlaying = musicServiceConnection.isPlaying

    fun setSortOrder(order: SongSortOrder) {
        viewModelScope.launch {
            settingsRepository.setSongSortOrder(order)
        }
    }

    fun playSong(song: Song) {
        val currentList = songsState.value.songs
        if (currentList.isNotEmpty()) {
            val index = currentList.indexOf(song)
            if (index != -1) {
                musicServiceConnection.playSongs(currentList, index)
            }
        }
    }

    fun shuffleAll() {
        val currentList = songsState.value.songs
        if (currentList.isNotEmpty()) {
            musicServiceConnection.playSongs(currentList.shuffled(), 0)
        }
    }

    fun onSearchQueryChange(query: String) {
        _searchQuery.value = query
    }
}

data class SongsUiState(
    val songs: List<Song> = emptyList(),
    val sortOrder: SongSortOrder = SongSortOrder.DEFAULT,
    val isLoading: Boolean = false
)
