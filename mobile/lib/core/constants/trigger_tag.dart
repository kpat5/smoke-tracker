/// Optional reason tagged to a log entry; [none] is an untagged one.
///
/// [wireValue] is what the database stores.
enum TriggerTag {
  none('none'),
  stress('stress'),
  boredom('boredom'),
  social('social'),
  afterMeal('after_meal'),
  coffee('coffee'),
  alcohol('alcohol'),
  custom('custom');

  const TriggerTag(this.wireValue);

  final String wireValue;
}
