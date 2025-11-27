import '../models/audio_item.dart';
import 'databasehelper.dart';

class AudioCanciones {
  final DatabaseHelper dbHelper = DatabaseHelper.instance;

  final List<AudioItem> listaCanciones = [
    AudioItem(
      "allthat.mp3",
      "All that",
      "Mayelo",
      "assets/allthat_colored.jpg",
    ),
    AudioItem("love.mp3",
        "Love",
        "Diego",
        "assets/love_colored.jpg"),
    AudioItem(
      "thejazzpiano.mp3",
      "Jazz Piano",
      "Jazira",
      "assets/thejazzpiano_colored.jpg",
    ),
    AudioItem(
      "CompaBladi.mp3",
      "Compa Bladi",
      "Natanael Cano",
      "assets/compabladi.jpeg",
    ),
    AudioItem(
      "Dijeron.mp3",
      "No la iba a lograr",
      "Chino Pacas",
      "assets/dijieron.jpg",
    ),
    AudioItem(
      "ElGordoTraeElMando.mp3",
      "El gordo trae el mando",
      "Chino Pacas",
      "assets/elgordotraeelmando.jpeg",
    ),
    AudioItem(
      "LosLujosDelR.mp3",
      "Los lujos del R",
      "Arturo Olivas",
      "assets/loslujosdelr.jpg",
    ),
    AudioItem(
      "MiGustoMiDinero.mp3",
      "Mi gusto mi dinero",
      "Nivel Codiciado",
      "assets/migustomidinero.jpg",
    ),
    AudioItem(
      "Militar.mp3",
      "Militar",
      "El de las R's",
      "assets/militar.jpeg",
    ),
    AudioItem(
      "NothingElseMatters.mp3",
      "Nothing Else Matters",
      "Metallica",
      "assets/nothingelsematters.jpg",
    ),
    AudioItem(
      "ThePrice.mp3",
      "The Price",
      "Leprous",
      "assets/theprice.jpg",
    ),
  ];
  Future<List<AudioItem>> loadInitialAudioItems() async {
    // Checar si tiene canciones la tabla
    final count = await dbHelper.getCount();

    if (count == 0) {
      await dbHelper.insertAudioItems(listaCanciones);
    }
    return await dbHelper.getAllAudioItems();
  }
}