import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:share_plus/share_plus.dart';

import '../credits.dart';
import '../theme.dart';
import '../utils/app_paths.dart';
import '../utils/feast.dart';
import '../utils/patron.dart';
import 'common.dart';
import 'saint_card.dart';

/// El lienzo de la imagen que se comparte: vertical 4:5, la proporción que
/// las redes muestran entera sin recortar.
const shareImageSize = Size(1080, 1350);

/// La tarjeta preparada para publicar: la misma que dibuja la app, agrandada
/// y con el nombre del programa, sobre el fondo de capilla.
///
/// Es de tamaño fijo y no de la pantalla: la imagen que sale de un teléfono
/// chico tiene que ser igual a la que sale de una tablet.
class ShareCardImage extends StatelessWidget {
  const ShareCardImage({super.key, required this.saint, required this.scores});

  final SaintInfo saint;
  final SaintScores? scores;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final feast = feastLong(saint.feastMonth, saint.feastDay);

    return SizedBox(
      width: shareImageSize.width,
      height: shareImageSize.height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1,
            colors: [Color(0xFF241D44), Palette.ink],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(90, 64, 90, 56),
          child: Column(
            children: [
              Text(
                'EL SANTO DEL DÍA',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 30,
                  color: Palette.gold,
                  letterSpacing: 10,
                ),
              ),
              const SizedBox(height: 18),
              const Ornament(width: 260),
              const Spacer(),
              SaintCard(saint: saint, scores: scores, width: 620),
              const Spacer(),
              if (feast != null) ...[
                Text(
                  feast.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 24,
                    color: Palette.gold,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 18),
              ],
              const ProgramLogo(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hasta tres cartas para el abanico: la más nueva al frente, que en el
/// momento del festejo es la que completó el álbum.
List<CollectedCard> fanCards(List<CollectedCard> cards) {
  final sorted = [...cards]
    ..sort((a, b) => b.obtainedAt.compareTo(a.obtainedAt));
  return sorted.take(3).toList();
}

/// Hasta tres cartas abiertas en abanico: la primera al frente y al centro,
/// las otras dos inclinadas detrás. [width] es el ancho de la del centro.
class CardFan extends StatelessWidget {
  const CardFan({super.key, required this.cards, required this.width});

  final List<CollectedCard> cards;
  final double width;

  static const _sideScale = 0.82;
  static const _angle = 0.13;

  @override
  Widget build(BuildContext context) {
    final side = width * _sideScale;
    final offset = width * 0.42;
    Widget card(CollectedCard c, double w) =>
        SaintCard(saint: c.saint, scores: c.scores, width: w);
    Widget tilted(CollectedCard c, int direction) => Transform.translate(
      offset: Offset(offset * direction, width * 0.06),
      child: Transform.rotate(angle: _angle * direction, child: card(c, side)),
    );
    return SizedBox(
      // Lo justo para el abanico: el giro de las cartas de los costados se
      // pinta un poco por fuera, dentro del margen del lienzo.
      width: cards.length > 1 ? width * 1.7 : width,
      height: width / cardAspectRatio * 1.08,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (cards.length > 2) tilted(cards[2], 1),
          if (cards.length > 1) tilted(cards[1], -1),
          if (cards.isNotEmpty) card(cards.first, width),
        ],
      ),
    );
  }
}

/// La imagen para festejar el álbum completo, con el mismo fondo y el mismo
/// marco que [ShareCardImage]. [cards] son las del abanico ([fanCards]).
class AlbumCompleteShareImage extends StatelessWidget {
  const AlbumCompleteShareImage({
    super.key,
    required this.cards,
    required this.total,
  });

  final List<CollectedCard> cards;
  final int total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: shareImageSize.width,
      height: shareImageSize.height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1,
            colors: [Color(0xFF241D44), Palette.ink],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(90, 64, 90, 56),
          child: Column(
            children: [
              Text(
                'ÁLBUM COMPLETO',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 30,
                  color: Palette.gold,
                  letterSpacing: 10,
                ),
              ),
              const SizedBox(height: 18),
              const Ornament(width: 260),
              const Spacer(),
              CardFan(cards: cards, width: 500),
              const Spacer(),
              Text(
                '$total de $total',
                style: textTheme.displaySmall?.copyWith(
                  fontSize: 64,
                  color: Palette.goldLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'SANTOS EN MI ÁLBUM',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 24,
                  color: Palette.gold,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 28),
              const ProgramLogo(height: 110),
            ],
          ),
        ),
      ),
    );
  }
}

