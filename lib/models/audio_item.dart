class AudioItem {
  final int? id;
  final String assetPath, title, artist, imagePath;

  AudioItem(this.assetPath, this.title, this.artist, this.imagePath, {this.id});

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artist': artist,
      'assetPath': assetPath,
      'imagePath': imagePath,
    };
  }

  factory AudioItem.fromMap(Map<String, dynamic> map) {
    return AudioItem(
      map['assetPath'],
      map['title'],
      map['artist'],
      map['imagePath'],
      id: map['id'],
    );
  }
}
