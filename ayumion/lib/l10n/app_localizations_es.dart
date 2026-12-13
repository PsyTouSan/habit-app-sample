// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Ayumion';

  @override
  String get navHome => 'Inicio';

  @override
  String get navAction => 'Acción';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get homePlaceholder => 'Tus objetivos principales aparecerán aquí.';

  @override
  String get actionPlaceholder => 'Tu próxima acción aparecerá aquí.';

  @override
  String get calendarPlaceholder => 'Tu historial aparecerá aquí.';

  @override
  String get setupTitle => 'Configurar';

  @override
  String get setupLoading => 'Cargando';

  @override
  String get setupLoadFailed => 'No se pudieron abrir tus objetivos.';

  @override
  String get setupRetry => 'Intentar de nuevo';

  @override
  String get setupSaveFailed => 'No se pudieron guardar estos objetivos.';

  @override
  String setupStep(int current, int total) {
    return 'Paso $current / $total';
  }

  @override
  String get setupMainHeading => '¿En quién quieres convertirte?';

  @override
  String get setupMainIntro =>
      'Empieza por imaginar en quién quieres convertirte. Puedes cambiarlo más adelante.';

  @override
  String setupVisionCardLabel(int number) {
    return 'Objetivo principal $number';
  }

  @override
  String get setupVisionExample =>
      'Ejemplo: Convertirme en alguien que hace ejercicio cada mañana';

  @override
  String get setupVisionConfirmed => 'Confirmado';

  @override
  String get setupVisionAdvice =>
      'Es mejor empezar con uno o dos objetivos grandes. Siempre puedes dividirlos en pasos más pequeños.';

  @override
  String get setupNextSubTarget => 'Siguiente: Objetivos secundarios';

  @override
  String get setupVisionLabel => 'Objetivo principal';

  @override
  String get setupVisionHint =>
      'Convertirme en alguien que hace ejercicio cada mañana';

  @override
  String get setupAddMainTarget => 'Añadir un objetivo';

  @override
  String get setupRemove => 'Quitar';

  @override
  String get setupNext => 'Siguiente';

  @override
  String get setupVisionRequired => 'Introduce al menos un objetivo.';

  @override
  String get setupSubHeading => 'Dividamos esto en pasos pequeños';

  @override
  String get setupSubIntro =>
      'Empieza por el obstáculo más bajo. Puedes cambiar el orden en cualquier momento con el icono de reordenar.';

  @override
  String get setupSelectedMainTarget => 'Objetivo principal seleccionado';

  @override
  String setupTargetProgress(int current, int total) {
    return 'Objetivo $current de $total';
  }

  @override
  String get setupSubTargetLabel => 'Objetivo secundario';

  @override
  String get setupSubTargetHint => 'Hacer ejercicio dos veces por semana';

  @override
  String get setupSubTargetEmpty =>
      'Añade un paso pequeño o elige configurarlo después.';

  @override
  String setupGoalCount(int count) {
    return '$count veces';
  }

  @override
  String get setupGoalCountLabel => 'Racha objetivo';

  @override
  String get setupAddSubTarget => 'Añadir un objetivo secundario';

  @override
  String get setupNextAction => 'Siguiente: Configurar la acción';

  @override
  String get setupCurrentPosition => 'Paso actual';

  @override
  String setupGoalStreak(int count) {
    return 'Racha objetivo: $count';
  }

  @override
  String get setupExpandSubTarget => 'Expandir';

  @override
  String get setupCollapseSubTarget => 'Contraer';

  @override
  String get setupSetLater => 'Configurar después';

  @override
  String get setupReorder => 'Arrastra para reordenar';

  @override
  String get setupMoveUp => 'Subir';

  @override
  String get setupMoveDown => 'Bajar';

  @override
  String get setupActionHeading => 'La acción que vas a hacer';

  @override
  String get setupActionIntro =>
      'Decide cuándo, dónde y qué harás, para poder empezar sin dudar.';

  @override
  String get setupFinalStep => 'Paso final';

  @override
  String get setupSelectedSubTarget => 'Objetivo secundario seleccionado';

  @override
  String setupSectionProgress(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String setupToward(String name) {
    return 'Hacia $name';
  }

  @override
  String get setupUnnamedSubTarget => 'Este paso';

  @override
  String get setupContentLabel => 'Qué hacer';

  @override
  String get setupContentHint => 'Caminar 10 minutos';

  @override
  String get setupStartDateLabel => 'Fecha de inicio';

  @override
  String get setupPlannedStartDateLabel => 'Fecha de inicio prevista';

  @override
  String get setupPickDate => 'Elegir una fecha';

  @override
  String get setupPickTime => 'Elegir una hora';

  @override
  String get setupConditionLabel => 'Tipo de condición de inicio';

  @override
  String get setupConditionTime => 'Por hora';

  @override
  String get setupConditionText => 'Con palabras';

  @override
  String get setupCompletionLabel => 'Condición de fin';

  @override
  String setupCompletionSummary(String text, String time) {
    return '$text ($time)';
  }

  @override
  String get setupStartTimeLabel => 'Hora de inicio';

  @override
  String get setupEndTimeLabel => 'Hora de fin';

  @override
  String get setupStartTextLabel => 'Cuándo empezar';

  @override
  String get setupStartTextHint => 'Después del desayuno';

  @override
  String get setupEndTextLabel => 'Cuándo está hecho';

  @override
  String get setupEndTextHint => 'Después de caminar 10 minutos';

  @override
  String get setupPlaceLabel => 'Lugar';

  @override
  String get setupPlaceHint => 'Cerca';

  @override
  String get setupIntervalLabel => 'Cada N días';

  @override
  String get setupIntervalHelp => '1 significa cada día.';

  @override
  String setupIntervalEvery(int count) {
    return 'Cada $count días';
  }

  @override
  String get setupReminderLabel => 'Recordatorio';

  @override
  String setupReminderLead(int count) {
    return '$count min antes';
  }

  @override
  String get setupReminderOff => 'Desactivado';

  @override
  String get setupLeadMinutesLabel => 'Minutos antes del inicio';

  @override
  String get setupNotificationTimeLabel => 'Hora del recordatorio';

  @override
  String get setupComplete => 'Terminar la configuración y empezar';

  @override
  String get setupKeepSchedule => 'Mantener así';

  @override
  String get setupRequired => 'Este campo es obligatorio.';

  @override
  String get setupTimeInvalid => 'Usa una hora como 07:00.';

  @override
  String get setupDateInvalid => 'Usa una fecha como 2026-10-17.';

  @override
  String get setupNumberInvalid => 'Introduce un número entero de 1 o más.';

  @override
  String get setupLeadInvalid => 'Introduce 0 minutos o más.';

  @override
  String get setupTimeRangeInvalid =>
      'La hora de fin no puede ser la misma que la de inicio.';

  @override
  String get setupOverlapTitle => 'Este horario está cerca de otro plan';

  @override
  String setupOverlapBody(String name, String start, String end) {
    return '«$name ($start–$end)» puede coincidir. Un horario con más margen:';
  }

  @override
  String get setupCandidatesLabel => 'Horas libres';

  @override
  String setupCandidateButton(String time) {
    return 'Pasar a $time';
  }

  @override
  String get homeGreetingMorning => 'Buenos días';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String get homeUpcomingLabel => 'Próxima acción';

  @override
  String homeStreak(int count) {
    return '$count seguidas';
  }

  @override
  String homeStage(int current, int total) {
    return 'Paso $current / $total';
  }

  @override
  String homeRatio(int numerator, int denominator) {
    return '$numerator / $denominator';
  }

  @override
  String homeOpenTarget(String vision) {
    return 'Abrir $vision';
  }

  @override
  String homeHeaderDate(int month, int day, String weekday) {
    return '$day/$month ($weekday)';
  }

  @override
  String get homeUpcomingMorning => 'Acción de esta mañana';

  @override
  String get homeUpcomingAfternoon => 'Acción de hoy';

  @override
  String get homeUpcomingEvening => 'Acción de esta noche';

  @override
  String get homeUpcomingOpen => 'Abrir';

  @override
  String homeUpcomingSchedule(String when) {
    return 'Previsto: $when';
  }

  @override
  String homeUpcomingScheduleRemaining(String when, String remaining) {
    return 'Previsto: $when ($remaining)';
  }

  @override
  String homeRemainingMinutes(int minutes) {
    return 'en $minutes min';
  }

  @override
  String homeRemainingHours(int hours) {
    return 'en $hours h';
  }

  @override
  String homeRemainingHoursMinutes(int hours, int minutes) {
    return 'en $hours h $minutes min';
  }

  @override
  String get homeSectionTitle => 'Objetivos principales en curso';

  @override
  String homeGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetivos',
      one: '1 objetivo',
    );
    return '$_temp0';
  }

  @override
  String homeCurrentSubTarget(String vision) {
    return 'Objetivo secundario actual: $vision';
  }

  @override
  String homeStreakChip(int count) {
    return 'Racha: $count seguidas';
  }

  @override
  String homeAchievementChip(int numerator, int denominator) {
    return 'Progreso: $numerator / $denominator';
  }

  @override
  String homeDayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String homeNextAction(String when, String name) {
    return 'Siguiente: $when «$name»';
  }

  @override
  String get homeWhenToday => 'Hoy';

  @override
  String get homeWhenTomorrow => 'Mañana';

  @override
  String homePercent(int percent) {
    return '$percent%';
  }

  @override
  String get detailCalendarTab => 'Progreso';

  @override
  String get detailSubTargetsTab => 'Situación actual';

  @override
  String get detailMainTargetStep => 'Objetivo principal';

  @override
  String get detailNoActions => 'No hay acciones este día.';

  @override
  String get detailStatusIncomplete => 'Sin completar';

  @override
  String get detailStatusStarted => 'Empezada';

  @override
  String get detailStatusCompleted => 'Completada';

  @override
  String get detailSubTargetReached => 'Alcanzado';

  @override
  String get detailSubTargetActive => 'En curso';

  @override
  String get detailSubTargetWaiting => 'Aún no empezado';

  @override
  String get detailEmptySubTargets =>
      'Este objetivo no tiene objetivos secundarios.';

  @override
  String get detailMissing => 'No se encontró este objetivo.';

  @override
  String get detailPreviousMonth => 'Mes anterior';

  @override
  String get detailNextMonth => 'Mes siguiente';

  @override
  String get actionUpNext => 'A continuación';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionStartNow => 'Empezar ahora';

  @override
  String actionStreak(int current, int goal) {
    return '$current / $goal seguidos';
  }

  @override
  String actionForVision(String vision) {
    return 'Objetivo principal: $vision';
  }

  @override
  String get actionStartCondition => 'Condición de inicio';

  @override
  String get actionCompletionCondition => 'Termina cuando';

  @override
  String actionTimeAndText(String time, String text) {
    return '$time ($text)';
  }

  @override
  String get actionLaterHeading => 'Más tarde';

  @override
  String get actionPlanned => 'Previsto';

  @override
  String get actionRunning => 'En curso';

  @override
  String actionStartedAt(String time) {
    return 'Empezó $time';
  }

  @override
  String actionGoalDuration(String duration) {
    return 'Meta: $duration';
  }

  @override
  String get actionComplete => 'Completar';

  @override
  String get actionInterrupt => 'Pausar y hacerlo más tarde';

  @override
  String get actionReturnsHome => 'Al completar, vuelves a Inicio.';

  @override
  String get actionEditTitle => 'Editar esta acción';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionCommandFailed => 'No se pudo actualizar esta acción.';

  @override
  String get actionTimerPause => 'Pausar';

  @override
  String get actionTimerResume => 'Reanudar';

  @override
  String get calendarHistoryTitle => 'Calendario del historial';

  @override
  String calendarDaySummary(int completed, int scheduled) {
    return '$completed de $scheduled completadas';
  }

  @override
  String get calendarLegendComplete => 'Todas completadas';

  @override
  String get calendarLegendPartial => 'Completadas en parte';

  @override
  String get calendarLegendNone => 'Nada previsto';

  @override
  String calendarPlannedAt(String when) {
    return 'Previsto $when';
  }

  @override
  String calendarDoneAt(String when) {
    return 'Hecho $when';
  }

  @override
  String get reviewRecordButton => 'Registrar como completada';

  @override
  String get reviewUndoButton => 'Deshacer la finalización';

  @override
  String get reviewEditDefinition => 'Editar la definición futura';

  @override
  String get reviewClose => 'Cerrar';

  @override
  String reviewOccurrenceBadge(String date) {
    return 'Registro del $date';
  }

  @override
  String get reviewStatusOpen => 'Aún sin registrar';

  @override
  String get reviewScheduledTime => 'Hora prevista';

  @override
  String get reviewTreatment => 'Cómo se trata esto';

  @override
  String get reviewNoPenalty => 'Sin penalización';

  @override
  String get reviewRecordScopeTitle => 'Sobre el registro de este día';

  @override
  String get reviewRecordScopeBody =>
      'Esto actualiza solo el registro de este día. Los planes futuros y la definición de la acción se quedan como están.';

  @override
  String reviewTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get reviewValueMissing => '—';

  @override
  String get reviewCommandFailed => 'No se pudo actualizar este registro.';

  @override
  String get reliefPromptTitle => '¿Quieres hacerlo un poco más fácil?';

  @override
  String get reliefPromptBody =>
      'Hay épocas de mucho ajetreo. Puedes ajustarlo a una forma más fácil de mantener. Tus registros se quedan.';

  @override
  String get reliefPromptPlans => 'Un plan más fácil para empezar';

  @override
  String get reliefShorterTimeTitle => 'La mitad del tiempo';

  @override
  String get reliefShorterTimeBody =>
      'Mantén el mismo inicio y acorta la duración prevista.';

  @override
  String get reliefSlowerPaceTitle => 'Una vez por semana';

  @override
  String get reliefSlowerPaceBody =>
      'Hazlo con menos frecuencia, a un ritmo más fácil de mantener.';

  @override
  String get reliefRecommended => 'Recomendado';

  @override
  String get reliefReviewSelected => 'Revisar el cambio elegido';

  @override
  String get reliefKeepCurrent => 'Mantener la meta actual';

  @override
  String homeTargetMenu(String vision) {
    return 'Menú de $vision';
  }

  @override
  String get homeEditTarget => 'Editar';

  @override
  String get homeDeleteTarget => 'Eliminar';

  @override
  String get homeEditTitle => 'Editar este objetivo';

  @override
  String get homeEditVisionLabel => 'En quién quieres convertirte';

  @override
  String get homeEditStartDateLabel => 'Fecha de inicio del plan';

  @override
  String get homeEditStartDateHelp =>
      'Es la fecha de inicio de la primera acción. Los pasos siguientes conservan sus fechas.';

  @override
  String get homeEditSave => 'Guardar';

  @override
  String get homeEditFailed => 'No se pudo actualizar este objetivo.';

  @override
  String get homeCancel => 'Cancelar';

  @override
  String get homeDeleteTitle => '¿Eliminar este objetivo?';

  @override
  String homeDeleteBody(String vision) {
    return 'Se eliminará \"$vision\", junto con sus objetivos secundarios, acciones y sesiones sin completar.';
  }

  @override
  String get homeDeleteConfirm => 'Eliminar';

  @override
  String get homeDeleteFailed => 'No se pudo eliminar este objetivo.';

  @override
  String get setupNextScheduledDateLabel => 'Próxima fecha prevista';

  @override
  String get setupDateBeforeToday => 'Elige hoy o una fecha posterior.';

  @override
  String get setupGoalBelowStreak => 'No puede ser menor que tu racha actual.';

  @override
  String get actionClosedNotice =>
      'Esta etapa ya está lograda, así que no se puede cambiar.';

  @override
  String get actionGoalReachedTitle => '¿Lograr esta meta ahora?';

  @override
  String get actionGoalReachedSubTarget =>
      'Al guardar, este objetivo secundario queda logrado y empieza la siguiente etapa.';

  @override
  String get actionGoalReachedMainTarget =>
      'Al guardar, este objetivo principal queda logrado.';

  @override
  String get actionGoalReachedConfirm => 'Lograr';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionShiftFollowing => 'Mover también las etapas siguientes';

  @override
  String actionShiftFollowingLater(int days) {
    return 'Las etapas siguientes empiezan $days días más tarde.';
  }

  @override
  String actionShiftFollowingEarlier(int days) {
    return 'Las etapas siguientes empiezan $days días antes.';
  }

  @override
  String get homeEditStageClosed =>
      'La primera etapa ya está lograda, así que su fecha de inicio no se puede cambiar.';

  @override
  String get actionPlanTitle => 'Configurar acciones concretas';

  @override
  String get actionPlanSubtitle =>
      'Suma pequeñas submetas y alcanza tu gran objetivo paso a paso.';

  @override
  String actionPlanStepLabel(int number) {
    return 'Paso $number';
  }

  @override
  String get actionPlanStatusDone => 'Listo';

  @override
  String get actionPlanStatusEditing => 'Editando';

  @override
  String get actionPlanSubTargetHeading => 'Acción de la submeta';

  @override
  String get actionPlanEditingIntro =>
      'Define una acción de preparación que sirva de apoyo';

  @override
  String get actionPlanActionContentLabel => 'Acción concreta';

  @override
  String get actionPlanConditionTypeLabel => 'Tipo de condición de inicio';

  @override
  String get actionPlanConditionTime => 'Por hora';

  @override
  String get actionPlanConditionText => 'Por texto';

  @override
  String get actionPlanVisionToggle =>
      'Añadir quién quieres ser con esta submeta';

  @override
  String get actionPlanOptional => 'Opcional';

  @override
  String get actionPlanDeleteSubTarget => 'Eliminar esta submeta';

  @override
  String get actionPlanVisionHint =>
      'Ej.: Ser alguien que se pone en marcha nada más despertar';

  @override
  String get actionPlanAddSubTarget => 'Añadir una submeta';

  @override
  String get actionPlanFinalBadge => 'Paso final';

  @override
  String get actionPlanFinalEyebrow => 'Meta esencial';

  @override
  String get actionPlanFinalHeading => 'Acción de la meta principal';

  @override
  String get actionPlanFinalIntro =>
      'La acción principal a la que quieres llegar';

  @override
  String get actionPlanFinalActionLabel =>
      'Acción para lograr la meta principal';

  @override
  String get actionPlanFinish => 'Terminar y empezar';

  @override
  String get reminderChannelName => 'Recordatorios';

  @override
  String get reminderChannelDescription =>
      'Un aviso antes de la siguiente acción.';

  @override
  String get reminderStartAction => 'Empezar';

  @override
  String get reminderCompleteAction => 'Completar';
}
