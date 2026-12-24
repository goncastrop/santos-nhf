# Santos NHF — Flutter & Serverpod project

App de la sección "El santo del día" del streaming católico **No Hacemos Fotocopias**.
Los usuarios coleccionan las tarjetas estilo FIFA de los santos (una por día, más un mazo
inicial de 5), leen su biografía y oración, y saltan al fragmento del programa en YouTube.
El roadmap completo, con las fases de juego individual y social, está en `ROADMAP.md`.

## Cómo está armada

This project is a Flutter app (frontend) backed by a Serverpod server (backend). Always build the app's backend with Serverpod.
Build for multiple users, use Serverpod's built-in authentication, which is already set up in `lib/server.dart`.

**Servidor (`saints_nhf_server/lib/src/`)**

- `saints/`: modelo `Saint` (tabla `saint`, con los 6 puntajes como columnas, estado
  `draft`/`published`, fecha de fiesta, años de nacimiento y muerte, temporada/capítulo,
  `youtubeUrl`, `illustrationPath` en el storage público), `SaintRevision` (snapshot JSON
  previo a cada edición admin), DTOs públicos `SaintInfo` (sin puntajes) y `SaintScores`,
  `SaintEndpoint` (catálogo público, sin login), `SaintMapper` y `seed_saints.dart` (10 santos
  de ejemplo que se insertan en desarrollo si la tabla está vacía; sus puntajes son inventados,
  y `backfillExampleYears` les completa los años si la base de desarrollo es anterior a esas
  columnas).
- `collection/`: `PlayerProfile` (por usuario: mazo inicial otorgado y día del último
  reclamo), `UserSaintCard` (cartas por usuario), `CollectionService` (reglas: mazo inicial
  de 5, una carta por día en calendario argentino UTC-3, prioriza el santo cuya fiesta es
  hoy, sin duplicados) y `CollectionEndpoint` (requiere login).
- `admin/`: `AdminSaintEndpoint` (CRUD con revisiones, restauración y subida de
  ilustración; requiere scope `admin`), `AdminAccessEndpoint` (consultar/solicitar acceso:
  se otorga si el email está en `adminEmails` de `config/passwords.yaml`) y
  `AdminUsersEndpoint` (dar/quitar admin por email).
- `questions/`: banco de preguntas (`Question`, 4 opciones), `QuestionService`, y el quiz
  diario (`QuizService`, `QuizEndpoint`): una pregunta por día sobre un santo de tu
  colección, con racha guardada en `PlayerProfile`. `QuestionSeen` (tabla `question_seen`,
  par jugador + pregunta) recuerda qué preguntas ya le tocaron a cada uno:
  `QuestionService.pickForPlayer` elige siempre entre las que nunca vio y solo cuando se
  agota el pozo vuelve a las vistas hace más tiempo, al azar dentro de la mitad más vieja.
  El Sacristán no se registra ahí (no tiene usuario) y sigue usando `randomFor`. En el duelo
  además se excluyen las preguntas ya jugadas en ese mismo duelo (`_usedQuestionIds`).
- `questions/contemporary_questions.dart`: la pregunta "¿De quién fue contemporáneo…?", que
  nadie carga. Sale de los años de nacimiento y muerte: una por santo publicado que tenga con
  quién emparejarse (hoy 54 de 61), con una sola opción contemporánea y tres que seguro no lo
  fueron, tomadas entre los no contemporáneos más cercanos. Las fechas "c." se leen con 5 años
  de margen hacia el lado que haga dudosa la respuesta, contemporáneos son los que vivieron a la
  vez al menos 10 años (o la mitad de la vida más corta), y una opción equivocada tiene que
  quedar a 30 años o más; lo que cae en el medio no se ofrece nunca. Se guardan como filas
  comunes de `question` con `kind: contemporary` y `optionSaintIds`, así que la pregunta del
  día, el duelo, la Letanía y la trivia las usan sin saberlo. `sync` las pone al día y corre al
  arrancar el servidor (en todos los modos) y después de cada escritura de santos (editor,
  borrado, importación CSV, `seed_demo_saints`); una que sigue siendo verdad se conserva, y una
  que dejó de serlo se reescribe en el lugar, con el mismo id. El panel admin no las deja
  editar ni borrar y el CSV de preguntas no las exporta ni las importa. `QuizQuestion` lleva los
  `optionSaintIds` en el orden en que se ven, y `QuizView` muestra los años de cada opción
  cuando la respuesta queda en pantalla.
- `duel/`: motor del duelo (`DuelService`) con tablas `duel`, `duel_deck` y `duel_round`,
  `DuelEndpoint`, y la máquina "El Sacristán" (id fijo `11111111-1111-4111-8111-111111111111`,
  juega dentro de la misma transacción tras cada jugada humana). Reglas en `ROADMAP.md`.
- `live/`: la trivia en vivo estilo Kahoot (`LiveGame`, `LiveAnswer`, `LiveService`,
  `LiveEndpoint` público y `AdminLiveEndpoint`). Las preguntas se abren y cierran con
  `LiveFutureCall` (por eso `futureCall.scanInterval` es de 1 segundo en la config) y el stream
  `live.watch` manda la vista entera en cada cambio. Las vistas salen de una sola foto en
  memoria por cambio y los avisos van por `session.messages` con alcance local: anda porque
  producción es un solo servidor; con dos haría falta Redis. Reglas en `ROADMAP.md`.
