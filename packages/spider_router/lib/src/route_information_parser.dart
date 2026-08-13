part of '../spider_router.dart';

class SharedRouteInformationParser extends RouteInformationParser<Uri> {
  const SharedRouteInformationParser();

  @override
  Future<Uri> parseRouteInformation(RouteInformation routeInformation) {
    return SynchronousFuture(Uri.parse(routeInformation.uri.toString()));
  }

  @override
  RouteInformation restoreRouteInformation(Uri configuration) {
    return RouteInformation(uri: configuration);
  }
}
