/// Los textos del santo patrono del año. Editalos a mano.
///
/// Lo que se afirma acá tiene que ser verdad: la costumbre de sortear un
/// patrono al empezar el año la cuenta Santa Faustina en su Diario, n. 360.
library;

import 'package:material_ui/material_ui.dart';

const patronTradition =
    'Santa Faustina Kowalska cuenta en su Diario (n. 360) una costumbre de su '
    'convento: el día de Año Nuevo, cada hermana recibía por sorteo un patrono '
    'para todo el año. Es una invitación a conocer a un santo, pedirle que '
    'interceda por vos y dejar que su ejemplo te acerque a Cristo.';

const patronPrayer =
    'Ven, Espíritu Santo, llena los corazones de tus fieles y enciende en '
    'ellos el fuego de tu amor.';

const patronCaveat =
    'El santo sale al azar entre todos los de la app. Es una ayuda para rezar, '
    'no una revelación ni una predicción. Lo importante empieza después.';

/// Una manera concreta de caminar el año con el patrono.
class PatronStep {
  const PatronStep(this.icon, this.title, this.text);

  final IconData icon;
  final String title;
  final String text;
}

const patronSteps = <PatronStep>[
  PatronStep(
    Icons.auto_stories_rounded,
    'Conocé su vida',
    'Empezá por su ficha: quién fue, cuándo vivió y qué le costó. Si tiene '
        'libros recomendados, elegí uno para el año.',
  ),
  PatronStep(
    Icons.volunteer_activism_rounded,
    'Pedile que rece por vos',
    'Una frase por día alcanza. Contale también lo que te preocupa y a quién '
        'querés encomendar.',
  ),
  PatronStep(
    Icons.church_rounded,
    'Celebrá su fiesta',
    'Si podés, andá a Misa ese día y ofrecela por una intención.',
  ),
  PatronStep(
    Icons.local_fire_department_rounded,
    'Imitá una virtud suya',
    'Una sola, en algo concreto y durante todo el año.',
  ),
];
