import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../utils/app_paths.dart';
import 'catalog_screen.dart';
import 'map_screen.dart';
import 'timeline_screen.dart';

enum ExploreView {
  list('/santos'),
  timeline(AppPaths.timeline),
  map(AppPaths.map);

  const ExploreView(this.path);

  /// Its web address.
  final String path;
}

/// The Santos tab: the ways of exploring the catalog, behind one switcher.
/// The shell holds which one is on, because it is part of the web address.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.view, required this.onChanged});

  final ExploreView view;
  final ValueChanged<ExploreView> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: SegmentedButton<ExploreView>(
            segments: const [
              // No icons: with them "LÍNEA DE TIEMPO" wraps to two lines on
              // a phone.
              ButtonSegment(value: ExploreView.list, label: Text('LISTA')),
              ButtonSegment(
                value: ExploreView.timeline,
                label: Text('LÍNEA DE TIEMPO'),
              ),
              ButtonSegment(value: ExploreView.map, label: Text('MAPA')),
            ],
            selected: {view},
            showSelectedIcon: false,
            onSelectionChanged: (s) => onChanged(s.first),
            style: ButtonStyle(
              textStyle: WidgetStatePropertyAll(
                Theme.of(context).textTheme.labelSmall,
              ),
              side: const WidgetStatePropertyAll(
                BorderSide(color: Palette.inkLine),
              ),
              // "LÍNEA DE TIEMPO" se parte en dos renglones en un teléfono;
              // sin esto los dos quedan pegados al borde del botón.
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              ),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: view.index,
            children: const [CatalogScreen(), TimelineScreen(), MapScreen()],
          ),
        ),
      ],
    );
  }
}
