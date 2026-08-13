part of '../spider_router.dart';

RouterConfig<Object> getRouterConfig(SharedRouteConfig config) {
  final initialUri = Uri.parse(PlatformDispatcher.instance.defaultRouteName);
  return RouterConfig(
    routerDelegate: SpiderRouterDelegate(
      initialUri: initialUri,
      config: config,
    ),
    backButtonDispatcher: RootBackButtonDispatcher(),
    routeInformationProvider: PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: initialUri),
    ),
    routeInformationParser: SharedRouteInformationParser(),
  );
}

class SpiderRouterProvider extends InheritedWidget {
  const SpiderRouterProvider({
    super.key,
    required RouterDelegate delegate,
    required super.child,
  }) : assert(delegate is SpiderRouter, 'delegate must be a SpiderRouter'),
       router = delegate as SpiderRouter;

  final SpiderRouter router;

  @override
  bool updateShouldNotify(SpiderRouterProvider oldWidget) {
    return router != oldWidget.router;
  }
}
