import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/return_code.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/statistics.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'models.dart';

typedef FrameCaptureCallback = Future<CapturedFrame?> Function(int timeMs);

class CapturedFrame {
  final Uint8List bytes;
  final int width;
  final int height;

  const CapturedFrame({
    required this.bytes,
    required this.width,
    required this.height,
  });
}

class ExportCancelled implements Exception {}

enum _Encoder { hardware, software }

class ExportResult {
  final String path;
  final bool savedToGallery;

  const ExportResult({required this.path, required this.savedToGallery});
}

class VideoExporter {
  static const int maxDurationMs = 180000;

  /// Frames are encoded in small batches so a long video never fills the
  /// device's storage with thousands of full-resolution raw frames.
  static const int _segmentFrames = 32;

  Future<ExportResult> export({
    required StudioConfig config,
    required StudioData data,
    required FrameCaptureCallback captureFrame,
    required int quality,
    required int fps,
    required bool Function() isCancelled,
    required void Function(double progress, String status) onProgress,
    bool useHardware = true,
  }) async {
    if (data.verses.isEmpty || data.durationMs <= 0) {
      throw Exception('There are no ayahs to export.');
    }
    if (data.durationMs > maxDurationMs) {
      throw Exception(
        'This selection is longer than 3 minutes. Choose a shorter ayah range for a mobile export.',
      );
    }

    final totalFrames = ((data.durationMs / 1000) * fps)
        .ceil()
        .clamp(1, 100000)
        .toInt();
    final totalSegments = (totalFrames / _segmentFrames).ceil();

    final tempRoot = await getTemporaryDirectory();
    final workDir = Directory(
      '${tempRoot.path}/qs_export_${DateTime.now().millisecondsSinceEpoch}',
    );
    final framesDir = Directory('${workDir.path}/frames');
    await framesDir.create(recursive: true);

    var encoder = useHardware && await _probeHardwareEncoder(workDir)
        ? _Encoder.hardware
        : _Encoder.software;

    var renderedFrames = 0;
    var encodedSegments = 0;
    void report(String status) {
      final renderPart = totalFrames == 0 ? 0.0 : renderedFrames / totalFrames;
      final encodePart = totalSegments == 0
          ? 0.0
          : encodedSegments / totalSegments;
      onProgress(
        0.02 + 0.66 * (renderPart * 0.74 + encodePart * 0.26),
        status,
      );
    }

    try {
      final segments = <File>[];
      var frameIndex = 0;
      var segmentIndex = 0;
      var frameWidth = 0;
      var frameHeight = 0;

      Future<({Directory dir, int index, int count})> renderNext() async {
        final count = (totalFrames - frameIndex)
            .clamp(0, _segmentFrames)
            .toInt();
        final dir = Directory('${framesDir.path}/seg_$segmentIndex');
        await dir.create(recursive: true);
        final rawFile = File('${dir.path}/frames.rgba');
        final sink = rawFile.openWrite();
        final startFrame = frameIndex;
        try {
          for (var i = 0; i < count; i++) {
            if (isCancelled()) throw ExportCancelled();
            final timeMs =
                data.startMs + ((startFrame + i) * 1000 / fps).round();
            final frame = await captureFrame(timeMs);
            if (frame == null) {
              throw Exception('Could not render frame ${startFrame + i + 1}.');
            }
            if (frame.width <= 0 || frame.height <= 0) {
              throw Exception('The preview produced an empty frame.');
            }
            if (frameWidth == 0) {
              frameWidth = frame.width;
              frameHeight = frame.height;
            } else if (frame.width != frameWidth ||
                frame.height != frameHeight) {
              throw Exception('The preview changed size during export.');
            }
            sink.add(frame.bytes);
            frameIndex++;
            renderedFrames++;
            report('Rendering frame $renderedFrames of $totalFrames');
          }
        } finally {
          await sink.flush();
          await sink.close();
        }
        final result = (dir: dir, index: segmentIndex, count: count);
        segmentIndex++;
        return result;
      }

      Future<File> encodeWithFallback(
        ({Directory dir, int index, int count}) segment,
      ) async {
        try {
          return await _encodeSegment(
            workDir: workDir,
            segmentDir: segment.dir,
            index: segment.index,
            count: segment.count,
            width: frameWidth,
            height: frameHeight,
            fps: fps,
            quality: quality,
            encoder: encoder,
            isCancelled: isCancelled,
          );
        } on ExportCancelled {
          rethrow;
        } catch (_) {
          if (encoder == _Encoder.hardware) {
            encoder = _Encoder.software;
            report('Switching to software encoding…');
            return _encodeSegment(
              workDir: workDir,
              segmentDir: segment.dir,
              index: segment.index,
              count: segment.count,
              width: frameWidth,
              height: frameHeight,
              fps: fps,
              quality: quality,
              encoder: _Encoder.software,
              isCancelled: isCancelled,
            );
          }
          rethrow;
        }
      }

      // Render the first scene, then overlap rendering the next scene with
      // encoding the previous one. On phones this cuts export time a lot.
      var next = await renderNext();
      while (true) {
        final current = next;
        final encodeFuture = encodeWithFallback(current);
        final hasMore = frameIndex < totalFrames;
        if (hasMore) {
          next = await renderNext();
        }
        final file = await encodeFuture;
        segments.add(file);
        encodedSegments++;
        report('Encoded scene $encodedSegments of $totalSegments');
        if (!hasMore) break;
      }

      if (isCancelled()) throw ExportCancelled();

      // Join the encoded segments without re-encoding.
      final concatList = File('${workDir.path}/segments.txt');
      await concatList.writeAsString(
        segments.map((s) => "file '${s.path}'").join('\n'),
      );

      final outFile = File('${workDir.path}/quran_studio.mp4');
      final startSec = (data.startMs / 1000).toStringAsFixed(3);
      final durationSec = (data.durationMs / 1000).toStringAsFixed(3);
      final expectsAudio =
          data.audioUrl != null && data.audioUrl!.trim().isNotEmpty;

      onProgress(0.72, 'Preparing the recitation…');
      final audioPath = await _prepareAudio(data, workDir);
      if (isCancelled()) throw ExportCancelled();
      if (expectsAudio && audioPath == null) {
        throw Exception(
          'Could not download the recitation audio. Check your internet '
          'connection and try again.',
        );
      }

      var ok = false;
      if (audioPath != null) {
        // One pass: concat the scenes and mux the recitation together. This
        // avoids writing a separate joined.mp4 before adding audio.
        onProgress(0.76, 'Adding the recitation…');
        ok = await _runFfmpeg(
          [
            '-y',
            '-hide_banner',
            '-loglevel', 'error',
            '-f', 'concat',
            '-safe', '0',
            '-i', concatList.path,
            '-i', audioPath,
            '-filter_complex',
            '[1:a]atrim=start=$startSec:duration=$durationSec,'
                'asetpts=PTS-STARTPTS,apad[a]',
            '-map', '0:v:0',
            '-map', '[a]',
            '-c:v', 'copy',
            '-c:a', 'aac',
            '-b:a', '160k',
            '-ar', '44100',
            '-t', durationSec,
            '-movflags', '+faststart',
            outFile.path,
          ],
          durationMs: data.durationMs,
          isCancelled: isCancelled,
          onProgress: (p) =>
              onProgress(0.76 + 0.2 * p, 'Adding the recitation…'),
        );
        if (!ok && !isCancelled()) {
          throw Exception(
            'The recitation could not be added to the video. Please try again.',
          );
        }
      }

      if (audioPath == null) {
        onProgress(0.9, 'Finalising video…');
        ok = await _runFfmpeg(
          [
            '-y',
            '-hide_banner',
            '-loglevel', 'error',
            '-f', 'concat',
            '-safe', '0',
            '-i', concatList.path,
            '-c', 'copy',
            '-movflags', '+faststart',
            outFile.path,
          ],
          durationMs: data.durationMs,
          isCancelled: isCancelled,
          onProgress: (p) => onProgress(0.9 + 0.06 * p, 'Finalising video…'),
        );
      }

      if (isCancelled()) throw ExportCancelled();
      if (!ok || !await outFile.exists()) {
        throw Exception(
          'Video encoding failed. Try a shorter range or lower quality.',
        );
      }

      final docs = await getApplicationDocumentsDirectory();
      final folder = Directory('${docs.path}/QuranStudio');
      if (!await folder.exists()) await folder.create(recursive: true);
      final stamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '')
          .replaceAll('-', '')
          .split('.')
          .first;
      final finalPath =
          '${folder.path}/Quran_${config.surahId}_${config.verseStart}-${config.verseEnd}_$stamp.mp4';
      await outFile.copy(finalPath);

      var gallery = false;
      try {
        gallery = await Gal.hasAccess(toAlbum: true);
        if (!gallery) gallery = await Gal.requestAccess(toAlbum: true);
        if (gallery) {
          await Gal.putVideo(finalPath, album: 'Quran Studio');
        }
      } catch (_) {
        gallery = false;
      }

      onProgress(1, 'Video ready');
      return ExportResult(path: finalPath, savedToGallery: gallery);
    } finally {
      try {
        if (await workDir.exists()) {
          await workDir.delete(recursive: true);
        }
      } catch (_) {}
    }
  }

  /// Downloads the recitation to a local file so FFmpeg never has to open a
  /// remote URL itself. Some FFmpeg builds have no TLS support, which is why
  /// exports could finish without sound.
  Future<String?> _prepareAudio(StudioData data, Directory workDir) async {
    final audio = data.audioUrl;
    if (audio == null || audio.trim().isEmpty) return null;
    final trimmed = audio.trim();
    if (trimmed.startsWith('file://')) {
      try {
        final path = Uri.parse(trimmed).toFilePath();
        return await File(path).exists() ? path : null;
      } catch (_) {
        return null;
      }
    }
    if (!trimmed.startsWith('http')) {
      return await File(trimmed).exists() ? trimmed : null;
    }

    final file = File('${workDir.path}/recitation.source');
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(trimmed));
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final sink = file.openWrite();
      await response.stream.pipe(sink);
      if (!await file.exists() || await file.length() == 0) return null;
      return file.path;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  Future<File> _encodeSegment({
    required Directory workDir,
    required Directory segmentDir,
    required int index,
    required int count,
    required int width,
    required int height,
    required int fps,
    required int quality,
    required _Encoder encoder,
    required bool Function() isCancelled,
  }) async {
    final segmentFile = File(
      '${workDir.path}/segment_${index.toString().padLeft(3, '0')}.mp4',
    );
    final needsPad = width.isOdd || height.isOdd;
    final ok = await _runFfmpeg(
      [
        '-y',
        '-hide_banner',
        '-loglevel', 'error',
        '-f', 'rawvideo',
        '-pix_fmt', 'rgba',
        '-video_size', '${width}x$height',
        '-framerate', '$fps',
        '-i', '${segmentDir.path}/frames.rgba',
        if (needsPad) ...[
          '-vf', 'pad=ceil(iw/2)*2:ceil(ih/2)*2',
        ],
        ..._encoderArgs(encoder, fps, quality),
        '-r', '$fps',
        segmentFile.path,
      ],
      durationMs: (count * 1000 / fps).round(),
      isCancelled: isCancelled,
      onProgress: (_) {},
    );
    if (!ok) {
      if (isCancelled()) throw ExportCancelled();
      throw Exception(
        'Video encoding failed. Try a shorter range or lower fps.',
      );
    }
    try {
      await segmentDir.delete(recursive: true);
    } catch (_) {}
    return segmentFile;
  }

  List<String> _encoderArgs(_Encoder encoder, int fps, int quality) {
    final gop = fps * 2;
    if (encoder == _Encoder.hardware) {
      final bitrate = switch (quality) {
        >= 2160 => 32000,
        >= 1440 => 14000,
        >= 1080 => 7000,
        _ => 3500,
      };
      return [
        '-c:v', 'h264_mediacodec',
        '-b:v', '${bitrate}k',
        '-pix_fmt', 'yuv420p',
        '-g', '$gop',
        '-bf', '0',
        '-threads', '0',
      ];
    }
    final crf = quality >= 2160 ? 24 : (quality >= 1440 ? 23 : 22);
    return [
      '-c:v', 'libx264',
      '-preset', 'ultrafast',
      '-crf', '$crf',
      '-pix_fmt', 'yuv420p',
      '-g', '$gop',
      '-bf', '0',
      '-threads', '0',
    ];
  }

  /// Tries the device's hardware H.264 encoder once. If the probe fails we
  /// silently fall back to software encoding.
  Future<bool> _probeHardwareEncoder(Directory workDir) async {
    final probe = File('${workDir.path}/hw_probe.mp4');
    try {
      final ok = await _runFfmpeg(
        [
          '-y',
          '-hide_banner',
          '-loglevel', 'error',
          '-f', 'lavfi',
          '-i', 'color=c=black:s=256x256:d=0.3',
          '-c:v', 'h264_mediacodec',
          '-b:v', '500k',
          '-pix_fmt', 'yuv420p',
          '-an',
          probe.path,
        ],
        durationMs: 300,
        isCancelled: () => false,
        onProgress: (_) {},
      );
      if (!ok) return false;
      return await probe.exists() && await probe.length() > 0;
    } catch (_) {
      return false;
    } finally {
      try {
        if (await probe.exists()) await probe.delete();
      } catch (_) {}
    }
  }

  Future<bool> _runFfmpeg(
    List<String> args, {
    required int durationMs,
    required bool Function() isCancelled,
    required void Function(double progress) onProgress,
  }) async {
    final completer = Completer<bool>();
    int? sessionId;
    await FFmpegKit.executeWithArgumentsAsync(
      args,
      (FFmpegSession session) async {
        final code = await session.getReturnCode();
        if (!completer.isCompleted) {
          completer.complete(ReturnCode.isSuccess(code));
        }
      },
      null,
      (Statistics stats) {
        if (durationMs > 0) {
          onProgress((stats.getTime() / durationMs).clamp(0.0, 1.0));
        }
        if (isCancelled()) {
          final id = sessionId;
          if (id != null) FFmpegKit.cancel(id);
        }
      },
    ).then((session) {
      sessionId = session.getSessionId();
    });
    return completer.future;
  }
}
