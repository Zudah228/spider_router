part of '../spider_router.dart';

class TabPageLayoutBuilder extends StatelessWidget {
  const TabPageLayoutBuilder({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tabs = _TabPageScope.of(context).tabs;

    return Column(
      children: [
        TabBar(tabs: tabs.map((tab) => Tab(text: tab)).toList()),
        Expanded(child: TabBarView(children: children)),
      ],
    );
  }
}

class _TabPageScope extends InheritedWidget {
  const _TabPageScope({required this.tabs, required super.child});

  final List<String> tabs;

  static _TabPageScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw StateError(
        '_TabPageScope is only available within a TabPageScaffold',
      );
    }
    return scope;
  }

  static _TabPageScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_TabPageScope>();
  }

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) {
    return false;
  }
}

class TabRoutePageBuilder extends StatelessWidget {
  const TabRoutePageBuilder({
    super.key,
    this.initialTab,
    required this.tabs,
    required this.layoutBuilder,
  });

  final String? initialTab;
  final List<String> tabs;
  final Widget Function(
    BuildContext context,
    List<Widget> children,
  )
  layoutBuilder;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: initialTab != null ? tabs.indexOf(initialTab!) : 0,
      length: tabs.length,
      child: _TabPageScope(
        tabs: tabs,
        child: Builder(
          builder: (context) {
            final routerDelegate = SpiderRouter.of(context);
            final tabController = DefaultTabController.of(context);

            return _TabSystemNavigatorAdapter(
              router: routerDelegate,
              tabs: tabs,
              builder: (context) => layoutBuilder(
                context,
                tabs.map(
                  (tab) {
                    return routerDelegate.config.buildByPath(
                      path: tab,
                      context: context,
                      getTabRouteData: false,
                    );
                  },
                ).toList(),
              ),
              tabController: tabController,
            );
          },
        ),
      ),
    );
  }
}

/// Synchronize the router and the tab controller.
/// Router → TabController
/// TabController → Router
class _TabSystemNavigatorAdapter extends StatefulWidget {
  const _TabSystemNavigatorAdapter({
    required this.router,
    required this.tabs,
    required this.builder,
    required this.tabController,
  });

  final SpiderRouter router;
  final TabController tabController;
  final List<String> tabs;
  final WidgetBuilder builder;

  @override
  State<_TabSystemNavigatorAdapter> createState() =>
      _TabSystemNavigatorAdapterState();
}

class _TabSystemNavigatorAdapterState
    extends State<_TabSystemNavigatorAdapter> {
  void _adaptTab() {
    final uri = Router.of(context).routeInformationProvider!.value.uri;
    final path = widget.tabs.elementAt(widget.tabController.index);

    debugPrint('uri: $uri, path: $path');

    SystemNavigator.routeInformationUpdated(
      uri: Uri.parse(p.join(uri.toString(), path)),
    );
  }

  void _adaptRouter() {
    final uri = widget.router.currentConfiguration;
    if (uri == null) return;

    final path = uri.path;
    final index = widget.tabs.indexOf(path);
    if (index != -1) {
      widget.tabController.animateTo(index);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.tabController.addListener(_adaptTab);
    widget.router.addListener(_adaptRouter);
  }

  @override
  void dispose() {
    widget.tabController.removeListener(_adaptTab);
    widget.router.removeListener(_adaptRouter);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _TabSystemNavigatorAdapter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabController != widget.tabController) {
      widget.tabController.addListener(_adaptTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context);
  }
}
