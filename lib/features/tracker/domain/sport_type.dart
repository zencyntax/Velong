/// Sports Velo can record. Named SportType (not ActivityType) because
/// geolocator already exports an ActivityType enum.
enum SportType {
  run('run', 'Lari'),
  ride('ride', 'Sepeda'),
  walk('walk', 'Jalan');

  const SportType(this.code, this.label);

  final String code;
  final String label;

  static SportType fromCode(String code) =>
      SportType.values.firstWhere((s) => s.code == code, orElse: () => SportType.run);

  /// Fastest plausible speed in m/s. GPS fixes implying more are spikes.
  double get maxPlausibleSpeed => switch (this) {
        SportType.run => 8.0,
        SportType.ride => 25.0,
        SportType.walk => 3.5,
      };

  /// Weight of one minute of this sport in the training-load score that the
  /// readiness engine uses.
  double get loadFactor => switch (this) {
        SportType.run => 1.0,
        SportType.ride => 0.75,
        SportType.walk => 0.35,
      };
}
