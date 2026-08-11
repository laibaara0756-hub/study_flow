import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class ExploreSound extends StatelessWidget {
  const ExploreSound({super.key});

  @override
  Widget build(BuildContext context) {
    return const CalmMusicScreen();
  }
}

class CalmMusicScreen extends StatefulWidget {
  const CalmMusicScreen({Key? key}) : super(key: key);

  @override
  State<CalmMusicScreen> createState() => _CalmMusicScreenState();
}

class _CalmMusicScreenState extends State<CalmMusicScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingAsset;
  bool _isPlaying = false;
  bool _isFavorite = false;

  final List<Map<String, dynamic>> _soundList = [
    {
      'title': 'Rain Sounds',
      'subtitle': 'Gentle rainfall to help you relax and focus.',
      'icon': Icons.thunderstorm_outlined,
      'color': const Color(0xFFFFD54F),
      'accentColor': const Color(0xFFFFB300),
      'assets': 'audio/rain.mp3'
    },
    {
      'title': 'Forest Sounds',
      'subtitle': 'Birds chirping and wind in the forest.',
      'icon': Icons.forest_outlined,
      'color': const Color(0xFFF48FB1),
      'accentColor': const Color(0xFFD81B60),
      'assets': 'audio/forestwave.mp3'
    },
    {
      'title': 'Ocean Waves',
      'subtitle': 'Calm ocean waves to soothe your mind.',
      'icon': Icons.water_outlined,
      'color': const Color(0xFF80DEEA),
      'accentColor': const Color(0xFF00ACC1),
      'assets': 'audio/ocean.mp3'
    }
  ];

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayStop(String assetsPath) async {
    try {
      if (_currentlyPlayingAsset == assetsPath && _isPlaying) {
        await _audioPlayer.stop();
        setState(() {
          _isPlaying = false;
          _currentlyPlayingAsset = null;
        });
      } else {
        await _audioPlayer.stop();
        setState(() {
          _currentlyPlayingAsset = assetsPath;
          _isPlaying = true;
        });
        await _audioPlayer.play(AssetSource(assetsPath));
      }
    } catch (e) {
      debugPrint("Error playing audio: $e");
      setState(() {
        _isPlaying = false;
        _currentlyPlayingAsset = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 15),

              // TOP BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: theme.colorScheme.onSurface,
                      size: 22,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),

                  // HEART BUTTON
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.redAccent : theme.colorScheme.onSurface,
                      size: 26,
                    ),
                    onPressed: () {
                      setState(() {
                        _isFavorite = !_isFavorite;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // HEADPHONES HERO
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withOpacity(0.08),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.15),
                      blurRadius: 40,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: Icon(
                  Icons.headphones,
                  size: 75,
                  color: primaryColor,
                ),
              ),

              const SizedBox(height: 25),

              Text(
                'Calm Music',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a relaxing sound',
                style: TextStyle(
                  fontSize: 15,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),

              const SizedBox(height: 35),

              // SOUND CARDS
              Expanded(
                child: ListView.builder(
                  itemCount: _soundList.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    final sound = _soundList[index];
                    final isCurrentSound =
                        _currentlyPlayingAsset == sound['assets'] && _isPlaying;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: isCurrentSound
                            ? sound['color'].withOpacity(0.18)
                            : theme.cardColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isCurrentSound
                              ? sound['accentColor']
                              : theme.dividerColor.withOpacity(0.1),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isCurrentSound
                                ? sound['accentColor'].withOpacity(0.2)
                                : Colors.black.withOpacity(0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.all(18.0),
                          child: Row(
                            children: [
                              // Icon Box
                              Container(
                                width: 65,
                                height: 65,
                                decoration: BoxDecoration(
                                  color: sound['color'].withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: sound['color'].withOpacity(0.25),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  sound['icon'],
                                  color: sound['accentColor'],
                                  size: 30,
                                ),
                              ),

                              const SizedBox(width: 16),

                              // Title & Subtitle
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sound['title'],
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      sound['subtitle'],
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10),

                              // Play/Stop Button
                              GestureDetector(
                                onTap: () => _togglePlayStop(sound['assets']),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isCurrentSound
                                        ? sound['accentColor']
                                        : sound['color'].withOpacity(0.2),
                                    boxShadow: isCurrentSound
                                        ? [
                                      BoxShadow(
                                        color: sound['accentColor'].withOpacity(0.4),
                                        blurRadius: 10,
                                        spreadRadius: 1,
                                      )
                                    ]
                                        : [],
                                  ),
                                  child: Icon(
                                    isCurrentSound
                                        ? Icons.stop_rounded
                                        : Icons.play_arrow_rounded,
                                    color: isCurrentSound
                                        ? Colors.white
                                        : sound['accentColor'],
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}