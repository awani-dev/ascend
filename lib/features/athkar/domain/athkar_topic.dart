import 'package:ascend/features/athkar/domain/athkar.dart';

/// Groups the chapters of Hisn al-Muslim, which has them in one long row.
enum AthkarTopic {
  daily({2, 3, 4, 5, 6, 7, 8, 9, 10, 107, 111, 112, 123, 124, 127}),
  prayer({
    ...{12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26},
    ...{33, 34},
  }),
  sleep({1, 29, 30, 31, 32}),
  hardship({
    ...{35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 46, 47, 49},
    ...{89, 93, 95, 126, 129},
  }),
  praise({45, 108, 130, 131, 132, 133, 134, 135, 136}),
  people({
    ...{78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 90, 91, 92, 94},
    ...{109, 110, 113, 114, 115},
  }),
  food({69, 70, 71, 72, 73, 74, 75, 76, 77}),
  travel({96, 97, 98, 100, 101, 102, 103, 104, 105, 106}),
  hajj({116, 117, 118, 119, 120, 121, 122, 128}),
  weather({62, 63, 64, 65, 66, 67, 68}),
  illness({50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 125});

  new(this._chapters);
  final Set<int> _chapters;

  /// Its chapters among [categories], in the order of the book.
  List<AthkarCategory> of(List<AthkarCategory> categories) => [
    for (final category in categories)
      if (_chapters.contains(int.tryParse(category.id.replaceFirst('ch', ''))))
        category,
  ];
}
