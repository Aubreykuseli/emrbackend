import 'package:flutter/widgets.dart';

/// Global navigator key so non-widget code — specifically ApiClient, deep in
/// the network layer with no BuildContext or Riverpod ref of its own — can
/// force a redirect to the login screen when a session genuinely expires
/// (refresh token rejected), instead of leaving every open screen sitting
/// on stale data with silently-failing API calls.
///
/// Kept in its own file with no app imports so ApiClient can depend on it
/// without creating an import cycle back through routes.dart -> screens ->
/// providers -> ApiClient.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
