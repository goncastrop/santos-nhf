import 'package:material_ui/material_ui.dart';

/// El cuerpo de una pantalla de lectura: una columna en el teléfono y, si hay
/// lugar, [start] y [end] lado a lado. Se desplaza todo el ancho y no solo la columna
/// del medio, para que la rueda del mouse ande en cualquier parte.
class TwoColumnBody extends StatelessWidget {
  const TwoColumnBody({
    super.key,
    this.controller,
    this.header = const [],
    required this.start,
    this.end = const [],
    this.startFlex = 1,
    this.endFlex = 1,
  });

  final ScrollController? controller;
  final List<Widget> header;
  final List<Widget> start;
  final List<Widget> end;
  final int startFlex;
  final int endFlex;

  /// Desde qué ancho entran las dos columnas.
  static const wideFrom = 840.0;

  static Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = end.isNotEmpty && constraints.maxWidth >= wideFrom;
      return SingleChildScrollView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(24, wide ? 32 : 12, 24, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 1040 : 560),
            child: _column([
              ...header,
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: startFlex, child: _column(start)),
                    const SizedBox(width: 56),
                    Expanded(flex: endFlex, child: _column(end)),
                  ],
                )
              else ...[
                ...start,
                if (end.isNotEmpty) const SizedBox(height: 28),
                ...end,
              ],
            ]),
          ),
        ),
      );
    },
  );
}
