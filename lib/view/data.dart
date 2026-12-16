import 'dart:typed_data';
import 'package:flutter/material.dart';

// The repository boundary is deliberately local: replace it with an API later.
class TourismPlace {
  const TourismPlace(this.name, this.image);
  final String name;
  final String image;
}

abstract class TourismRepository {
  Future<List<TourismPlace>> places();
}

class LocalTourismRepository implements TourismRepository {
  @override
  Future<List<TourismPlace>> places() async => const [
    TourismPlace('موقع أثري', 'image/5.jpg'),
    TourismPlace('آثار تاريخية', 'image/6.jpg'),
    TourismPlace('معالم تراثية', 'image/7.jpg'),
    TourismPlace('مدينة تاريخية', 'image/9.jpg'),
    TourismPlace('بوابة أثرية', 'image/10.jpg'),
    TourismPlace('أعمدة تاريخية', 'image/11.jpg'),
  ];
}

class AppState extends ChangeNotifier {
  String username = '';
  String email = '';
  String password = '';
  String? language;
  String? category, country, governorate;
  String locationName = '', locationDescription = '';
  String personName = '', phone = '';
  DateTime? photoDate;
  Uint8List? selectedImage;
  Uint8List? profileImage;
  String? heritageRegion, tourismType;
  DateTime? tripDate;
  void refresh() => notifyListeners();
}
