import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../screens/patron_screen.dart';
import '../theme.dart';
import '../utils/patron.dart';
import 'common.dart';
import 'saint_illustration.dart';

/// El santo patrono del año en la pestaña Hoy: el que acompaña, y la
/// invitación cuando hay uno por recibir. En diciembre pueden salir los dos.
class PatronSection extends StatelessWidget {
  const PatronSection({super.key, required this.status, required this.today});

  final PatronStatus status;

  /// El día argentino de hoy.
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final patron = patronFor(status, today.year);
    final next = nextPatron(status, today.year);
    final receivable = status.receivableYear;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (patron != null)
          _Companion(patron: patron, next: next, today: today),
        if (patron != null && receivable != null) const SizedBox(height: 12),
        if (receivable != null) _Invitation(year: receivable),
      ],
    );
  }
}

class _Companion extends StatelessWidget {
  const _Companion({
    required this.patron,
    required this.next,
    required this.today,
  });

  final PatronView patron;
  final PatronView? next;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final saint = patron.saint;
    final feast = isFeastOn(saint, today);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: feast
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Palette.gold, width: 1.5),
            )
          : null,
      child: InkWell(
        onTap: () => PatronScreen.open(context, patron.year),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 66,
                height: 88,
                child: ClipPath(
                  clipper: const ArchClipper(),
                  child: SaintIllustration(
                    url: saint.illustrationUrl,
                    name: saint.name,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow('Tu ${patronWord(saint.name)} ${patron.year}'),
                    const SizedBox(height: 6),
                    Text(
                      patronInvocation(saint.name),
                      style: textTheme.titleMedium?.copyWith(
                        color: Palette.parchment,
                      ),
                    ),
                    if (feast) ...[
                      const SizedBox(height: 4),
                      Text(
                        '¡Hoy es su fiesta!',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Palette.goldLight,
                        ),
                      ),
                    ],
                    if (next case final n?) ...[
                      const SizedBox(height: 4),
                      Text(
                        'En ${n.year} te acompaña ${n.saint.name}',
                        style: textTheme.bodySmall?.copyWith(
                          color: Palette.parchmentDim,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Palette.parchmentDim,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Invitation extends StatelessWidget {
  const _Invitation({required this.year});

  final int year;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ReceivePatronScreen.open(context, year),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Santo patrono del año'),
              const SizedBox(height: 8),
              Text(
                'Recibí tu santo patrono para $year',
                style: textTheme.titleMedium?.copyWith(
                  color: Palette.goldLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Un santo para conocer, rezarle y caminar juntos todo el año.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Palette.parchmentDim,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
