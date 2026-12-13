// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Ayumion';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAction => 'الإجراء';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get homePlaceholder => 'ستظهر أهدافك الرئيسية هنا.';

  @override
  String get actionPlaceholder => 'سيظهر إجراؤك التالي هنا.';

  @override
  String get calendarPlaceholder => 'سيظهر سجلك هنا.';

  @override
  String get setupTitle => 'الإعداد';

  @override
  String get setupLoading => 'جارٍ التحميل';

  @override
  String get setupLoadFailed => 'تعذر فتح أهدافك.';

  @override
  String get setupRetry => 'حاول مرة أخرى';

  @override
  String get setupSaveFailed => 'تعذر حفظ هذه الأهداف.';

  @override
  String setupStep(int current, int total) {
    return 'الخطوة $current / $total';
  }

  @override
  String get setupMainHeading => 'ما الصورة التي تريد أن تصبحها؟';

  @override
  String get setupMainIntro =>
      'ابدأ بتخيل الشخص الذي تريد أن تصبحه. يمكنك تغيير ذلك لاحقًا.';

  @override
  String setupVisionCardLabel(int number) {
    return 'الهدف الرئيسي $number';
  }

  @override
  String get setupVisionExample => 'مثال: أن أصبح شخصًا يمارس الرياضة كل صباح';

  @override
  String get setupVisionConfirmed => 'تم التأكيد';

  @override
  String get setupVisionAdvice =>
      'يُفضَّل البدء بهدف أو هدفين كبيرين. يمكنك دائمًا تقسيمهما إلى خطوات أصغر.';

  @override
  String get setupNextSubTarget => 'التالي: الأهداف الفرعية';

  @override
  String get setupVisionLabel => 'الهدف الرئيسي';

  @override
  String get setupVisionHint => 'أن أصبح شخصًا يمارس الرياضة كل صباح';

  @override
  String get setupAddMainTarget => 'إضافة هدف';

  @override
  String get setupRemove => 'إزالة';

  @override
  String get setupNext => 'التالي';

  @override
  String get setupVisionRequired => 'أدخل هدفًا واحدًا على الأقل.';

  @override
  String get setupSubHeading => 'لنقسّم هذا إلى خطوات صغيرة';

  @override
  String get setupSubIntro =>
      'ابدأ من العقبة الأدنى. يمكنك تغيير الترتيب في أي وقت باستخدام أيقونة إعادة الترتيب.';

  @override
  String get setupSelectedMainTarget => 'الهدف الرئيسي المحدد';

  @override
  String setupTargetProgress(int current, int total) {
    return 'الهدف $current من $total';
  }

  @override
  String get setupSubTargetLabel => 'هدف فرعي';

  @override
  String get setupSubTargetHint => 'ممارسة الرياضة مرتين في الأسبوع';

  @override
  String get setupSubTargetEmpty => 'أضف خطوة صغيرة، أو اختر الإعداد لاحقًا.';

  @override
  String setupGoalCount(int count) {
    return '$count مرات';
  }

  @override
  String get setupGoalCountLabel => 'سلسلة الهدف';

  @override
  String get setupAddSubTarget => 'إضافة هدف فرعي';

  @override
  String get setupNextAction => 'التالي: إعداد الإجراء';

  @override
  String get setupCurrentPosition => 'الخطوة الحالية';

  @override
  String setupGoalStreak(int count) {
    return 'سلسلة الهدف: $count';
  }

  @override
  String get setupExpandSubTarget => 'توسيع';

  @override
  String get setupCollapseSubTarget => 'طي';

  @override
  String get setupSetLater => 'الإعداد لاحقًا';

  @override
  String get setupReorder => 'اسحب لإعادة الترتيب';

  @override
  String get setupMoveUp => 'تحريك لأعلى';

  @override
  String get setupMoveDown => 'تحريك لأسفل';

  @override
  String get setupActionHeading => 'الإجراء الذي ستقوم به';

  @override
  String get setupActionIntro =>
      'حدّد متى وأين وماذا ستفعل، حتى تبدأ دون تردد.';

  @override
  String get setupFinalStep => 'الخطوة الأخيرة';

  @override
  String get setupSelectedSubTarget => 'الهدف الفرعي المحدد';

  @override
  String setupSectionProgress(int current, int total) {
    return 'المرحلة $current من $total';
  }

  @override
  String setupToward(String name) {
    return 'نحو $name';
  }

  @override
  String get setupUnnamedSubTarget => 'هذه المرحلة';

  @override
  String get setupContentLabel => 'ماذا ستفعل';

  @override
  String get setupContentHint => 'المشي لمدة 10 دقائق';

  @override
  String get setupStartDateLabel => 'تاريخ البدء';

  @override
  String get setupPlannedStartDateLabel => 'تاريخ البدء المخطط';

  @override
  String get setupPickDate => 'اختر تاريخًا';

  @override
  String get setupPickTime => 'اختر وقتًا';

  @override
  String get setupConditionLabel => 'نوع شرط البدء';

  @override
  String get setupConditionTime => 'بالتوقيت';

  @override
  String get setupConditionText => 'بالكلمات';

  @override
  String get setupCompletionLabel => 'شرط الإتمام';

  @override
  String setupCompletionSummary(String text, String time) {
    return '$text ($time)';
  }

  @override
  String get setupStartTimeLabel => 'وقت البدء';

  @override
  String get setupEndTimeLabel => 'وقت الانتهاء';

  @override
  String get setupStartTextLabel => 'متى تبدأ';

  @override
  String get setupStartTextHint => 'بعد الفطور';

  @override
  String get setupEndTextLabel => 'متى يكتمل';

  @override
  String get setupEndTextHint => 'بعد المشي لمدة 10 دقائق';

  @override
  String get setupPlaceLabel => 'المكان';

  @override
  String get setupPlaceHint => 'بالقرب';

  @override
  String get setupIntervalLabel => 'كل كم يوم';

  @override
  String get setupIntervalHelp => '1 تعني كل يوم.';

  @override
  String setupIntervalEvery(int count) {
    return 'كل $count أيام';
  }

  @override
  String get setupReminderLabel => 'التذكير';

  @override
  String setupReminderLead(int count) {
    return 'قبل $count دقائق';
  }

  @override
  String get setupReminderOff => 'متوقف';

  @override
  String get setupLeadMinutesLabel => 'دقائق قبل البدء';

  @override
  String get setupNotificationTimeLabel => 'وقت التذكير';

  @override
  String get setupComplete => 'إنهاء الإعداد والبدء';

  @override
  String get setupKeepSchedule => 'الإبقاء على هذا';

  @override
  String get setupRequired => 'هذا الحقل مطلوب.';

  @override
  String get setupTimeInvalid => 'استخدم وقتًا مثل 07:00.';

  @override
  String get setupDateInvalid => 'استخدم تاريخًا مثل 2026-10-17.';

  @override
  String get setupNumberInvalid => 'أدخل عددًا صحيحًا من 1 أو أكثر.';

  @override
  String get setupLeadInvalid => 'أدخل 0 دقيقة أو أكثر.';

  @override
  String get setupTimeRangeInvalid =>
      'لا يمكن أن يساوي وقت الانتهاء وقت البدء.';

  @override
  String get setupOverlapTitle => 'هذا الوقت قريب من خطة أخرى';

  @override
  String setupOverlapBody(String name, String start, String end) {
    return '«$name ($start–$end)» قد يتداخل. وقت بمساحة أكبر:';
  }

  @override
  String get setupCandidatesLabel => 'أوقات متاحة';

  @override
  String setupCandidateButton(String time) {
    return 'نقل إلى $time';
  }

  @override
  String get homeGreetingMorning => 'صباح الخير';

  @override
  String get homeGreetingAfternoon => 'طاب يومك';

  @override
  String get homeGreetingEvening => 'مساء الخير';

  @override
  String get homeUpcomingLabel => 'الإجراء التالي';

  @override
  String homeStreak(int count) {
    return '$count متتالية';
  }

  @override
  String homeStage(int current, int total) {
    return 'الخطوة $current / $total';
  }

  @override
  String homeRatio(int numerator, int denominator) {
    return '$numerator / $denominator';
  }

  @override
  String homeOpenTarget(String vision) {
    return 'فتح $vision';
  }

  @override
  String homeHeaderDate(int month, int day, String weekday) {
    return '$day/$month ($weekday)';
  }

  @override
  String get homeUpcomingMorning => 'إجراء هذا الصباح';

  @override
  String get homeUpcomingAfternoon => 'إجراء اليوم';

  @override
  String get homeUpcomingEvening => 'إجراء هذه الليلة';

  @override
  String get homeUpcomingOpen => 'فتح';

  @override
  String homeUpcomingSchedule(String when) {
    return 'الموعد: $when';
  }

  @override
  String homeUpcomingScheduleRemaining(String when, String remaining) {
    return 'الموعد: $when ($remaining)';
  }

  @override
  String homeRemainingMinutes(int minutes) {
    return 'بعد $minutes د';
  }

  @override
  String homeRemainingHours(int hours) {
    return 'بعد $hours س';
  }

  @override
  String homeRemainingHoursMinutes(int hours, int minutes) {
    return 'بعد $hours س $minutes د';
  }

  @override
  String get homeSectionTitle => 'الأهداف الرئيسية الجارية';

  @override
  String homeGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count هدف',
      many: '$count هدفًا',
      few: '$count أهداف',
      two: 'هدفان',
      one: 'هدف واحد',
      zero: '$count أهداف',
    );
    return '$_temp0';
  }

  @override
  String homeCurrentSubTarget(String vision) {
    return 'الهدف الفرعي الحالي: $vision';
  }

  @override
  String homeStreakChip(int count) {
    return 'الاستمرار: $count متتالية';
  }

  @override
  String homeAchievementChip(int numerator, int denominator) {
    return 'الإنجاز: $numerator / $denominator';
  }

  @override
  String homeDayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String homeNextAction(String when, String name) {
    return 'التالي: $when «$name»';
  }

  @override
  String get homeWhenToday => 'اليوم';

  @override
  String get homeWhenTomorrow => 'غدًا';

  @override
  String homePercent(int percent) {
    return '$percent%';
  }

  @override
  String get detailCalendarTab => 'التقدم';

  @override
  String get detailSubTargetsTab => 'الوضع الحالي';

  @override
  String get detailMainTargetStep => 'الهدف الرئيسي';

  @override
  String get detailNoActions => 'لا إجراءات في هذا اليوم.';

  @override
  String get detailStatusIncomplete => 'غير مكتمل';

  @override
  String get detailStatusStarted => 'بدأ';

  @override
  String get detailStatusCompleted => 'مكتمل';

  @override
  String get detailSubTargetReached => 'تم الوصول';

  @override
  String get detailSubTargetActive => 'قيد التقدم';

  @override
  String get detailSubTargetWaiting => 'لم يبدأ بعد';

  @override
  String get detailEmptySubTargets => 'لا أهداف فرعية لهذا الهدف.';

  @override
  String get detailMissing => 'تعذر العثور على هذا الهدف.';

  @override
  String get detailPreviousMonth => 'الشهر السابق';

  @override
  String get detailNextMonth => 'الشهر التالي';

  @override
  String get actionUpNext => 'التالي';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionStartNow => 'ابدأ الآن';

  @override
  String actionStreak(int current, int goal) {
    return '$current / $goal على التوالي';
  }

  @override
  String actionForVision(String vision) {
    return 'الهدف الرئيسي: $vision';
  }

  @override
  String get actionStartCondition => 'شرط البدء';

  @override
  String get actionCompletionCondition => 'يكتمل عندما';

  @override
  String actionTimeAndText(String time, String text) {
    return '$time ($text)';
  }

  @override
  String get actionLaterHeading => 'لاحقًا';

  @override
  String get actionPlanned => 'مخطط';

  @override
  String get actionRunning => 'قيد التنفيذ';

  @override
  String actionStartedAt(String time) {
    return 'بدأ $time';
  }

  @override
  String actionGoalDuration(String duration) {
    return 'الهدف: $duration';
  }

  @override
  String get actionComplete => 'إكمال';

  @override
  String get actionInterrupt => 'أوقف مؤقتًا وافعل هذا لاحقًا';

  @override
  String get actionReturnsHome => 'عند الإكمال تعود إلى الرئيسية.';

  @override
  String get actionEditTitle => 'تعديل هذا الإجراء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCommandFailed => 'تعذر تحديث هذا الإجراء.';

  @override
  String get actionTimerPause => 'إيقاف مؤقت';

  @override
  String get actionTimerResume => 'استئناف';

  @override
  String get calendarHistoryTitle => 'تقويم السجل';

  @override
  String calendarDaySummary(int completed, int scheduled) {
    return 'اكتمل $completed من $scheduled';
  }

  @override
  String get calendarLegendComplete => 'اكتمل الكل';

  @override
  String get calendarLegendPartial => 'اكتمل جزئيًا';

  @override
  String get calendarLegendNone => 'لا شيء مجدول';

  @override
  String calendarPlannedAt(String when) {
    return 'مخطط $when';
  }

  @override
  String calendarDoneAt(String when) {
    return 'تم $when';
  }

  @override
  String get reviewRecordButton => 'تسجيل كمكتمل';

  @override
  String get reviewUndoButton => 'التراجع عن الإكمال';

  @override
  String get reviewEditDefinition => 'تعديل التعريف القادم';

  @override
  String get reviewClose => 'إغلاق';

  @override
  String reviewOccurrenceBadge(String date) {
    return 'سجل $date';
  }

  @override
  String get reviewStatusOpen => 'لم يُسجَّل بعد';

  @override
  String get reviewScheduledTime => 'الوقت المجدول';

  @override
  String get reviewTreatment => 'كيف يُعامل هذا';

  @override
  String get reviewNoPenalty => 'بلا عقوبة';

  @override
  String get reviewRecordScopeTitle => 'عن سجل هذا اليوم';

  @override
  String get reviewRecordScopeBody =>
      'يحدّث هذا سجل اليوم فقط. الخطط القادمة وتعريف الإجراء يبقيان كما هما.';

  @override
  String reviewTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get reviewValueMissing => '—';

  @override
  String get reviewCommandFailed => 'تعذر تحديث هذا السجل.';

  @override
  String get reliefPromptTitle => 'هل تريد جعل هذا أسهل قليلًا؟';

  @override
  String get reliefPromptBody =>
      'تمر فترات انشغال. يمكنك تعديله إلى شكل أسهل في الاستمرار. سجلاتك تبقى.';

  @override
  String get reliefPromptPlans => 'خطة أسهل للبدء منها';

  @override
  String get reliefShorterTimeTitle => 'نصف الوقت';

  @override
  String get reliefShorterTimeBody =>
      'أبقِ البداية كما هي، واختصر المدة المخططة.';

  @override
  String get reliefSlowerPaceTitle => 'مرة في الأسبوع';

  @override
  String get reliefSlowerPaceBody =>
      'افعل هذا بوتيرة أقل، يسهل الاستمرار عليها.';

  @override
  String get reliefRecommended => 'موصى به';

  @override
  String get reliefReviewSelected => 'راجع التغيير المحدد';

  @override
  String get reliefKeepCurrent => 'الإبقاء على الهدف الحالي';

  @override
  String homeTargetMenu(String vision) {
    return 'قائمة $vision';
  }

  @override
  String get homeEditTarget => 'تعديل';

  @override
  String get homeDeleteTarget => 'حذف';

  @override
  String get homeEditTitle => 'تعديل هذا الهدف';

  @override
  String get homeEditVisionLabel => 'الشخص الذي تريد أن تصبحه';

  @override
  String get homeEditStartDateLabel => 'تاريخ بدء الخطة';

  @override
  String get homeEditStartDateHelp =>
      'هذا تاريخ بدء الإجراء الأول. تحتفظ الخطوات اللاحقة بتواريخها.';

  @override
  String get homeEditSave => 'حفظ';

  @override
  String get homeEditFailed => 'تعذر تحديث هذا الهدف.';

  @override
  String get homeCancel => 'إلغاء';

  @override
  String get homeDeleteTitle => 'حذف هذا الهدف؟';

  @override
  String homeDeleteBody(String vision) {
    return 'سيُحذف \"$vision\" مع أهدافه الفرعية وإجراءاته والجلسات غير المكتملة.';
  }

  @override
  String get homeDeleteConfirm => 'حذف';

  @override
  String get homeDeleteFailed => 'تعذر حذف هذا الهدف.';

  @override
  String get setupNextScheduledDateLabel => 'الموعد التالي';

  @override
  String get setupDateBeforeToday => 'اختر اليوم أو تاريخًا لاحقًا.';

  @override
  String get setupGoalBelowStreak => 'لا يمكن أن يكون أقل من سلسلتك الحالية.';

  @override
  String get actionClosedNotice =>
      'تم إنجاز هذه المرحلة بالفعل، لذا لا يمكن تغييرها.';

  @override
  String get actionGoalReachedTitle => 'هل تريد تحقيق هذا الهدف الآن؟';

  @override
  String get actionGoalReachedSubTarget =>
      'عند الحفظ يُعتبر هذا الهدف الفرعي محققًا وتبدأ المرحلة التالية.';

  @override
  String get actionGoalReachedMainTarget =>
      'عند الحفظ يُعتبر هذا الهدف الرئيسي محققًا.';

  @override
  String get actionGoalReachedConfirm => 'تحقيق';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionShiftFollowing => 'تحريك المراحل اللاحقة أيضًا';

  @override
  String actionShiftFollowingLater(int days) {
    return 'تبدأ المراحل اللاحقة بعد $days يومًا.';
  }

  @override
  String actionShiftFollowingEarlier(int days) {
    return 'تبدأ المراحل اللاحقة قبل $days يومًا.';
  }

  @override
  String get homeEditStageClosed =>
      'تم إنجاز المرحلة الأولى بالفعل، لذا لا يمكن تغيير تاريخ بدئها.';

  @override
  String get actionPlanTitle => 'إعداد إجراءات محددة';

  @override
  String get actionPlanSubtitle =>
      'اجمع أهدافًا فرعية صغيرة وحقق هدفك الكبير خطوة بخطوة.';

  @override
  String actionPlanStepLabel(int number) {
    return 'الخطوة $number';
  }

  @override
  String get actionPlanStatusDone => 'تم الإعداد';

  @override
  String get actionPlanStatusEditing => 'قيد التعديل';

  @override
  String get actionPlanSubTargetHeading => 'إعداد إجراء الهدف الفرعي';

  @override
  String get actionPlanEditingIntro => 'حدّد إجراءً تحضيريًا يكون نقطة انطلاق';

  @override
  String get actionPlanActionContentLabel => 'الإجراء المحدد';

  @override
  String get actionPlanConditionTypeLabel => 'نوع شرط البدء';

  @override
  String get actionPlanConditionTime => 'حسب الوقت';

  @override
  String get actionPlanConditionText => 'حسب النص';

  @override
  String get actionPlanVisionToggle =>
      'أضف الصورة التي تطمح إليها في هذا الهدف الفرعي';

  @override
  String get actionPlanOptional => 'اختياري';

  @override
  String get actionPlanDeleteSubTarget => 'حذف هذا الهدف الفرعي';

  @override
  String get actionPlanVisionHint =>
      'مثال: أن أصبح شخصًا يبدأ العمل فور الاستيقاظ';

  @override
  String get actionPlanAddSubTarget => 'إضافة هدف فرعي';

  @override
  String get actionPlanFinalBadge => 'الخطوة الأخيرة';

  @override
  String get actionPlanFinalEyebrow => 'الهدف الجوهري';

  @override
  String get actionPlanFinalHeading => 'إعداد إجراء الهدف الرئيسي';

  @override
  String get actionPlanFinalIntro =>
      'عادة العمل الرئيسية التي تريد الوصول إليها';

  @override
  String get actionPlanFinalActionLabel => 'إجراء تحقيق الهدف الرئيسي';

  @override
  String get actionPlanFinish => 'إنهاء الإعداد والبدء';

  @override
  String get reminderChannelName => 'التذكيرات';

  @override
  String get reminderChannelDescription => 'تنبيه قبل الإجراء التالي.';

  @override
  String get reminderStartAction => 'ابدأ';

  @override
  String get reminderCompleteAction => 'إكمال';
}
