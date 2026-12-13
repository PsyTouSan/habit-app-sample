// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ayumion';

  @override
  String get navHome => 'Home';

  @override
  String get navAction => 'Action';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get homePlaceholder => 'Your main targets will appear here.';

  @override
  String get actionPlaceholder => 'Your next action will appear here.';

  @override
  String get calendarPlaceholder => 'Your history will appear here.';

  @override
  String get setupTitle => 'Set up';

  @override
  String get setupLoading => 'Loading';

  @override
  String get setupLoadFailed => 'Could not open your goals.';

  @override
  String get setupRetry => 'Try again';

  @override
  String get setupSaveFailed => 'Could not save these goals.';

  @override
  String setupStep(int current, int total) {
    return 'Step $current / $total';
  }

  @override
  String get setupMainHeading => 'What do you want to become?';

  @override
  String get setupMainIntro =>
      'Start by picturing who you want to become. You can change this along the way.';

  @override
  String setupVisionCardLabel(int number) {
    return 'Main target $number';
  }

  @override
  String get setupVisionExample =>
      'Example: Become someone who exercises every morning';

  @override
  String get setupVisionConfirmed => 'Confirmed';

  @override
  String get setupVisionAdvice =>
      'Starting with one or two big goals works best. You can always break them into smaller steps.';

  @override
  String get setupNextSubTarget => 'Next: Sub targets';

  @override
  String get setupVisionLabel => 'Main target';

  @override
  String get setupVisionHint => 'Become someone who exercises every morning';

  @override
  String get setupAddMainTarget => 'Add a goal';

  @override
  String get setupRemove => 'Remove';

  @override
  String get setupNext => 'Next';

  @override
  String get setupVisionRequired => 'Enter at least one goal.';

  @override
  String get setupSubHeading => 'Break this into small steps';

  @override
  String get setupSubIntro =>
      'Start with the lowest hurdle. You can change the order anytime with the reorder icon.';

  @override
  String get setupSelectedMainTarget => 'Selected main target';

  @override
  String setupTargetProgress(int current, int total) {
    return 'Goal $current of $total';
  }

  @override
  String get setupSubTargetLabel => 'Sub target';

  @override
  String get setupSubTargetHint => 'Exercise twice a week';

  @override
  String get setupSubTargetEmpty => 'Add a small step, or choose set later.';

  @override
  String setupGoalCount(int count) {
    return '$count times';
  }

  @override
  String get setupGoalCountLabel => 'Goal streak';

  @override
  String get setupAddSubTarget => 'Add a sub target';

  @override
  String get setupNextAction => 'Next: Action setup';

  @override
  String get setupCurrentPosition => 'Current step';

  @override
  String setupGoalStreak(int count) {
    return 'Goal streak: $count';
  }

  @override
  String get setupExpandSubTarget => 'Expand';

  @override
  String get setupCollapseSubTarget => 'Collapse';

  @override
  String get setupSetLater => 'Set later';

  @override
  String get setupReorder => 'Drag to reorder';

  @override
  String get setupMoveUp => 'Move up';

  @override
  String get setupMoveDown => 'Move down';

  @override
  String get setupActionHeading => 'The action you will take';

  @override
  String get setupActionIntro =>
      'Decide when, where, and what you will do, so you can start without hesitation.';

  @override
  String get setupFinalStep => 'Final step';

  @override
  String get setupSelectedSubTarget => 'Selected sub target';

  @override
  String setupSectionProgress(int current, int total) {
    return 'Section $current of $total';
  }

  @override
  String setupToward(String name) {
    return 'Toward $name';
  }

  @override
  String get setupUnnamedSubTarget => 'This step';

  @override
  String get setupContentLabel => 'What to do';

  @override
  String get setupContentHint => 'Walk for 10 minutes';

  @override
  String get setupStartDateLabel => 'Start date';

  @override
  String get setupPlannedStartDateLabel => 'Planned start date';

  @override
  String get setupPickDate => 'Choose a date';

  @override
  String get setupPickTime => 'Choose a time';

  @override
  String get setupConditionLabel => 'Start condition type';

  @override
  String get setupConditionTime => 'Set by time';

  @override
  String get setupConditionText => 'Set in words';

  @override
  String get setupCompletionLabel => 'Completion';

  @override
  String setupCompletionSummary(String text, String time) {
    return '$text ($time)';
  }

  @override
  String get setupStartTimeLabel => 'Start time';

  @override
  String get setupEndTimeLabel => 'Finish time';

  @override
  String get setupStartTextLabel => 'When to start';

  @override
  String get setupStartTextHint => 'After breakfast';

  @override
  String get setupEndTextLabel => 'When it is done';

  @override
  String get setupEndTextHint => 'After walking for 10 minutes';

  @override
  String get setupPlaceLabel => 'Place';

  @override
  String get setupPlaceHint => 'Nearby';

  @override
  String get setupIntervalLabel => 'Every N days';

  @override
  String get setupIntervalHelp => '1 means every day.';

  @override
  String setupIntervalEvery(int count) {
    return 'Every $count days';
  }

  @override
  String get setupReminderLabel => 'Reminder';

  @override
  String setupReminderLead(int count) {
    return '$count min before';
  }

  @override
  String get setupReminderOff => 'Off';

  @override
  String get setupLeadMinutesLabel => 'Minutes before the start';

  @override
  String get setupNotificationTimeLabel => 'Reminder time';

  @override
  String get setupComplete => 'Finish setup and start';

  @override
  String get setupKeepSchedule => 'Keep this setting';

  @override
  String get setupRequired => 'This field is required.';

  @override
  String get setupTimeInvalid => 'Use a time like 07:00.';

  @override
  String get setupDateInvalid => 'Use a date like 2026-10-17.';

  @override
  String get setupNumberInvalid => 'Enter a whole number of 1 or more.';

  @override
  String get setupLeadInvalid => 'Enter 0 minutes or more.';

  @override
  String get setupTimeRangeInvalid =>
      'The finish time cannot be the same as the start time.';

  @override
  String get setupOverlapTitle => 'This time is close to another plan';

  @override
  String setupOverlapBody(String name, String start, String end) {
    return '\"$name ($start–$end)\" may overlap. A time with more room:';
  }

  @override
  String get setupCandidatesLabel => 'Times that are free';

  @override
  String setupCandidateButton(String time) {
    return 'Shift to $time';
  }

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeUpcomingLabel => 'Next action';

  @override
  String homeStreak(int count) {
    return '$count in a row';
  }

  @override
  String homeStage(int current, int total) {
    return 'Step $current / $total';
  }

  @override
  String homeRatio(int numerator, int denominator) {
    return '$numerator / $denominator';
  }

  @override
  String homeOpenTarget(String vision) {
    return 'Open $vision';
  }

  @override
  String homeHeaderDate(int month, int day, String weekday) {
    return '$month/$day ($weekday)';
  }

  @override
  String get homeUpcomingMorning => 'This morning\'s action';

  @override
  String get homeUpcomingAfternoon => 'Today\'s action';

  @override
  String get homeUpcomingEvening => 'Tonight\'s action';

  @override
  String get homeUpcomingOpen => 'Open';

  @override
  String homeUpcomingSchedule(String when) {
    return 'Scheduled: $when';
  }

  @override
  String homeUpcomingScheduleRemaining(String when, String remaining) {
    return 'Scheduled: $when ($remaining)';
  }

  @override
  String homeRemainingMinutes(int minutes) {
    return 'in $minutes min';
  }

  @override
  String homeRemainingHours(int hours) {
    return 'in $hours hr';
  }

  @override
  String homeRemainingHoursMinutes(int hours, int minutes) {
    return 'in $hours hr $minutes min';
  }

  @override
  String get homeSectionTitle => 'Main targets in progress';

  @override
  String homeGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals',
      one: '1 goal',
    );
    return '$_temp0';
  }

  @override
  String homeCurrentSubTarget(String vision) {
    return 'Current sub target: $vision';
  }

  @override
  String homeStreakChip(int count) {
    return 'Streak: $count in a row';
  }

  @override
  String homeAchievementChip(int numerator, int denominator) {
    return 'Progress: $numerator / $denominator';
  }

  @override
  String homeDayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String homeNextAction(String when, String name) {
    return 'Next: $when \"$name\"';
  }

  @override
  String get homeWhenToday => 'Today';

  @override
  String get homeWhenTomorrow => 'Tomorrow';

  @override
  String homePercent(int percent) {
    return '$percent%';
  }

  @override
  String get detailCalendarTab => 'Progress';

  @override
  String get detailSubTargetsTab => 'Current status';

  @override
  String get detailMainTargetStep => 'Main target';

  @override
  String get detailNoActions => 'No actions on this day.';

  @override
  String get detailStatusIncomplete => 'Not completed';

  @override
  String get detailStatusStarted => 'Started';

  @override
  String get detailStatusCompleted => 'Completed';

  @override
  String get detailSubTargetReached => 'Reached';

  @override
  String get detailSubTargetActive => 'In progress';

  @override
  String get detailSubTargetWaiting => 'Not started yet';

  @override
  String get detailEmptySubTargets => 'This goal has no sub targets.';

  @override
  String get detailMissing => 'This goal could not be found.';

  @override
  String get detailPreviousMonth => 'Previous month';

  @override
  String get detailNextMonth => 'Next month';

  @override
  String get actionUpNext => 'Up next';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionStartNow => 'Start now';

  @override
  String actionStreak(int current, int goal) {
    return '$current / $goal in a row';
  }

  @override
  String actionForVision(String vision) {
    return 'Main target: $vision';
  }

  @override
  String get actionStartCondition => 'Start condition';

  @override
  String get actionCompletionCondition => 'Done when';

  @override
  String actionTimeAndText(String time, String text) {
    return '$time ($text)';
  }

  @override
  String get actionLaterHeading => 'Coming up';

  @override
  String get actionPlanned => 'Planned';

  @override
  String get actionRunning => 'In progress';

  @override
  String actionStartedAt(String time) {
    return 'Started $time';
  }

  @override
  String actionGoalDuration(String duration) {
    return 'Goal: $duration';
  }

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionInterrupt => 'Pause and do this later';

  @override
  String get actionReturnsHome => 'When you complete this, you return to Home.';

  @override
  String get actionEditTitle => 'Edit this action';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCommandFailed => 'Could not update this action.';

  @override
  String get actionTimerPause => 'Pause';

  @override
  String get actionTimerResume => 'Resume';

  @override
  String get calendarHistoryTitle => 'History calendar';

  @override
  String calendarDaySummary(int completed, int scheduled) {
    return '$completed of $scheduled completed';
  }

  @override
  String get calendarLegendComplete => 'All completed';

  @override
  String get calendarLegendPartial => 'Partly completed';

  @override
  String get calendarLegendNone => 'Nothing scheduled';

  @override
  String calendarPlannedAt(String when) {
    return 'Planned $when';
  }

  @override
  String calendarDoneAt(String when) {
    return '$when done';
  }

  @override
  String get reviewRecordButton => 'Record as completed';

  @override
  String get reviewUndoButton => 'Undo completion';

  @override
  String get reviewEditDefinition => 'Edit the future definition';

  @override
  String get reviewClose => 'Close';

  @override
  String reviewOccurrenceBadge(String date) {
    return 'Record for $date';
  }

  @override
  String get reviewStatusOpen => 'Not recorded yet';

  @override
  String get reviewScheduledTime => 'Scheduled time';

  @override
  String get reviewTreatment => 'How this is treated';

  @override
  String get reviewNoPenalty => 'No penalty';

  @override
  String get reviewRecordScopeTitle => 'About this day\'s record';

  @override
  String get reviewRecordScopeBody =>
      'This updates only this day\'s record. Future plans and the action definition stay as they are.';

  @override
  String reviewTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get reviewValueMissing => '—';

  @override
  String get reviewCommandFailed => 'Could not update this record.';

  @override
  String get reliefPromptTitle => 'Want to make this a little easier?';

  @override
  String get reliefPromptBody =>
      'Busy stretches happen. You can adjust this into a form that is easier to keep. Your records stay.';

  @override
  String get reliefPromptPlans => 'An easier plan to start from';

  @override
  String get reliefShorterTimeTitle => 'Half the time';

  @override
  String get reliefShorterTimeBody =>
      'Keep the same start, and shorten the planned length.';

  @override
  String get reliefSlowerPaceTitle => 'Once a week';

  @override
  String get reliefSlowerPaceBody =>
      'Do this less often, on a pace that is easier to keep.';

  @override
  String get reliefRecommended => 'Recommended';

  @override
  String get reliefReviewSelected => 'Review the selected change';

  @override
  String get reliefKeepCurrent => 'Keep the current goal';

  @override
  String homeTargetMenu(String vision) {
    return 'Menu for $vision';
  }

  @override
  String get homeEditTarget => 'Edit';

  @override
  String get homeDeleteTarget => 'Delete';

  @override
  String get homeEditTitle => 'Edit this goal';

  @override
  String get homeEditVisionLabel => 'What you want to become';

  @override
  String get homeEditStartDateLabel => 'Plan start date';

  @override
  String get homeEditStartDateHelp =>
      'This is the start date of the first action. Later steps keep their own dates.';

  @override
  String get homeEditSave => 'Save';

  @override
  String get homeEditFailed => 'Could not update this goal.';

  @override
  String get homeCancel => 'Cancel';

  @override
  String get homeDeleteTitle => 'Delete this goal?';

  @override
  String homeDeleteBody(String vision) {
    return '\"$vision\" will be deleted, along with its sub targets, actions, and unfinished sessions.';
  }

  @override
  String get homeDeleteConfirm => 'Delete';

  @override
  String get homeDeleteFailed => 'Could not delete this goal.';

  @override
  String get setupNextScheduledDateLabel => 'Next scheduled date';

  @override
  String get setupDateBeforeToday => 'Choose today or a later date.';

  @override
  String get setupGoalBelowStreak =>
      'Can\'t be lower than your current streak.';

  @override
  String get actionClosedNotice =>
      'This step is already achieved, so it can\'t be changed.';

  @override
  String get actionGoalReachedTitle => 'Reach this goal now?';

  @override
  String get actionGoalReachedSubTarget =>
      'Saving marks this sub target as achieved and starts the next step.';

  @override
  String get actionGoalReachedMainTarget =>
      'Saving marks this main target as achieved.';

  @override
  String get actionGoalReachedConfirm => 'Achieve';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionShiftFollowing => 'Shift later steps too';

  @override
  String actionShiftFollowingLater(int days) {
    return 'Later steps start $days days later.';
  }

  @override
  String actionShiftFollowingEarlier(int days) {
    return 'Later steps start $days days earlier.';
  }

  @override
  String get homeEditStageClosed =>
      'The first step is already achieved, so its start date can\'t be changed.';

  @override
  String get actionPlanTitle => 'Set up concrete actions';

  @override
  String get actionPlanSubtitle =>
      'Stack small sub targets and reach your big goal step by step.';

  @override
  String actionPlanStepLabel(int number) {
    return 'Step $number';
  }

  @override
  String get actionPlanStatusDone => 'Set';

  @override
  String get actionPlanStatusEditing => 'Editing';

  @override
  String get actionPlanSubTargetHeading => 'Sub target action setup';

  @override
  String get actionPlanEditingIntro =>
      'Define a preparation action that becomes your foothold';

  @override
  String get actionPlanActionContentLabel => 'Concrete action';

  @override
  String get actionPlanConditionTypeLabel => 'Start condition type';

  @override
  String get actionPlanConditionTime => 'By time';

  @override
  String get actionPlanConditionText => 'By text';

  @override
  String get actionPlanVisionToggle =>
      'Add who you aim to be with this sub target';

  @override
  String get actionPlanOptional => 'Optional';

  @override
  String get actionPlanDeleteSubTarget => 'Delete this sub target';

  @override
  String get actionPlanVisionHint =>
      'e.g. Become someone who gets moving right after waking up';

  @override
  String get actionPlanAddSubTarget => 'Add a sub target';

  @override
  String get actionPlanFinalBadge => 'Final step';

  @override
  String get actionPlanFinalEyebrow => 'Essential goal';

  @override
  String get actionPlanFinalHeading => 'Main target action setup';

  @override
  String get actionPlanFinalIntro =>
      'The main action you finally want to reach';

  @override
  String get actionPlanFinalActionLabel => 'Main target achievement action';

  @override
  String get actionPlanFinish => 'Finish setup and start';

  @override
  String get reminderChannelName => 'Reminders';

  @override
  String get reminderChannelDescription => 'A nudge before the next action.';

  @override
  String get reminderStartAction => 'Start';

  @override
  String get reminderCompleteAction => 'Complete';
}
