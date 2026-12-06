import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import '../data/models.dart';

/// Audio playback for the Surah, verse by verse, by the chosen reciter.
/// The [AudioService] abstraction keeps widget tests independent
/// of real audio; [RealAudioService] uses audioplayers, [FakeAudioService]
/// is used in tests.
///
/// Reciters with no per-ayah files (Khaled Al-Jalil, Hassan Saleh) play
/// the full surah: [playAyah] falls back to the full-surah file and
/// [isFullSurahMode] is true (no auto-advance, no per-ayah jumping).
abstract class AudioService {
  Stream<int?> get currentAyah;
  Stream<bool> get isPlaying;
  Stream<bool> get isDownloading;
  Stream<Reciter> get reciterChanged;
  int get current;
  bool get repeatOne;
  double get speed;
  Reciter get reciter;
  bool get isFullSurahMode;
  Future<void> setReciter(Reciter reciter);
  Future<void> playAyah(int n);
  Future<void> playFullSurah();
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> next();
  Future<void> previous();
  Future<void> setSpeed(double value);
  Future<void> toggleRepeat();
  Future<bool> downloadFullSurah();
  Future<bool> get isFullSurahDownloaded;
  void dispose();
}

class RealAudioService implements AudioService {
  final AudioPlayer _player = AudioPlayer();
  final _currentAyah = StreamController<int?>.broadcast();
  final _isPlaying = StreamController<bool>.broadcast();
  final _isDownloading = StreamController<bool>.broadcast();
  final _reciterChanged = StreamController<Reciter>.broadcast();
  int _current = 0;
  bool _repeatOne = false;
  double _speed = 1.0;
  bool _disposed = false;
  bool _fullSurahMode = false;
  Reciter _reciter = reciters.first;

  RealAudioService() {
    _player.onPlayerComplete.listen((_) {
      if (_disposed) return;
      if (_fullSurahMode) {
        // Full-surah playback: stop at the end, no auto-advance.
        _isPlaying.add(false);
        _currentAyah.add(null);
        _current = 0;
        _fullSurahMode = false;
        return;
      }
      if (_repeatOne && _current > 0) {
        playAyah(_current);
      } else if (_current > 0 && _current < 110) {
        playAyah(_current + 1); // auto-advance, verse by verse
      } else {
        _isPlaying.add(false);
        _currentAyah.add(null);
        _current = 0;
      }
    });
    _player.onPlayerStateChanged.listen((s) {
      if (!_disposed) _isPlaying.add(s == PlayerState.playing);
    });
  }

  @override
  Stream<int?> get currentAyah => _currentAyah.stream;
  @override
  Stream<bool> get isPlaying => _isPlaying.stream;
  @override
  Stream<bool> get isDownloading => _isDownloading.stream;
  @override
  Stream<Reciter> get reciterChanged => _reciterChanged.stream;
  @override
  int get current => _current;
  @override
  bool get repeatOne => _repeatOne;
  @override
  double get speed => _speed;
  @override
  Reciter get reciter => _reciter;
  @override
  bool get isFullSurahMode => _fullSurahMode;

  @override
  Future<void> setReciter(Reciter reciter) async {
    if (reciter.id == _reciter.id) return;
    await stop();
    _reciter = reciter;
    _reciterChanged.add(reciter);
  }

  Future<void> _playUrl(String url, {required int ayah}) async {
    try {
      await _player.setPlaybackRate(_speed);
      await _player.play(UrlSource(url));
      _current = ayah;
      _currentAyah.add(ayah);
    } catch (_) {
      // Fall back to the reciter's full-surah file if a per-ayah file fails.
      if (ayah > 0 && !_fullSurahMode) {
        _fullSurahMode = true;
        await _playUrl(_reciter.fullSurahUrl, ayah: ayah);
      }
    }
  }

  @override
  Future<void> playAyah(int n) async {
    if (!_reciter.hasPerAyah) {
      // Full-surah-only reciter: play the whole surah, honestly labelled.
      await playFullSurah();
      return;
    }
    _fullSurahMode = false;
    final local = await _localAyahFile(n);
    if (local != null) {
      await _playUrl(local.path, ayah: n);
    } else {
      await _playUrl(_reciter.ayahUrl(n), ayah: n);
    }
  }

  @override
  Future<void> playFullSurah() async {
    _fullSurahMode = true;
    final local = await _localFullFile();
    await _playUrl(local?.path ?? _reciter.fullSurahUrl, ayah: 1);
  }

  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> resume() => _player.resume();
  @override
  Future<void> stop() async {
    await _player.stop();
    _current = 0;
    _fullSurahMode = false;
    _currentAyah.add(null);
  }

  @override
  Future<void> next() async {
    if (_fullSurahMode) return;
    if (_current > 0 && _current < 110) await playAyah(_current + 1);
  }

