/// The cards of home that the user can move and hide.
enum HomeCard {
  /// The fast of today, while there is something to say about it.
  fasting,
  date,
  times,
  quran,
  memorize,

  /// The dhikr counter, or the athkar while their time lasts.
  dhikr;

  /// Whether its words fit in half of the width.
  bool get canBeNarrow => switch (this) {
    fasting || date || times => false,
    quran || memorize || dhikr => true,
  };
}

/// How the user has arranged the cards of home.
///
/// Whether the memorizing card shows is part of the Zad settings, which had
/// that choice before.
final class HomeLayout {
  const new({
    this.order = HomeCard.values,
    this.hidden = const {},
    this.narrow = const {HomeCard.quran, HomeCard.memorize},
  });

  factory fromJson(Map<String, Object?> json) {
    Set<HomeCard> cards(String key) => {
      for (final name in json[key]! as List<Object?>)
        HomeCard.values.byName(name! as String),
    };
    return HomeLayout(
      // A card that came with a later version stands at the end. The fast stood
      // above all of them before.
      order: [
        ...{
          if (!cards('order').contains(HomeCard.fasting)) HomeCard.fasting,
          ...cards('order'),
          ...HomeCard.values,
        },
      ],
      hidden: cards('hidden'),
      narrow: cards('narrow'),
    );
  }

  /// All cards, also the hidden ones.
  final List<HomeCard> order;
  final Set<HomeCard> hidden;

  /// Those that share a row with a narrow card next to them.
  final Set<HomeCard> narrow;

  /// Puts [card] where [target] is, which makes room towards the old place.
  HomeLayout move(HomeCard card, HomeCard target) {
    final to = order.indexOf(target);
    return copyWith(
      order: [...order]
        ..remove(card)
        ..insert(to, card),
    );
  }

  HomeLayout withHidden(HomeCard card, {required bool isHidden}) =>
      copyWith(hidden: _with(hidden, card, isIn: isHidden));

  HomeLayout withNarrow(HomeCard card, {required bool isNarrow}) =>
      copyWith(narrow: _with(narrow, card, isIn: isNarrow));

  static Set<HomeCard> _with(
    Set<HomeCard> cards,
    HomeCard card, {
    required bool isIn,
  }) => isIn ? {...cards, card} : cards.difference({card});

  HomeLayout copyWith({
    List<HomeCard>? order,
    Set<HomeCard>? hidden,
    Set<HomeCard>? narrow,
  }) => HomeLayout(
    order: order ?? this.order,
    hidden: hidden ?? this.hidden,
    narrow: narrow ?? this.narrow,
  );

  Map<String, Object?> toJson() => {
    'order': [for (final card in order) card.name],
    'hidden': [for (final card in hidden) card.name],
    'narrow': [for (final card in narrow) card.name],
  };
}
