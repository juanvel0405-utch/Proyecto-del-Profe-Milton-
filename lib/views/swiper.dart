import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../blocs/player_load_event.dart';
import '../blocs/player_load_states.dart';
import '../blocs/player_state.dart';
import '../blocs/playerbloc.dart';
import 'package:proyectou3/blocs/player_event.dart';
import '../models/audio_item.dart';

class Swiper extends StatefulWidget {
  final PageController pageController;
  final List<AudioItem> audioList;
  final Color color;
  final PlayerBloc bloc;

  const Swiper({
    super.key,
    required this.pageController,
    required this.audioList,
    required this.color,
    required this.bloc,
  });

  @override
  State<Swiper> createState() => _SwiperState();
}

class _SwiperState extends State<Swiper> {
  bool isUserSwiping = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PlayerBloc, PlayState>(
      listener: (context, state) {
        if (state is PlayingState) {
          final int targetIndex = state.currentIndex;

          if (!isUserSwiping && widget.pageController.hasClients && widget.pageController.page != targetIndex.toDouble()) {
            widget.pageController.jumpToPage(targetIndex);
          }
        }
      },
      builder: (context, state) {
        if (widget.audioList.isEmpty) {
          if (state is LoadingState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * .50,
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            );
          }
          return SizedBox(
            height: MediaQuery.of(context).size.height * .50,
            child: const Center(child: CircularProgressIndicator(color: Colors.white)),
          );
        }

        int displayIndex = 0;
        if (state is PlayingState) {
          displayIndex = state.currentIndex;
        }

        return Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * .20,
              child: NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification notification) {
                  if (notification is ScrollStartNotification) {
                    setState(() {
                      isUserSwiping = true;
                    });
                  }
                  else if (notification is ScrollEndNotification) {
                    setState(() {
                      isUserSwiping = false;
                    });
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: widget.pageController,
                  itemCount: widget.audioList.length,
                  pageSnapping: true,
                  onPageChanged: (indice) {
                    final actual = widget.bloc.state;
                    if (actual is PlayingState && indice != actual.currentIndex) {
                      widget.bloc.add(PlayerLoadEvent(indice));
                    }
                  },
                  itemBuilder: (contex, index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: Image.asset(
                        widget.audioList[index].imagePath,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SmoothPageIndicator(
              controller: widget.pageController,
              count: widget.audioList.length,
              axisDirection: Axis.horizontal,
              effect: SlideEffect(
                spacing: 8.0,
                radius: 4.0,
                dotWidth: 17.0,
                dotHeight: 17.0,
                paintStyle: PaintingStyle.stroke,
                strokeWidth: 1.5,
                dotColor: Colors.grey,
                activeDotColor: widget.color,
              ),
            ),
            const SizedBox(height: 30),
            _buildSongInfo(widget.audioList[displayIndex]),
            const SizedBox(height: 30),
            if (state is PlayingState)
              _buildPlayerControls(context, state as PlayingState)
            else
              const SizedBox.shrink(),
          ],
        );
      },
    );
  }

  Widget _buildSongInfo(AudioItem audioItem) {
    return Column(
      children: [
        Text(
          audioItem.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          audioItem.artist,
          style: const TextStyle(fontSize: 15, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildPlayerControls(BuildContext context, PlayingState state) {
    return _PlayerControlsWidget(state: state, bloc: widget.bloc);
  }
}
class _PlayerControlsWidget extends StatefulWidget {
  final PlayingState state;
  final PlayerBloc bloc;

  const _PlayerControlsWidget({
    super.key,
    required this.state,
    required this.bloc,
  });

  @override
  _PlayerControlsWidgetState createState() => _PlayerControlsWidgetState();
}

class _PlayerControlsWidgetState extends State<_PlayerControlsWidget> {
  double? _dragValue;
  bool _isDragging = false;

  @override
  void didUpdateWidget(_PlayerControlsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.currentIndex != oldWidget.state.currentIndex) {
      setState(() {
        _isDragging = false;
        _dragValue = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayState>(
      bloc: widget.bloc,
      builder: (context, state) {
        if (state is! PlayingState) {
          return const SizedBox.shrink();
        }

        final duration = state.duration;
        final position = _isDragging && _dragValue != null
            ? Duration(milliseconds: _dragValue!.toInt())
            : state.position;

        final isPlaying = state.playing;

        String formatDuration(Duration duration) {
          String twoDigits(int n) => n.toString().padLeft(2, '0');
          final minutes = twoDigits(duration.inMinutes.remainder(60));
          final seconds = twoDigits(duration.inSeconds.remainder(60));
          return '$minutes:$seconds';
        }

        final maxDuration = duration.inMilliseconds > 0
            ? duration.inMilliseconds.toDouble()
            : (position.inMilliseconds > 0
            ? position.inMilliseconds * 2.0
            : 100.0);

        final currentValue = _isDragging && _dragValue != null
            ? _dragValue!.clamp(0.0, maxDuration)
            : (maxDuration > 0
            ? position.inMilliseconds.toDouble().clamp(0.0, maxDuration)
            : 0.0);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Colors.white,
                  inactiveTrackColor: Colors.white38,
                  thumbColor: Colors.white,
                  overlayColor: Colors.white.withOpacity(0.2),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                ),
                child: Slider(
                  value: currentValue.clamp(0.0, maxDuration),
                  max: maxDuration,
                  onChanged: (value) {
                    setState(() {
                      _isDragging = true;
                      _dragValue = value.clamp(0.0, maxDuration);
                    });
                  },
                  onChangeEnd: (value) {
                    setState(() {
                      _isDragging = false;
                      _dragValue = null;
                    });
                    widget.bloc.add(
                      SeekEvent(Duration(milliseconds: value.toInt())),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatDuration(position),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      formatDuration(duration),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: duration.inMilliseconds > 0
                          ? (position.inMilliseconds / duration.inMilliseconds)
                          .clamp(0.0, 1.0)
                          : 0.0,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3.0,
                      backgroundColor: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          widget.bloc.add(PrevEvent());
                        },
                        icon: const Icon(
                          Icons.skip_previous,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                        ),
                        child: IconButton(
                          onPressed: () {
                            widget.bloc.add(PlayPauseEvent());
                          },
                          icon: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 40,
                          ),
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                      const SizedBox(width: 20),
                      IconButton(
                        onPressed: () {
                          widget.bloc.add(NextEvent());
                        },
                        icon: const Icon(
                          Icons.skip_next,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}