/// La imagen para contar qué santo acompaña este año, con el mismo fondo y el
/// mismo marco que [ShareCardImage].
class PatronShareImage extends StatelessWidget {
  const PatronShareImage({
    super.key,
    required this.saint,
    required this.scores,
    required this.year,
  });

  final SaintInfo saint;
  final SaintScores? scores;
  final int year;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: shareImageSize.width,
      height: shareImageSize.height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1,
            colors: [Color(0xFF241D44), Palette.ink],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(90, 64, 90, 56),
          child: Column(
            children: [
              Text(
                'MI ${patronWord(saint.name).toUpperCase()} $year',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 30,
                  color: Palette.gold,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: 18),
              const Ornament(width: 260),
              const Spacer(),
              SaintCard(saint: saint, scores: scores, width: 600),
              const Spacer(),
              // Hay nombres largos: el renglón se achica en vez de cortarse.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  patronInvocation(saint.name),
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 40,
                    color: Palette.goldLight,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const ProgramLogo(height: 110),
            ],
          ),
        ),
      ),
    );
  }
}

/// Saca la foto de [PatronShareImage] y devuelve el PNG.
Future<Uint8List> capturePatron(
  BuildContext context, {
  required SaintInfo saint,
  required SaintScores? scores,
  required int year,
}) => captureShareImage(
  context,
  image: PatronShareImage(saint: saint, scores: scores, year: year),
  illustrations: [saint.illustrationUrl],
);

/// Saca la foto de [ShareCardImage] y devuelve el PNG.
Future<Uint8List> captureShareCard(
  BuildContext context, {
  required SaintInfo saint,
  required SaintScores? scores,
}) => captureShareImage(
  context,
  image: ShareCardImage(saint: saint, scores: scores),
  illustrations: [saint.illustrationUrl],
);

/// Saca la foto de [AlbumCompleteShareImage] y devuelve el PNG.
Future<Uint8List> captureAlbumComplete(
  BuildContext context, {
  required List<CollectedCard> cards,
  required int total,
}) {
  final shown = fanCards(cards);
  return captureShareImage(
    context,
    image: AlbumCompleteShareImage(cards: shown, total: total),
    illustrations: [for (final c in shown) c.saint.illustrationUrl],
  );
}

/// Saca la foto de [image], un lienzo de [shareImageSize], y devuelve el PNG.
///
/// La dibuja fuera de la pantalla en el overlay, que es la forma de que se
/// pinte de verdad —un `Offstage` no pinta y no habría nada que fotografiar—,
/// y la saca de ahí apenas termina. [illustrations] son las URLs de las
/// ilustraciones que aparecen en el lienzo, para precargarlas.
Future<Uint8List> captureShareImage(
  BuildContext context, {
  required Widget image,
  Iterable<String?> illustrations = const [],
}) async {
  // Las ilustraciones viajan por red: si no están listas, la foto sale con el
  // fondo del placeholder.
  for (final url in illustrations.nonNulls) {
    final ImageProvider provider = kIsWeb
        ? NetworkImage(url)
        : CachedNetworkImageProvider(url);
    try {
      if (context.mounted) await precacheImage(provider, context);
    } catch (_) {
      // Sin ilustración la tarjeta cae en el monograma, que también se
      // comparte bien.
    }
  }
  // El logo es un asset y también se decodifica de forma asíncrona: sin
  // precargarlo, la foto puede salir sin él.
  if (context.mounted) {
    await precacheImage(const AssetImage(programLogoAsset), context);
  }
  if (!context.mounted) {
    throw StateError('La pantalla se cerró antes de armar la imagen.');
  }

  final boundary = GlobalKey();
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      // Lejos de la pantalla, pero dentro del árbol: se pinta igual.
      left: -shareImageSize.width - 100,
      top: 0,
      child: RepaintBoundary(key: boundary, child: image),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
  try {
    // La ilustración aparece con un fundido de 200 ms: sacarla antes deja la
    // cara a medio aparecer.
    await Future<void>.delayed(const Duration(milliseconds: 320));
    await WidgetsBinding.instance.endOfFrame;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('No se pudo generar la imagen.');
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    entry.remove();
  }
}

