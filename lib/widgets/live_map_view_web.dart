import 'dart:ui_web' as ui_web;
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Real interactive Google Maps iframe embed for Flutter Web
class LiveMapView extends StatefulWidget {
  const LiveMapView({
    super.key,
    required this.query,
    required this.placeTitle,
    required this.landmarkPrimary,
    required this.landmarkSecondary,
  });

  final String query;
  final String placeTitle;
  final String landmarkPrimary;
  final String landmarkSecondary;

  @override
  State<LiveMapView> createState() => _LiveMapViewState();
}

class _LiveMapViewState extends State<LiveMapView> {
  static int _counter = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _counter++;
    _viewType = 'local-narrative-google-map-$_counter';
    final encodedQuery = Uri.encodeComponent(widget.query);
    final embedUrl =
        'https://maps.google.com/maps?q=$encodedQuery&t=&z=16&ie=UTF8&iwloc=B&output=embed';

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = embedUrl
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allowFullscreen = true
        ..loading = 'lazy'
        ..referrerPolicy = 'no-referrer-when-downgrade';
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
