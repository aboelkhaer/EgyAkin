import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Duration _fade(BuildContext context) =>
    NewLookMetrics.reduceMotion(context) ? Duration.zero : NewLookMetrics.tap;

/// The icon in the search box: a small spinner while a search is on its way.
class SearchStatusIcon extends StatelessWidget {
  const SearchStatusIcon({
    super.key,
    required this.searching,
    required this.color,
    required this.activeColor,
  });

  final ValueListenable<bool> searching;
  final Color color;
  final Color activeColor;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    heightFactor: 1,
    child: SizedBox.square(
      dimension: 20,
      child: ValueListenableBuilder<bool>(
        valueListenable: searching,
        builder: (context, busy, _) => AnimatedSwitcher(
          duration: _fade(context),
          child: busy
              ? Padding(
                  key: const ValueKey('search-busy'),
                  padding: const EdgeInsets.all(2),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: activeColor,
                  ),
                )
              : Icon(Icons.search_rounded, size: 20, color: color),
        ),
      ),
    ),
  );
}

/// What the page shows now. Another [view] fades in; the results of the
/// search before stay, dimmed, until the next ones take their place.
class SearchViews extends StatelessWidget {
  const SearchViews({
    super.key,
    required this.view,
    required this.searching,
    required this.child,
  });

  final SearchView view;
  final ValueListenable<bool> searching;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: _fade(context),
    layoutBuilder: (current, previous) =>
        Stack(fit: StackFit.expand, children: [...previous, ?current]),
    child: KeyedSubtree(
      key: ValueKey(view),
      child: view != SearchView.results
          ? child
          : ValueListenableBuilder<bool>(
              valueListenable: searching,
              builder: (context, busy, results) => AnimatedOpacity(
                key: const ValueKey('search-results'),
                duration: _fade(context),
                opacity: busy ? .5 : 1,
                child: results,
              ),
              child: child,
            ),
    ),
  );
}

enum SearchView { idle, loading, results }