/// El link a la ficha de [saint], que se lee sin cuenta ni app. Siempre al
/// sitio público: el que lo recibe no está en esta máquina ni en este teléfono.
String saintUrl(SaintInfo saint) => '$siteUrl${AppPaths.saint(saint.slug)}';

/// Botón de compartir de la ficha: arma la imagen y la pasa al menú de
/// compartir del sistema.
///
/// No todos los navegadores saben compartir archivos —en una computadora casi
/// ninguno—, así que en la web, cuando compartir no sale, bajamos la imagen
/// nosotros y lo decimos. El plan B del plugin no sirve acá: mete la imagen
/// entera dentro de la URL de un ancla, y con una tarjeta de 1080 × 1350 eso
/// es un megabyte de URL que algunos navegadores rechazan sin avisar.
class ShareCardButton extends StatelessWidget {
  const ShareCardButton({super.key, required this.saint, required this.scores});

  final SaintInfo saint;
  final SaintScores? scores;

  @override
  Widget build(BuildContext context) => ShareImageButton(
    capture: (context) =>
        captureShareCard(context, saint: saint, scores: scores),
    fileName: saint.slug,
    text: '${saint.name} · El santo del día de $programName',
    subject: saint.name,
    link: saintUrl(saint),
    label: 'COMPARTIR LA TARJETA',
  );
}

/// Arma una imagen con [capture] y la pasa al menú de compartir del sistema,
/// o la descarga en la web cuando el navegador no sabe compartir archivos.
class ShareImageButton extends StatefulWidget {
  const ShareImageButton({
    super.key,
    required this.capture,
    required this.fileName,
    required this.text,
    required this.subject,
    required this.label,
    this.link,
  });

  final Future<Uint8List> Function(BuildContext context) capture;

  /// Sin extensión: siempre es un PNG.
  final String fileName;
  final String text;
  final String subject;
  final String label;

  /// Va en un renglón aparte después del texto.
  final String? link;

  @override
  State<ShareImageButton> createState() => _ShareImageButtonState();
}

class _ShareImageButtonState extends State<ShareImageButton> {
  bool _working = false;

  Future<void> _share() async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final bytes = await widget.capture(context);
      final name = '${widget.fileName}.png';
      try {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(bytes, mimeType: 'image/png', name: name)],
            // XFile.fromData no tiene ruta y algunas plataformas necesitan el
            // nombre aparte.
            fileNameOverrides: [name],
            text: [widget.text, ?widget.link].join('\n'),
            subject: widget.subject,
            // En iPad y en Mac la hoja de compartir sale de acá.
            sharePositionOrigin: _origin(),
            downloadFallbackEnabled: false,
          ),
        );
      } catch (e) {
        // Fuera de la web no hay plan B: si el sistema no pudo compartir, es
        // un error de verdad.
        if (!kIsWeb) rethrow;
        debugPrint('Compartir falló, bajamos la imagen: $e');
        await FileSaver.instance.saveFile(
          name: widget.fileName,
          bytes: bytes,
          fileExtension: 'png',
          mimeType: MimeType.png,
        );
        final copied = await _copyLink();
        if (mounted) {
          showMessage(
            context,
            'Tu navegador no puede compartir archivos: te descargamos la '
            'imagen${copied ? ' y copiamos el link' : ''}. Desde el celular, el botón abre el menú para compartir.',
          );
        }
      }
    } catch (e) {
      debugPrint('No pudimos compartir la imagen: $e');
      if (mounted) {
        showMessage(context, 'No pudimos compartir la imagen.', error: true);
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  /// La imagen descargada va sola: el link queda listo para pegar al lado.
  Future<bool> _copyLink() async {
    final link = widget.link;
    if (link == null) return false;
    try {
      await Clipboard.setData(ClipboardData(text: link));
      return true;
    } catch (_) {
      return false;
    }
  }

  Rect? _origin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _working ? null : _share,
      icon: _working
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Palette.gold,
              ),
            )
          : const Icon(Icons.ios_share_rounded),
      label: Text(_working ? 'ARMANDO LA IMAGEN…' : widget.label),
    );
  }
}
