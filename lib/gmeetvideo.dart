import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'providers/font_size_provider.dart';
import 'dashboardsidebar.dart';
import 'services/tts_service.dart';

class GMeetInstallVideoPage extends StatefulWidget {
  const GMeetInstallVideoPage({super.key});

  @override
  State<GMeetInstallVideoPage> createState() => _GMeetInstallVideoPageState();
}

class _GMeetInstallVideoPageState extends State<GMeetInstallVideoPage> {
  late VideoPlayerController _videoController;
  final _supabase = Supabase.instance.client;

  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isFullscreen = false;
  bool _isTtsEnabled = false;
  bool _isBuffering = false;
  String _errorMessage = '';
  String _selectedLanguage = 'English'; // 'English' or 'Tagalog'
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Duration _buffered = Duration.zero;
  double _volume = 1.0;
  double _playbackSpeed = 1.0;

  Timer? _hideControlsTimer;

  @override
  void initState() {
    super.initState();
    _loadTtsPreference();
    _initializeVideo();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  Future<void> _loadTtsPreference() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('users')
            .select('tts_enabled')
            .eq('id', user.id)
            .single();

        if (mounted) {
          setState(() {
            _isTtsEnabled = response['tts_enabled'] ?? false;
          });
        }
      }
    } catch (e) {
      print('Error loading TTS preference: $e');
    }
  }

  String _getVideoPath() {
    if (_selectedLanguage == 'Tagalog') {
      return 'assets/videos/installgmeettagalog.mp4';
    }
    return 'assets/videos/installgmeet.mp4';
  }

  Future<void> _changeLanguage(String language) async {
    if (_selectedLanguage == language) return;

    setState(() {
      _selectedLanguage = language;
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });

    // Dispose current video controller
    if (_isInitialized) {
      await _videoController.pause();
      _videoController.removeListener(_videoListener);
      await _videoController.dispose();
      _isInitialized = false;
    }

    // Initialize new video
    await _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      final videoPath = _getVideoPath();
      print('Attempting to load video: $videoPath');

      _videoController = VideoPlayerController.asset(videoPath);

      _videoController.addListener(() {
        if (_videoController.value.hasError) {
          print(
              'Video player error: ${_videoController.value.errorDescription}');
          if (mounted) {
            setState(() {
              _hasError = true;
              _isLoading = false;
              _errorMessage =
                  'Video format not supported. Please ensure the video is in MP4 format with H.264 codec.';
            });
          }
        }

        if (mounted) {
          setState(() {
            _isBuffering = _videoController.value.isBuffering;
            _buffered = _videoController.value.buffered.isNotEmpty
                ? _videoController.value.buffered.last.end
                : Duration.zero;
          });
        }
      });

      await _videoController.initialize();
      _videoController.addListener(_videoListener);
      await _videoController.setVolume(_volume);

      print(
          'Video initialized successfully. Duration: ${_videoController.value.duration}');

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isLoading = false;
          _duration = _videoController.value.duration;
        });
      }
    } catch (e) {
      print('Error initializing video: $e');
      String errorMessage = e.toString();
      if (errorMessage.contains('Unable to load asset') ||
          errorMessage.contains('AssetManifest')) {
        errorMessage =
            'Video file not found. Please ensure "${_getVideoPath()}" is placed in the assets/videos/ folder and listed in pubspec.yaml under assets.';
      } else if (errorMessage.contains('MEDIA_ERR_SRC_NOT_SUPPORTED') ||
          errorMessage.contains('Format error')) {
        errorMessage =
            'Video format not supported. Please try:\n• Converting video to MP4 with H.264 codec\n• Using the mobile app instead\n• Trying the interactive tutorial';
      }

      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
          _errorMessage = errorMessage;
        });
      }
    }
  }

  void _videoListener() {
    if (mounted && _videoController.value.isInitialized) {
      setState(() {
        _position = _videoController.value.position;
        _isPlaying = _videoController.value.isPlaying;

        if (_position >= _duration && _duration.inSeconds > 0) {
          _videoController.pause();
          // Automatically exit fullscreen when video finishes
          if (_isFullscreen) {
            _toggleFullscreen();
          }
        }
      });
    }
  }

  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      await TTSService().speak(text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Reading: ${text.length > 30 ? text.substring(0, 30) + "..." : text}',
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  double _getFontSize(BuildContext context, {double multiplier = 1.0}) {
    try {
      final fontSizeProvider = Provider.of<FontSizeProvider>(
        context,
        listen: false,
      );
      return fontSizeProvider.fontSize * multiplier;
    } catch (e) {
      return 16.0 * multiplier;
    }
  }

  Widget _buildText(
    String text,
    BuildContext context, {
    double multiplier = 1.0,
    FontWeight? fontWeight,
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return GestureDetector(
      onLongPress: () => _speakText(text),
      child: Text(
        text,
        style: TextStyle(
          fontSize: _getFontSize(context, multiplier: multiplier),
          fontWeight: fontWeight,
          color: color,
        ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow ?? TextOverflow.ellipsis,
      ),
    );
  }

  void _togglePlayPause() {
    setState(() {
      if (_isPlaying) {
        _videoController.pause();
      } else {
        _videoController.play();
        _resetHideControlsTimer();
      }
    });
  }

  void _seekTo(Duration position) {
    _videoController.seekTo(position);
    _resetHideControlsTimer();
  }

  void _skipForward() {
    final newPosition = _position + Duration(seconds: 10);
    if (newPosition < _duration) {
      _seekTo(newPosition);
    } else {
      _seekTo(_duration);
    }
  }

  void _skipBackward() {
    final newPosition = _position - Duration(seconds: 10);
    if (newPosition > Duration.zero) {
      _seekTo(newPosition);
    } else {
      _seekTo(Duration.zero);
    }
  }

  void _changeVolume(double volume) {
    setState(() {
      _volume = volume;
    });
    _videoController.setVolume(volume);
  }

  void _changePlaybackSpeed(double speed) {
    setState(() {
      _playbackSpeed = speed;
    });
    _videoController.setPlaybackSpeed(speed);
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _resetHideControlsTimer();
    }
  }

  void _resetHideControlsTimer() {
    _hideControlsTimer?.cancel();
    if (_showControls && _isPlaying) {
      _hideControlsTimer = Timer(Duration(seconds: 6), () {
        if (mounted && _isPlaying) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  void _handleDoubleTapLeft() {
    _skipBackward();
    _showSkipFeedback(isForward: false);
  }

  void _handleDoubleTapRight() {
    _skipForward();
    _showSkipFeedback(isForward: true);
  }

  void _showSkipFeedback({required bool isForward}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isForward ? 'Skipped forward 10s' : 'Skipped back 10s'),
        duration: Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: 100, left: 20, right: 20),
      ),
    );
  }

  bool _showVolumeSlider = false;
  Timer? _hideVolumeTimer;

  void _toggleVolumeSlider() {
    print('Volume button clicked! Current state: $_showVolumeSlider');
    setState(() {
      _showVolumeSlider = !_showVolumeSlider;
    });
    print('New state: $_showVolumeSlider');

    if (_showVolumeSlider) {
      _hideVolumeTimer?.cancel();
      _hideVolumeTimer = Timer(Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showVolumeSlider = false;
          });
        }
      });
    } else {
      _hideVolumeTimer?.cancel();
    }
  }

  void _resetVolumeTimer() {
    _hideVolumeTimer?.cancel();
    _hideVolumeTimer = Timer(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showVolumeSlider = false;
        });
      }
    });
  }

  void _showSpeedDialog() {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Playback Speed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: speeds.map((speed) {
            return ListTile(
              title: Text(
                speed == 1.0 ? '${speed}x (Normal)' : '${speed}x',
                style: TextStyle(
                  fontWeight: _playbackSpeed == speed
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              trailing: _playbackSpeed == speed
                  ? Icon(Icons.check, color: Colors.green.shade600)
                  : null,
              onTap: () {
                _changePlaybackSpeed(speed);
                Navigator.of(context).pop();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  Widget _buildLanguageSelector() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language, color: Colors.blue.shade600, size: 20),
              SizedBox(width: 8),
              _buildText(
                'Video Language',
                context,
                multiplier: 1.0,
                fontWeight: FontWeight.w600,
                color: Color(0xFF27445D),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildLanguageButton('English', '🇺🇸'),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildLanguageButton('Tagalog', '🇵🇭'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageButton(String language, String flag) {
    final isSelected = _selectedLanguage == language;
    return GestureDetector(
      onTap: () => _changeLanguage(language),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade600 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue.shade700 : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              flag,
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(width: 8),
            _buildText(
              language,
              context,
              multiplier: 0.95,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleVideoPlayer() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isPortrait = screenHeight > screenWidth;
    final videoHeight = isPortrait ? screenWidth * 0.56 : screenHeight * 0.6;

    if (_isLoading) {
      return Container(
        width: double.infinity,
        height: videoHeight,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              SizedBox(height: 16),
              Text(
                'Loading video...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Container(
        width: double.infinity,
        height: videoHeight,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                color: Colors.red.shade600,
                size: 32,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Video Not Available',
              style: TextStyle(
                color: Colors.red.shade800,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage,
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 13,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/gmeet-tutorial'),
                    icon: Icon(Icons.touch_app, size: 18),
                    label: Text('Interactive', style: TextStyle(fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/tutorials'),
                    icon: Icon(Icons.arrow_back, size: 18),
                    label:
                        Text('All Tutorials', style: TextStyle(fontSize: 14)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade600,
                      side: BorderSide(color: Colors.blue.shade600),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        width: double.infinity,
        height: videoHeight,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: videoHeight,
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onDoubleTap: _handleDoubleTapLeft,
                    onTap: _toggleControls,
                    child: Container(color: Colors.transparent),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onDoubleTap: _handleDoubleTapRight,
                    onTap: _toggleControls,
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ],
            ),
            Center(
              child: AspectRatio(
                aspectRatio: _videoController.value.aspectRatio,
                child: VideoPlayer(_videoController),
              ),
            ),
            if (_isBuffering)
              Center(
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Buffering...',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            if (_showControls)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                    stops: [0.0, 0.2, 0.7, 1.0],
                  ),
                ),
                child: Column(
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Row(
                          children: [
                            _buildControlButton(
                              icon: Icons.arrow_back,
                              onPressed: () => context.go('/tutorials'),
                            ),
                            Expanded(
                              child: Text(
                                'Google Meet Installation',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isPortrait ? 16 : 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _buildControlButton(
                              icon: _isFullscreen
                                  ? Icons.fullscreen_exit
                                  : Icons.fullscreen,
                              onPressed: _toggleFullscreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: _togglePlayPause,
                            icon: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              color: Colors.white,
                              size: isPortrait ? 56 : 48,
                            ),
                            iconSize: isPortrait ? 56 : 48,
                            padding: EdgeInsets.all(20),
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(12, 8, 12, 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _formatDuration(_position),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Expanded(
                                  child: Stack(
                                    children: [
                                      SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3,
                                          thumbShape: RoundSliderThumbShape(
                                              enabledThumbRadius: 0),
                                          overlayShape: RoundSliderOverlayShape(
                                              overlayRadius: 0),
                                          activeTrackColor:
                                              Colors.white.withOpacity(0.4),
                                          inactiveTrackColor:
                                              Colors.white.withOpacity(0.2),
                                        ),
                                        child: Slider(
                                          value: _buffered.inSeconds
                                              .toDouble()
                                              .clamp(
                                                0.0,
                                                _duration.inSeconds.toDouble(),
                                              ),
                                          max: _duration.inSeconds
                                              .toDouble()
                                              .clamp(1.0, double.infinity),
                                          onChanged: null,
                                        ),
                                      ),
                                      SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3,
                                          thumbShape: RoundSliderThumbShape(
                                              enabledThumbRadius: 8),
                                          overlayShape: RoundSliderOverlayShape(
                                              overlayRadius: 16),
                                          activeTrackColor:
                                              Colors.green.shade500,
                                          inactiveTrackColor:
                                              Colors.transparent,
                                          thumbColor: Colors.green.shade400,
                                          overlayColor:
                                              Colors.green.withOpacity(0.3),
                                        ),
                                        child: Slider(
                                          value: _position.inSeconds
                                              .toDouble()
                                              .clamp(
                                                0.0,
                                                _duration.inSeconds.toDouble(),
                                              ),
                                          max: _duration.inSeconds
                                              .toDouble()
                                              .clamp(1.0, double.infinity),
                                          onChanged: (value) => _seekTo(
                                              Duration(seconds: value.toInt())),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  _formatDuration(_duration),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildMobileControlButton(
                                  icon: Icons.replay_10,
                                  onPressed: _skipBackward,
                                  label: '10s',
                                ),
                                _buildMobileControlButton(
                                  icon: _isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                  onPressed: _togglePlayPause,
                                  isPrimary: true,
                                ),
                                _buildMobileControlButton(
                                  icon: Icons.forward_10,
                                  onPressed: _skipForward,
                                  label: '10s',
                                ),
                                _buildMobileControlButton(
                                  icon: Icons.speed,
                                  onPressed: _showSpeedDialog,
                                  label: '${_playbackSpeed}x',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 22),
        constraints: BoxConstraints(minWidth: 44, minHeight: 44),
        padding: EdgeInsets.all(8),
      ),
    );
  }

  Widget _buildMobileControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    String? label,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: () {
        print('Control button tapped: $icon');
        onPressed();
      },
      child: Container(
        decoration: BoxDecoration(
          color: isPrimary
              ? Colors.green.shade600.withOpacity(0.3)
              : Colors.black.withOpacity(0.4),
          borderRadius: BorderRadius.circular(8),
          border: isPrimary
              ? Border.all(
                  color: Colors.green.shade400.withOpacity(0.6), width: 1.5)
              : null,
        ),
        padding: EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: isPrimary ? 28 : 22,
            ),
            if (label != null) ...[
              SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTutorialInfo() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.video_call,
                  color: Colors.green.shade600,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildText(
                      'How to Install Google Meet',
                      context,
                      multiplier: 1.2,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF27445D),
                      maxLines: 2,
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade600,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: _buildText(
                            'VIDEO TUTORIAL',
                            context,
                            multiplier: 0.75,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _selectedLanguage == 'English'
                                ? Colors.blue.shade600
                                : Colors.orange.shade600,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedLanguage == 'English' ? '🇺🇸' : '🇵🇭',
                                style: TextStyle(fontSize: 12),
                              ),
                              SizedBox(width: 4),
                              _buildText(
                                _selectedLanguage.toUpperCase(),
                                context,
                                multiplier: 0.7,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildText(
            'This comprehensive video tutorial will guide you through every step of installing Google Meet on your device. Perfect for seniors and first-time users, the video includes clear visual instructions and helpful tips.',
            context,
            color: Colors.grey.shade700,
            maxLines: 6,
            multiplier: 0.95,
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    color: Colors.blue.shade700, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: _buildText(
                    'Tip: Double tap left/right to skip 10 seconds',
                    context,
                    multiplier: 0.85,
                    color: Colors.blue.shade900,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMobileFeatureBadge('📱 Mobile Setup', Colors.blue.shade600),
              _buildMobileFeatureBadge('🔊 Audio Guide', Colors.green.shade600),
              _buildMobileFeatureBadge(
                  '👥 Senior Friendly', Colors.purple.shade600),
              _buildMobileFeatureBadge('📺 HD Video', Colors.orange.shade600),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileFeatureBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: _buildText(
        text,
        context,
        multiplier: 0.8,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/tutorials'),
              icon: Icon(Icons.arrow_back, color: Colors.white, size: 20),
              label: _buildText(
                'Back to All Tutorials',
                context,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                multiplier: 1.0,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF27445D),
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),
          SizedBox(height: 12),
          Container(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go('/gmeet-tutorial'),
              icon:
                  Icon(Icons.touch_app, color: Colors.green.shade600, size: 20),
              label: _buildText(
                'Try Interactive Tutorial',
                context,
                color: Colors.green.shade600,
                fontWeight: FontWeight.w600,
                multiplier: 1.0,
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.green.shade600, width: 1.5),
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullscreen) {
      return _buildFullscreenPlayer();
    }

    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        return SidebarLayoutWrapper(
          currentPage: '/tutorials',
          pageTitle: 'Video Tutorial',
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 80),
                    physics: BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLanguageSelector(),
                        _buildSimpleVideoPlayer(),
                        _buildTutorialInfo(),
                        _buildNavigationButtons(),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFullscreenPlayer() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Video player layer
            GestureDetector(
              onTap: _toggleControls,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: AspectRatio(
                  aspectRatio: _videoController.value.aspectRatio,
                  child: VideoPlayer(_videoController),
                ),
              ),
            ),
            
            // Buffering indicator
            if (_isBuffering)
              Center(
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 3),
                      SizedBox(height: 16),
                      Text(
                        'Buffering...',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            
            // Controls overlay
            if (_showControls)
              GestureDetector(
                onTap: () {}, // Prevent taps on controls from hiding them
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                      stops: [0.0, 0.2, 0.7, 1.0],
                    ),
                  ),
                  child: Column(
                    children: [
                      // Top controls
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    print('Exit fullscreen button pressed');
                                    _toggleFullscreen();
                                  },
                                  icon: Icon(Icons.fullscreen_exit,
                                      color: Colors.white, size: 28),
                                  padding: EdgeInsets.all(12),
                                  tooltip: 'Exit Fullscreen',
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Google Meet Installation Tutorial',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    print('Close button pressed');
                                    if (_isFullscreen) {
                                      _toggleFullscreen();
                                    }
                                    context.go('/tutorials');
                                  },
                                  icon: Icon(Icons.close,
                                      color: Colors.white, size: 28),
                                  padding: EdgeInsets.all(12),
                                  tooltip: 'Close',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Center play/pause button
                      Expanded(
                        child: Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              onPressed: _togglePlayPause,
                              icon: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 64,
                              ),
                              iconSize: 64,
                              padding: EdgeInsets.all(24),
                            ),
                          ),
                        ),
                      ),
                      
                      // Bottom controls
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    _formatDuration(_position),
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  Expanded(
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        trackHeight: 4,
                                        thumbShape: RoundSliderThumbShape(
                                            enabledThumbRadius: 10),
                                        overlayShape: RoundSliderOverlayShape(
                                            overlayRadius: 20),
                                        activeTrackColor:
                                            Colors.green.shade500,
                                        inactiveTrackColor:
                                            Colors.white.withOpacity(0.3),
                                        thumbColor: Colors.green.shade400,
                                      ),
                                      child: Slider(
                                        value: _position.inSeconds
                                            .toDouble()
                                            .clamp(
                                              0.0,
                                              _duration.inSeconds.toDouble(),
                                            ),
                                        max: _duration.inSeconds
                                            .toDouble()
                                            .clamp(1.0, double.infinity),
                                        onChanged: (value) => _seekTo(
                                            Duration(seconds: value.toInt())),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(_duration),
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    onPressed: _skipBackward,
                                    icon: Icon(Icons.replay_10,
                                        color: Colors.white, size: 32),
                                  ),
                                  IconButton(
                                    onPressed: _togglePlayPause,
                                    icon: Icon(
                                      _isPlaying
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _skipForward,
                                    icon: Icon(Icons.forward_10,
                                        color: Colors.white, size: 32),
                                  ),
                                  IconButton(
                                    onPressed: _toggleVolumeSlider,
                                    icon: Icon(
                                      _volume == 0
                                          ? Icons.volume_off
                                          : Icons.volume_up,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _showSpeedDialog,
                                    icon: Icon(Icons.speed,
                                        color: Colors.white, size: 28),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            // Always visible exit hint when controls are hidden
            if (!_showControls)
              Positioned(
                top: 20,
                right: 20,
                child: GestureDetector(
                  onTap: _toggleControls,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.touch_app,
                      color: Colors.white.withOpacity(0.6),
                      size: 20,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _hideVolumeTimer?.cancel();
    if (_isInitialized) {
      _videoController.removeListener(_videoListener);
      _videoController.dispose();
    }

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    super.dispose();
  }
}