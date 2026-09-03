/// A version, compared the way semantic versioning says.
///
/// Only the three numbers are kept. A build number after `+` is what tells two builds of the
/// same version apart in a store, and it says nothing about what the app can do, so it is not
/// part of whether this build is still supported.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  /// Returns null rather than throwing on anything it cannot read.
  ///
  /// The caller is deciding whether to lock somebody out of the app, and a version string it
  /// cannot parse is not good enough grounds for that.
  static AppVersion? tryParse(String value) {
    final core = value.trim().split(RegExp('[+-]')).first;
    final parts = core.split('.');
    if (parts.length != 3) {
      return null;
    }
    final numbers = <int>[];
    for (final part in parts) {
      final number = int.tryParse(part);
      if (number == null || number < 0) {
        return null;
      }
      numbers.add(number);
    }
    return AppVersion(numbers[0], numbers[1], numbers[2]);
  }

  final int major;
  final int minor;
  final int patch;

  @override
  int compareTo(AppVersion other) {
    final byMajor = major.compareTo(other.major);
    if (byMajor != 0) {
      return byMajor;
    }
    final byMinor = minor.compareTo(other.minor);
    return byMinor != 0 ? byMinor : patch.compareTo(other.patch);
  }

  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
