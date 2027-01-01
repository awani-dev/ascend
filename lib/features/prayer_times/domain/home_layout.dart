/// The cards of home that the user can move and hide.
enum HomeCard {
  times,

  /// The time left of the day or the night.
  day,
}

/// How the user has arranged the cards of home.
final class HomeLayout {
  const new({this.order = HomeCard.values, this.hidden = const {}});

  factory fromJson(Map<String, Object?> json) {
    Set<HomeCard> cards(String key) => {
      for (final name in json[key]! as List<Object?>)
        ?switch (name! as String) {
          'times' => HomeCard.times,
          // The day stands where the fast stood, and shows even if that was
          // hidden: it asks nothing.
          'fasting' when key == 'order' => HomeCard.day,
          'day' => HomeCard.day,
          // A card of a feature that was removed.
          _ => null,
        },
    };
    final saved = (json['order']! as List<Object?>).join(' ');
    return HomeLayout(
      order: saved == _formerOrder || saved == 'fasting $_formerOrder'
          ? HomeCard.values
          // The day stood above all of them before it was a card.
          : [
              ...{
                if (!cards('order').contains(HomeCard.day)) HomeCard.day,
                ...cards('order'),
                ...HomeCard.values,
              },
            ],
      hidden: cards('hidden'),
    );
  }

  /// How the cards stood before. Whoever never moved them gets the new order.
  static const _formerOrder = 'date times quran memorize dhikr';

  /// All cards, also the hidden ones.
  final List<HomeCard> order;
  final Set<HomeCard> hidden;

  /// Puts [card] where [target] is, which makes room towards the old place.
  HomeLayout move(HomeCard card, HomeCard target) {
    final to = order.indexOf(target);
    return HomeLayout(
      order: [...order]
        ..remove(card)
        ..insert(to, card),
      hidden: hidden,
    );
  }

  HomeLayout withHidden(HomeCard card, {required bool isHidden}) => HomeLayout(
    order: order,
    hidden: isHidden ? {...hidden, card} : hidden.difference({card}),
  );

  Map<String, Object?> toJson() => {
    'order': [for (final card in order) card.name],
    'hidden': [for (final card in hidden) card.name],
  };
}
