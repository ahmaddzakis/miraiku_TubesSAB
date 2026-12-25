/// Core domain models for JLPT N5 Simulation v2 (non-listening format).
///
/// Intentionally omits audio and romaji fields so exam items remain true to
/// JLPT N5 written sections without leaking kanji readings.
library;

/// The two timed sections in the JLPT N5 written simulation.
enum ExamSectionId {
  /// Part 1: Vocabulary (文字・語彙) — 20 minutes, 25 questions, max 50 pts.
  vocab('vocab', '文字・語彙'),

  /// Part 2: Grammar & Reading (文法・読解) — 40 minutes, 35 questions, max 70 pts.
  grammarReading('grammar_reading', '文法・読解');

  final String storageKey;
  final String japaneseLabel;

  const ExamSectionId(this.storageKey, this.japaneseLabel);

  static ExamSectionId fromStorageKey(String? key) {
    for (final value in ExamSectionId.values) {
      if (value.storageKey == key) return value;
    }
    return ExamSectionId.vocab;
  }
}

/// Official JLPT N5 non-listening question types (Mondai).
enum ExamQuestionType {
  // Part 1: Vocabulary (文字・語彙)
  kanjiReading('kanji_reading', ExamSectionId.vocab, false),
  orthography('orthography', ExamSectionId.vocab, false),
  contextVocab('context_vocab', ExamSectionId.vocab, false),
  paraphrase('paraphrase', ExamSectionId.vocab, false),

  // Part 2: Grammar & Reading (文法・読解)
  grammarForm('grammar_form', ExamSectionId.grammarReading, false),
  sentenceStar('sentence_star', ExamSectionId.grammarReading, false),
  textGrammar('text_grammar', ExamSectionId.grammarReading, true),
  shortReading('short_reading', ExamSectionId.grammarReading, true),
  mediumReading('medium_reading', ExamSectionId.grammarReading, true),
  infoRetrieval('info_retrieval', ExamSectionId.grammarReading, true);

  final String storageKey;
  final ExamSectionId section;
  final bool requiresPassage;

  const ExamQuestionType(this.storageKey, this.section, this.requiresPassage);

  static ExamQuestionType fromStorageKey(String? key) {
    for (final value in ExamQuestionType.values) {
      if (value.storageKey == key) return value;
    }
    return ExamQuestionType.grammarForm;
  }
}

/// Passage categories used by passage-backed Part 2 question types.
enum ExamPassageType {
  textGrammar('text_grammar'),
  shortReading('short_reading'),
  mediumReading('medium_reading'),
  infoRetrieval('info_retrieval');

  final String storageKey;

  const ExamPassageType(this.storageKey);

  static ExamPassageType fromStorageKey(String? key) {
    for (final value in ExamPassageType.values) {
      if (value.storageKey == key) return value;
    }
    return ExamPassageType.shortReading;
  }
}

/// A single row in a structured notice, schedule, or timetable for info retrieval.
class ExamInfoRow {
  final String labelJp;
  final String valueJp;
  final String? noteJp;

  const ExamInfoRow({
    required this.labelJp,
    required this.valueJp,
    this.noteJp,
  });

  Map<String, dynamic> toJson() => {
        'label_jp': labelJp,
        'value_jp': valueJp,
        if (noteJp != null) 'note_jp': noteJp,
      };

  factory ExamInfoRow.fromJson(Map<String, dynamic> json) => ExamInfoRow(
        labelJp: json['label_jp']?.toString() ?? '',
        valueJp: json['value_jp']?.toString() ?? '',
        noteJp: json['note_jp']?.toString(),
      );
}

/// Text-based structured schedule/announcement card (no image dependency).
class ExamInfoTable {
  final String headingJp;
  final String? subtitleJp;
  final List<String> columnHeadersJp;
  final List<ExamInfoRow> rows;
  final String? footerNoteJp;