- `live/live_prize_service.dart`: los premios físicos de la trivia (`LivePrize` en la tabla
  `live_prize`, `LivePrizeEndpoint` para el ganador y `AdminPrizeEndpoint`). Cada partida puede
  tener `physicalPrizes` para los mejores puntajes, del mismo ranking que las cartas (el primero
  puede llevarse las dos cosas). Al terminar, cada ganador recibe un código `NHF-XXXXXX` y
  `claimWindow` (7 días) para reclamarlo en Mis premios, donde elige compartir un email: es el
  único lugar donde un admin ve un email de jugador, y solo después del reclamo. Quien escribe
  al programa con el código se valida en el panel (`lookup` acepta el código escrito de
  cualquier forma). Vencido sin reclamar, el admin lo pasa al siguiente del ranking que no haya
  tenido premio en esa partida (`passToNext`, con código y plazo nuevos). Borrar la cuenta borra
  sus premios. Los 7 días también están escritos en la ayuda, los términos y el formulario de
  la trivia: si cambia el plazo, cambian esos textos.
- `duel/duel_events.dart`: cada jugada avisa por el canal del duelo y por el de cada jugador,
  y los streams `duel.watch` y `duel.watchMine` mandan el tablero y la lista actualizados.
  Los tests de streams que reaccionan a otra llamada en curso van en un grupo con
  `rollbackDatabase: RollbackDatabase.disabled` (ver `duel_stream_test.dart`): el proxy de
  rollback no permite dos consultas a la vez.
- `litany/`: "La Letanía", el juego individual (`LitanyRun` en la tabla `litany_run`,
  `LitanyService`, `LitanyEndpoint`, DTO `LitanyView`). Una corrida de preguntas sobre los
  santos del álbum con 3 vidas: acertar suma `basePoints` por el multiplicador, que sube un
  paso cada `streakPerStep` aciertos seguidos hasta `maxMultiplier`; errar cuesta una vida y
  corta la racha. Hay como máximo una corrida sin terminar por jugador, así que volver a la
  pantalla la retoma en lugar de perder el puntaje. `askedQuestionIds` evita repetir dentro de
  la corrida incluso cuando el pozo global ya se agotó. Al terminar, el puntaje queda en
  `PlayerProfile.litanyBest` y entra en `Leaderboard.byLitany`. Las reglas (`maxLives`,
  `maxMultiplier`) viajan en el DTO para que la app no tenga su propia copia de los números.
- `social/`: `ProfileService` (nombre público y código de amigo), `FriendsEndpoint`
  (amistad inmediata por código, tabla `friendship` con el par ordenado) y
  `LeaderboardEndpoint` (rankings con SQL crudo para contar cartas).
- `books/`: libros recomendados de cada santo (`SaintBook` en la tabla `saint_book`, con
  `BookKind` como categoría única), `BookService` (orden de lectura: primero lo que escribió el
  santo —`obra`, `autobiografia`, `compilado`—, después lo que se escribió sobre él, y dentro de
  cada grupo por `position`) y `seed_books.dart`. Viajan en `SaintDetail`, no en `SaintInfo`: el
  catálogo se pide entero y en cada duelo, así que la lista de lectura solo baja al abrir la
  ficha. Por lo mismo no está en el snapshot offline. Se administran con `AdminBookEndpoint`.
- `meetings/`: con qué santos se conoció en vida cada uno (`SaintMeeting` en la tabla
  `saint_meeting`, un par por fila con el id menor primero, en cascada con los dos santos, y
  `MeetingService`). No se deduce de los años: vivir a la vez no es haberse conocido, así que se
  carga a mano, desde el editor admin (`AdminMeetingEndpoint`, cada cambio se guarda solo y vale
  para los dos) o por el CSV `encuentros`. `whyNot` rechaza solo lo imposible: un santo consigo
  mismo o dos que no vivieron en la misma época, con el margen de las fechas "c." de la pregunta
  de contemporáneos. Viajan en `SaintDetail.metSaints` (solo los publicados, del más antiguo al
  más nuevo) por la misma razón que los libros, y la ficha esconde la sección si está vacía.
- `push/`: notificaciones push. `PushDevice` (tabla `push_device`, un token de FCM por
  dispositivo, en cascada con el usuario), `PushEndpoint` (registrar y dar de baja el dispositivo,
  preferencias por `PushTopic`, guardadas en `PlayerProfile.mutedPushTopics`) y `PushService`,
  cuyo `notify` respeta las preferencias, olvida los tokens inválidos y nunca lanza. El envío pasa
  por `PushService.sender`: hoy `LogPushSender`, que lo escribe en el log porque Firebase no está
  configurado; los tests ponen uno que graba. `duel/duel_notifications.dart` decide el aviso de
  cada jugada comparando el duelo antes y después (`DuelMark`), así una ronda suena una sola vez.
