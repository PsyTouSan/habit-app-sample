import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('ja'),
    Locale('pt'),
  ];

  /// Application title shown by the operating system.
  ///
  /// In en, this message translates to:
  /// **'Ayumion'**
  String get appTitle;

  /// Bottom navigation label for the main target list.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label for the next action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get navAction;

  /// Bottom navigation label for the history calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// Empty home tab message before targets exist.
  ///
  /// In en, this message translates to:
  /// **'Your main targets will appear here.'**
  String get homePlaceholder;

  /// Empty action tab message before an action is scheduled.
  ///
  /// In en, this message translates to:
  /// **'Your next action will appear here.'**
  String get actionPlaceholder;

  /// Empty calendar tab message before history exists.
  ///
  /// In en, this message translates to:
  /// **'Your history will appear here.'**
  String get calendarPlaceholder;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setupTitle;

  /// No description provided for @setupLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get setupLoading;

  /// No description provided for @setupLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open your goals.'**
  String get setupLoadFailed;

  /// No description provided for @setupRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get setupRetry;

  /// No description provided for @setupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save these goals.'**
  String get setupSaveFailed;

  /// Setup step indicator, for example Step 1 / 3.
  ///
  /// In en, this message translates to:
  /// **'Step {current} / {total}'**
  String setupStep(int current, int total);

  /// No description provided for @setupMainHeading.
  ///
  /// In en, this message translates to:
  /// **'What do you want to become?'**
  String get setupMainHeading;

  /// Supporting line under the main target heading.
  ///
  /// In en, this message translates to:
  /// **'Start by picturing who you want to become. You can change this along the way.'**
  String get setupMainIntro;

  /// Label above one main target field.
  ///
  /// In en, this message translates to:
  /// **'Main target {number}'**
  String setupVisionCardLabel(int number);

  /// Example shown under a main target field.
  ///
  /// In en, this message translates to:
  /// **'Example: Become someone who exercises every morning'**
  String get setupVisionExample;

  /// Status shown when a main target field has text.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get setupVisionConfirmed;

  /// Gentle advice under the add-goal button.
  ///
  /// In en, this message translates to:
  /// **'Starting with one or two big goals works best. You can always break them into smaller steps.'**
  String get setupVisionAdvice;

  /// Primary button on the main target step.
  ///
  /// In en, this message translates to:
  /// **'Next: Sub targets'**
  String get setupNextSubTarget;

  /// No description provided for @setupVisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Main target'**
  String get setupVisionLabel;

  /// No description provided for @setupVisionHint.
  ///
  /// In en, this message translates to:
  /// **'Become someone who exercises every morning'**
  String get setupVisionHint;

  /// No description provided for @setupAddMainTarget.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get setupAddMainTarget;

  /// No description provided for @setupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get setupRemove;

  /// No description provided for @setupNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupNext;

  /// No description provided for @setupVisionRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one goal.'**
  String get setupVisionRequired;

  /// Heading on the sub target step.
  ///
  /// In en, this message translates to:
  /// **'Break this into small steps'**
  String get setupSubHeading;

  /// Supporting line under the sub target heading.
  ///
  /// In en, this message translates to:
  /// **'Start with the lowest hurdle. You can change the order anytime with the reorder icon.'**
  String get setupSubIntro;

  /// Label on the menu that switches the main target being edited.
  ///
  /// In en, this message translates to:
  /// **'Selected main target'**
  String get setupSelectedMainTarget;

  /// Which main target is being edited.
  ///
  /// In en, this message translates to:
  /// **'Goal {current} of {total}'**
  String setupTargetProgress(int current, int total);

  /// No description provided for @setupSubTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Sub target'**
  String get setupSubTargetLabel;

  /// No description provided for @setupSubTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Exercise twice a week'**
  String get setupSubTargetHint;

  /// No description provided for @setupSubTargetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a small step, or choose set later.'**
  String get setupSubTargetEmpty;

  /// Goal streak shown on a sub target or action.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String setupGoalCount(int count);

  /// No description provided for @setupGoalCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal streak'**
  String get setupGoalCountLabel;

  /// No description provided for @setupAddSubTarget.
  ///
  /// In en, this message translates to:
  /// **'Add a sub target'**
  String get setupAddSubTarget;

  /// Primary button on the sub target step.
  ///
  /// In en, this message translates to:
  /// **'Next: Action setup'**
  String get setupNextAction;

  /// Badge on the first, lowest sub target.
  ///
  /// In en, this message translates to:
  /// **'Current step'**
  String get setupCurrentPosition;

  /// Collapsed sub target line for the streak goal.
  ///
  /// In en, this message translates to:
  /// **'Goal streak: {count}'**
  String setupGoalStreak(int count);

  /// Tooltip for opening a sub target card.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get setupExpandSubTarget;

  /// Tooltip for closing a sub target card.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get setupCollapseSubTarget;

  /// No description provided for @setupSetLater.
  ///
  /// In en, this message translates to:
  /// **'Set later'**
  String get setupSetLater;

  /// No description provided for @setupReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get setupReorder;

  /// No description provided for @setupMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get setupMoveUp;

  /// No description provided for @setupMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get setupMoveDown;

  /// No description provided for @setupActionHeading.
  ///
  /// In en, this message translates to:
  /// **'The action you will take'**
  String get setupActionHeading;

  /// Supporting line under the action heading.
  ///
  /// In en, this message translates to:
  /// **'Decide when, where, and what you will do, so you can start without hesitation.'**
  String get setupActionIntro;

  /// Label at the end of the setup progress header.
  ///
  /// In en, this message translates to:
  /// **'Final step'**
  String get setupFinalStep;

  /// Label on the menu when the action belongs to a sub target.
  ///
  /// In en, this message translates to:
  /// **'Selected sub target'**
  String get setupSelectedSubTarget;

  /// Which section's action is being edited.
  ///
  /// In en, this message translates to:
  /// **'Section {current} of {total}'**
  String setupSectionProgress(int current, int total);

  /// The sub target or main target this action moves toward.
  ///
  /// In en, this message translates to:
  /// **'Toward {name}'**
  String setupToward(String name);

  /// No description provided for @setupUnnamedSubTarget.
  ///
  /// In en, this message translates to:
  /// **'This step'**
  String get setupUnnamedSubTarget;

  /// No description provided for @setupContentLabel.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get setupContentLabel;

  /// No description provided for @setupContentHint.
  ///
  /// In en, this message translates to:
  /// **'Walk for 10 minutes'**
  String get setupContentHint;

  /// No description provided for @setupStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get setupStartDateLabel;

  /// Start date label for an action after the first stage.
  ///
  /// In en, this message translates to:
  /// **'Planned start date'**
  String get setupPlannedStartDateLabel;

  /// No description provided for @setupPickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get setupPickDate;

  /// No description provided for @setupPickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get setupPickTime;

  /// No description provided for @setupConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Start condition type'**
  String get setupConditionLabel;

  /// No description provided for @setupConditionTime.
  ///
  /// In en, this message translates to:
  /// **'Set by time'**
  String get setupConditionTime;

  /// No description provided for @setupConditionText.
  ///
  /// In en, this message translates to:
  /// **'Set in words'**
  String get setupConditionText;

  /// No description provided for @setupCompletionLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get setupCompletionLabel;

  /// Completion card when the action has both words and a finish time.
  ///
  /// In en, this message translates to:
  /// **'{text} ({time})'**
  String setupCompletionSummary(String text, String time);

  /// No description provided for @setupStartTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get setupStartTimeLabel;

  /// No description provided for @setupEndTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Finish time'**
  String get setupEndTimeLabel;

  /// No description provided for @setupStartTextLabel.
  ///
  /// In en, this message translates to:
  /// **'When to start'**
  String get setupStartTextLabel;

  /// No description provided for @setupStartTextHint.
  ///
  /// In en, this message translates to:
  /// **'After breakfast'**
  String get setupStartTextHint;

  /// No description provided for @setupEndTextLabel.
  ///
  /// In en, this message translates to:
  /// **'When it is done'**
  String get setupEndTextLabel;

  /// No description provided for @setupEndTextHint.
  ///
  /// In en, this message translates to:
  /// **'After walking for 10 minutes'**
  String get setupEndTextHint;

  /// No description provided for @setupPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get setupPlaceLabel;

  /// No description provided for @setupPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get setupPlaceHint;

  /// No description provided for @setupIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Every N days'**
  String get setupIntervalLabel;

  /// No description provided for @setupIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'1 means every day.'**
  String get setupIntervalHelp;

  /// How often the action repeats. 1 means every day.
  ///
  /// In en, this message translates to:
  /// **'Every {count} days'**
  String setupIntervalEvery(int count);

  /// No description provided for @setupReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get setupReminderLabel;

  /// Reminder lead time shown on the summary card.
  ///
  /// In en, this message translates to:
  /// **'{count} min before'**
  String setupReminderLead(int count);

  /// No description provided for @setupReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get setupReminderOff;

  /// No description provided for @setupLeadMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes before the start'**
  String get setupLeadMinutesLabel;

  /// No description provided for @setupNotificationTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get setupNotificationTimeLabel;

  /// No description provided for @setupComplete.
  ///
  /// In en, this message translates to:
  /// **'Finish setup and start'**
  String get setupComplete;

  /// Accepts a time that overlaps another main target and continues.
  ///
  /// In en, this message translates to:
  /// **'Keep this setting'**
  String get setupKeepSchedule;

  /// No description provided for @setupRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get setupRequired;

  /// No description provided for @setupTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a time like 07:00.'**
  String get setupTimeInvalid;

  /// No description provided for @setupDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a date like 2026-10-17.'**
  String get setupDateInvalid;

  /// No description provided for @setupNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of 1 or more.'**
  String get setupNumberInvalid;

  /// No description provided for @setupLeadInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 minutes or more.'**
  String get setupLeadInvalid;

  /// No description provided for @setupTimeRangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The finish time cannot be the same as the start time.'**
  String get setupTimeRangeInvalid;

  /// No description provided for @setupOverlapTitle.
  ///
  /// In en, this message translates to:
  /// **'This time is close to another plan'**
  String get setupOverlapTitle;

  /// Explains which other main target action is close to this time.
  ///
  /// In en, this message translates to:
  /// **'\"{name} ({start}–{end})\" may overlap. A time with more room:'**
  String setupOverlapBody(String name, String start, String end);

  /// No description provided for @setupCandidatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Times that are free'**
  String get setupCandidatesLabel;

  /// Button that moves the action to a free start time.
  ///
  /// In en, this message translates to:
  /// **'Shift to {time}'**
  String setupCandidateButton(String time);

  /// Home greeting between 5:00 and 11:59.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// Home greeting between 12:00 and 17:59.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// Home greeting from 18:00 through 4:59.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// Label on the small upcoming-action card.
  ///
  /// In en, this message translates to:
  /// **'Next action'**
  String get homeUpcomingLabel;

  /// Current consecutive completions on a main target card.
  ///
  /// In en, this message translates to:
  /// **'{count} in a row'**
  String homeStreak(int count);

  /// Current section out of the sections on a main target.
  ///
  /// In en, this message translates to:
  /// **'Step {current} / {total}'**
  String homeStage(int current, int total);

  /// Achievement ratio shown next to the circular progress.
  ///
  /// In en, this message translates to:
  /// **'{numerator} / {denominator}'**
  String homeRatio(int numerator, int denominator);

  /// Semantic label for opening a main target.
  ///
  /// In en, this message translates to:
  /// **'Open {vision}'**
  String homeOpenTarget(String vision);

  /// Date line above the home greeting.
  ///
  /// In en, this message translates to:
  /// **'{month}/{day} ({weekday})'**
  String homeHeaderDate(int month, int day, String weekday);

  /// Upcoming-action label from 5:00 through 11:59.
  ///
  /// In en, this message translates to:
  /// **'This morning\'s action'**
  String get homeUpcomingMorning;

  /// Upcoming-action label from 12:00 through 17:59.
  ///
  /// In en, this message translates to:
  /// **'Today\'s action'**
  String get homeUpcomingAfternoon;

  /// Upcoming-action label from 18:00 through 4:59.
  ///
  /// In en, this message translates to:
  /// **'Tonight\'s action'**
  String get homeUpcomingEvening;

  /// Button that opens the main target of the upcoming action.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeUpcomingOpen;

  /// Scheduled clock or date on the upcoming-action card.
  ///
  /// In en, this message translates to:
  /// **'Scheduled: {when}'**
  String homeUpcomingSchedule(String when);

  /// Scheduled time plus how long until it starts.
  ///
  /// In en, this message translates to:
  /// **'Scheduled: {when} ({remaining})'**
  String homeUpcomingScheduleRemaining(String when, String remaining);

  /// Minutes until an action that starts later today.
  ///
  /// In en, this message translates to:
  /// **'in {minutes} min'**
  String homeRemainingMinutes(int minutes);

  /// Whole hours until an action that starts later today.
  ///
  /// In en, this message translates to:
  /// **'in {hours} hr'**
  String homeRemainingHours(int hours);

  /// Hours and minutes until an action that starts later today.
  ///
  /// In en, this message translates to:
  /// **'in {hours} hr {minutes} min'**
  String homeRemainingHoursMinutes(int hours, int minutes);

  /// Heading above the main-target cards.
  ///
  /// In en, this message translates to:
  /// **'Main targets in progress'**
  String get homeSectionTitle;

  /// How many main targets are on the home list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 goal} other{{count} goals}}'**
  String homeGoalCount(int count);

  /// The sub target the user is working on now.
  ///
  /// In en, this message translates to:
  /// **'Current sub target: {vision}'**
  String homeCurrentSubTarget(String vision);

  /// Chip for the current consecutive completions.
  ///
  /// In en, this message translates to:
  /// **'Streak: {count} in a row'**
  String homeStreakChip(int count);

  /// Chip for the achievement ratio.
  ///
  /// In en, this message translates to:
  /// **'Progress: {numerator} / {denominator}'**
  String homeAchievementChip(int numerator, int denominator);

  /// A relative day followed by a clock time.
  ///
  /// In en, this message translates to:
  /// **'{day} {time}'**
  String homeDayAndTime(String day, String time);

  /// Next action line on a main target card.
  ///
  /// In en, this message translates to:
  /// **'Next: {when} \"{name}\"'**
  String homeNextAction(String when, String name);

  /// Relative day when the next action is today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeWhenToday;

  /// Relative day when the next action is tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get homeWhenTomorrow;

  /// Achievement percent inside the home progress ring.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String homePercent(int percent);

  /// Tab that shows the achievement calendar of one main target.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get detailCalendarTab;

  /// Tab that lists the current step, earlier sub targets, and the main target.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get detailSubTargetsTab;

  /// Label on the row that leads to the main target.
  ///
  /// In en, this message translates to:
  /// **'Main target'**
  String get detailMainTargetStep;

  /// Empty list under the calendar when the selected day has no actions.
  ///
  /// In en, this message translates to:
  /// **'No actions on this day.'**
  String get detailNoActions;

  /// No description provided for @detailStatusIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get detailStatusIncomplete;

  /// No description provided for @detailStatusStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get detailStatusStarted;

  /// No description provided for @detailStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get detailStatusCompleted;

  /// No description provided for @detailSubTargetReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get detailSubTargetReached;

  /// No description provided for @detailSubTargetActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get detailSubTargetActive;

  /// No description provided for @detailSubTargetWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get detailSubTargetWaiting;

  /// Empty state when a main target goes straight to the final section.
  ///
  /// In en, this message translates to:
  /// **'This goal has no sub targets.'**
  String get detailEmptySubTargets;

  /// No description provided for @detailMissing.
  ///
  /// In en, this message translates to:
  /// **'This goal could not be found.'**
  String get detailMissing;

  /// No description provided for @detailPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get detailPreviousMonth;

  /// No description provided for @detailNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get detailNextMonth;

  /// Label above the action that is about to start.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get actionUpNext;

  /// Button that opens the action definition editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Primary button that starts the focused action.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get actionStartNow;

  /// Current streak against the goal count.
  ///
  /// In en, this message translates to:
  /// **'{current} / {goal} in a row'**
  String actionStreak(int current, int goal);

  /// The main target this action belongs to.
  ///
  /// In en, this message translates to:
  /// **'Main target: {vision}'**
  String actionForVision(String vision);

  /// No description provided for @actionStartCondition.
  ///
  /// In en, this message translates to:
  /// **'Start condition'**
  String get actionStartCondition;

  /// No description provided for @actionCompletionCondition.
  ///
  /// In en, this message translates to:
  /// **'Done when'**
  String get actionCompletionCondition;

  /// A condition that has both a clock time and words.
  ///
  /// In en, this message translates to:
  /// **'{time} ({text})'**
  String actionTimeAndText(String time, String text);

  /// Heading above actions after the focused one.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get actionLaterHeading;

  /// Badge on an action that has not started.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get actionPlanned;

  /// Label while an action has been started.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get actionRunning;

  /// Planned or actual start time while an action is in progress.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String actionStartedAt(String time);

  /// Planned length shown inside the elapsed timer.
  ///
  /// In en, this message translates to:
  /// **'Goal: {duration}'**
  String actionGoalDuration(String duration);

  /// Primary button that records the action as done.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get actionComplete;

  /// Text button that returns a started action to not started.
  ///
  /// In en, this message translates to:
  /// **'Pause and do this later'**
  String get actionInterrupt;

  /// Caption under the complete button.
  ///
  /// In en, this message translates to:
  /// **'When you complete this, you return to Home.'**
  String get actionReturnsHome;

  /// No description provided for @actionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit this action'**
  String get actionEditTitle;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCommandFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update this action.'**
  String get actionCommandFailed;

  /// Button that freezes the running timer without ending the action.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionTimerPause;

  /// Button that continues the running timer from where it was frozen.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionTimerResume;

  /// Title above the month on the history calendar.
  ///
  /// In en, this message translates to:
  /// **'History calendar'**
  String get calendarHistoryTitle;

  /// How many actions on the selected day are completed.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {scheduled} completed'**
  String calendarDaySummary(int completed, int scheduled);

  /// Legend for a day whose actions are all completed.
  ///
  /// In en, this message translates to:
  /// **'All completed'**
  String get calendarLegendComplete;

  /// Legend for a day with some actions completed.
  ///
  /// In en, this message translates to:
  /// **'Partly completed'**
  String get calendarLegendPartial;

  /// Legend for a day with no actions.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get calendarLegendNone;

  /// Start time or words for an action that is not completed.
  ///
  /// In en, this message translates to:
  /// **'Planned {when}'**
  String calendarPlannedAt(String when);

  /// Start time or words for a completed action.
  ///
  /// In en, this message translates to:
  /// **'{when} done'**
  String calendarDoneAt(String when);

  /// Records this occurrence as completed without changing the future definition.
  ///
  /// In en, this message translates to:
  /// **'Record as completed'**
  String get reviewRecordButton;

  /// Returns this occurrence to not completed.
  ///
  /// In en, this message translates to:
  /// **'Undo completion'**
  String get reviewUndoButton;

  /// Opens the editor for upcoming occurrences, not this past record.
  ///
  /// In en, this message translates to:
  /// **'Edit the future definition'**
  String get reviewEditDefinition;

  /// Closes the occurrence review sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get reviewClose;

  /// Badge that this sheet is about one day's record.
  ///
  /// In en, this message translates to:
  /// **'Record for {date}'**
  String reviewOccurrenceBadge(String date);

  /// Gentle status when this occurrence is not completed.
  ///
  /// In en, this message translates to:
  /// **'Not recorded yet'**
  String get reviewStatusOpen;

  /// Label for the planned time range of this occurrence.
  ///
  /// In en, this message translates to:
  /// **'Scheduled time'**
  String get reviewScheduledTime;

  /// Label for the supportive note that there is no penalty.
  ///
  /// In en, this message translates to:
  /// **'How this is treated'**
  String get reviewTreatment;

  /// States that a missed action has no penalty.
  ///
  /// In en, this message translates to:
  /// **'No penalty'**
  String get reviewNoPenalty;

  /// Title explaining that the sheet changes one occurrence.
  ///
  /// In en, this message translates to:
  /// **'About this day\'s record'**
  String get reviewRecordScopeTitle;

  /// Explains that recording or undoing does not edit the future definition.
  ///
  /// In en, this message translates to:
  /// **'This updates only this day\'s record. Future plans and the action definition stay as they are.'**
  String get reviewRecordScopeBody;

  /// Clock range for one occurrence.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String reviewTimeRange(String start, String end);

  /// Placeholder when a condition has no words or time.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get reviewValueMissing;

  /// Shown when recording or undoing an occurrence fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update this record.'**
  String get reviewCommandFailed;

  /// Title of the sheet that offers an easier action after repeated relief.
  ///
  /// In en, this message translates to:
  /// **'Want to make this a little easier?'**
  String get reliefPromptTitle;

  /// Body of the relief suggestion sheet. Records are kept.
  ///
  /// In en, this message translates to:
  /// **'Busy stretches happen. You can adjust this into a form that is easier to keep. Your records stay.'**
  String get reliefPromptBody;

  /// Heading above the unsaved easier-action choices.
  ///
  /// In en, this message translates to:
  /// **'An easier plan to start from'**
  String get reliefPromptPlans;

  /// Choice that shortens the planned time range by half.
  ///
  /// In en, this message translates to:
  /// **'Half the time'**
  String get reliefShorterTimeTitle;

  /// Explains the half-time choice. It is not saved until the editor is saved.
  ///
  /// In en, this message translates to:
  /// **'Keep the same start, and shorten the planned length.'**
  String get reliefShorterTimeBody;

  /// Choice that changes the interval to every 7 days.
  ///
  /// In en, this message translates to:
  /// **'Once a week'**
  String get reliefSlowerPaceTitle;

  /// Explains the weekly choice. It is not saved until the editor is saved.
  ///
  /// In en, this message translates to:
  /// **'Do this less often, on a pace that is easier to keep.'**
  String get reliefSlowerPaceBody;

  /// Badge on the first easier-action choice.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get reliefRecommended;

  /// Opens the editor with the selected unsaved suggestion.
  ///
  /// In en, this message translates to:
  /// **'Review the selected change'**
  String get reliefReviewSelected;

  /// Closes the suggestion sheet without changing the action definition.
  ///
  /// In en, this message translates to:
  /// **'Keep the current goal'**
  String get reliefKeepCurrent;

  /// Semantic label for the menu on a main target card.
  ///
  /// In en, this message translates to:
  /// **'Menu for {vision}'**
  String homeTargetMenu(String vision);

  /// Menu item that edits the vision and plan start date.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get homeEditTarget;

  /// Menu item that deletes the main target.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get homeDeleteTarget;

  /// Title of the dialog that edits a main target.
  ///
  /// In en, this message translates to:
  /// **'Edit this goal'**
  String get homeEditTitle;

  /// Label for the vision field in the main target editor.
  ///
  /// In en, this message translates to:
  /// **'What you want to become'**
  String get homeEditVisionLabel;

  /// Label for the first action's start date.
  ///
  /// In en, this message translates to:
  /// **'Plan start date'**
  String get homeEditStartDateLabel;

  /// Explains that only stage 1's start date changes.
  ///
  /// In en, this message translates to:
  /// **'This is the start date of the first action. Later steps keep their own dates.'**
  String get homeEditStartDateHelp;

  /// Saves the vision and plan start date.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get homeEditSave;

  /// Shown when saving the vision or plan start date fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update this goal.'**
  String get homeEditFailed;

  /// Closes the edit or delete dialog without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeCancel;

  /// Title of the dialog that confirms deleting a main target.
  ///
  /// In en, this message translates to:
  /// **'Delete this goal?'**
  String get homeDeleteTitle;

  /// Explains what deleting a main target removes.
  ///
  /// In en, this message translates to:
  /// **'\"{vision}\" will be deleted, along with its sub targets, actions, and unfinished sessions.'**
  String homeDeleteBody(String vision);

  /// Confirms deletion of the main target.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get homeDeleteConfirm;

  /// Shown when deleting a main target fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this goal.'**
  String get homeDeleteFailed;

  /// Date label for an action already under way. Changing it pauses and resumes the plan.
  ///
  /// In en, this message translates to:
  /// **'Next scheduled date'**
  String get setupNextScheduledDateLabel;

  /// Shown when a start date or next scheduled date is in the past.
  ///
  /// In en, this message translates to:
  /// **'Choose today or a later date.'**
  String get setupDateBeforeToday;

  /// Shown when the goal streak of a running step is below the current streak.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be lower than your current streak.'**
  String get setupGoalBelowStreak;

  /// Shown on the action editor when the step is completed and read-only.
  ///
  /// In en, this message translates to:
  /// **'This step is already achieved, so it can\'t be changed.'**
  String get actionClosedNotice;

  /// Title of the dialog shown when the new goal streak equals the current streak.
  ///
  /// In en, this message translates to:
  /// **'Reach this goal now?'**
  String get actionGoalReachedTitle;

  /// Body of the goal reached dialog for a step toward a sub target.
  ///
  /// In en, this message translates to:
  /// **'Saving marks this sub target as achieved and starts the next step.'**
  String get actionGoalReachedSubTarget;

  /// Body of the goal reached dialog for the final step.
  ///
  /// In en, this message translates to:
  /// **'Saving marks this main target as achieved.'**
  String get actionGoalReachedMainTarget;

  /// Confirms saving and achieving the goal.
  ///
  /// In en, this message translates to:
  /// **'Achieve'**
  String get actionGoalReachedConfirm;

  /// Closes a dialog on the action editor without saving.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Switch that also moves the start dates of the later steps.
  ///
  /// In en, this message translates to:
  /// **'Shift later steps too'**
  String get actionShiftFollowing;

  /// Explains how far the later steps move forward.
  ///
  /// In en, this message translates to:
  /// **'Later steps start {days} days later.'**
  String actionShiftFollowingLater(int days);

  /// Explains how far the later steps move back.
  ///
  /// In en, this message translates to:
  /// **'Later steps start {days} days earlier.'**
  String actionShiftFollowingEarlier(int days);

  /// Shown on the edit dialog when stage 1 is completed.
  ///
  /// In en, this message translates to:
  /// **'The first step is already achieved, so its start date can\'t be changed.'**
  String get homeEditStageClosed;

  /// No description provided for @actionPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up concrete actions'**
  String get actionPlanTitle;

  /// No description provided for @actionPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stack small sub targets and reach your big goal step by step.'**
  String get actionPlanSubtitle;

  /// Step label on an action plan card.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String actionPlanStepLabel(int number);

  /// No description provided for @actionPlanStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get actionPlanStatusDone;

  /// No description provided for @actionPlanStatusEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get actionPlanStatusEditing;

  /// No description provided for @actionPlanSubTargetHeading.
  ///
  /// In en, this message translates to:
  /// **'Sub target action setup'**
  String get actionPlanSubTargetHeading;

  /// No description provided for @actionPlanEditingIntro.
  ///
  /// In en, this message translates to:
  /// **'Define a preparation action that becomes your foothold'**
  String get actionPlanEditingIntro;

  /// No description provided for @actionPlanActionContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Concrete action'**
  String get actionPlanActionContentLabel;

  /// No description provided for @actionPlanConditionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start condition type'**
  String get actionPlanConditionTypeLabel;

  /// No description provided for @actionPlanConditionTime.
  ///
  /// In en, this message translates to:
  /// **'By time'**
  String get actionPlanConditionTime;

  /// No description provided for @actionPlanConditionText.
  ///
  /// In en, this message translates to:
  /// **'By text'**
  String get actionPlanConditionText;

  /// No description provided for @actionPlanVisionToggle.
  ///
  /// In en, this message translates to:
  /// **'Add who you aim to be with this sub target'**
  String get actionPlanVisionToggle;

  /// No description provided for @actionPlanOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get actionPlanOptional;

  /// No description provided for @actionPlanDeleteSubTarget.
  ///
  /// In en, this message translates to:
  /// **'Delete this sub target'**
  String get actionPlanDeleteSubTarget;

  /// No description provided for @actionPlanVisionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Become someone who gets moving right after waking up'**
  String get actionPlanVisionHint;

  /// No description provided for @actionPlanAddSubTarget.
  ///
  /// In en, this message translates to:
  /// **'Add a sub target'**
  String get actionPlanAddSubTarget;

  /// No description provided for @actionPlanFinalBadge.
  ///
  /// In en, this message translates to:
  /// **'Final step'**
  String get actionPlanFinalBadge;

  /// No description provided for @actionPlanFinalEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Essential goal'**
  String get actionPlanFinalEyebrow;

  /// No description provided for @actionPlanFinalHeading.
  ///
  /// In en, this message translates to:
  /// **'Main target action setup'**
  String get actionPlanFinalHeading;

  /// No description provided for @actionPlanFinalIntro.
  ///
  /// In en, this message translates to:
  /// **'The main action you finally want to reach'**
  String get actionPlanFinalIntro;

  /// No description provided for @actionPlanFinalActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Main target achievement action'**
  String get actionPlanFinalActionLabel;

  /// No description provided for @actionPlanFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish setup and start'**
  String get actionPlanFinish;

  /// Android notification channel name for action reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderChannelName;

  /// Android notification channel description for action reminders.
  ///
  /// In en, this message translates to:
  /// **'A nudge before the next action.'**
  String get reminderChannelDescription;

  /// Notification action that opens the running action.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get reminderStartAction;

  /// Notification action that records the action as done.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get reminderCompleteAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'ja', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
