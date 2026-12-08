/// Estados expresivos básicos del personaje Chuchi.
enum ChuchiMood {
  happy,
  hungry,
  dirty,
  sick,
  sleeping,
  eating;

  String get label => switch (this) {
        ChuchiMood.happy => 'Feliz',
        ChuchiMood.hungry => 'Hambriento',
        ChuchiMood.dirty => 'Sucio',
        ChuchiMood.sick => 'Enfermo',
        ChuchiMood.sleeping => 'Dormido',
        ChuchiMood.eating => 'Comiendo',
      };
}