  const ExamInfoTable({
    required this.headingJp,
    this.subtitleJp,
    this.columnHeadersJp = const [],
    required this.rows,
    this.footerNoteJp,
  });

  Map<String, dynamic> toJson() => {
        'heading_jp': headingJp,
        if (subtitleJp != null) 'subtitle_jp': subtitleJp,
        'column_headers_jp': columnHeadersJp,
        'rows': rows.map((row) => row.toJson()).toList(),
        if (footerNoteJp != null) 'footer_note_jp': footerNoteJp,
      };

  factory ExamInfoTable.fromJson(Map<String, dynamic> json) => ExamInfoTable(
        headingJp: json['heading_jp']?.toString() ?? '',
        subtitleJp: json['subtitle_jp']?.toString(),
        columnHeadersJp: (json['column_headers_jp'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        rows: (json['rows'] as List?)
                ?.whereType<Map>()
                .map(
                  (e) => ExamInfoRow.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList() ??
            const [],
        footerNoteJp: json['footer_note_jp']?.toString(),
      );
}

/// Reading passage or structured notice shared by one or more questions.
class ExamPassage {
  final String id;
  final ExamPassageType type;
  final String? titleJp;
  final String bodyJp;
  final ExamInfoTable? infoTable;
  final bool needsReview;

  const ExamPassage({
    required this.id,
    required this.type,
    this.titleJp,
    required this.bodyJp,
    this.infoTable,
    this.needsReview = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.storageKey,
        if (titleJp != null) 'title_jp': titleJp,
        'body_jp': bodyJp,
        if (infoTable != null) 'info_table': infoTable!.toJson(),
        'needs_review': needsReview,
      };

  factory ExamPassage.fromJson(Map<String, dynamic> json) => ExamPassage(
        id: json['id']?.toString() ?? '',
        type: ExamPassageType.fromStorageKey(json['type']?.toString()),
        titleJp: json['title_jp']?.toString(),
        bodyJp: json['body_jp']?.toString() ?? '',
        infoTable: json['info_table'] is Map
            ? ExamInfoTable.fromJson(
                Map<String, dynamic>.from(json['info_table'] as Map),
              )
            : null,
        needsReview: json['needs_review'] == true,
      );
}

/// Structured 4-slot sentence ordering layout (`＿ ＿ ★ ＿`) for JLPT star items.
class ExamStarSentence {
  final String prefixJp;
  final String suffixJp;

  /// Zero-based index (0..3) among the four blank slots where `★` appears.
  final int starSlotIndex;

  const ExamStarSentence({
    required this.prefixJp,
    required this.suffixJp,
    required this.starSlotIndex,
  }) : assert(starSlotIndex >= 0 && starSlotIndex < 4);

  Map<String, dynamic> toJson() => {
        'prefix_jp': prefixJp,
        'suffix_jp': suffixJp,
        'star_slot_index': starSlotIndex,
      };

  factory ExamStarSentence.fromJson(Map<String, dynamic> json) =>
      ExamStarSentence(
        prefixJp: json['prefix_jp']?.toString() ?? '',
        suffixJp: json['suffix_jp']?.toString() ?? '',
        starSlotIndex: ((json['star_slot_index'] as num?)?.toInt() ?? 2)
            .clamp(0, 3),
      );
}

/// Immutable source question stored in the JLPT N5 simulation bank.
class ExamQuestion {
  final String id;
  final String level;
  final ExamSectionId section;
  final ExamQuestionType type;

  /// Links to [ExamPassage.id] for passage-based Part 2 questions.
  final String? passageId;

  /// 1-based ordering within a multi-question passage (e.g., 1..5 or 1..2).
  final int passageOrder;

  /// Main Japanese question prompt/sentence.
  final String stemJp;

  /// Optional target substring in [stemJp] highlighted/underlined in UI.
  final String? targetWordJp;

  /// Structured 4-slot layout for [ExamQuestionType.sentenceStar].
  final ExamStarSentence? starSentence;

  /// Exactly 4 options (A–D) in canonical bank order.
  final List<String> options;

  /// Zero-based index (0..3) of the single correct answer in [options].
  final int correctAnswerIndex;

  final String explanationId;
  final String explanationEn;
  final String topicTag;

  /// Marks newly authored or repaired items awaiting final human review.
  final bool needsReview;

  const ExamQuestion({
    required this.id,
    this.level = 'N5',
    required this.section,
    required this.type,
    this.passageId,
    this.passageOrder = 1,
    required this.stemJp,
    this.targetWordJp,
    this.starSentence,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanationId,
    required this.explanationEn,
    required this.topicTag,
    this.needsReview = false,
  }) : assert(correctAnswerIndex >= 0 && correctAnswerIndex < 4);

  String explanationForLocale(bool isEnglish) =>
      isEnglish ? explanationEn : explanationId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'level': level,
        'section': section.storageKey,
        'type': type.storageKey,
        if (passageId != null) 'passage_id': passageId,
        'passage_order': passageOrder,
        'stem_jp': stemJp,
        if (targetWordJp != null) 'target_word_jp': targetWordJp,
        if (starSentence != null) 'star_sentence': starSentence!.toJson(),
        'options': options,
        'correct_answer_index': correctAnswerIndex,
        'explanation_id': explanationId,
        'explanation_en': explanationEn,
        'topic_tag': topicTag,
        'needs_review': needsReview,
      };

  factory ExamQuestion.fromJson(Map<String, dynamic> json) {
    final parsedOptions =
        (json['options'] as List?)?.map((e) => e.toString()).toList() ??
            const ['', '', '', ''];
    final safeOptions = parsedOptions.length == 4
        ? parsedOptions
        : List<String>.generate(
            4,
            (i) => i < parsedOptions.length ? parsedOptions[i] : '',
          );

    return ExamQuestion(
      id: json['id']?.toString() ?? '',
      level: json['level']?.toString() ?? 'N5',
      section: ExamSectionId.fromStorageKey(json['section']?.toString()),
      type: ExamQuestionType.fromStorageKey(json['type']?.toString()),
      passageId: json['passage_id']?.toString(),
      passageOrder: (json['passage_order'] as num?)?.toInt() ?? 1,
      stemJp: json['stem_jp']?.toString() ?? '',
      targetWordJp: json['target_word_jp']?.toString(),
      starSentence: json['star_sentence'] is Map
          ? ExamStarSentence.fromJson(
              Map<String, dynamic>.from(json['star_sentence'] as Map),
            )
          : null,
      options: safeOptions,
      correctAnswerIndex: ((json['correct_answer_index'] as num?)?.toInt() ?? 0)
          .clamp(0, 3),
      explanationId: json['explanation_id']?.toString() ?? '',
      explanationEn: json['explanation_en']?.toString() ?? '',
      topicTag: json['topic_tag']?.toString() ?? '',
      needsReview: json['needs_review'] == true,
    );
  }
}

/// A materialized exam item with shuffled option order for a single attempt.
class GeneratedExamQuestion {
  final ExamQuestion question;

  /// Shuffled 4 options presented to the examinee as A–D.
  final List<String> shuffledOptions;

  /// Zero-based index (0..3) of the correct option within [shuffledOptions].
  final int correctAnswerIndex;

  /// Permutation mapping displayed index -> original [ExamQuestion.options] index.
  final List<int> optionOrder;

  /// Zero-based global index across the 60-question exam (0..59).
  final int examIndex;

  /// Zero-based index within its section (0..24 for Part 1, 0..34 for Part 2).
  final int sectionIndex;

  const GeneratedExamQuestion({
    required this.question,
    required this.shuffledOptions,
    required this.correctAnswerIndex,
    required this.optionOrder,
    required this.examIndex,
    required this.sectionIndex,
  })  : assert(shuffledOptions.length == 4),
        assert(optionOrder.length == 4),
        assert(correctAnswerIndex >= 0 && correctAnswerIndex < 4);

  String get id => question.id;
  ExamSectionId get section => question.section;
  ExamQuestionType get type => question.type;
  String? get passageId => question.passageId;

  Map<String, dynamic> toJson() => {
        'question': question.toJson(),
        'shuffled_options': shuffledOptions,
        'correct_answer_index': correctAnswerIndex,
        'option_order': optionOrder,
        'exam_index': examIndex,
        'section_index': sectionIndex,
      };

  factory GeneratedExamQuestion.fromJson(Map<String, dynamic> json) {
    final question = ExamQuestion.fromJson(
      Map<String, dynamic>.from(json['question'] as Map),
    );
    final parsedShuffled = (json['shuffled_options'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        question.options;
    final parsedOrder = (json['option_order'] as List?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        const [0, 1, 2, 3];

    return GeneratedExamQuestion(
      question: question,
      shuffledOptions: parsedShuffled.length == 4
          ? parsedShuffled
          : question.options,
      correctAnswerIndex: ((json['correct_answer_index'] as num?)?.toInt() ?? 0)
          .clamp(0, 3),
      optionOrder: parsedOrder.length == 4 ? parsedOrder : const [0, 1, 2, 3],
      examIndex: (json['exam_index'] as num?)?.toInt() ?? 0,
      sectionIndex: (json['section_index'] as num?)?.toInt() ?? 0,
    );
  }
}

/// A complete generated 60-question JLPT N5 mock exam instance.
class GeneratedExam {
  final String examId;
  final int formatVersion;
  final List<GeneratedExamQuestion> part1Questions;
  final List<GeneratedExamQuestion> part2Questions;
  final Map<String, ExamPassage> passagesById;
  final DateTime createdAtUtc;

  const GeneratedExam({
    required this.examId,
    required this.formatVersion,
    required this.part1Questions,
    required this.part2Questions,
    required this.passagesById,
    required this.createdAtUtc,
  });

  List<GeneratedExamQuestion> get allQuestions => [
        ...part1Questions,
        ...part2Questions,
      ];

  int get totalQuestions => part1Questions.length + part2Questions.length;

  Set<String> get questionIds => {
        for (final q in part1Questions) q.id,
        for (final q in part2Questions) q.id,
      };

  List<GeneratedExamQuestion> questionsForSection(ExamSectionId section) =>
      section == ExamSectionId.vocab ? part1Questions : part2Questions;

  ExamPassage? passageFor(GeneratedExamQuestion item) {
    final pid = item.passageId;
    if (pid == null) return null;
    return passagesById[pid];
  }

  Map<String, dynamic> toJson() => {
        'exam_id': examId,
        'format_version': formatVersion,
        'part1_questions': part1Questions.map((q) => q.toJson()).toList(),
        'part2_questions': part2Questions.map((q) => q.toJson()).toList(),
        'passages': passagesById.map((k, v) => MapEntry(k, v.toJson())),
        'created_at_utc': createdAtUtc.toUtc().toIso8601String(),
      };

  factory GeneratedExam.fromJson(Map<String, dynamic> json) {
    final rawPassages = json['passages'] is Map
        ? Map<String, dynamic>.from(json['passages'] as Map)
        : const <String, dynamic>{};

    return GeneratedExam(
      examId: json['exam_id']?.toString() ?? '',
      formatVersion: (json['format_version'] as num?)?.toInt() ?? 2,
      part1Questions: (json['part1_questions'] as List?)
              ?.whereType<Map>()
              .map(
                (e) => GeneratedExamQuestion.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          const [],
      part2Questions: (json['part2_questions'] as List?)
              ?.whereType<Map>()
              .map(
                (e) => GeneratedExamQuestion.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          const [],
      passagesById: rawPassages.map(
        (key, value) => MapEntry(
          key,
          ExamPassage.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      ),
      createdAtUtc: DateTime.tryParse(json['created_at_utc']?.toString() ?? '')
              ?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }
}
