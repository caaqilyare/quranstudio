import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'studio_controller.dart';
import 'video_exporter.dart';
import 'widgets/audio_panel.dart';
import 'widgets/design_panel.dart';
import 'widgets/export_panel.dart';
import 'widgets/preview_canvas.dart';
import 'widgets/selection_panel.dart';
import 'widgets/studio_controls.dart';
import 'widgets/translation_panel.dart';

class StudioScreen extends StatefulWidget {
  final StudioController controller;

  const StudioScreen({super.key, required this.controller});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 5, vsync: this);
  final GlobalKey _boundaryKey = GlobalKey();
  bool _focus = false;
  bool _cancelExport = false;
  String? _precachedUrl;

  StudioController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.addListener(_onControllerChanged);
    controller.init();
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    _tabs.dispose();
    controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final url = controller.config.backgroundImage;
    if (url != null &&
        url.startsWith('http') &&
        url != _precachedUrl &&
        mounted) {
      _precachedUrl = url;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        precacheImage(NetworkImage(url), context).catchError((_) {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return PopScope(
          canPop: !controller.exporting,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              backgroundColor: StudioPalette.bg,
              body: SafeArea(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(-0.85, -0.95),
                              radius: 1.25,
                              colors: [
                                StudioPalette.accent.withValues(alpha: 0.16),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(1.0, 0.15),
                              radius: 1.1,
                              colors: [
                                StudioPalette.gold.withValues(alpha: 0.07),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        _header(context),
                        Expanded(child: _previewArea(context)),
                        if (controller.error != null && !controller.loading)
                          _errorBanner(context),
                        _controls(context),
                        if (!_focus) _panel(context) else _focusBar(context),
                      ],
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        ignoring: !controller.exporting,
                        child: AnimatedOpacity(
                          opacity: controller.exporting ? 1 : 0,
                          duration: const Duration(milliseconds: 220),
                          child: _exportOverlay(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [StudioPalette.accentBright, StudioPalette.accent],
              ),
              borderRadius: BorderRadius.circular(13),
              boxShadow: [
                BoxShadow(
                  color: StudioPalette.accent.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.auto_stories, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quran Studio',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: StudioPalette.text,
                  letterSpacing: 0.2,
                ),
              ),
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    StudioPalette.goldSoft,
                    StudioPalette.gold,
                    StudioPalette.accentBright,
                  ],
                ).createShader(bounds),
                child: const Text(
                  'VIDEO STUDIO',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.4,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          IconCircleButton(
            icon: _focus ? Icons.fullscreen_exit : Icons.fullscreen,
            tooltip: _focus ? 'Show editor' : 'Focus preview',
            onPressed: () => setState(() => _focus = !_focus),
          ),
          const SizedBox(width: 8),
          IconCircleButton(
            icon: Icons.info_outline,
            tooltip: 'About',
            onPressed: () => _showAbout(context),
          ),
        ],
      ),
    );
  }

  Widget _previewArea(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth - 34;
        final maxH = constraints.maxHeight - 10;
        final ratio = controller.config.aspect.ratio;
        var width = maxW;
        var height = width / ratio;
        if (height > maxH) {
          height = maxH;
          width = height * ratio;
        }
        return Center(
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
              boxShadow: [
                BoxShadow(
                  color: StudioPalette.accent.withValues(alpha: 0.18),
                  blurRadius: 44,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    key: _boundaryKey,
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.noScaling,
                      ),
                      child: ValueListenableBuilder<int?>(
                        valueListenable: controller.previewTimeOverride,
                        builder: (context, override, _) {
                          return ValueListenableBuilder<int>(
                            valueListenable: controller.audio.positionMs,
                            builder: (context, position, _) {
                              return PreviewCanvas(
                                config: controller.config,
                                data: controller.data,
                                timeMs: override ?? position,
                                backgroundImageBytes: controller.backgroundBytes,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  if (controller.loading)
                    Container(
                      color: Colors.black.withValues(alpha: 0.45),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: StudioPalette.gold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.loadingStatus,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!controller.loading && controller.data.verses.isEmpty)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(18),
                      child: const Text(
                        'Choose a surah and ayah range to begin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _errorBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2A0D12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF7F1D1D)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 15, color: Color(0xFFFCA5A5)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              controller.error!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 10,
                color: Color(0xFFFCA5A5),
              ),
            ),
          ),
          TextButton(
            onPressed: controller.reload,
            child: const Text(
              'Retry',
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFCA5A5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: controller.audio.buffering,
            builder: (context, buffering, _) {
              return ValueListenableBuilder<bool>(
                valueListenable: controller.audio.playing,
                builder: (context, playing, _) {
                  return IconCircleButton(
                    icon: buffering
                        ? Icons.hourglass_top
                        : (playing ? Icons.pause : Icons.play_arrow),
                    size: 50,
                    filled: true,
                    onPressed: controller.loading ||
                            controller.data.verses.isEmpty
                        ? null
                        : controller.togglePlayback,
                  );
                },
              );
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: controller.audio.positionMs,
              builder: (context, position, _) {
                final duration = controller.data.durationMs;
                final elapsed =
                    (position - controller.data.startMs).clamp(0, duration);
                final progress =
                    duration <= 0 ? 0.0 : (elapsed / duration).clamp(0.0, 1.0);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 26,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          activeTrackColor: StudioPalette.accentBright,
                          inactiveTrackColor: StudioPalette.border,
                          thumbColor: StudioPalette.text,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14,
                          ),
                          overlayColor:
                              StudioPalette.accent.withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: progress,
                          onChanged: controller.loading
                              ? null
                              : controller.seekFraction,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _formatMs(elapsed),
                          style: const TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 9,
                            color: StudioPalette.muted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatMs(duration),
                          style: const TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 9,
                            color: StudioPalette.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          AccentButton(
            label: 'Export',
            icon: Icons.movie_creation_outlined,
            onPressed: controller.loading ||
                    controller.data.verses.isEmpty ||
                    controller.exporting
                ? null
                : _startExport,
          ),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final height = (screenHeight * 0.36).clamp(250.0, 380.0);
    return Container(
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1D1D22), Color(0xFF111113)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: Color(0x1AFFFFFF))),
        boxShadow: [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 26,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicator: BoxDecoration(
              gradient: StudioPalette.accentGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: StudioPalette.accent.withValues(alpha: 0.38),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(
              vertical: 4,
              horizontal: 1,
            ),
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor: StudioPalette.muted,
            labelStyle: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
            unselectedLabelStyle: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tabs: const [
              Tab(height: 40, text: 'Surah'),
              Tab(height: 40, text: 'Translation'),
              Tab(height: 40, text: 'Audio'),
              Tab(height: 40, text: 'Design'),
              Tab(height: 40, text: 'Export'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                SelectionPanel(controller: controller),
                TranslationPanel(controller: controller),
                AudioPanel(controller: controller),
                DesignPanel(controller: controller),
                ExportPanel(
                  controller: controller,
                  onExport: _startExport,
                  onShare: _shareLast,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _focusBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: GestureDetector(
        onTap: () => setState(() => _focus = false),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: StudioPalette.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: StudioPalette.border),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.keyboard_arrow_up,
                  size: 17, color: StudioPalette.gold),
              SizedBox(width: 6),
              Text(
                'Show editor',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: StudioPalette.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _exportOverlay(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.1),
            radius: 1.1,
            colors: [
              StudioPalette.accent.withValues(alpha: 0.18),
              Colors.black,
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder<double>(
                  valueListenable: controller.exportProgressNotifier,
                  builder: (context, progress, _) {
                    return SizedBox(
                      width: 132,
                      height: 132,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 6,
                            backgroundColor: StudioPalette.panel,
                            color: StudioPalette.accentBright,
                          ),
                          Center(
                            child: Text(
                              '${(progress * 100).round()}%',
                              style: const TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: StudioPalette.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Rendering your video',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: StudioPalette.text,
                  ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<String>(
                  valueListenable: controller.exportStatusNotifier,
                  builder: (context, status, _) {
                    return Text(
                      status,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 12,
                        color: StudioPalette.muted,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                const Text(
                  'Keep Quran Studio open while the MP4 is created.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 10,
                    color: StudioPalette.muted,
                  ),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () {
                    setState(() => _cancelExport = true);
                    controller.updateExport(
                      controller.exportProgress,
                      'Cancelling…',
                    );
                  },
                  child: const Text(
                    'Cancel export',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFCA5A5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  Future<void> _startExport() async {
    if (controller.exporting || controller.loading) return;
    if (controller.data.verses.isEmpty) {
      _snack('Choose a surah and ayah range first.');
      return;
    }
    if (controller.data.durationMs > VideoExporter.maxDurationMs) {
      _snack('Mobile export is limited to 3 minutes. Pick a shorter range.');
      return;
    }
    final boundary = _boundaryKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      _snack('The preview is not ready yet. Try again in a moment.');
      return;
    }

    setState(() => _cancelExport = false);
    await controller.audio.pause();
    controller.beginExport();
    final exporter = VideoExporter();
    final quality = controller.exportQuality;
    try {
      final result = await exporter.export(
        config: controller.config,
        data: controller.data,
        quality: quality,
        fps: controller.exportFps,
        isCancelled: () => _cancelExport,
        onProgress: controller.updateExport,
        useHardware: controller.exportHardware,
        captureFrame: (timeMs) async {
          controller.previewTimeOverride.value = timeMs;
          await Future<void>.delayed(Duration.zero);
          await WidgetsBinding.instance.endOfFrame;
          final render = _boundaryKey.currentContext?.findRenderObject();
          if (render is! RenderRepaintBoundary) return null;
          final targetWidth =
              (controller.config.aspect.outputSize.width * quality / 1080)
                  .round();
          final pixelRatio = targetWidth / render.size.width;
          final image = await render.toImage(pixelRatio: pixelRatio);
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final width = image.width;
          final height = image.height;
          image.dispose();
          if (bytes == null) return null;
          return CapturedFrame(
            bytes: bytes.buffer.asUint8List(),
            width: width,
            height: height,
          );
        },
      );
      controller.finishExport(result.path);
      if (mounted) _showExportResult(result);
    } on ExportCancelled {
      controller.cancelExport();
    } catch (e) {
      controller.failExport(
        e.toString().replaceFirst('Exception: ', '').replaceFirst(
              'ExportCancelled: ',
              '',
            ),
      );
    } finally {
      controller.previewTimeOverride.value = null;
    }
  }

  Future<void> _shareLast() async {
    final path = controller.lastExportPath;
    if (path == null) return;
    await _sharePath(path);
  }

  Future<void> _sharePath(String path) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          text: 'Made with Quran Studio',
        ),
      );
    } catch (_) {
      _snack('Could not open the share sheet.');
    }
  }

  void _showExportResult(ExportResult result) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: StudioPalette.panel,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4ADE80).withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF4ADE80),
                  size: 34,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your video is ready',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: StudioPalette.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                result.savedToGallery
                    ? 'Saved to your Gallery in the “Quran Studio” album.'
                    : 'Saved inside the app. Use Share to send it anywhere.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 11,
                  height: 1.4,
                  color: StudioPalette.muted,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                result.path.split('/').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: AccentButton(
                      label: 'Share video',
                      icon: Icons.ios_share,
                      expanded: true,
                      onPressed: () => _sharePath(result.path),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: StudioPalette.panelAlt,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: StudioPalette.border),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: StudioPalette.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAbout(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StudioSheet(
          title: 'About Quran Studio',
          maxHeightFactor: 0.86,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
            children: const [
              Text(
                'Quran Studio',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: StudioPalette.text,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'A native Flutter app for making Quran recitation videos for YouTube, Reels, Shorts and TikTok.',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 12,
                  height: 1.5,
                  color: StudioPalette.muted,
                ),
              ),
              SizedBox(height: 18),
              _AboutLine(
                icon: Icons.menu_book,
                title: 'Quran text, translations and timings',
                body:
                    'Verses, translations and word-by-word recitation timings are provided by the Quran.com API.',
              ),
              _AboutLine(
                icon: Icons.graphic_eq,
                title: 'Recitations',
                body:
                    'Reciter audio is streamed from the Quran.com QDC library and QuranicAudio.com.',
              ),
              _AboutLine(
                icon: Icons.font_download_outlined,
                title: 'Fonts',
                body:
                    'Amiri Quran (SIL OFL), Lato (SIL OFL), IndoPak Nastaleeq (Quran Foundation) and the Surah Names font.',
              ),
              _AboutLine(
                icon: Icons.favorite_outline,
                title: 'Open-source inspiration',
                body:
                    'This native companion is inspired by the GPL-3.0 Quran Video Studio by Muhammad Zaheer Ahmad (DashingMZA).',
              ),
              _AboutLine(
                icon: Icons.verified_outlined,
                title: 'Version',
                body: '1.0.0 · Made for mobile creators.',
              ),
              SizedBox(height: 18),
              Text(
                'Quran text and translations are sacred content. Please review your video before sharing and keep the recitation and translation accurate.',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  height: 1.5,
                  color: StudioPalette.muted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Lato', fontSize: 12),
        ),
        backgroundColor: StudioPalette.panel,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

String _formatMs(int ms) {
  final total = (ms / 1000).round().clamp(0, 359999);
  final minutes = total ~/ 60;
  final seconds = total % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

class _AboutLine extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _AboutLine({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: StudioPalette.panelAlt,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: StudioPalette.border),
            ),
            child: Icon(icon, size: 17, color: StudioPalette.gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: StudioPalette.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 10,
                    height: 1.5,
                    color: StudioPalette.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
