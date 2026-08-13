part of '../spider_router.dart';

class _CurrentRoute {
  const _CurrentRoute(this.route, {this.tabRoute});

  final RouteData route;
  final TabRouteData? tabRoute;
}

RouteData? _findRouteByPath({
  required List<RouteData> routes,
  required String path,
  required bool getTabRouteData,
}) {
  final pathSegments = _splitPathSegments(path);
  _CurrentRoute? currentRoute;

  for (final pathSegment in pathSegments) {
    if (currentRoute != null && currentRoute.route.children != null) {
      final foundRoute = _findRouteByPath(
        routes: currentRoute.route.children!,
        path: pathSegment,
        getTabRouteData: getTabRouteData,
      );
      if (foundRoute != null) {
        currentRoute = _CurrentRoute(foundRoute);
      }
    } else {
      bool findTabRoute(RouteData route) =>
          getTabRouteData &&
          route is TabRouteData &&
          route.containsPath(pathSegment) &&
          route.primary;

      for (final route in routes) {
        if (findTabRoute(route)) {
          currentRoute = _CurrentRoute(route, tabRoute: route as TabRouteData);
          break;
        }

        if (route.path.hasMatch(pathSegment) ||
            routes.where(findTabRoute).isNotEmpty) {
          currentRoute = _CurrentRoute(route);
          break;
        }
      }
    }
  }
  return currentRoute?.route;
}

List<String> _splitPathSegments(String path) {
  if (path.isEmpty) {
    return ['/'];
  }

  var pathSegments = p.split(path);
  if (pathSegments.length > 1 && pathSegments.first == '/') {
    pathSegments.removeAt(0);
  }
  if (pathSegments.last == '/') {
    pathSegments.removeLast();
  }

  if (pathSegments.isEmpty) {
    return ['/'];
  }

  return pathSegments;
}
