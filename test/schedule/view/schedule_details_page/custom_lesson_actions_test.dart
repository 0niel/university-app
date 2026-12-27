import 'package:bloc_test/bloc_test.dart';
import 'package:campus_repository/campus_repository.dart';
import 'package:flutter/material.dart' hide TimeOfDay;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_repository/friends_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rtu_mirea_app/schedule/bloc/schedule_bloc.dart';
import 'package:rtu_mirea_app/schedule/cubit/cubit.dart';
import 'package:rtu_mirea_app/schedule/models/models.dart';
import 'package:rtu_mirea_app/schedule/view/schedule_details_page.dart';
import 'package:schedule_repository/schedule_repository.dart';

import '../../../helpers/pump_app.dart';
import 'mock_schedule_repository.dart';

class _ScheduleBloc extends MockBloc<ScheduleEvent, ScheduleState>
    implements ScheduleBloc {}

class _CustomSchedules extends MockCubit<CustomScheduleState>
    implements CustomScheduleCubit {}

void main() {
  final day = DateTime(2026, 12, 28);
  final lesson = LessonSchedulePart(
    uid: 'personal-lesson',
    subject: 'Independent study',
    lessonType: .lecture,
    teachers: const [],
    classrooms: const [],
    lessonBells: LessonBells(
      number: 1,
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 30),
    ),
    dates: [day],
  );
  late _CustomSchedules customSchedules;

  Future<void> pumpDetails(
    WidgetTester tester, {
    required String selectedScheduleId,
  }) async {
    final scheduleRepository = MockScheduleRepository();
    final friendsRepository = MockFriendsRepository();
    final scheduleBloc = _ScheduleBloc();
    when(
      () => scheduleRepository.getLessonDetails(
        subjectName: any(named: 'subjectName'),
        lessonDate: any(named: 'lessonDate'),
        lessonBellsNumber: any(named: 'lessonBellsNumber'),
      ),
    ).thenAnswer(
      (_) async => const LessonDetailsResponse(
        reactions: LessonReactionResponse(counts: {}),
        materials: [],
        reviews: [],
      ),
    );
    when(
      friendsRepository.getGroupMembers,
    ).thenAnswer((_) async => GroupRoster.empty);
    when(() => scheduleBloc.state).thenReturn(
      ScheduleState(
        selectedSchedule: SelectedSchedule.custom(
          id: selectedScheduleId,
          name: 'Personal schedule',
          schedule: [lesson],
        ),
      ),
    );
    customSchedules = _CustomSchedules();
    when(() => customSchedules.state).thenReturn(
      CustomScheduleState(
        customSchedules: [
          CustomSchedule(
            id: 'personal',
            name: 'Personal schedule',
            lessons: [CustomLesson.fromSchedulePart(lesson, now: day)],
          ),
        ],
      ),
    );
    when(
      () => customSchedules.removeLesson('personal', lesson),
    ).thenReturn(.success);
    await tester.pumpApp(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ScheduleRepository>.value(
            value: scheduleRepository,
          ),
          RepositoryProvider<FriendsRepository>.value(value: friendsRepository),
          RepositoryProvider<CampusRepository>.value(
            value: MockCampusRepository(),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ScheduleBloc>.value(value: scheduleBloc),
            BlocProvider<CustomScheduleCubit>.value(value: customSchedules),
          ],
          child: ScheduleDetailsPage(lesson: lesson, selectedDate: day),
        ),
      ),
      size: const Size(390, 844),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a saved personal lesson offers edit and confirmed deletion', (
    tester,
  ) async {
    await pumpDetails(tester, selectedScheduleId: 'personal');

    final edit = find.text('Редактировать пару');
    final delete = find.text('Удаление пары');
    expect(edit, findsOneWidget);
    expect(delete, findsOneWidget);

    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    verifyNever(() => customSchedules.removeLesson('personal', lesson));

    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    verifyNever(() => customSchedules.removeLesson('personal', lesson));

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    verify(() => customSchedules.removeLesson('personal', lesson)).called(1);
  });

  testWidgets('an unrelated schedule cannot edit or delete the lesson', (
    tester,
  ) async {
    await pumpDetails(tester, selectedScheduleId: 'other');

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Редактировать пару'), findsNothing);
    expect(find.text('Удаление пары'), findsNothing);
  });
}