- `patron/`: el santo patrono del año (`YearPatron` en la tabla `year_patron`, uno por jugador y
  año calendario argentino, `PatronService`, `PatronEndpoint`). `yearOffered` decide para qué año
  se recibe: en diciembre, ya el siguiente. Sale al azar entre los publicados que no tuvo en años
  anteriores, no se vuelve a sortear (otra llamada devuelve el mismo) y trae su carta con
  `CardSource.patron` si faltaba. `keep` conserva el del año anterior. Si el santo se despublica,
  se puede recibir otro. A las apps ese origen les llega como `starter`
  (`CollectionService.sourceForApp`), porque las versiones de Android anteriores no lo conocen y
  no podrían leer el álbum. Toma el mismo candado que la carta del día
  (`CollectionService.lockedProfile`).
- `codes/`: códigos de desbloqueo (`UnlockCode`, `UnlockRedemption`), canje en
  `CollectionService.redeem` y `AdminCodesEndpoint`.
- `admin/csv_catalog.dart` + `AdminCatalogEndpoint`: export/import CSV de santos, preguntas,
  libros y encuentros (paquete `csv`, cabeceras en español, upsert por `slug` / `id`, los
  encuentros por el par de slugs, vista previa con `apply: false`). `saints/saint_revisions.dart` guarda revisiones y lo usan tanto el
  editor como la importación.
- `saints/saint_title.spy.yaml`: enum `SaintTitle` con los títulos litúrgicos (doctor, mártir,
  virgen…), guardado en `Saint.titles` y expuesto en `SaintInfo`. El enum está ordenado de más a
  menos distintivo: el primero que tiene un santo es el que sale como medalla en la tarjeta. El
  femenino se deduce de si el nombre empieza con "Santa"/"Beata" (`utils/titles.dart` en la app).
- `saints/saint_endpoint.dart#recentChanges`: notas del parche a partir de las revisiones.
- `questions/option_order.dart`: las opciones se guardan en el orden en que las cargó el admin,
  pero cada jugador las ve barajadas con una permutación estable derivada de una semilla
  (usuario + día + pregunta en la pregunta del día; ronda + jugador + pregunta en el duelo).
  Los índices de respuesta se guardan siempre en el orden original: la traducción pasa solo al
  entrar (`toQuiz`) y al salir (`toStored`).
- `stats/` + `admin/admin_stats_endpoint.dart`: las métricas del panel admin (`AppStats`, con la
  serie diaria `DailyStat`, cohortes semanales `CohortStat` y rangos `StatBucket`). No hay log de
  eventos: `StatsService` las calcula con SQL crudo sobre las fechas que ya guardan las tablas, y
  "activo un día" es haber dejado cualquier rastro ese día (carta, pregunta vista, corrida de
  Letanía, duelo creado, respuesta de trivia, canje o alta de la cuenta). Lo que no deja rastro,
  como entrar a la app sin hacer nada, no se puede medir. La pantalla es
  `screens/admin/admin_stats_screen.dart`. Las fichas leídas y los clics a YouTube sí se
  registran a propósito (`SaintEvent` en la tabla `saint_event`, `saint_events.dart`):
  `saint.detail` cuenta la lectura y la app llama a `saint.trackYoutube` sin esperar
  (`openShowLink`). Con cuenta, una vez por jugador, santo, tipo y día (índice único con
  `ON CONFLICT DO NOTHING`); sin cuenta, cada visita y sin nada que identifique; los admins no
  cuentan. Borrar la cuenta borra sus lecturas, y la política de privacidad lo dice.
- `util/argentina_day.dart`: el "día" del juego es el día calendario en Argentina.

Los puntajes solo viajan al cliente dentro de `CollectedCard` (santo ya coleccionado) o
por los endpoints admin. El catálogo público nunca los incluye.

**App Flutter (`saints_nhf_flutter/lib/`)**

- `theme.dart`: paleta "capilla nocturna" (tinta, dorado, pergamino) con Cinzel para
  títulos y Nunito Sans para texto.
- Material: desde Flutter 3.50 `package:flutter/material.dart` está obsoleto y el proyecto importa
  `package:material_ui/material_ui.dart` (que también exporta `widgets.dart`). Los paquetes que
  siguen en el Material viejo —el `SignInWidget` de Serverpod, `google_fonts` 8— leen otro
  `ThemeData`: `main.dart` pone `MaterialUiCompatibilityBridge` en el `builder` del `MaterialApp`
  para pasarles el tema, y `theme.dart` aplica las fuentes estilo por estilo (`_withFont`) porque
  el `TextTheme` de `google_fonts` 8 es del tipo viejo. `google_fonts` queda en 8 mientras
  `serverpod_auth_idp_flutter` lo pida; cuando Serverpod migre, se sube a 9 y se quitan el puente y
  `_withFont`. Un `dart fix --apply --code=migrate_design_widgets` hace la migración de imports, pero
  además mueve `flutter_driver` a `dependencies` como paquete de pub: hay que devolverlo.
