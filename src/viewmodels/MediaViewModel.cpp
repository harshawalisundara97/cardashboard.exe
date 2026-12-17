#include "MediaViewModel.h"

#include <QRandomGenerator>
#include <algorithm>

namespace {
QVariantMap track(const char *title, const char *artist, const char *album, int seconds,
                  const char *colorA, const char *colorB)
{
    return {
        { QStringLiteral("title"), QString::fromUtf8(title) },
        { QStringLiteral("artist"), QString::fromUtf8(artist) },
        { QStringLiteral("album"), QString::fromUtf8(album) },
        { QStringLiteral("duration"), seconds },
        { QStringLiteral("colorA"), QString::fromLatin1(colorA) },
        { QStringLiteral("colorB"), QString::fromLatin1(colorB) },
    };
}

QVariantMap station(double frequency, const char *name, const char *genre, const char *colorA, const char *colorB)
{
    return {
        { QStringLiteral("frequency"), frequency },
        { QStringLiteral("name"), QString::fromUtf8(name) },
        { QStringLiteral("genre"), QString::fromUtf8(genre) },
        { QStringLiteral("colorA"), QString::fromLatin1(colorA) },
        { QStringLiteral("colorB"), QString::fromLatin1(colorB) },
    };
}
}

MediaViewModel::MediaViewModel(QObject *parent)
    : QObject(parent)
{
    // Placeholder catalogue: fictional artists and titles, generated artwork.
    m_tracks = {
        track("Midnight Circuit", "Aurora Lane", "Electric Avenues", 214, "#FF6B6B", "#5B2A86"),
        track("Glass Horizon", "The Quiet Engines", "Coastline", 247, "#36D1DC", "#5B86E5"),
        track("Low Orbit", "Nova Kaye", "Satellites", 198, "#F7971E", "#C0392B"),
        track("Silver Lines", "Halcyon Drive", "Night Transit", 263, "#A8E063", "#1D976C"),
        track("Afterglow Boulevard", "Mira Sol", "Golden Hour", 231, "#F857A6", "#FF5858"),
        track("Northbound", "Echo Valley", "Long Roads", 285, "#4776E6", "#8E54E9"),
        track("Static Bloom", "Velvet Arcade", "Neon Garden", 192, "#11998E", "#38EF7D"),
        track("Tidal Lights", "Aurora Lane", "Electric Avenues", 239, "#FC466B", "#3F5EFB"),
    };
    m_stations = {
        station(88.4, "Coast FM", "Pop & Hits", "#FF9966", "#FF5E62"),
        station(91.2, "Jazz Lounge", "Smooth Jazz", "#C79081", "#5D4157"),
        station(94.7, "Metro Drive", "Talk & Traffic", "#56CCF2", "#2F80ED"),
        station(98.1, "Pulse 98", "Electronic", "#B24592", "#F15F79"),
        station(101.6, "Classic Air", "Classical", "#E0C3FC", "#8EC5FC"),
        station(105.3, "Indie Wave", "Alternative", "#43E97B", "#38F9D7"),
    };
    m_timer.setInterval(1000);
    connect(&m_timer, &QTimer::timeout, this, &MediaViewModel::tick);
    m_timer.start();
}

QStringList MediaViewModel::sources() const
{
    return { QStringLiteral("Streaming"), QStringLiteral("Bluetooth"), QStringLiteral("FM Radio"), QStringLiteral("USB") };
}

QVariantMap MediaViewModel::currentTrack() const
{
    if (isRadio())
        return m_stations.value(m_stationIndex).toMap();
    return m_tracks.value(m_index).toMap();
}

int MediaViewModel::duration() const
{
    return isRadio() ? 0 : m_tracks.value(m_index).toMap().value(QStringLiteral("duration")).toInt();
}

void MediaViewModel::setVolume(int volume)
{
    volume = std::clamp(volume, 0, 100);
    if (volume == m_volume && !m_muted)
        return;
    m_volume = volume;
    m_muted = false;
    emit volumeChanged();
}

void MediaViewModel::setMuted(bool muted)
{
    if (muted == m_muted)
        return;
    m_muted = muted;
    emit volumeChanged();
}

void MediaViewModel::togglePlay()
{
    m_playing = !m_playing;
    emit playingChanged();
}

void MediaViewModel::changeTrack(int index, bool keepPlaying)
{
    const int count = int(m_tracks.size());
    m_index = (index % count + count) % count;
    m_position = 0;
    if (keepPlaying && !m_playing) {
        m_playing = true;
        emit playingChanged();
    }
    emit trackChanged();
    emit positionChanged();
}

void MediaViewModel::next()
{
    if (isRadio()) {
        tuneStation((m_stationIndex + 1) % int(m_stations.size()));
        return;
    }
    if (m_shuffle && m_tracks.size() > 1) {
        int candidate = m_index;
        while (candidate == m_index)
            candidate = QRandomGenerator::global()->bounded(int(m_tracks.size()));
        changeTrack(candidate, true);
    } else {
        changeTrack(m_index + 1, true);
    }
}

void MediaViewModel::previous()
{
    if (isRadio()) {
        tuneStation((m_stationIndex - 1 + int(m_stations.size())) % int(m_stations.size()));
        return;
    }
    // Like most players: restart the track unless we are near its start.
    if (m_position > 3) {
        seek(0);
        return;
    }
    changeTrack(m_index - 1, true);
}

void MediaViewModel::seek(int seconds)
{
    m_position = std::clamp(seconds, 0, duration());
    emit positionChanged();
}

void MediaViewModel::playTrack(int index)
{
    if (isRadio())
        setSource(QStringLiteral("Streaming"));
    changeTrack(index, true);
}

void MediaViewModel::tuneStation(int index)
{
    if (index < 0 || index >= m_stations.size())
        return;
    m_stationIndex = index;
    if (!m_playing) {
        m_playing = true;
        emit playingChanged();
    }
    emit trackChanged();
}

void MediaViewModel::setSource(const QString &source)
{
    if (!sources().contains(source) || source == m_source)
        return;
    m_source = source;
    m_position = 0;
    emit sourceChanged();
    emit trackChanged();
    emit positionChanged();
}

void MediaViewModel::cycleRepeat()
{
    m_repeatMode = (m_repeatMode + 1) % 3;
    emit modesChanged();
}

QString MediaViewModel::formatTime(int seconds) const
{
    return QStringLiteral("%1:%2").arg(seconds / 60).arg(seconds % 60, 2, 10, QLatin1Char('0'));
}

void MediaViewModel::tick()
{
    if (!m_playing || isRadio())
        return;
    if (m_position + 1 < duration()) {
        ++m_position;
        emit positionChanged();
        return;
    }
    if (m_repeatMode == 2) {
        seek(0);
    } else if (m_repeatMode == 0 && !m_shuffle && m_index == m_tracks.size() - 1) {
        m_playing = false;
        changeTrack(0, false);
        emit playingChanged();
    } else {
        next();
    }
}
