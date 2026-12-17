#pragma once

#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>

// Media player with placeholder catalogue (no real audio integration).
// Playback position advances on a timer so progress, track changes and
// repeat / shuffle behave like a real player.
class MediaViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QStringList sources READ sources CONSTANT)
    Q_PROPERTY(QString source READ source NOTIFY sourceChanged)
    Q_PROPERTY(QVariantList tracks READ tracks CONSTANT)
    Q_PROPERTY(QVariantList stations READ stations CONSTANT)
    Q_PROPERTY(int currentIndex READ currentIndex NOTIFY trackChanged)
    Q_PROPERTY(QVariantMap currentTrack READ currentTrack NOTIFY trackChanged)
    Q_PROPERTY(int stationIndex READ stationIndex NOTIFY trackChanged)
    Q_PROPERTY(bool isRadio READ isRadio NOTIFY sourceChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged)
    Q_PROPERTY(int position READ position NOTIFY positionChanged)
    Q_PROPERTY(int duration READ duration NOTIFY trackChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(bool muted READ muted WRITE setMuted NOTIFY volumeChanged)
    Q_PROPERTY(bool shuffle MEMBER m_shuffle NOTIFY modesChanged)
    Q_PROPERTY(int repeatMode MEMBER m_repeatMode NOTIFY modesChanged) // 0 off, 1 all, 2 one

public:
    explicit MediaViewModel(QObject *parent = nullptr);

    QStringList sources() const;
    QString source() const { return m_source; }
    QVariantList tracks() const { return m_tracks; }
    QVariantList stations() const { return m_stations; }
    int currentIndex() const { return m_index; }
    QVariantMap currentTrack() const;
    int stationIndex() const { return m_stationIndex; }
    bool isRadio() const { return m_source == QLatin1String("FM Radio"); }
    bool playing() const { return m_playing; }
    int position() const { return m_position; }
    int duration() const;
    int volume() const { return m_volume; }
    void setVolume(int volume);
    bool muted() const { return m_muted; }
    void setMuted(bool muted);

    Q_INVOKABLE void togglePlay();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void seek(int seconds);
    Q_INVOKABLE void playTrack(int index);
    Q_INVOKABLE void tuneStation(int index);
    Q_INVOKABLE void setSource(const QString &source);
    Q_INVOKABLE void cycleRepeat();
    Q_INVOKABLE QString formatTime(int seconds) const;

signals:
    void sourceChanged();
    void trackChanged();
    void playingChanged();
    void positionChanged();
    void volumeChanged();
    void modesChanged();

private:
    void tick();
    void changeTrack(int index, bool keepPlaying);

    QTimer m_timer;
    QVariantList m_tracks;
    QVariantList m_stations;
    QString m_source = QStringLiteral("Streaming");
    int m_index = 0;
    int m_stationIndex = 2;
    bool m_playing = true;
    int m_position = 42;
    int m_volume = 38;
    bool m_muted = false;
    bool m_shuffle = false;
    int m_repeatMode = 1;
};
