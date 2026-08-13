import 'package:example/routes.dart';
import 'package:flutter/material.dart';
import 'package:spider_router/spider_router.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final routerConfig = getRouterConfig(SharedRouteConfig(routes: routes));

  @override
  Widget build(BuildContext context) {
    return SpiderRouterProvider(
      delegate: routerConfig.routerDelegate,
      child: MaterialApp.router(routerConfig: routerConfig),
    );
  }
}