- Direcciones web (sin `#`, `usePathUrlStrategy`): `utils/app_paths.dart` las define (`/hoy`,
  `/santos`, `/santos/<slug>`, `/patrono/2027`, `/jugar/letania`…) y `routes.dart`
  (`AppLocation.parse`) dice qué abre cada una: una pestaña y, encima, una página. Las pantallas se
  siguen abriendo con `Navigator.push`; para que una tenga dirección, su ruta lleva
  `RouteSettings(name: AppPaths.x)` y `parse` la reconoce. `url_reporter.dart` mantiene la barra del
  navegador al día, también con las pestañas, que no son rutas. `screens/linked_pages.dart` son las
  envolturas para entrar directo desde un link, antes de que estén el catálogo y la sesión. No hay
  historial de pestañas: atrás cierra la pantalla de arriba, como en el teléfono. No cambiar una
  dirección publicada, ni usar una que ya sirve el servidor (`/privacidad`, `/terminos`, `/acerca`,
  `/borrar-cuenta`, `/auth`, `/assets`). Las del panel admin y el álbum de un amigo no tienen. Un
  slug no puede ser `mapa` ni `linea-de-tiempo`, y cambiar el de un santo rompe sus links.
- `state/app_state.dart`: `AppState` (ChangeNotifier con catálogo, colección y acceso
  admin) expuesto con `AppStateScope`; se lee con `AppState.of(context)`. `signedIn` decide
  el modo: sin cuenta solo se carga el catálogo, y `widgets/account_gate.dart` tapa las
  pestañas que necesitan cuenta con una invitación a ingresar (`SignInScreen.open`). Carga primero el
  snapshot local (`state/local_cache.dart`, `shared_preferences`, modelo compartido
  `LocalSnapshot`) y después la red; si la red falla con datos en pantalla, `offline = true`
  y `home_shell` muestra el aviso. Las ilustraciones usan `cached_network_image`.
- Al agregar un plugin de Flutter nuevo, la app web no lo registra hasta que `serverpod start`
  relanza el proceso de Flutter (un `hot_restart` no alcanza): si un plugin falla en silencio,
  esperar el relanzamiento o usar `spawn_flutter_app`. Hoy los plugins son `share_plus`
  (compartir la tarjeta), `file_selector` y `file_saver` (CSV), `image_picker`,
  `url_launcher`, `shared_preferences`, `cached_network_image`, y para las notificaciones
  `firebase_core`, `firebase_messaging` y `flutter_local_notifications` (con `timezone`).
- `notifications.dart`: las notificaciones del teléfono, solo en Android (`supported`). El
  recordatorio local de la carta del día y, si se compiló con los `FIREBASE_*`
  (`pushConfigured`), el token de FCM para el servidor y abrir el duelo al tocar un aviso
  (`navigatorKey`). `offer` pide el permiso una sola vez por dispositivo, en un momento con
  sentido. En la web todo esto queda apagado. Los iconos chicos (`ic_notification`) salen de
  `tools/generar_iconos.sh`.
- `widgets/saint_card.dart`: la tarjeta se dibuja en Flutter a partir de la ilustración y
  los puntajes (`SaintCard`), con dorso (`SaintCardBack`) y animación de giro (`FlipCard`).
  Con `scores == null` se muestra bloqueada en gris.
- `widgets/share_card.dart`: la tarjeta como imagen para redes. `ShareCardImage` es el lienzo
  fijo de 1080 × 1350 (`shareImageSize`), `captureShareCard` lo dibuja en el overlay fuera de
  la pantalla y saca el PNG con `RepaintBoundary.toImage` (fuera del overlay no se pinta y no
  hay foto), y `ShareCardButton` lo pasa a `share_plus`. El botón sale en la ficha solo para
  las cartas que ya tenés. Junto con la imagen va el link a la ficha (`saintUrl`), y si el navegador
  no comparte archivos se descarga la imagen y se copia el link. `captureShareImage` y `ShareImageButton` sirven para cualquier
  lienzo de ese tamaño; el otro es `AlbumCompleteShareImage`, con tres cartas en abanico
  (`CardFan`).
- Álbum completo (`utils/album.dart`): sin cartas por recibir, el lugar de la carta en Hoy
  muestra el santo cuya fiesta es hoy o, si no hay, `cardToReread` (uno de la colección por
  día, en orden fijo). El festejo (`_AlbumCompleteDialog`) sale una vez por cuenta y
  dispositivo, venga la última carta de donde venga, y otra vez si el catálogo crece y se
  vuelve a completar (`LocalCache.albumCelebrated` guarda el total festejado). La fecha de
  completado (`albumCompletedAt` en `CollectionOverview`, `MyProfile` y `FriendSummary`,
  `completedAt` en las entradas de `Leaderboard.byCards`) no se guarda: es el `obtainedAt` de
  la carta publicada más nueva cuando ya están todas (`ProfileService.albumCompletedAt`), así
  que se borra sola cuando se publica un santo nuevo y no hay que escribirla en ningún camino.
  El ranking de álbum desempata por esa misma marca: con las mismas cartas, primero quien
  llegó antes.
- `utils/world.dart` + `assets/world.json`: los contornos del mundo (Natural Earth, dominio
  público) y la proyección Web Mercator. El mapa no usa ningún servicio de teselas: se dibuja
  con un `CustomPainter`, así que anda sin conexión y no hay clave ni cuota. El `LEEME.md` del
  asset explica cómo se generó y con qué tolerancia se simplificó.
