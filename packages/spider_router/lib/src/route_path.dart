part of '../spider_router.dart';

sealed class RoutePath {
  const RoutePath._();

  factory RoutePath(String path) = StaticRoutePath._;
  factory RoutePath.dynamic() = DynamicRoutePath;

  bool hasMatch(String path) => switch (this) {
    StaticRoutePath(path: final staticPath) => match(staticPath, path),
    DynamicRoutePath() => true,
  };

  static bool match(String a, String b) =>
      a.replaceAll('/', '') == b.replaceAll('/', '');
}

class StaticRoutePath extends RoutePath {
  StaticRoutePath._(this.path)
    : assert(path.isNotEmpty, 'Path cannot be empty'),
      assert(path.startsWith('/'), 'Path must start with /'),
      super._();

  final String path;

  @override
  String toString() {
    return 'StaticRoutePath(path: $path)';
  }
}

class DynamicRoutePath extends RoutePath {
  const DynamicRoutePath() : super._();

  @override
  String toString() {
    return 'DynamicRoutePath()';
  }
}
