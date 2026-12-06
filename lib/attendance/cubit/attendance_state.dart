import 'package:academic_calendar/academic_calendar.dart';
import 'package:equatable/equatable.dart';
import 'package:rtu_mirea_app/attendance/models/models.dart';
import 'package:schedule_repository/schedule_repository.dart';

class AttendanceState extends Equatable {
  const AttendanceState({
    this.status = AttendanceStatus.initial,
    this.absences = const [],
    this.lessons = const [],
    this.expandedSubject,
    this.now,
  });

  static const weekCount = 14;

  final AttendanceStatus status;
  final List<Absence> absences;
  final List<LessonSchedulePart> lessons;
  final String? expandedSubject;
  final DateTime? now;

  DateTime get today => _dayOnly(now ?? DateTime.now());

  DateTime get semesterStart =>
      _dayOnly(getSemesterStartWithPeriod(getPeriod(today)));

  bool get isEmpty => lessons.isEmpty && absences.isEmpty;

  List<Absence> get semesterAbsences {
    final start = semesterStart;
    final end = today;
    return [
      for (final absence in absences)
        if (!absence.day.isBefore(start) && !absence.day.isAfter(end)) absence,
    ];
  }

  List<AttendanceSubject> get subjects => summary.subjects;
  int? get totalPercent => summary.totalPercent;
  int get missedCount => semesterAbsences.length;
  int get riskCount => summary.riskSubjects.length;
  AttendanceSubject? get riskSubject => summary.riskSubjects.firstOrNull;

  int get currentWeekIndex =>
      (today.difference(semesterStart).inDays ~/ 7).clamp(0, weekCount - 1);

  List<AttendanceWeek> get weeks => summary.weeks;

  AttendanceSummary get summary {
    final current = now ?? DateTime.now();
    final today = _dayOnly(current);
    final start = _dayOnly(getSemesterStartWithPeriod(getPeriod(today)));
    final currentWeek = (today.difference(start).inDays ~/ 7).clamp(
      0,
      weekCount - 1,
    );
    final weeklyTotals = List<int>.filled(weekCount, 0);
    final weeklyMisses = List<int>.filled(weekCount, 0);
    final held = <String, int>{};
    final misses = <String, List<Absence>>{};

    for (final lesson in lessons) {
      final name = lesson.subject.trim();
      var total = 0;
      final end = lesson.lessonBells.endTime;
      for (final date in lesson.dates.toSet()) {
        final day = _dayOnly(date);
        if (day.isBefore(start) || day.isAfter(today)) continue;
        final finished = DateTime(
          day.year,
          day.month,
          day.day,
          end.hour,
          end.minute,
        );
        if (finished.isAfter(current)) continue;
        total++;
        final week = day.difference(start).inDays ~/ 7;
        if (week < weekCount) weeklyTotals[week]++;
      }
      if (name.isNotEmpty) held[name] = (held[name] ?? 0) + total;
    }

    var missedCount = 0;
    for (final absence in absences) {
      final day = absence.day;
      if (day.isBefore(start) || day.isAfter(today)) continue;
      missedCount++;
      final week = day.difference(start).inDays ~/ 7;
      if (week < weekCount) weeklyMisses[week]++;
      (misses[absence.subject] ??= []).add(absence);
      held.putIfAbsent(absence.subject, () => 0);
    }

    final subjects = <AttendanceSubject>[];
    final riskSubjects = <AttendanceSubject>[];
    var total = 0;
    var attended = 0;
    for (final entry in held.entries) {
      final subjectMisses = misses[entry.key]
        ?..sort((a, b) => b.date.compareTo(a.date));
      final subject = AttendanceSubject(
        subject: entry.key,
        total: entry.value,
        misses: subjectMisses ?? const [],
      );
      subjects.add(subject);
      if (subject.isRisk) riskSubjects.add(subject);
      total += subject.total;
      attended += subject.attended;
    }
    return AttendanceSummary(
      subjects: subjects,
      riskSubjects: riskSubjects,
      missedCount: missedCount,
      totalPercent: total == 0 ? null : (attended / total * 100).round(),
      weeks: [
        for (var week = 0; week < weekCount; week++)
          AttendanceWeek(
            index: week,
            total: weeklyTotals[week],
            misses: weeklyMisses[week],
            isCurrent: week == currentWeek,
          ),
      ],
    );
  }

  static DateTime _dayOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  AttendanceState copyWith({
    AttendanceStatus? status,
    List<Absence>? absences,
    List<LessonSchedulePart>? lessons,
    String? Function()? expandedSubject,
    DateTime? now,
  }) => AttendanceState(
    status: status ?? this.status,
    absences: absences ?? this.absences,
    lessons: lessons ?? this.lessons,
    expandedSubject: expandedSubject == null
        ? this.expandedSubject
        : expandedSubject(),
    now: now ?? this.now,
  );

  @override
  List<Object?> get props => [status, absences, lessons, expandedSubject, now];
}

enum AttendanceStatus { initial, loading, ready, failure }

class AttendanceSummary {
  const AttendanceSummary({
    required this.subjects,
    required this.riskSubjects,
    required this.weeks,
    required this.missedCount,
    required this.totalPercent,
  });

  final List<AttendanceSubject> subjects;
  final List<AttendanceSubject> riskSubjects;
  final List<AttendanceWeek> weeks;
  final int missedCount;
  final int? totalPercent;
}
