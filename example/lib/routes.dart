import 'package:flutter/material.dart';
import 'package:spider_router/spider_router.dart';

import './pages/book_details_page.dart';
import './pages/books_page.dart';
import './pages/home_page.dart';
import './pages/settings_page.dart';

List<RouteData> get routes {
  return [
    TabRouteData(
      path: RoutePath('/'),
      primary: true,
      tabs: ['/', '/books', '/settings'],
      layoutBuilder: (BuildContext context, List<Widget> children) =>
          TabPageLayoutBuilder(children: children),
      builder: (BuildContext context) => const HomePage(),
    ),
    RouteData(
      path: RoutePath('/settings'),
      builder: (BuildContext context) => const SettingsPage(),
    ),
    RouteData(
      path: RoutePath('/books'),
      builder: (BuildContext context) => const BooksPage(),
      children: [
        RouteData(
          path: DynamicRoutePath(),
          builder: (BuildContext context) => BookDetailsPage(
            bookId:
                SpiderRouter.of(
                  context,
                ).currentConfiguration?.pathSegments.last ??
                '',
          ),
        ),
      ],
    ),
  ];
}
