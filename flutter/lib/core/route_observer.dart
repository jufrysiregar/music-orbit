import 'package:flutter/material.dart';

/// A single app-wide [RouteObserver] so widgets (e.g. the animated starfield) can pause
/// their infinite animations when another route is pushed on top — freeing the GPU during
/// page transitions (Settings / About / Back) that otherwise felt laggy.
final RouteObserver<ModalRoute<void>> orbitRouteObserver = RouteObserver<ModalRoute<void>>();