  @override
  Future<void> previous() async {
    if (_fullSurahMode) return;
    if (_current > 1) await playAyah(_current - 1);
  }

  @override
  Future<void> setSpeed(double value) async {
    _speed = value;
    await _player.setPlaybackRate(value);
  }

  @override
  Future<void> toggleRepeat() async {
    _repeatOne = !_repeatOne;
  }

  Future<Directory> _docs() async => getApplicationDocumentsDirectory();

  Future<File> _fullFile() async =>
      File('${(await _docs()).path}/kahf_full_${_reciter.id}.mp3');

  Future<File?> _localFullFile() async {
    final f = await _fullFile();
    return await f.exists() ? f : null;
  }

  Future<File?> _localAyahFile(int n) async {
    final f = File(
        '${(await _docs()).path}/kahf_${_reciter.id}_ayah_${n.toString().padLeft(3, '0')}.mp3');
    return await f.exists() ? f : null;
  }

  @override
  Future<bool> get isFullSurahDownloaded async =>
      await (await _fullFile()).exists();

  @override
  Future<bool> downloadFullSurah() async {
    _isDownloading.add(true);
    try {
      final client = HttpClient();
      final urls = [
        _reciter.fullSurahUrl,
        if (_reciter.fullSurahFallback != null) _reciter.fullSurahFallback!,
      ];
      for (final url in urls) {
        try {
          final req = await client.getUrl(Uri.parse(url));
          final res = await req.close();
          if (res.statusCode == 200) {
            await res.pipe((await _fullFile()).openWrite());
            client.close();
            return true;
          }
        } catch (_) {
          continue;
        }
      }
      client.close();
      return false;
    } catch (_) {
      return false;
    } finally {
      _isDownloading.add(false);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _player.dispose();
    _currentAyah.close();
    _isPlaying.close();
    _isDownloading.close();
    _reciterChanged.close();
  }
}

/// Test double: no real audio, records calls and emits the same streams.
class FakeAudioService implements AudioService {
  final _currentAyah = StreamController<int?>.broadcast();
  final _isPlaying = StreamController<bool>.broadcast();
  final _isDownloading = StreamController<bool>.broadcast();
  final _reciterChanged = StreamController<Reciter>.broadcast();
  int _current = 0;
  bool _repeatOne = false;
  double _speed = 1.0;
  bool _fullSurahMode = false;
  Reciter _reciter = reciters.first;
  final List<int> playedAyahs = [];
  int playedFullSurahCount = 0;

  @override
  Stream<int?> get currentAyah => _currentAyah.stream;
  @override
  Stream<bool> get isPlaying => _isPlaying.stream;
  @override
  Stream<bool> get isDownloading => _isDownloading.stream;
  @override
  Stream<Reciter> get reciterChanged => _reciterChanged.stream;
  @override
  int get current => _current;
  @override
  bool get repeatOne => _repeatOne;
  @override
  double get speed => _speed;
  @override
  Reciter get reciter => _reciter;
  @override
  bool get isFullSurahMode => _fullSurahMode;

  @override
  Future<void> setReciter(Reciter reciter) async {
    _reciter = reciter;
    _fullSurahMode = false;
    _current = 0;
    _currentAyah.add(null);
    _reciterChanged.add(reciter);
  }

  @override
  Future<void> playAyah(int n) async {
    if (!_reciter.hasPerAyah) {
      await playFullSurah();
      return;
    }
    _fullSurahMode = false;
    playedAyahs.add(n);
    _current = n;
    _currentAyah.add(n);
    _isPlaying.add(true);
  }

  @override
  Future<void> playFullSurah() async {
    _fullSurahMode = true;
    playedFullSurahCount++;
    _current = 1;
    _currentAyah.add(1);
    _isPlaying.add(true);
  }

  @override
  Future<void> pause() async => _isPlaying.add(false);
  @override
  Future<void> resume() async => _isPlaying.add(true);
  @override
  Future<void> stop() async {
    _current = 0;
    _fullSurahMode = false;
    _currentAyah.add(null);
    _isPlaying.add(false);
  }

  @override
  Future<void> next() async {
    if (_fullSurahMode) return;
    if (_current > 0 && _current < 110) await playAyah(_current + 1);
  }

  @override
  Future<void> previous() async {
    if (_fullSurahMode) return;
    if (_current > 1) await playAyah(_current - 1);
  }

  @override
  Future<void> setSpeed(double value) async => _speed = value;
  @override
  Future<void> toggleRepeat() async => _repeatOne = !_repeatOne;
  @override
  Future<bool> downloadFullSurah() async => true;
  @override
  Future<bool> get isFullSurahDownloaded async => false;
  @override
  void dispose() {
    _currentAyah.close();
    _isPlaying.close();
    _isDownloading.close();
    _reciterChanged.close();
  }
}
