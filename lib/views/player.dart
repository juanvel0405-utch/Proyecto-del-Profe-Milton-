import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slider_drawer/flutter_slider_drawer.dart';
import 'package:proyectou3/views/swiper.dart';
import '../blocs/player_load_event.dart';
import '../blocs/player_load_states.dart';
import '../blocs/player_state.dart';
import '../blocs/playerbloc.dart';
import '../models/audio_item.dart';
import '../service/audio_canciones.dart';
import 'audio_settings_sheet.dart';
import 'menu_drawer.dart';

class Player extends StatefulWidget {
  final AudioPlayer audioPlayer;

  const Player({Key? key, required this.audioPlayer}) : super(key: key);

  @override
  _PlayerState createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  Color? wormColor;
  PageController? pageController;
  int _lastIndex = 0;
  final GlobalKey<SliderDrawerState> sliderDrawerKey = GlobalKey<SliderDrawerState>();
  final List<AudioItem> canciones = [];
  final AudioCanciones listaCanciones = AudioCanciones();
  late final PlayerBloc bloc = PlayerBloc(
    audioPlayer: widget.audioPlayer,
    canciones: canciones,
    listaCanciones: listaCanciones
  );

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    wormColor = Color(0xffda1cd2);
    pageController = PageController(viewportFraction: .8, initialPage: 0);
    bloc.add(const LoadAllAudioItemsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc,
      child: BlocListener<PlayerBloc, PlayState>(
        listener: (context, state) {
          if (state is PlayingState) {
            final currentPageIndex = pageController?.page?.round() ?? -1;

            if (state.currentIndex != _lastIndex || currentPageIndex != state.currentIndex) {
              _lastIndex = state.currentIndex;
              
              if (pageController != null && pageController!.hasClients) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (pageController != null && pageController!.hasClients) {
                    final currentPage = pageController!.page?.round() ?? 0;
                    if (currentPage != state.currentIndex) {
                      pageController!.animateToPage(
                        state.currentIndex,
                        duration: Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                      );
                    }
                  }
                });
              }
            }
          }
        },
        child: SliderDrawer(

          key: sliderDrawerKey,
          sliderOpenSize: 260,
          isDraggable: true,
          appBar: SliderAppBar(
            config: SliderAppBarConfig(
              backgroundColor: const Color(0xff3966da),
              drawerIconColor: Colors.white,
              title:const Text('') ,
              trailing: IconButton(
                icon: const Icon(
                  Icons.settings_outlined,
                  color: Colors.white,
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => BlocProvider.value(
                      value: bloc,
                      child: const AudioSettingsSheet(),
                    ),
                  );
                },
              ),
            ),
          ),
          slider: MenuDrawer(
            canciones: canciones,
            sliderMenuKey: sliderDrawerKey,
            onCloseDrawer: () {
              sliderDrawerKey.currentState?.closeSlider();
            },
          ),
          child: Scaffold(
            backgroundColor: const Color(0xff3966da),
            body: SafeArea(
              child: Column(
                children: <Widget>[
                  Expanded(child: Swiper(
                    pageController: pageController!,
                    audioList: canciones,
                    color: wormColor!,
                    bloc: bloc,
                  ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    pageController?.dispose();
    bloc.close();
    super.dispose();
  }
} 
