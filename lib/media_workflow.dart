part of 'main.dart';

const _media = MethodChannel('englishbd.video_compressor/media');

class _DeviceClip {
  const _DeviceClip(
    this.uri,
    this.name,
    this.bytes,
    this.durationMs,
    this.width,
    this.height, {
    this.hasAudio = false,
    this.thumbnail,
  });

  factory _DeviceClip.fromMap(Map<Object?, Object?> data) => _DeviceClip(
    data['uri']! as String,
    data['name']! as String,
    data['bytes']! as int,
    data['durationMs']! as int,
    data['width']! as int,
    data['height']! as int,
    hasAudio: data['hasAudio'] == true,
    thumbnail: data['thumbnail'] as Uint8List?,
  );

  final String uri;
  final String name;
  final int bytes;
  final int durationMs;
  final int width;
  final int height;
  final bool hasAudio;
  final Uint8List? thumbnail;

  String get details =>
      '$width × $height · ${_mediaTime(durationMs)} · ${_fileSize(bytes)}';
}

class _DeviceExport {
  const _DeviceExport(this.clip, this.id, this.bytes);
  factory _DeviceExport.fromHistory(Map<Object?, Object?> data) =>
      _DeviceExport(
        _DeviceClip(
          '',
          data['name']! as String,
          data['inputBytes']! as int,
          data['durationMs']! as int,
          data['width']! as int,
          data['height']! as int,
        ),
        data['id']! as String,
        data['bytes']! as int,
      );

  final _DeviceClip clip;
  final String id;
  final int bytes;

  String get name =>
      '${clip.name.replaceFirst(RegExp(r'\.[^.]+$'), '')}-compressed.mp4';
}

String _mediaTime(int milliseconds) {
  final seconds = milliseconds ~/ 1000;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

String _fileSize(int bytes) => bytes <= 0
    ? 'Size unavailable'
    : bytes < 1000000
    ? '${(bytes / 1000).toStringAsFixed(1)} KB'
    : '${(bytes / 1000000).toStringAsFixed(1)} MB';
