import '../../models/chuchi_mood.dart';
import '../../models/room_type.dart';

/// Rutas centralizadas de assets para mantener consistencia en todas las fases.
abstract final class AppAssets {
  static const String _chuchiDir = 'assets/images/chuchi';
  static const String _roomsDir = 'assets/images/rooms';

  static String chuchiSprite(ChuchiMood mood) {
    return switch (mood) {
      ChuchiMood.happy => '$_chuchiDir/chuchi_happy.png',
      ChuchiMood.hungry => '$_chuchiDir/chuchi_hungry.png',
      ChuchiMood.dirty => '$_chuchiDir/chuchi_dirty.png',
      ChuchiMood.sick => '$_chuchiDir/chuchi_sick.png',
      ChuchiMood.sleeping => '$_chuchiDir/chuchi_sleeping.png',
      ChuchiMood.eating => '$_chuchiDir/chuchi_eating.png',
    };
  }

  static String roomBackground(RoomType room) {
    return switch (room) {
      RoomType.kitchen => '$_roomsDir/room_kitchen.png',
      RoomType.bathroom => '$_roomsDir/room_bathroom.png',
      RoomType.lab => '$_roomsDir/room_lab.png',
      RoomType.bedroom => '$_roomsDir/room_bedroom.png',
      RoomType.playroom => '$_roomsDir/room_playroom.png',
    };
  }
}
