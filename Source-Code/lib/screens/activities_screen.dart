import 'package:material_ui/material_ui.dart';

import '../widgets/glass_widgets.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  static const _questions = [
    _QuizQuestion(
      question: 'Which of these is a draped garment?',
      choices: ['Sari', 'Agbada', 'Hanbok', 'Kente cloth'],
      answerIndex: 0,
      explanation: 'A sari is the draped garment in this list. Its drape and styling vary across communities.',
    ),
    _QuizQuestion(
      question: 'Kente cloth is best known as a type of…',
      choices: [
        'Embroidered cap',
        'Woven cloth',
        'Pleated skirt',
        'Beaded necklace',
      ],
      answerIndex: 1,
      explanation: 'Kente is a woven cloth. Patterns and meanings can have community-specific context.',
    ),
    _QuizQuestion(
      question: 'When unsure about a wedding dress code, what is best?',
      choices: [
        'Assume every tradition is the same',
        'Ask the couple or hosts',
        'Choose the couple’s outfit colours',
        'Skip checking the invitation',
      ],
      answerIndex: 1,
      explanation: 'The couple or hosts can clarify dress codes, colour guidance, and ceremony-specific expectations.',
    ),
  ];

  static const _matchingPairs = {
    'Sari': 'Draped garment',
    'Kente cloth': 'Woven cloth',
    'Hanbok': 'Traditional Korean clothing',
  };

  static const _memoryPairs = [
    _MemoryPair('Ring', Icons.favorite_outline_rounded),
    _MemoryPair('Flower', Icons.local_florist_outlined),
    _MemoryPair('Gift', Icons.redeem_outlined),
    _MemoryPair('Ring', Icons.favorite_outline_rounded),
    _MemoryPair('Flower', Icons.local_florist_outlined),
    _MemoryPair('Gift', Icons.redeem_outlined),
  ];

  String? _activity;
  int _questionIndex = 0;
  int _quizScore = 0;
  int? _selectedAnswer;
  List<int?> _quizAnswers = List<int?>.filled(_questions.length, null);
  final Set<String> _matchedTerms = {};
  String? _selectedTerm;
  String? _selectedDescription;
  String? _matchingMessage;
  final Set<int> _matchedMemoryCards = {};
  final List<int> _openMemoryCards = [];
  int _memoryTurns = 0;

  void _startActivity(String activity) {
    setState(() {
      _activity = activity;
      _questionIndex = 0;
      _quizScore = 0;
      _selectedAnswer = null;
      _quizAnswers = List<int?>.filled(_questions.length, null);
      _matchedTerms.clear();
      _selectedTerm = null;
      _selectedDescription = null;
      _matchingMessage = null;
      _matchedMemoryCards.clear();
      _openMemoryCards.clear();
      _memoryTurns = 0;
    });
  }

  void _answerQuiz(int index) {
    if (_selectedAnswer != null) return;
    final question = _questions[_questionIndex];
    setState(() {
      _selectedAnswer = index;
      _quizAnswers[_questionIndex] = index;
      if (index == question.answerIndex) _quizScore++;
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_questionIndex < _questions.length - 1) {
        _questionIndex++;
        _selectedAnswer = null;
      } else {
        _activity = 'quiz-complete';
      }
    });
  }

  void _selectMatchTerm(String term) {
    if (_matchedTerms.contains(term)) return;
    setState(() {
      _selectedTerm = term;
      _checkMatch();
    });
  }

  void _selectMatchDescription(String description) {
    final term = _matchingPairs.entries
        .where((entry) => entry.value == description)
        .map((entry) => entry.key)
        .first;
    if (_matchedTerms.contains(term)) return;
    setState(() {
      _selectedDescription = description;
      _checkMatch();
    });
  }

  void _checkMatch() {
    if (_selectedTerm == null || _selectedDescription == null) return;
    if (_matchingPairs[_selectedTerm] == _selectedDescription) {
      _matchedTerms.add(_selectedTerm!);
      _matchingMessage = 'Nice match!';
    } else {
      _matchingMessage = 'Not quite. Try another pairing.';
    }
    _selectedTerm = null;
    _selectedDescription = null;
  }

  void _flipMemoryCard(int index) {
    if (_matchedMemoryCards.contains(index) ||
        _openMemoryCards.contains(index)) {
      return;
    }
    setState(() {
      if (_openMemoryCards.length == 2) {
        _openMemoryCards.clear();
      }
      _openMemoryCards.add(index);
      if (_openMemoryCards.length == 2) {
        _memoryTurns++;
        final first = _memoryPairs[_openMemoryCards[0]];
        final second = _memoryPairs[_openMemoryCards[1]];
        if (first.label == second.label) {
          _matchedMemoryCards.addAll(_openMemoryCards);
          _openMemoryCards.clear();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;

    return AppBackground(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 36),
          children: [
            Row(
              children: [
                if (_activity != null)
                  IconButton(
                    key: const Key('activities-back'),
                    tooltip: 'Back to activities',
                    onPressed: () => setState(() => _activity = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                Expanded(
                  child: Text(
                    _activity == null ? 'Wedding activities' : _activityTitle,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _activity == null
                  ? 'Learn about traditions with quick, thoughtful games.'
                  : 'Explore at your own pace. Traditions can vary across communities and families.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            if (_activity == null) _activityPicker(),
            if (_activity == 'quiz') _quizView(),
            if (_activity == 'quiz-complete') _quizCompleteView(),
            if (_activity == 'matching') _matchingView(),
            if (_activity == 'memory') _memoryView(),
          ],
        ),
      ),
    );
  }

  String get _activityTitle => switch (_activity) {
    'quiz' || 'quiz-complete' => 'Tradition quiz',
    'matching' => 'Matching game',
    'memory' => 'Memory game',
    _ => 'Wedding activities',
  };

  Widget _activityPicker() {
    return Column(
      children: [
        _ActivityCard(
          key: const Key('activities-quiz'),
          icon: Icons.quiz_outlined,
          title: 'Tradition quiz',
          description: 'Answer a few quick questions about wedding attire.',
          action: 'Start quiz',
          onTap: () => _startActivity('quiz'),
        ),
        const SizedBox(height: 12),
        _ActivityCard(
          key: const Key('activities-matching'),
          icon: Icons.compare_arrows_rounded,
          title: 'Matching game',
          description: 'Pair garments with their simple descriptions.',
          action: 'Start matching',
          onTap: () => _startActivity('matching'),
        ),
        const SizedBox(height: 12),
        _ActivityCard(
          key: const Key('activities-memory'),
          icon: Icons.grid_view_rounded,
          title: 'Memory game',
          description: 'Find the matching pairs of celebration symbols.',
          action: 'Start memory game',
          onTap: () => _startActivity('memory'),
        ),
      ],
    );
  }

  Widget _quizView() {
    final question = _questions[_questionIndex];
    final answered = _selectedAnswer != null;
    final colors = Theme.of(context).colorScheme;
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Question ${_questionIndex + 1} of ${_questions.length}',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Score: $_quizScore / ${_questions.length}',
                key: const Key('quiz-live-score'),
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              key: const Key('quiz-progress'),
              value: (_questionIndex + 1) / _questions.length,
              minHeight: 6,
              backgroundColor: colors.primary.withValues(alpha: 0.10),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            question.question,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < question.choices.length; index++)
            Builder(
              builder: (context) {
                final isCorrect = answered && index == question.answerIndex;
                final isIncorrect =
                    answered && index == _selectedAnswer && !isCorrect;
                final choiceColor = isCorrect
                    ? colors.primary
                    : isIncorrect
                    ? colors.error
                    : colors.outline;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    key: Key('quiz-answer-$index'),
                    onPressed: answered ? null : () => _answerQuiz(index),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      side: BorderSide(
                        color: answered && (isCorrect || isIncorrect)
                            ? choiceColor
                            : colors.outlineVariant,
                      ),
                      backgroundColor: isCorrect
                          ? colors.primary.withValues(alpha: 0.10)
                          : isIncorrect
                          ? colors.error.withValues(alpha: 0.10)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(question.choices[index])),
                        if (isCorrect)
                          Icon(
                            Icons.check_circle_outline_rounded,
                            color: colors.primary,
                          ),
                        if (isIncorrect)
                          Icon(
                            Icons.highlight_off_rounded,
                            color: colors.error,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          if (answered) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Container(
                key: const Key('quiz-feedback'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color:
                      (_selectedAnswer == question.answerIndex
                              ? colors.primary
                              : colors.error)
                          .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _selectedAnswer == question.answerIndex
                          ? Icons.check_circle_outline_rounded
                          : Icons.info_outline_rounded,
                      color: _selectedAnswer == question.answerIndex
                          ? colors.primary
                          : colors.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _selectedAnswer == question.answerIndex
                            ? 'Correct! ${question.explanation}'
                            : 'Not quite. ${question.explanation}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('quiz-next'),
              onPressed: _nextQuestion,
              child: Text(
                _questionIndex == _questions.length - 1
                    ? 'See results'
                    : 'Next question',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _quizCompleteView() {
    final percentage = (_quizScore / _questions.length * 100).round();
    final level = switch (percentage) {
      100 => 'Tradition Expert',
      >= 67 => 'Culture Explorer',
      >= 34 => 'Curious Learner',
      _ => 'Getting Started',
    };
    final feedback = switch (_quizScore) {
      3 => 'Excellent work! You got every question right.',
      2 => 'Nice work! Keep exploring the traditions behind each answer.',
      _ => 'Keep learning! Review the explanations and give it another try.',
    };
    return GlassContainer(
      child: Column(
        children: [
          const Icon(Icons.celebration_outlined, size: 44),
          const SizedBox(height: 12),
          Text(
            '$_quizScore / ${_questions.length}',
            key: const Key('quiz-final-score'),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '$percentage% · Quiz complete',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            key: const Key('quiz-level'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Level: $level',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('You got $_quizScore of ${_questions.length} correct.'),
          const SizedBox(height: 8),
          Text(feedback, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Answer review',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < _questions.length; index++) ...[
            if (index > 0) const Divider(height: 24),
            _quizAnswerReview(index),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('quiz-restart'),
            onPressed: () => _startActivity('quiz'),
            child: const Text('Play again'),
          ),
        ],
      ),
    );
  }

  Widget _quizAnswerReview(int index) {
    final question = _questions[index];
    final answerIndex = _quizAnswers[index];
    final isCorrect = answerIndex == question.answerIndex;
    final colors = Theme.of(context).colorScheme;
    return Column(
      key: Key('quiz-result-answer-$index'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${index + 1}',
          style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(question.question),
        const SizedBox(height: 6),
        Text(
          'Your answer: ${answerIndex == null ? 'Not answered' : question.choices[answerIndex]}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (!isCorrect)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Correct answer: ${question.choices[question.answerIndex]}',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          question.explanation,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _matchingView() {
    final descriptions = _matchingPairs.values.toList();
    final complete = _matchedTerms.length == _matchingPairs.length;
    return Column(
      children: [
        GlassContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tap one garment, then its description.'),
              const SizedBox(height: 14),
              for (final term in _matchingPairs.keys)
                _MatchOption(
                  key: Key('matching-term-$term'),
                  label: term,
                  selected: _selectedTerm == term,
                  matched: _matchedTerms.contains(term),
                  onTap: () => _selectMatchTerm(term),
                ),
              const SizedBox(height: 10),
              for (final description in descriptions)
                _MatchOption(
                  key: Key('matching-description-$description'),
                  label: description,
                  selected: _selectedDescription == description,
                  matched: _matchedTerms.contains(
                    _matchingPairs.entries
                        .where((entry) => entry.value == description)
                        .first
                        .key,
                  ),
                  onTap: () => _selectMatchDescription(description),
                ),
              if (_matchingMessage != null) ...[
                const SizedBox(height: 8),
                Text(_matchingMessage!),
              ],
            ],
          ),
        ),
        if (complete) ...[
          const SizedBox(height: 12),
          const Text(
            'All matched! Remember that clothing traditions vary by region and community.',
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _memoryView() {
    final complete = _matchedMemoryCards.length == _memoryPairs.length;
    return Column(
      children: [
        GlassContainer(
          child: Column(
            children: [
              Text(
                'Turns: $_memoryTurns',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                key: const Key('memory-grid'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _memoryPairs.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final visible =
                      _matchedMemoryCards.contains(index) ||
                      _openMemoryCards.contains(index);
                  final card = _memoryPairs[index];
                  return OutlinedButton(
                    key: Key('memory-card-$index'),
                    onPressed: _matchedMemoryCards.contains(index)
                        ? null
                        : () => _flipMemoryCard(index),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          visible ? card.icon : Icons.help_outline_rounded,
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          visible ? card.label : 'Reveal',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        if (complete) ...[
          const SizedBox(height: 12),
          Text('All pairs found in $_memoryTurns turns!'),
        ],
      ],
    );
  }
}

class _QuizQuestion {
  const _QuizQuestion({
    required this.question,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
  });

  final String question;
  final List<String> choices;
  final int answerIndex;
  final String explanation;
}

class _MemoryPair {
  const _MemoryPair(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primary, size: 30),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(description),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onTap, child: Text(action)),
          ),
        ],
      ),
    );
  }
}

class _MatchOption extends StatelessWidget {
  const _MatchOption({
    super.key,
    required this.label,
    required this.selected,
    required this.matched,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool matched;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        onPressed: matched ? null : onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          backgroundColor: selected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (matched) const Icon(Icons.check_circle_outline_rounded),
          ],
        ),
      ),
    );
  }
}
