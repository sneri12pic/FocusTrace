/// A self-reported feeling, independent of the amount of recorded usage.
enum ReflectionMood {
  calm,
  balanced,
  overwhelmed;

  static ReflectionMood? fromStorage(String? value) {
    for (final mood in values) {
      if (mood.name == value) return mood;
    }
    return null;
  }
}
