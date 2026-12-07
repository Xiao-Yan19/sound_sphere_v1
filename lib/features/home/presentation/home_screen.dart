import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sound_sphere_v1/app/theme.dart';

import 'dart:async';

import 'package:sound_sphere_v1/features/music/data/models/music_track.dart';
import 'package:sound_sphere_v1/features/music/application/music_providers.dart';

import 'package:sound_sphere_v1/features/music/data/models/music_artist.dart';

import '../../auth/presentation/login_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../auth/application/auth_controller.dart';

import 'package:audio_service/audio_service.dart';

import '../../music/presentation/search_screen.dart';
import '../../player/application/audio_handler_provider.dart';
import '../../player/presentation/player_screen.dart';

import '../../music/application/liked_songs_provider.dart';
import '../../music/presentation/liked_songs_screen.dart';
import '../../music/presentation/library_screen.dart';

// Centralized SoundSphere theme colours
const Color _mint = AppColors.primary;
const Color _deepTeal = AppColors.charcoalLight;
const Color _ink = AppColors.textPrimary;
const Color _mutedInk = AppColors.textSecondary;

const Color _peach = AppColors.primary;
const Color _coral = AppColors.primaryDark;
const Color _softPeach = AppColors.peachLight;
const Color _palePeach = AppColors.peachPale;

const Color _cream = AppColors.background;
const Color _white = AppColors.pureWhite;

const Color _charcoal = AppColors.charcoal;
const Color _charcoalLight = AppColors.charcoalLight;

class HomeScreen extends ConsumerStatefulWidget {
  final bool isAuthenticated;

  const HomeScreen({super.key, this.isAuthenticated = false});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String selectedMood = 'All';
  int selectedTab = 2;

  final List<String> moods = [
    'All',
    'Relax',
    'Romance',
    'Workout',
    'Feel Good',
    'Sleep',
  ];
  final PageController _quickPickController = PageController();

  final PageController _popularPageController = PageController();
  int _popularPage = 0;

  Timer? _quickPickTimer;
  int _quickPickCount = 0;
  int _quickPickIndex = 0;

  bool _playerOpen = false;

  void _goToHome() {
    setState(() {
      selectedTab = 2;
    });
  }

