part of '../spider_router.dart';

Page<Uri> _page({required Widget child}) {
  if (kIsWeb) {
    return MaterialPage(child: child);
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return CupertinoPage(child: child);
    case TargetPlatform.macOS:
      return CupertinoPage(child: child);
    default:
      return MaterialPage(child: child);
  }
}

@immutable
class SharedRouteConfig {
  const SharedRouteConfig({
    required this.routes,
    this.errorBuilder = _defaultErrorBuilder,
  });

  static Widget _defaultErrorBuilder(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Error')));
  }

  final List<RouteData> routes;
  final WidgetBuilder errorBuilder;

  /// TabView の中身を表示するためには、 [getTabRouteData] を false にする必要がある。
  RouteData findRouteByPath(String path, {required bool getTabRouteData}) {
    return _findRouteByPath(
          routes: routes,
          path: path,
          getTabRouteData: getTabRouteData,
        ) ??
        ErrorRouteData(path: RoutePath(path), builder: errorBuilder);
  }

  Widget buildByPath({
    required String path,
    required BuildContext context,
    required bool getTabRouteData,
  }) {
    final route = findRouteByPath(path, getTabRouteData: false);
    return route.builder(context);
  }
}

@immutable
class RouteData {
  const RouteData({required this.path, this.children, required this.builder});

  final RoutePath path;
  final List<RouteData>? children;
  final WidgetBuilder builder;

  Page<Uri> buildPage(BuildContext context) {
    return _page(child: builder(context));
  }

  @override
  String toString() {
    return 'RouteData(path: $path)';
  }
}

class ErrorRouteData extends RouteData {
  const ErrorRouteData({required super.path, required super.builder});
}

class TabRouteData extends RouteData {
  const TabRouteData({
    required super.path,
    required super.builder,
    required this.tabs,
    required this.layoutBuilder,
    this.primary = false,
    super.children,
  });

  final bool primary;
  final List<String> tabs;
  final Widget Function(BuildContext context, List<Widget> children)
  layoutBuilder;

  @override
  Page<Uri> buildPage(BuildContext context) {
    return _page(
      child: TabRoutePageBuilder(
        initialTab: SpiderRouter.of(context).currentConfiguration?.path,
        tabs: tabs,
        layoutBuilder: layoutBuilder,
      ),
    );
  }

  bool containsPath(String path) {
    return tabs.any((tab) => RoutePath.match(tab, path));
  }

  @override
  String toString() {
    return 'TabRouteData(path: $path, tabs: $tabs, primary: $primary)';
  }
}

class StepRouteData<T> extends RouteData {
  const StepRouteData({
    required super.path,
    required this.steps,
    required super.builder,
    super.children,
  });

  final List<T> steps;

  @override
  Page<Uri> buildPage(BuildContext context) {
    return _page(child: builder(context));
  }
}