- `utils/books.dart` y `utils/years.dart`: etiquetas de las categorías de libro y su agrupación,
  y el formato de los años ("c. 1181 – 1226", "s. XIII", siglos y tramos para la línea de tiempo).
- `screens/`: `sign_in_screen` (SignInWidget de Serverpod, traducido con
  `SignInLocalizationProvider`; sus formularios tienen alto fijo, por eso los títulos son
  cortos y los requisitos de contraseña usan etiquetas breves), `home_shell` (tabs Hoy /
  Santos / Álbum / Jugar / Amigos, con contador de turnos pendientes), `today_screen`
  (carta del día, mazo inicial, pregunta del día, canje de código y, solo para admins, las notas del parche),
  `explore_screen` (la pestaña Santos, con el selector Lista / Línea de tiempo / Mapa),
  `catalog_screen` (buscador y orden por nombre o por fecha de fiesta), `timeline_screen` (tiempo en horizontal, una barra por vida, filas apiladas
  para los contemporáneos, regla de siglos arriba, riel de concilios y hechos de la Iglesia
  entre la regla y las barras —cada uno baja como línea tenue por detrás, tocarlo abre una
  hoja, y un botón al lado del zoom apaga todo el fondo—, minimapa con la densidad por siglo y la
  ventana visible para saltar, y zoom de tres pasos; cada barra muestra cara / nombre / años
  según su propio ancho en píxeles, que es su duración, así que el detalle es por santo y no
  global), `map_screen` (dónde nació y dónde murió cada uno, con interruptor entre las dos
  puntas y un hilo hasta la otra; `InteractiveViewer` para el zoom más botones propios, y tanto
  el trazo de la costa como los marcadores dividen por la escala para no engordar; los
  marcadores que se pisan se agrupan por celda de pantalla, y el grupo que ningún zoom
  separaría abre una lista en vez de acercar),
  `saint_detail_screen`, `album_screen`, `profile_screen` (cerrar
  sesión, acceso admin), `screens/play/` (hub, selector de mazo, tablero del duelo que
  sigue `duel.watch` en duelos entre amigos, con un sondeo cada 30 s de respaldo, adivinar el
  puntaje, `litany_screen` con La Letanía), `screens/live/` (la trivia en vivo, ver
  `state/live_state.dart`), `screens/friends/`
  (código, amigos, desafiar, rankings, álbum de un amigo) y `screens/admin/` (santos,
  edición, historial, preguntas, libros, encuentros, códigos, admins).
- `utils/scores.dart`: extensión sobre el enum compartido `ScoreCategory` (label,
  abreviatura, valor). Las pantallas admin cargan siempre el santo fresco por id antes de editar.
- `state/app_state.dart` vigila el cambio de día argentino (`watchDayChange` con un Timer hasta la
  medianoche y `checkDayChange` al volver del segundo plano) y recarga: la carta del día y la
  pregunta diaria son por día. `today_screen` además olvida la carta reclamada ayer.
- `widgets/common.dart`: además de los ladrillos compartidos (`Eyebrow`, `Ornament`, `InfoChip`,
  `ErrorView`, `showMessage`), `openLink` abre un link afuera de la app y, si el navegador lo
  bloquea por popup, lo copia al portapapeles.
- `widgets/two_column_body.dart`: el cuerpo de las pantallas de lectura (patrono, ficha), una
  columna en el teléfono y dos desde 840 px.
- `widgets/waiting_view.dart`: pantalla de espera con un santo para leer, usada al crear un duelo.
- `widgets/card_reveal.dart`: animación de carta nueva (`CardReveal`), usada en Hoy y en el
  mazo inicial. `credits.dart`: datos de la pantalla de créditos, para editar a mano.
- `help_content.dart` y `holiness.dart`: el contenido de la ayuda, también para editar a mano.
  El primero tiene un capítulo por pestaña (`HelpChapter`, con `HelpSection.ofTab` para abrir la
  guía donde estaba el lector) y las preguntas frecuentes; el segundo, los conceptos sobre la
  santidad (`HolinessTopic`) con su cita textual, la referencia y el link a vatican.va, más
  `topicOfTheDay` para el que se muestra en Hoy. Lo que afirman tiene que ser verdad en el
  código: si cambia una regla del juego, cambian estos archivos.
- `screens/guide_screen.dart` (la guía "Cómo funciona", con los capítulos plegables) y
  `screens/welcome_screen.dart` (la bienvenida de la primera vez, que `home_shell` muestra una
  sola vez según la marca de `LocalCache.welcomeSeen`). Las dos se abren también desde Perfil, y
  la guía desde el signo de pregunta de la barra de arriba. `widgets/holiness_card.dart` es la
  cita del día en la pestaña Hoy.
- `patron_content.dart`: los textos del santo patrono del año (la costumbre, la oración y cómo
  caminar con él), también para editar a mano. Las pantallas están en `screens/patron_screen.dart`
  y la tarjeta de Hoy en `widgets/patron_card.dart`. La colección se recarga recién cuando termina
  el giro de la carta, para que el festejo del álbum completo no lo tape.