  void _openLogin() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        barrierColor: _cream,
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const LoginScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _openPlayer() {
    if (_playerOpen) return;
    _playerOpen = true;
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PlayerScreen()))
        .whenComplete(() => _playerOpen = false);
  }

  @override
  void initState() {
    super.initState();

    _quickPickTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_quickPickController.hasClients || _quickPickCount < 2) {
        return;
      }

      final nextIndex = (_quickPickIndex + 1) % _quickPickCount;

      _quickPickController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _quickPickTimer?.cancel();
    _quickPickController.dispose();
    _popularPageController.dispose();
    super.dispose();
  }

  Widget _buildCenterMiniPlayer() {
    final handler = ref.read(audioHandlerProvider);

    return StreamBuilder<MediaItem?>(
      stream: handler.mediaItem,
      builder: (context, snapshot) {
        final item = snapshot.data;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _deepTeal,
                border: Border.all(
                  color: _mint.withValues(alpha: 0.35),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black38,
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
                image: item?.artUri != null
                    ? DecorationImage(
                        image: NetworkImage(item!.artUri.toString()),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: item?.artUri == null
                  ? const Icon(Icons.graphic_eq_rounded, color: _mint, size: 39)
                  : null,
            ),

            const SizedBox(height: 5),

            GestureDetector(
              onTap: item == null
                  ? null
                  : () {
                      _openPlayer();
                    },
              child: Column(
                children: [
                  Text(
                    item?.title ?? 'Home',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    item?.artist ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDockPlaybackControls() {
    final handler = ref.read(audioHandlerProvider);

    return StreamBuilder<PlaybackState>(
      stream: handler.playbackState,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data?.playing ?? false;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => handler.skipToPrevious(),
              icon: const Icon(
                Icons.skip_previous_rounded,
                color: Colors.white70,
                size: 25,
              ),
            ),

            const SizedBox(width: 8),

            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _mint.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () {
                  if (isPlaying) {
                    handler.pause();
                  } else {
                    handler.play();
                  }
                },
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
            ),

            const SizedBox(width: 8),

            IconButton(
              onPressed: () => handler.skipToNext(),
              icon: const Icon(
                Icons.skip_next_rounded,
                color: Colors.white70,
                size: 25,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> playMusicTrack(MusicTrack track) async {
    if (track.audioUrl == null || track.audioUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio is unavailable for this track.')),
      );
      return;
    }

    // Use the queue method so the track ID is passed to PlayerScreen.
    await playMusicQueue([track], 0);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: selectedTab != 1,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedTab == 1) {
          setState(() {
            selectedTab = 2;
          });
        }
      },
      child: Scaffold(
        backgroundColor: _cream,
        body: Container(
          decoration: const BoxDecoration(color: _cream),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: selectedTab == 1
                      ? SearchScreen(onGoHome: _goToHome)
                      : selectedTab == 3
                      ? LikedSongsScreen(onGoHome: _goToHome)
                      : selectedTab == 4
                      ? LibraryScreen(onGoHome: _goToHome)
                      : SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 200),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(),
                              _buildMoodFilters(),

                              const SizedBox(height: 28),

                              _buildSectionTitle('Quick Picks'),
                              const SizedBox(height: 10),
                              _buildQuickPicks(),

                              const SizedBox(height: 22),

                              _buildSectionTitle('Hot & Trending'),
                              const SizedBox(height: 10),
                              _buildTrending(),

                              const SizedBox(height: 24),

                              _buildSectionTitle('Popular Picks'),
                              const SizedBox(height: 10),
                              _buildPopular(),

                              const SizedBox(height: 28),

                              _buildSectionTitle('Popular Artists'),
                              const SizedBox(height: 12),
                              _buildPopularArtists(),

                              const SizedBox(height: 28),

                              _buildSectionTitle('Recommended for You'),
                              const SizedBox(height: 12),
                              _buildRecommendedForYou(),
                            ],
                          ),
                        ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _buildBottomNavigation(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget _buildMiniPlayer() {
  //   final handler = ref.read(audioHandlerProvider);

  //   return StreamBuilder<MediaItem?>(
  //     stream: handler.mediaItem,
  //     builder: (context, snapshot) {
  //       final item = snapshot.data;

  //       if (item == null) {
  //         return const SizedBox(height: 5);
  //       }

  //       return Container(
  //         height: 62,
  //         margin: const EdgeInsets.symmetric(horizontal: 5),
  //         padding: const EdgeInsets.symmetric(horizontal: 9),
  //         decoration: BoxDecoration(
  //           color: _charcoalLight,
  //           borderRadius: BorderRadius.circular(14),
  //           border: Border.all(color: _mint.withValues(alpha: 0.3)),
  //         ),
  //         child: Row(
  //           children: [
  //             GestureDetector(
  //               onTap: _openPlayer,
  //               child: Row(
  //                 children: [
  //                   ClipRRect(
  //                     borderRadius: BorderRadius.circular(9),
  //                     child: item.artUri != null
  //                         ? Image.network(
  //                             item.artUri.toString(),
  //                             width: 42,
  //                             height: 42,
  //                             fit: BoxFit.cover,
  //                             errorBuilder: (_, _, _) => _miniPlayerIcon(),
  //                           )
  //                         : _miniPlayerIcon(),
  //                   ),
  //                   const SizedBox(width: 9),
  //                   SizedBox(
  //                     width: 125,
  //                     child: Column(
  //                       mainAxisAlignment: MainAxisAlignment.center,
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           item.title,
  //                           maxLines: 1,
  //                           overflow: TextOverflow.ellipsis,
  //                           style: const TextStyle(
  //                             color: Colors.white,
  //                             fontSize: 12,
  //                             fontWeight: FontWeight.w600,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 3),
  //                         Text(
  //                           item.artist ?? 'Unknown Artist',
  //                           maxLines: 1,
  //                           overflow: TextOverflow.ellipsis,
  //                           style: const TextStyle(
  //                             color: Colors.white70,
  //                             fontSize: 10,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             const Spacer(),
  //             StreamBuilder<PlaybackState>(
  //               stream: handler.playbackState,
  //               builder: (context, stateSnapshot) {
  //                 final isPlaying = stateSnapshot.data?.playing ?? false;

  //                 return IconButton(
  //                   visualDensity: VisualDensity.compact,
  //                   onPressed: () {
  //                     if (isPlaying) {
  //                       handler.pause();
  //                     } else {
  //                       handler.play();
  //                     }
  //                   },
  //                   icon: Icon(
  //                     isPlaying
  //                         ? Icons.pause_rounded
  //                         : Icons.play_arrow_rounded,
  //                     color: _mint,
  //                     size: 28,
  //                   ),
  //                 );
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _miniPlayerIcon() {
  //   return Container(
  //     width: 44,
  //     height: 44,
  //     color: _palePeach,
  //     child: const Icon(Icons.music_note_rounded, color: _coral, size: 25),
  //   );
  // }

  // HEADER

  Widget _buildHeader() {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    final bool isAuthenticated = authState.status == AuthStatus.authenticated;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 18, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
            child: const CircleAvatar(
              radius: 19,
              backgroundColor: _palePeach,
              child: Icon(Icons.person, color: _mutedInk, size: 29),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Text(
              isAuthenticated
                  ? 'Welcome, ${user?.displayName ?? 'User'}'
                  : 'Welcome, Guest',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: _ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          if (!isAuthenticated)
            TextButton(
              onPressed: _openLogin,
              style: TextButton.styleFrom(
                foregroundColor: _coral,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                'Log in',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          IconButton(
            tooltip: 'Listening history',
            onPressed: () {},
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.access_time, color: _mutedInk, size: 23),
          ),

          IconButton(
            tooltip: 'Settings',
            onPressed: () {},
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.settings, color: _mutedInk, size: 23),
          ),
        ],
      ),
    );
  }

  // MOOD FILTERS

  Widget _buildMoodFilters() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
        scrollDirection: Axis.horizontal,
        itemCount: moods.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final mood = moods[index];
          final isSelected = mood == selectedMood;

          return GestureDetector(
            onTap: () {
              if (selectedMood == mood) return;

              setState(() {
                selectedMood = mood;
                _quickPickIndex = 0;
              });

              if (_quickPickController.hasClients) {
                _quickPickController.jumpToPage(0);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? _peach : _palePeach.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? _mint.withValues(alpha: 0.5)
                      : Colors.transparent,
                ),
              ),
              child: Center(
                child: Text(
                  mood,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? _ink : _mutedInk,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // SECTION TITLES

  Widget _buildSectionTitle(String title) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 38,
              height: 1.05,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.3,
              color: _ink,
              shadows: const [
                Shadow(
                  color: Color(0x18A36D58),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // QUICK PICKS

  static const double _qpLeftPad = 16;
  static const double _qpNarrow = 56;
  static const double _qpGap = 10;

  // Works out where every Quick Pick card sits for a given (fractional) page.
  // The focused card is wide, the following cards are narrow pills.
  List<_QuickSlot> _quickPickSlots(double page, double width, int count) {
    final big = (width - (_qpLeftPad * 2) - 2 * (_qpNarrow + _qpGap))
        .clamp(120.0, 600.0)
        .toDouble();

    final i0 = page.floor().clamp(0, count - 1);
    final f = page - i0;

    double left = _qpLeftPad - f * (_qpNarrow + _qpGap);
    int start = i0;

    if (i0 > 0) {
      start = i0 - 1;
      left -= (_qpNarrow + _qpGap);
    }

    final slots = <_QuickSlot>[];

    for (int i = start; i < count; i++) {
      final t = (i - page).abs().clamp(0.0, 1.0).toDouble();
      final w = _qpNarrow + (big - _qpNarrow) * (1 - t);

      slots.add(_QuickSlot(index: i, left: left, width: w, t: t));

      left += w + _qpGap;
      if (left > width) break;
    }

    return slots;
  }

  Widget _buildQuickPicks() {
  final tracksAsync = selectedMood == 'All'
      ? ref.watch(trendingTracksProvider)
      : ref.watch(moodTracksProvider(selectedMood));

  final likedTracks =
      ref.watch(likedSongsProvider).asData?.value ?? <MusicTrack>[];

  return tracksAsync.when(
    loading: () => const SizedBox(
      height: 195,
      child: Center(child: CircularProgressIndicator(color: _mint)),
    ),
    error: (error, stack) => const SizedBox(
      height: 100,
      child: Center(
        child: Text(
          'Could not load tracks.',
          style: TextStyle(color: _mutedInk),
        ),
      ),
    ),
    data: (tracks) {
      // Merge the API tracks with liked songs, keeping the first
      // occurrence of each track ID.
      final mergedTracks = <MusicTrack>[];
      final seenIds = <String>{};

      for (final track in [...tracks, ...likedTracks]) {
        if (seenIds.add(track.id)) {
          mergedTracks.add(track);
        }
      }

      if (mergedTracks.isEmpty) {
        return const SizedBox(
          height: 100,
          child: Center(
            child: Text(
              'No tracks available yet.',
              style: TextStyle(color: _mutedInk),
            ),
          ),
        );
      }

      _quickPickCount = mergedTracks.length;

      // Keep the current index valid if the list changes.
      if (_quickPickIndex >= mergedTracks.length) {
        _quickPickIndex = 0;
      }

      double currentPage() {
        if (_quickPickController.hasClients &&
            _quickPickController.position.hasContentDimensions) {
          return (_quickPickController.page ??
                  _quickPickController.initialPage.toDouble())
              .clamp(0.0, (mergedTracks.length - 1).toDouble())
              .toDouble();
        }

        return _quickPickIndex.toDouble();
      }

      return SizedBox(
        height: 195,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return Stack(
              children: [
                Positioned.fill(
                  child: ClipRect(
                    child: AnimatedBuilder(
                      animation: _quickPickController,
                      builder: (context, _) {
                        final slots = _quickPickSlots(
                          currentPage(),
                          width,
                          mergedTracks.length,
                        );

                        return Stack(
                          children: [
                            for (final slot in slots)
                              Positioned(
                                left: slot.left,
                                top: 0,
                                bottom: 0,
                                width: slot.width,
                                child: _quickPickCard(
                                  track: mergedTracks[slot.index],
                                  width: slot.width,
                                  verticalText: slot.t > 0.8,
                                  color: Color.lerp(
                                    _cream,
                                    slot.index.isEven ? _softPeach : _peach,
                                    slot.t,
                                  )!,
                                  radius: 25 + 10 * slot.t,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                Positioned.fill(
                  child: PageView.builder(
                    controller: _quickPickController,
                    itemCount: mergedTracks.length,
                    onPageChanged: (index) {
                      _quickPickIndex = index;
                    },
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (details) {
                          final dx = details.localPosition.dx;
                          final slots = _quickPickSlots(
                            currentPage(),
                            width,
                            mergedTracks.length,
                          );

                          for (final slot in slots) {
                            if (dx >= slot.left &&
                                dx <= slot.left + slot.width) {
                              playMusicQueue(mergedTracks, slot.index);
                              break;
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

  Widget _quickPickCard({
    required MusicTrack track,
    required double width,
    required bool verticalText,
    Color color = const Color(0xFFFCE1D0),
    double radius = 25,
  }) {
    final hasImage = track.imageUrl != null && track.imageUrl!.isNotEmpty;
    final textColor = hasImage ? Colors.white : Colors.black87;

    return Container(
      width: width,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _softPeach.withValues(alpha: 0.7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18A36D58),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
        image: hasImage
            ? DecorationImage(
                image: NetworkImage(track.imageUrl!),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.25),
                  BlendMode.darken,
                ),
              )
            : null,
      ),
      padding: const EdgeInsets.all(12),
      child: verticalText
          ? Align(
              alignment: Alignment.topCenter,
              child: RotatedBox(
                quarterTurns: 1,
                child: Text(
                  track.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  track.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  track.artistName, // shown where the mock says "Genre"
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontSize: 11, color: textColor),
                ),
              ],
            ),
    );
  }

  // HOT & TRENDING
  Widget _buildTrending() {
    return ref
        .watch(trendingTracksProvider)
        .when(
          loading: () => const SizedBox(
            height: 110,
            child: Center(child: CircularProgressIndicator(color: _mint)),
          ),
          error: (error, stack) => const SizedBox(
            height: 100,
            child: Center(
              child: Text(
                'Could not load trending tracks.',
                style: TextStyle(color: _mutedInk),
              ),
            ),
          ),
          data: (tracks) {
            if (tracks.isEmpty) {
              return const SizedBox(
                height: 100,
                child: Center(
                  child: Text(
                    'No trending tracks available.',
                    style: TextStyle(color: _mutedInk),
                  ),
                ),
              );
            }

            return SizedBox(
              height: 110,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                scrollDirection: Axis.horizontal,
                itemCount: tracks.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 13),
                itemBuilder: (context, index) {
                  if (index == tracks.length) {
                    return Container(
                      width: 26,
                      decoration: BoxDecoration(
                        color: _palePeach,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: _ink,
                        size: 14,
                      ),
                    );
                  }

                  final track = tracks[index];
                  final hasImage =
                      track.imageUrl != null && track.imageUrl!.isNotEmpty;

                  return GestureDetector(
                    onTap: () => playMusicQueue(tracks, index),
                    child: Container(
                      width: 92,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_palePeach, _white],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _softPeach.withValues(alpha: 0.65),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14A36D58),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                        image: hasImage
                            ? DecorationImage(
                                image: NetworkImage(track.imageUrl!),
                                fit: BoxFit.cover,
                                colorFilter: ColorFilter.mode(
                                  Colors.black.withValues(alpha: 0.4),
                                  BlendMode.darken,
                                ),
                              )
                            : null,
                      ),
                      padding: const EdgeInsets.all(7),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: hasImage ? Colors.white : _ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            track.artistName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              color: hasImage ? Colors.white70 : _mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
  }

  Future<void> playMusicQueue(
    List<MusicTrack> tracks,
    int selectedIndex,
  ) async {
    if (selectedIndex < 0 || selectedIndex >= tracks.length) return;

    final selectedTrack = tracks[selectedIndex];

    if (selectedTrack.audioUrl == null || selectedTrack.audioUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio is unavailable for this track.')),
      );
      return;
    }

    final playableTracks = <MusicTrack>[];
    var queueIndex = 0;

    for (int i = 0; i < tracks.length; i++) {
      final track = tracks[i];

      if (track.audioUrl == null || track.audioUrl!.isEmpty) {
        continue;
      }

      if (i == selectedIndex) {
        queueIndex = playableTracks.length;
      }

      playableTracks.add(track);
    }

    final items = playableTracks.map((track) {
      return MediaItem(
        id: track.audioUrl!,
        title: track.name,
        artist: track.artistName,
        album: track.albumName ?? 'SoundSphere',
        artUri: track.imageUrl != null && track.imageUrl!.isNotEmpty
            ? Uri.tryParse(track.imageUrl!)
            : null,
        extras: {'trackId': track.id},
      );
    }).toList();

    final handler = ref.read(audioHandlerProvider);

    _openPlayer();

    try {
      await handler.playQueue(items: items, initialIndex: queueIndex);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Playback failed: $error')));
    }
  }

  // POPULAR PICKS

  Widget _buildPopular() {
  final likedTracks =
      ref.watch(likedSongsProvider).asData?.value ?? <MusicTrack>[];

  final likedTrackIds = likedTracks.map((track) => track.id).toSet();

  return ref.watch(popularTracksProvider).when(
    loading: () => const SizedBox(
      height: 180,
      child: Center(
        child: CircularProgressIndicator(color: _coral),
      ),
    ),
    error: (error, stack) => const Padding(
      padding: EdgeInsets.all(20),
      child: Center(
        child: Text(
          'Could not load popular tracks.',
          style: TextStyle(color: _mutedInk),
        ),
      ),
    ),
    data: (tracks) {
      if (tracks.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(
              'No popular tracks available.',
              style: TextStyle(color: _mutedInk),
            ),
          ),
        );
      }

      const int songsPerPage = 5;
      final pageCount = (tracks.length / songsPerPage).ceil();
      final currentPage = _popularPage.clamp(0, pageCount - 1);

      final startIndex = currentPage * songsPerPage;
      final endIndex = (startIndex + songsPerPage).clamp(
        0,
        tracks.length,
      );

      final pageTracks = tracks.sublist(startIndex, endIndex);

      return Column(
        children: [
          SizedBox(
            height: pageTracks.length * 78.0 +
                (pageTracks.length - 1) * 10.0,
            child: PageView.builder(
              controller: _popularPageController,
              itemCount: pageCount,
              onPageChanged: (index) {
                setState(() => _popularPage = index);
              },
              itemBuilder: (context, pageIndex) {
                final pageStart = pageIndex * songsPerPage;
                final pageEnd = (pageStart + songsPerPage).clamp(
                  0,
                  tracks.length,
                );

                final songs = tracks.sublist(pageStart, pageEnd);

                return Column(
                  children: [
                    for (int i = 0; i < songs.length; i++) ...[
                      _buildPopularTrackTile(
                        songs[i],
                        tracks.indexOf(songs[i]),
                        likedTrackIds,
                        tracks,
                      ),
                      if (i != songs.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: currentPage > 0
                    ? () {
                        _popularPageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.chevron_left_rounded,
                  color: currentPage > 0 ? _coral : _softPeach,
                  size: 27,
                ),
              ),

              const SizedBox(width: 5),

              ...List.generate(pageCount, (index) {
                final selected = index == currentPage;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: selected ? 19 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: selected ? _coral : _softPeach,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),

              const SizedBox(width: 5),

              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: currentPage < pageCount - 1
                    ? () {
                        _popularPageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.chevron_right_rounded,
                  color: currentPage < pageCount - 1
                      ? _coral
                      : _softPeach,
                  size: 27,
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}
Widget _buildPopularTrackTile(
  MusicTrack track,
  int index,
  Set<String> likedTrackIds,
  List<MusicTrack> allTracks,
) {
  final isLiked = likedTrackIds.contains(track.id);

  return GestureDetector(
    onTap: () => playMusicQueue(allTracks, index),
    child: Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_white, _palePeach],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: _softPeach.withValues(alpha: 0.75),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12A36D58),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Ranking number
          SizedBox(
            width: 25,
            child: Text(
              '${index + 1}'.padLeft(2, '0'),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: _coral,
              ),
            ),
          ),

          const SizedBox(width: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: track.imageUrl != null && track.imageUrl!.isNotEmpty
                ? Image.network(
                    track.imageUrl!,
                    width: 55,
                    height: 55,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        _popularArtworkPlaceholder(),
                  )
                : _popularArtworkPlaceholder(),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  track.artistName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: _mutedInk,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () {
              ref.read(likedSongsProvider.notifier).toggleLike(track);
            },
            icon: Icon(
              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isLiked ? _coral : _mutedInk,
              size: 21,
            ),
          ),

          const Icon(
            Icons.play_circle_fill_rounded,
            color: _coral,
            size: 25,
          ),
        ],
      ),
    ),
  );
}

Widget _popularArtworkPlaceholder() {
  return Container(
    width: 55,
    height: 55,
    color: _palePeach,
    child: const Icon(
      Icons.music_note_rounded,
      color: _coral,
      size: 25,
    ),
  );
}
// POPULAR ARTISTS

Widget _buildPopularArtists() {
  return ref.watch(popularArtistsProvider).when(
    loading: () => const SizedBox(
      height: 155,
      child: Center(
        child: CircularProgressIndicator(color: _coral),
      ),
    ),
    error: (error, stack) => const SizedBox(
      height: 100,
      child: Center(
        child: Text(
          'Could not load artists.',
          style: TextStyle(color: _mutedInk),
        ),
      ),
    ),
    data: (artists) {
      if (artists.isEmpty) {
        return const SizedBox(
          height: 100,
          child: Center(
            child: Text(
              'No artists available.',
              style: TextStyle(color: _mutedInk),
            ),
          ),
        );
      }

      return SizedBox(
        height: 160,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: artists.length,
          separatorBuilder: (_, _) => const SizedBox(width: 17),
          itemBuilder: (context, index) {
            final artist = artists[index];
            final hasImage =
                artist.image != null && artist.image!.trim().isNotEmpty;

            return GestureDetector(
              onTap: () => _showArtistDetails(artist),
              child: SizedBox(
                width: 94,
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppGradients.peach,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1AA36D58),
                            blurRadius: 11,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: _cream,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: hasImage
                              ? Image.network(
                                  artist.image!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _artistArtworkPlaceholder(),
                                )
                              : _artistArtworkPlaceholder(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 9),

                    Text(
                      artist.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Artist',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: _mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

Widget _artistArtworkPlaceholder() {
  return Container(
    color: _palePeach,
    alignment: Alignment.center,
    child: const Icon(
      Icons.person_rounded,
      color: _coral,
      size: 38,
    ),
  );
}

void _showArtistDetails(MusicArtist artist) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      final hasImage =
          artist.image != null && artist.image!.trim().isNotEmpty;

      return Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
        decoration: const BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: _softPeach,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 24),

            Container(
              width: 112,
              height: 112,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.peach,
              ),
              child: ClipOval(
                child: hasImage
                    ? Image.network(
                        artist.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _artistArtworkPlaceholder(),
                      )
                    : _artistArtworkPlaceholder(),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              artist.name,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Popular artist on SoundSphere',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: _mutedInk,
              ),
            ),

            if (artist.joinDate != null &&
                artist.joinDate!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Joined Jamendo: ${artist.joinDate}',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: _mutedInk,
                ),
              ),
            ],

            if (artist.website != null &&
                artist.website!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                artist.website!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: _coral,
                ),
              ),
            ],

            if (artist.shareUrl != null &&
                artist.shareUrl!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                artist.shareUrl!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: _mutedInk,
                ),
              ),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _coral,
                  side: const BorderSide(color: _peach),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
// RECOMMENDED FOR YOU

Widget _buildRecommendedForYou() {
  return ref.watch(likedSongsProvider).when(
    loading: () => const SizedBox(
      height: 190,
      child: Center(
        child: CircularProgressIndicator(color: _coral),
      ),
    ),
    error: (error, stack) => const SizedBox(
      height: 100,
      child: Center(
        child: Text(
          'Could not load your liked songs.',
          style: TextStyle(color: _mutedInk),
        ),
      ),
    ),
    data: (likedTracks) {
      if (likedTracks.isEmpty) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 25,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_white, _palePeach],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _softPeach.withValues(alpha: 0.8),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: const BoxDecoration(
                  color: _palePeach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: _coral,
                  size: 27,
                ),
              ),

              const SizedBox(height: 13),

              Text(
                'Your music journey starts here',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Like songs you enjoy and they will appear here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: _mutedInk,
                ),
              ),

              const SizedBox(height: 14),

              TextButton.icon(
                onPressed: () {
                  setState(() {
                    selectedTab = 3;
                  });
                },
                icon: const Icon(
                  Icons.favorite_rounded,
                  size: 16,
                ),
                label: Text(
                  'View Liked Songs',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: _coral,
                ),
              ),
            ],
          ),
        );
      }

      return SizedBox(
        height: 205,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: likedTracks.length,
          separatorBuilder: (_, _) => const SizedBox(width: 13),
          itemBuilder: (context, index) {
            final track = likedTracks[index];
            final hasImage =
                track.imageUrl != null && track.imageUrl!.isNotEmpty;

            return GestureDetector(
              onTap: () => playMusicQueue(likedTracks, index),
              child: Container(
                width: 150,
                decoration: BoxDecoration(
                  color: _white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: _softPeach.withValues(alpha: 0.8),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14A36D58),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        hasImage
                            ? Image.network(
                                track.imageUrl!,
                                width: 150,
                                height: 125,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    _recommendedArtworkPlaceholder(),
                              )
                            : _recommendedArtworkPlaceholder(),

                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _cream.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.favorite_rounded,
                                  color: _coral,
                                  size: 11,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'LIKED',
                                  style: GoogleFonts.inter(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Positioned(
                          right: 9,
                          bottom: 9,
                          child: Container(
                            width: 31,
                            height: 31,
                            decoration: const BoxDecoration(
                              color: _coral,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 9, 10, 7),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              track.artistName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                color: _mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

Widget _recommendedArtworkPlaceholder() {
  return Container(
    width: 150,
    height: 125,
    color: _palePeach,
    alignment: Alignment.center,
    child: const Icon(
      Icons.album_rounded,
      color: _coral,
      size: 42,
    ),
  );
}

  // BOTTOM NAVIGATION

  Widget _buildBottomNavigation() {
    const double domeTop = 30;

    return SizedBox(
      height: 215,
      width: double.infinity,
      child: Center(
        child: SizedBox(
          width: 300,
          height: 215,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Outer dome (smooth half-ellipse)
              Positioned(
                left: -10,
                right: -10,
                top: domeTop + 15,
                bottom: 0,
                child: ClipPath(
                  clipper: _DomeClipper(),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_charcoalLight, _charcoal],
                      ),
                    ),
                  ),
                ),
              ),

              // Inner dome behind the playback controls
              Positioned(
                left: 65,
                right: 65,
                bottom: 0,
                height: 84,
                child: ClipPath(
                  clipper: _DomeClipper(),
                  child: Container(color: _charcoalLight),
                ),
              ),

              // Search
              Positioned(
                left: 24,
                top: domeTop + 74,
                width: 80,
                child: _navItem(Icons.search, 'Search', 1),
              ),

              // Liked Songs
              Positioned(
                right: 24,
                top: domeTop + 74,
                width: 80,
                child: _navItem(Icons.favorite, 'Liked Songs', 3),
              ),

              // Connect
              Positioned(
                left: -5,
                bottom: 12,
                width: 80,
                child: _navItem(Icons.link, 'Connect', 0),
              ),

              // Library
              Positioned(
                right: -5,
                bottom: 12,
                width: 80,
                child: _navItem(Icons.library_music, 'Library', 4),
              ),

              // Center artwork and track information
              Positioned(
                top: 6,
                left: 90,
                right: 90,
                child: _buildCenterMiniPlayer(),
              ),

              // Playback controls
              Positioned(
                bottom: 20,
                left: 55,
                right: 55,
                child: _buildDockPlaybackControls(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NAVIGATION ITEM

  Widget _navItem(IconData icon, String label, int index) {
    final isSelected = selectedTab == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: SizedBox(
        width: 59,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 25, color: isSelected ? _peach : Colors.white70),

              const SizedBox(height: 4),

              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// QUICK PICK LAYOUT DATA

class _QuickSlot {
  final int index;
  final double left;
  final double width;
  final double t; // 0 = focused (wide), 1 = narrow

  const _QuickSlot({
    required this.index,
    required this.left,
    required this.width,
    required this.t,
  });
}

// SMOOTH DOME CLIPPER (true half-ellipse, used for both domes)

class _DomeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, size.height)
      ..arcToPoint(
        Offset(size.width, size.height),
        radius: Radius.elliptical(size.width / 2, size.height),
        clockwise: true,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
