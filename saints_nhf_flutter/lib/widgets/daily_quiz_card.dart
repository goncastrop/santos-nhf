import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';
import 'quiz_view.dart';

/// The daily question card shown on the Hoy tab.
class DailyQuizCard extends StatefulWidget {
  const DailyQuizCard({super.key});

  @override
  State<DailyQuizCard> createState() => _DailyQuizCardState();
}

class _DailyQuizCardState extends State<DailyQuizCard> {
  bool _busy = false;

  /// The option just tapped, while its result is on the way.
  int? _chosen;

  Future<void> _answer(int index) async {
    final state = AppState.of(context);
    final quiz = state.quiz;
    final questionId = quiz?.question?.id;
    if (questionId == null || quiz!.answeredToday) return;
    setState(() {
      _busy = true;
      _chosen = index;
    });
    try {
      // The card shows the result itself: the options marked and the line
      // under them.
      await state.answerQuiz(questionId, index);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _chosen = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final quiz = state.quiz;
    final textTheme = Theme.of(context).textTheme;
    if (quiz == null) return const SizedBox.shrink();
    // Answered, the question comes in its own field: older app versions
    // take a non-null [DailyQuiz.question] as still open.
    final shown = quiz.answeredToday ? quiz.answeredQuestion : quiz.question;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Eyebrow('Pregunta del día'),
                const Spacer(),
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 16,
                  color: Palette.crimsonLight,
                ),
                const SizedBox(width: 4),
                Text(
                  '${quiz.streak}',
                  style: textTheme.labelLarge?.copyWith(
                    color: Palette.parchment,
                    letterSpacing: 0,
                  ),
                ),
                Text(
                  '  · récord ${quiz.bestStreak}',
                  style: textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (quiz.saint != null)
              Text(
                'Sobre ${quiz.saint!.name}',
                style: textTheme.bodySmall?.copyWith(color: Palette.gold),
              ),
            const SizedBox(height: 10),
            if (shown != null)
              QuizView(
                question: shown,
                onAnswer: quiz.answeredToday ? null : _answer,
                // After answering, the right option in gold and the chosen
                // one in red: a wrong answer still teaches the right one.
                chosenIndex: quiz.answeredToday ? quiz.chosenIndex : _chosen,
                correctIndex: quiz.answeredToday ? quiz.correctIndex : null,
                busy: _busy,
              ),
            if (quiz.answeredToday) ...[
              if (shown != null) const SizedBox(height: 14),
              _Result(quiz: quiz),
            ] else if (shown == null)
              Text(
                quiz.unavailableReason ?? 'Sin pregunta por hoy.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Palette.parchmentDim,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The line under an answered question.
class _Result extends StatelessWidget {
  const _Result({required this.quiz});

  final DailyQuiz quiz;

  @override
  Widget build(BuildContext context) {
    final right = quiz.wasCorrect == true;
    final days = quiz.streak == 1 ? 'día' : 'días';
    return Row(
      children: [
        Icon(
          right ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: right ? Palette.gold : Palette.crimsonLight,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            right
                ? '¡Correcto! Racha de ${quiz.streak} $days. Mañana hay otra.'
                : 'Esta vez no. Mañana hay otra pregunta para seguir '
                      'aprendiendo.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
