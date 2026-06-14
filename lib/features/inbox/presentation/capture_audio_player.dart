import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

class CaptureAudioPlayer extends StatefulWidget {
  const CaptureAudioPlayer({
    super.key,
    required this.filePath,
    this.durationMs,
  });

  final String filePath;
  final int? durationMs;

  @override
  State<CaptureAudioPlayer> createState() => _CaptureAudioPlayerState();
}

class _CaptureAudioPlayerState extends State<CaptureAudioPlayer> {
  late final AudioPlayer _player;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _duration = Duration(milliseconds: widget.durationMs ?? 0);
    _player = AudioPlayer();
    _player.onDurationChanged.listen((value) {
      if (mounted) setState(() => _duration = value);
    });
    _player.onPositionChanged.listen((value) {
      if (mounted) setState(() => _position = value);
    });
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }
    if (_position > Duration.zero) {
      await _player.resume();
      return;
    }
    await _player.play(DeviceFileSource(widget.filePath));
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = _duration.inMilliseconds;
    final positionMs = _position.inMilliseconds.clamp(0, totalMs);
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: _toggle,
          icon:
              Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
        ),
        Expanded(
          child: Slider(
            value: totalMs == 0 ? 0 : positionMs.toDouble(),
            max: totalMs == 0 ? 1 : totalMs.toDouble(),
            onChanged: totalMs == 0
                ? null
                : (value) => _player.seek(
                      Duration(milliseconds: value.round()),
                    ),
          ),
        ),
        Text(
          _format(_duration),
          style: const TextStyle(fontSize: 12, color: AppColors.text3),
        ),
      ],
    );
  }

  String _format(Duration duration) {
    final seconds = duration.inSeconds;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}