- `church_events.dart`: los concilios ecuménicos y los hechos grandes de la Iglesia
  (`ChurchEvent`, lista `churchEvents`), también para editar a mano. La línea de tiempo los
  dibuja de fondo; `churchEventsBetween` deja solo los que caen dentro de los años que cubren
  los santos del catálogo, porque el eje es de ellos y no se estira por un hito.
- `screens/admin/admin_catalog_screen.dart`: import/export CSV con `file_selector` y
  `file_saver` (en macOS de escritorio `file_selector` necesita entitlements de acceso a archivos).

**Importar CSV sin pasar por la app**: `dart run bin/import_csv.dart [--apply] <archivos>`
corre el mismo importador que el panel admin contra la base de desarrollo. El nombre de cada
archivo decide qué es (santos, preguntas, libros, encuentros) y el orden se acomoda solo,
porque los otros tres necesitan que los santos existan. Sin `--apply` solo muestra la vista
previa; conviene aplicar primero los santos y después mirar la vista previa de los otros.

**Catálogo lleno en desarrollo**: `dart run bin/seed_demo_saints.dart` agrega 68 santos de
prueba (nombres y años reales, biografía y puntajes inventados, slug `demo-` y título corto
"Santo de prueba") para ver la línea de tiempo con el catálogo lleno; `--remove` los borra y la
cascada se lleva sus cartas, preguntas y libros. Quedan publicados, así que también entran en la
carta del día y en los duelos mientras estén cargados.

**Tests**: `saints_nhf_server/test/integration/` con `withServerpod`. El helper
`auth_test_helper.dart` inicializa `AuthServices` y crea usuarios reales de auth, porque
`player_profile` tiene FK a la tabla de usuarios.

**Ingreso con Google**: `server.dart` agrega `GoogleIdpConfigFromPasswords()` solo si
`googleClientSecret` tiene algo (en producción llega por `GOOGLE_CLIENT_SECRET_JSON` del `.env`, y
vacío lo deja apagado); `client.dart` inicializa Google solo si hay `GOOGLE_WEB_CLIENT_ID`, que
`deploy.yml` pasa para la web y que un release para teléfono trae por defecto. `auth/google_idp_endpoint.dart` une la cuenta de
Google con la de email que tenga el mismo email verificado, porque Serverpod por su cuenta crearía
un usuario nuevo. Detalles en `ROADMAP.md`, sección "Cuentas e ingreso".

**Despliegue (DonWeb)**: en migración desde Serverpod Cloud hacia un Cloud Server de DonWeb.
Toda la infra vive en `deploy/` (`docker-compose.yml` con Caddy + Postgres 16 + el servidor,
`Caddyfile`, `env.example`, `provision.sh`) y el runbook completo —pasos manuales, DNS, Brevo,
migración de datos, operación y rollback— está en `deploy/README.md`: **leerlo antes de tocar
cualquier cosa de producción**. El deploy lo hace `.github/workflows/deploy.yml` en cada push a
`main` que pase los tests: compila la app web, publica la imagen en GHCR taggeada con el SHA y
hace `pull` + `up -d` por SSH. Los secretos van por variables de entorno
(`SERVERPOD_PASSWORD_<clave>`, `SERVERPOD_DATABASE_PASSWORD`, `SERVERPOD_SERVICE_SECRET`) desde
`/srv/santos-nhf/.env`, nunca en la imagen: `.dockerignore` excluye `config/passwords.yaml`, que
el Dockerfile copiaría junto al resto de `config/`. `santos.nhf.com.ar` sirve la app y
`api.santos.nhf.com.ar` la API; Insights (8081) no se publica. El mismo Caddy sirve la web del
programa, `www.nhf.com.ar`, que es otro repo (`nhf-web`) y se publica sola en `/srv/nhf-web`. Las ilustraciones quedan en
`DatabaseCloudStorage`, al que `ServerpodCloudProvider` cae solo fuera de Serverpod Cloud; si
crecen, el camino es `serverpod_cloud_storage_s3_compat`.

Mientras dure la convivencia, `.scloudignore` excluye `config/passwords.yaml` y todos los
`config/*.yaml`, así que `config/production.yaml` —que ahora apunta al dominio propio— no llega a
Serverpod Cloud. Ahí los secretos se definen con `scloud password set <nombre> <valor>` y los
ajustes con `scloud variable set <VAR> <valor>`, y ambos requieren `scloud deploy` para tomar
efecto. Los peppers de auth de Serverpod Cloud no se pueden recuperar, así que el corte obliga a
todos los usuarios existentes a usar "olvidé mi contraseña"; los datos viajan intactos.

