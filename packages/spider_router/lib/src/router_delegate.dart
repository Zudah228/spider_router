part of '../spider_router.dart';

abstract interface class SpiderRouter {
  void push(String path);
  void replace(Uri uri);
  Uri? get currentConfiguration;
  SharedRouteConfig get config;
  void addListener(VoidCallback listener);
  void removeListener(VoidCallback listener);

  static SpiderRouter of(BuildContext context) {
    final delegate = maybeOf(context);
    if (delegate == null) {
      throw Exception(
        'SpiderRouter is not found. Please use SpiderRouterProvider to wrap your app.',
      );
    }
    return delegate;
  }

  static SpiderRouter? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SpiderRouterProvider>()
        ?.router;
  }

  static Widget buildFromPath({
    required String path,
    required BuildContext context,
    required bool getTabRouteData,
  }) {
    final delegate = of(context) as SpiderRouterDelegate;
    return delegate.config.buildByPath(
      path: path,
      context: context,
      getTabRouteData: getTabRouteData,
    );
  }
}

class SpiderRouterDelegate extends RouterDelegate<Uri>
    with PopNavigatorRouterDelegateMixin, ChangeNotifier
    implements SpiderRouter {
  SpiderRouterDelegate({
    required Uri initialUri,
    required this.config,
    GlobalKey<NavigatorState>? navigatorKey,
  }) : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>(),
       _history = [
         _History(
           route: config.findRouteByPath(
             initialUri.path,
             getTabRouteData: true,
           ),
           information: initialUri,
         ),
       ];

  @override
  final SharedRouteConfig config;

  @override
  void push(String path) => setNewRoutePath(Uri.parse(path));

  @override
  void replace(Uri uri) => setNewRoutePath(uri);

  @override
  Uri? get currentConfiguration => Uri.parse(_history.last.information.path);

  final List<_History> _history;

  @override
  Widget build(BuildContext context) {
    final pages = _history
        .map((history) => history.route.buildPage(context))
        .toList();
    return Navigator(
      key: navigatorKey,
      onDidRemovePage: (page) {
        _history.removeLast();
        notifyListeners();
      },
      pages: pages,
    );
  }

  @override
  Future<bool> popRoute() async {
    _history.removeLast();
    notifyListeners();
    return true;
  }

  @override
  Future<void> setNewRoutePath(Uri configuration) async {
    final route = config.findRouteByPath(
      configuration.path,
      getTabRouteData: true,
    );
    _history
      ..clear()
      ..add(_History(route: route, information: configuration));
    notifyListeners();
  }

  @override
  Future<void> setInitialRoutePath(Uri configuration) {
    return setNewRoutePath(configuration);
  }

  @override
  final GlobalKey<NavigatorState> navigatorKey;
}

class _History {
  _History({required this.route, required this.information});

  final RouteData route;
  final Uri information;
}