**Cuentas**: los códigos de verificación y de recuperación los manda
`src/email/verification_emails.dart` (`appEmailIdpConfig`) por SMTP con el paquete `mailer`,
configurado con las claves `smtpHost`, `smtpPort`, `smtpUsername`, `smtpPassword` y
`smtpFromAddress` (Brevo en producción, pero no hay nada atado al proveedor). Si falta alguna, el
código se escribe en el log en vez de enviarse —eso es lo normal en desarrollo
(`tail_server_logs`, líneas "Registration code" / "Password reset code")— y en producción queda
además un log de error nombrando las que faltan. El envío es best-effort y nunca lanza: si lo
hiciera, una caída del relay rompería el registro y en el reset revelaría si una cuenta existe.
Para probar el envío real en local, poner esas claves bajo `development:` en `passwords.yaml`.
Para restablecer una contraseña a mano: `dart run bin/set_password.dart <email> <contraseña>` en
el paquete del servidor (arranca Serverpod en rol `maintenance` sobre la base de desarrollo).
Los nombres públicos por defecto son aleatorios ("Peregrino 412") y nunca derivan del código de
amigo, que debe permanecer privado.

**Subida de ilustraciones**: los bytes van al endpoint `adminSaint.uploadIllustration` y el
servidor los guarda con `session.storage.storeFile`. No se usa subida directa al bucket con URL
firmada: en Serverpod Cloud el storage es un bucket de objetos en otro dominio y el navegador
bloquea ese PUT por CORS, sin dejar rastro en los logs del servidor. Pasar por el servidor también
unifica el camino entre el storage de base de datos (local) y el de la nube. Límite de 6 MB en
`AdminSaintEndpoint.maxIllustrationBytes` y en la pantalla de edición: los bytes viajan en base64,
que agrega un tercio, y el `maxRequestSize` es de 10 MB. Cada archivo se guarda con
`Cache-Control: public, max-age=31536000, immutable` (`illustrationCacheControl`), que el endpoint
público reenvía desde el metadata; el reemplazo de una imagen se nota porque `SaintMapper` le
agrega `?v=<updatedAt>` a la URL, así que no hay que purgar ninguna caché.

**Páginas legales**: la política de privacidad y los términos se escriben en `docs/legal/*.md` y
`python3 tools/legal_a_html.py` genera `saints_nhf_server/web/pages/{privacidad,terminos}.html`,
que el servidor sirve en `/privacidad` y `/terminos` (antes de la ruta de la app de Flutter), y lo
mismo con `docs/legal/borrar-cuenta.md` en `/borrar-cuenta` (el link de borrado de cuenta que pide
Google Play: tiene que servir sin instalar la app) y con `docs/legal/acerca.md` en `/acerca`, la página principal que figura en la pantalla de
consentimiento de Google: sus revisores no ejecutan la app de Flutter. Lo
que afirman tiene que ser verdad en el código, igual que la ayuda: si cambia qué datos se guardan
o con quién se comparten, cambian estos textos. La app las abre desde Perfil y desde la casilla de
aceptación del registro (`privacyUrl` y `termsUrl` en `credits.dart`). La política promete avisar en
la app los cambios importantes: lo hace `widgets/policy_notice.dart`, un cartel en Hoy que queda
hasta que se cierra, una vez por cuenta y dispositivo, y que no ven las cuentas recién creadas. Con
un cambio importante, además de la fecha del `.md`, hay que cambiar `policyVersion` y el texto.

**Android y Google Play**: el package es `ar.com.nhf.santos` y no se puede cambiar una vez
publicado. El release se firma con la clave de subida que describe `android/key.properties` (fuera
del repo, igual que el `.jks`); sin ese archivo cae a la de debug, que Play rechaza. Se compila con
`flutter build appbundle`, sin flags: un release para teléfono usa la API y el client id de Google
de producción (`client.dart`), y en debug sigue mandando `assets/config.json`, que apunta a
localhost. `SERVER_URL` y `GOOGLE_WEB_CLIENT_ID` pisan esos valores si hace falta. Los iconos (web, Android y el
de 512 px de la ficha en `docs/play/`) y la pantalla de carga salen de la marca dibujada en
`tools/generar_iconos.sh`: se editan ahí y se regeneran, nunca a mano. La app es siempre oscura, así
que no hay `values-night`. Los pendientes para publicar, incluidas las notificaciones push, están
en `ROADMAP.md`, sección "Publicar en Google Play".

**Optimizar ilustraciones**: cada imagen que se sube desde el panel admin la convierte el servidor
(`admin/illustration_optimizer.dart`) a WebP con transparencia, con el lado mayor en 1200 px como
máximo (alcanza para la tarjeta compartible de 1080 × 1350) y sin metadatos, así que se pueden
subir los originales tal como los entrega el ilustrador. Usa ImageMagick: `magick` (la imagen de
Docker lo instala con `apk`, y en macOS viene de Homebrew) o `convert` (versión 6, Ubuntu). Sin
ImageMagick, o si la conversión falla, se guarda el archivo original y queda un warning en el log;
el test que convierte una imagen real se saltea si no hay uno con soporte WebP. La extensión se
valida antes de convertir, porque ImageMagick también convertiría un PDF. El límite de subida
sigue siendo de 6 MB, y la app ya achica a 1600 px antes de mandar. Para un lote fuera de la app,
`tools/optimizar_ilustraciones.sh <carpeta>` hace lo mismo: con la colección original, de 109 MB
a 10 MB.

**Imágenes en desarrollo**: las ilustraciones se sirven desde el endpoint
`serverpod_cloud_storage` del puerto 8080. En Serverpod 4.0.0 ese endpoint se perdía tras cada hot
reload del servidor ("Endpoint not found", 404) y las tarjetas mostraban el monograma; 4.0.1 lo
vuelve a registrar y ya no hace falta `hot_restart` para eso.

**Versiones**: todos los paquetes `serverpod*` de los tres pubspecs están fijados a la misma
versión exacta (hoy 4.2.0) y se suben juntos. El CLI que corre `serverpod start` lo instala App
Studio con `dart install` en `~/Library/Application Support/Dart/install/bin/serverpod` (hoy 4.2.0).
Esa carpeta no está en el PATH de la terminal: para usarlo a mano, llamarlo con la ruta completa. El CLI tiene que ser de la misma versión que los paquetes: aunque solo sugiere actualizar
y no exige que coincidan, el código que genera puede usar parámetros que el paquete viejo no tiene.
Al subir uno, subir el otro, y también el `VERSION` de `.github/workflows/tests.yml`. Lo mismo con
Flutter: el `.fvmrc`, la versión global de fvm, el `flutter-version` de los cuatro workflows y la
imagen `dart:` del `saints_nhf_server/Dockerfile` se suben juntos (`fvm use <versión>` en la raíz
cambia el `.fvmrc` y el `.vscode/settings.json`).

**Toolchain**: App Studio ya no trae un SDK propio y usa el del sistema. Flutter y Dart son los de
fvm, y el proyecto fija su versión en `.fvmrc` (hoy 3.50.0 con Dart 3.14.0; `.fvm/` es el enlace
local al SDK y no va al repo, y `.vscode/settings.json` le apunta el editor). `fvm flutter` y
`fvm dart` respetan esa versión; en la terminal del usuario `flutter` y `dart` son alias de esos.
Lo que llama a `flutter` del PATH sin pasar por fvm (App Studio, `serverpod start`) usa la versión
global (`~/fvm/default`), así que la global tiene que seguir siendo la misma que la del `.fvmrc`. App Studio pide Flutter 3.47.0
o más nuevo del canal stable. Para cambiar de versión, usar `fvm install <versión> --setup` y
`fvm global <versión>`, nunca `flutter upgrade` dentro de una carpeta de `~/fvm/versions`, porque
cambia esa versión en el lugar y rompe los proyectos que la tienen fijada en su `.fvmrc`.

## Flujo de trabajo

The user starts the server and Flutter app with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then STOP and ask the user to start it. NEVER start the server yourself. The Flutter app is started along with it, or can be launched from the MCP tool `spawn_flutter_app`.

While running, `serverpod start` watches for file changes to run incremental code generation and hot reload both the server and the Flutter app.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

ALWAYS use the MCP server instead of the command line. Use the MCP server to:

- `create_migration` and `apply_migrations` for database (after you change data models).
- `create_repair_migration` if the database has drifted out of sync with the migrations.
- `tail_server_logs` to read logs from the server.
- `tail_flutter_logs` to read the raw stdout/stderr of the Flutter app.
- `hot_reload` / `hot_restart` to reload or restart the server and the Flutter app. ALWAYS call `hot_restart` after doing changes in the Flutter app that may not work with normal hot reload (which is automatically applied).
- `spawn_flutter_app` to start a Flutter app declared under `serverpod: flutter_apps:` in the server `pubspec.yaml`.
- `get_flutter_app_dtd` (Dart tooling daemon) for connecting to the app through the `dart` MCP.

NEVER edit generated code. The server's `lib/src/generated/` directory and the whole `saints_nhf_client` package are rewritten by the code generator. Change the `.spy.yaml` models, the endpoints, or `lib/server.dart` instead.

Migrations are a narrow exception: the `migration.sql` of a generated migration MAY be edited
  by hand when the generated SQL would lose data — to add a data transformation, or to reach a destructive change through non-destructive steps. Never touch the other files in the migration directory, and keep the schema the SQL ends up with identical to `definition.sql` — new databases are created from that file and never run `migration.sql`.

Only when the server cannot be started at all, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.
- `serverpod create-migration` after changing a model with a `table` (add `--force` for
  destructive changes). It only writes the migration; `serverpod start` applies pending migrations when it boots the server.

Tests need no Docker. `config/test.yaml` sets `database.dataPath`, so Serverpod starts and
  manages the test database (an embedded PostgreSQL) itself, and the project's `docker-compose.yaml` is not used for it. Just run `dart test` in the server package.

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- `create_migration` and `apply_migrations` (MCP - only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically). Will also hot restart Flutter app
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for any issues.

If the user asks you to test the app:

1. Use `get_flutter_app_dtd` (`serverpod` MCP) to get the Flutter app's DTD
2. Pass the DTD to `connect_dart_tooling_daemon` (`dart` MCP) to connect to the app
3. Use `flutter_driver` (`dart` MCP) to navigate through the app

The app is launched from `saints_nhf_flutter/lib/driver.dart`, which starts the Flutter driver extension with text entry emulation turned off so the app stays usable by hand. To let the driver type, set `enableTextEntryEmulation: true` there and `hot_restart` the app.
