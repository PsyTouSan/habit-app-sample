// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Ayumion';

  @override
  String get navHome => 'Início';

  @override
  String get navAction => 'Ação';

  @override
  String get navCalendar => 'Calendário';

  @override
  String get homePlaceholder => 'Seus objetivos principais vão aparecer aqui.';

  @override
  String get actionPlaceholder => 'Sua próxima ação vai aparecer aqui.';

  @override
  String get calendarPlaceholder => 'Seu histórico vai aparecer aqui.';

  @override
  String get setupTitle => 'Configurar';

  @override
  String get setupLoading => 'Carregando';

  @override
  String get setupLoadFailed => 'Não foi possível abrir seus objetivos.';

  @override
  String get setupRetry => 'Tentar de novo';

  @override
  String get setupSaveFailed => 'Não foi possível salvar estes objetivos.';

  @override
  String setupStep(int current, int total) {
    return 'Etapa $current / $total';
  }

  @override
  String get setupMainHeading => 'Em quem você quer se tornar?';

  @override
  String get setupMainIntro =>
      'Comece imaginando em quem você quer se tornar. Você pode mudar isso no caminho.';

  @override
  String setupVisionCardLabel(int number) {
    return 'Objetivo principal $number';
  }

  @override
  String get setupVisionExample =>
      'Exemplo: Tornar-me alguém que se exercita todas as manhãs';

  @override
  String get setupVisionConfirmed => 'Confirmado';

  @override
  String get setupVisionAdvice =>
      'É melhor começar com um ou dois objetivos grandes. Você sempre pode dividi-los em passos menores.';

  @override
  String get setupNextSubTarget => 'Avançar: Objetivos secundários';

  @override
  String get setupVisionLabel => 'Objetivo principal';

  @override
  String get setupVisionHint =>
      'Tornar-me alguém que se exercita todas as manhãs';

  @override
  String get setupAddMainTarget => 'Adicionar um objetivo';

  @override
  String get setupRemove => 'Remover';

  @override
  String get setupNext => 'Avançar';

  @override
  String get setupVisionRequired => 'Informe pelo menos um objetivo.';

  @override
  String get setupSubHeading => 'Vamos dividir isto em passos pequenos';

  @override
  String get setupSubIntro =>
      'Comece pelo obstáculo mais baixo. Você pode mudar a ordem a qualquer momento com o ícone de reordenar.';

  @override
  String get setupSelectedMainTarget => 'Objetivo principal selecionado';

  @override
  String setupTargetProgress(int current, int total) {
    return 'Objetivo $current de $total';
  }

  @override
  String get setupSubTargetLabel => 'Objetivo secundário';

  @override
  String get setupSubTargetHint => 'Exercitar-se duas vezes por semana';

  @override
  String get setupSubTargetEmpty =>
      'Adicione um passo pequeno ou escolha definir depois.';

  @override
  String setupGoalCount(int count) {
    return '$count vezes';
  }

  @override
  String get setupGoalCountLabel => 'Sequência desejada';

  @override
  String get setupAddSubTarget => 'Adicionar um objetivo secundário';

  @override
  String get setupNextAction => 'Avançar: Configurar a ação';

  @override
  String get setupCurrentPosition => 'Passo atual';

  @override
  String setupGoalStreak(int count) {
    return 'Sequência desejada: $count';
  }

  @override
  String get setupExpandSubTarget => 'Expandir';

  @override
  String get setupCollapseSubTarget => 'Recolher';

  @override
  String get setupSetLater => 'Definir depois';

  @override
  String get setupReorder => 'Arraste para reordenar';

  @override
  String get setupMoveUp => 'Mover para cima';

  @override
  String get setupMoveDown => 'Mover para baixo';

  @override
  String get setupActionHeading => 'A ação que você vai fazer';

  @override
  String get setupActionIntro =>
      'Decida quando, onde e o que vai fazer, para começar sem hesitar.';

  @override
  String get setupFinalStep => 'Etapa final';

  @override
  String get setupSelectedSubTarget => 'Objetivo secundário selecionado';

  @override
  String setupSectionProgress(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String setupToward(String name) {
    return 'Em direção a $name';
  }

  @override
  String get setupUnnamedSubTarget => 'Esta etapa';

  @override
  String get setupContentLabel => 'O que fazer';

  @override
  String get setupContentHint => 'Caminhar por 10 minutos';

  @override
  String get setupStartDateLabel => 'Data de início';

  @override
  String get setupPlannedStartDateLabel => 'Data de início prevista';

  @override
  String get setupPickDate => 'Escolher uma data';

  @override
  String get setupPickTime => 'Escolher um horário';

  @override
  String get setupConditionLabel => 'Tipo de condição de início';

  @override
  String get setupConditionTime => 'Por horário';

  @override
  String get setupConditionText => 'Em palavras';

  @override
  String get setupCompletionLabel => 'Condição de conclusão';

  @override
  String setupCompletionSummary(String text, String time) {
    return '$text ($time)';
  }

  @override
  String get setupStartTimeLabel => 'Horário de início';

  @override
  String get setupEndTimeLabel => 'Horário de término';

  @override
  String get setupStartTextLabel => 'Quando começar';

  @override
  String get setupStartTextHint => 'Depois do café da manhã';

  @override
  String get setupEndTextLabel => 'Quando termina';

  @override
  String get setupEndTextHint => 'Depois de caminhar por 10 minutos';

  @override
  String get setupPlaceLabel => 'Lugar';

  @override
  String get setupPlaceHint => 'Perto';

  @override
  String get setupIntervalLabel => 'A cada N dias';

  @override
  String get setupIntervalHelp => '1 significa todos os dias.';

  @override
  String setupIntervalEvery(int count) {
    return 'A cada $count dias';
  }

  @override
  String get setupReminderLabel => 'Lembrete';

  @override
  String setupReminderLead(int count) {
    return '$count min antes';
  }

  @override
  String get setupReminderOff => 'Desligado';

  @override
  String get setupLeadMinutesLabel => 'Minutos antes do início';

  @override
  String get setupNotificationTimeLabel => 'Horário do lembrete';

  @override
  String get setupComplete => 'Concluir a configuração e começar';

  @override
  String get setupKeepSchedule => 'Manter assim';

  @override
  String get setupRequired => 'Este campo é obrigatório.';

  @override
  String get setupTimeInvalid => 'Use um horário como 07:00.';

  @override
  String get setupDateInvalid => 'Use uma data como 2026-10-17.';

  @override
  String get setupNumberInvalid => 'Informe um número inteiro de 1 ou mais.';

  @override
  String get setupLeadInvalid => 'Informe 0 minutos ou mais.';

  @override
  String get setupTimeRangeInvalid =>
      'O horário de término não pode ser igual ao de início.';

  @override
  String get setupOverlapTitle => 'Este horário está perto de outro plano';

  @override
  String setupOverlapBody(String name, String start, String end) {
    return '\"$name ($start–$end)\" pode coincidir. Um horário com mais folga:';
  }

  @override
  String get setupCandidatesLabel => 'Horários livres';

  @override
  String setupCandidateButton(String time) {
    return 'Mover para $time';
  }

  @override
  String get homeGreetingMorning => 'Bom dia';

  @override
  String get homeGreetingAfternoon => 'Boa tarde';

  @override
  String get homeGreetingEvening => 'Boa noite';

  @override
  String get homeUpcomingLabel => 'Próxima ação';

  @override
  String homeStreak(int count) {
    return '$count seguidas';
  }

  @override
  String homeStage(int current, int total) {
    return 'Passo $current / $total';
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
  String get homeUpcomingMorning => 'Ação desta manhã';

  @override
  String get homeUpcomingAfternoon => 'Ação de hoje';

  @override
  String get homeUpcomingEvening => 'Ação desta noite';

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
    return 'em $minutes min';
  }

  @override
  String homeRemainingHours(int hours) {
    return 'em $hours h';
  }

  @override
  String homeRemainingHoursMinutes(int hours, int minutes) {
    return 'em $hours h $minutes min';
  }

  @override
  String get homeSectionTitle => 'Objetivos principais em andamento';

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
    return 'Objetivo secundário atual: $vision';
  }

  @override
  String homeStreakChip(int count) {
    return 'Sequência: $count seguidas';
  }

  @override
  String homeAchievementChip(int numerator, int denominator) {
    return 'Progresso: $numerator / $denominator';
  }

  @override
  String homeDayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String homeNextAction(String when, String name) {
    return 'Próxima: $when \"$name\"';
  }

  @override
  String get homeWhenToday => 'Hoje';

  @override
  String get homeWhenTomorrow => 'Amanhã';

  @override
  String homePercent(int percent) {
    return '$percent%';
  }

  @override
  String get detailCalendarTab => 'Progresso';

  @override
  String get detailSubTargetsTab => 'Situação atual';

  @override
  String get detailMainTargetStep => 'Objetivo principal';

  @override
  String get detailNoActions => 'Não há ações neste dia.';

  @override
  String get detailStatusIncomplete => 'Não concluída';

  @override
  String get detailStatusStarted => 'Iniciada';

  @override
  String get detailStatusCompleted => 'Concluída';

  @override
  String get detailSubTargetReached => 'Alcançado';

  @override
  String get detailSubTargetActive => 'Em andamento';

  @override
  String get detailSubTargetWaiting => 'Ainda não começou';

  @override
  String get detailEmptySubTargets =>
      'Este objetivo não tem objetivos secundários.';

  @override
  String get detailMissing => 'Este objetivo não foi encontrado.';

  @override
  String get detailPreviousMonth => 'Mês anterior';

  @override
  String get detailNextMonth => 'Próximo mês';

  @override
  String get actionUpNext => 'A seguir';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionStartNow => 'Começar agora';

  @override
  String actionStreak(int current, int goal) {
    return '$current / $goal seguidos';
  }

  @override
  String actionForVision(String vision) {
    return 'Objetivo principal: $vision';
  }

  @override
  String get actionStartCondition => 'Condição de início';

  @override
  String get actionCompletionCondition => 'Termina quando';

  @override
  String actionTimeAndText(String time, String text) {
    return '$time ($text)';
  }

  @override
  String get actionLaterHeading => 'Mais tarde';

  @override
  String get actionPlanned => 'Previsto';

  @override
  String get actionRunning => 'Em andamento';

  @override
  String actionStartedAt(String time) {
    return 'Começou $time';
  }

  @override
  String actionGoalDuration(String duration) {
    return 'Meta: $duration';
  }

  @override
  String get actionComplete => 'Concluir';

  @override
  String get actionInterrupt => 'Pausar e fazer isso depois';

  @override
  String get actionReturnsHome => 'Ao concluir, você volta para Início.';

  @override
  String get actionEditTitle => 'Editar esta ação';

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionCommandFailed => 'Não foi possível atualizar esta ação.';

  @override
  String get actionTimerPause => 'Pausar';

  @override
  String get actionTimerResume => 'Retomar';

  @override
  String get calendarHistoryTitle => 'Calendário do histórico';

  @override
  String calendarDaySummary(int completed, int scheduled) {
    return '$completed de $scheduled concluídas';
  }

  @override
  String get calendarLegendComplete => 'Todas concluídas';

  @override
  String get calendarLegendPartial => 'Concluídas em parte';

  @override
  String get calendarLegendNone => 'Nada previsto';

  @override
  String calendarPlannedAt(String when) {
    return 'Previsto $when';
  }

  @override
  String calendarDoneAt(String when) {
    return 'Concluído $when';
  }

  @override
  String get reviewRecordButton => 'Registrar como concluída';

  @override
  String get reviewUndoButton => 'Desfazer a conclusão';

  @override
  String get reviewEditDefinition => 'Editar a definição futura';

  @override
  String get reviewClose => 'Fechar';

  @override
  String reviewOccurrenceBadge(String date) {
    return 'Registro de $date';
  }

  @override
  String get reviewStatusOpen => 'Ainda não registrado';

  @override
  String get reviewScheduledTime => 'Horário previsto';

  @override
  String get reviewTreatment => 'Como isto é tratado';

  @override
  String get reviewNoPenalty => 'Sem penalidade';

  @override
  String get reviewRecordScopeTitle => 'Sobre o registro deste dia';

  @override
  String get reviewRecordScopeBody =>
      'Isto atualiza apenas o registro deste dia. Os planos futuros e a definição da ação permanecem como estão.';

  @override
  String reviewTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get reviewValueMissing => '—';

  @override
  String get reviewCommandFailed => 'Não foi possível atualizar este registro.';

  @override
  String get reliefPromptTitle => 'Quer deixar isto um pouco mais fácil?';

  @override
  String get reliefPromptBody =>
      'Fases corridas acontecem. Você pode ajustar isto para uma forma mais fácil de manter. Seus registros ficam.';

  @override
  String get reliefPromptPlans => 'Um plano mais fácil para começar';

  @override
  String get reliefShorterTimeTitle => 'Metade do tempo';

  @override
  String get reliefShorterTimeBody =>
      'Mantenha o mesmo início e encurte a duração prevista.';

  @override
  String get reliefSlowerPaceTitle => 'Uma vez por semana';

  @override
  String get reliefSlowerPaceBody =>
      'Faça isto com menos frequência, num ritmo mais fácil de manter.';

  @override
  String get reliefRecommended => 'Recomendado';

  @override
  String get reliefReviewSelected => 'Revisar a mudança escolhida';

  @override
  String get reliefKeepCurrent => 'Manter a meta atual';

  @override
  String homeTargetMenu(String vision) {
    return 'Menu de $vision';
  }

  @override
  String get homeEditTarget => 'Editar';

  @override
  String get homeDeleteTarget => 'Excluir';

  @override
  String get homeEditTitle => 'Editar este objetivo';

  @override
  String get homeEditVisionLabel => 'Em quem você quer se tornar';

  @override
  String get homeEditStartDateLabel => 'Data de início do plano';

  @override
  String get homeEditStartDateHelp =>
      'Esta é a data de início da primeira ação. As etapas seguintes mantêm as próprias datas.';

  @override
  String get homeEditSave => 'Salvar';

  @override
  String get homeEditFailed => 'Não foi possível atualizar este objetivo.';

  @override
  String get homeCancel => 'Cancelar';

  @override
  String get homeDeleteTitle => 'Excluir este objetivo?';

  @override
  String homeDeleteBody(String vision) {
    return '\"$vision\" será excluído, junto com os objetivos secundários, as ações e as sessões não concluídas.';
  }

  @override
  String get homeDeleteConfirm => 'Excluir';

  @override
  String get homeDeleteFailed => 'Não foi possível excluir este objetivo.';

  @override
  String get setupNextScheduledDateLabel => 'Próxima data prevista';

  @override
  String get setupDateBeforeToday => 'Escolha hoje ou uma data posterior.';

  @override
  String get setupGoalBelowStreak =>
      'Não pode ser menor que a sua sequência atual.';

  @override
  String get actionClosedNotice =>
      'Esta etapa já foi concluída, então não pode ser alterada.';

  @override
  String get actionGoalReachedTitle => 'Alcançar esta meta agora?';

  @override
  String get actionGoalReachedSubTarget =>
      'Ao salvar, este objetivo secundário é alcançado e a próxima etapa começa.';

  @override
  String get actionGoalReachedMainTarget =>
      'Ao salvar, este objetivo principal é alcançado.';

  @override
  String get actionGoalReachedConfirm => 'Alcançar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionShiftFollowing => 'Mover também as etapas seguintes';

  @override
  String actionShiftFollowingLater(int days) {
    return 'As etapas seguintes começam $days dias depois.';
  }

  @override
  String actionShiftFollowingEarlier(int days) {
    return 'As etapas seguintes começam $days dias antes.';
  }

  @override
  String get homeEditStageClosed =>
      'A primeira etapa já foi concluída, então a data de início não pode ser alterada.';

  @override
  String get actionPlanTitle => 'Definir ações concretas';

  @override
  String get actionPlanSubtitle =>
      'Empilhe pequenas submetas e alcance seu grande objetivo passo a passo.';

  @override
  String actionPlanStepLabel(int number) {
    return 'Passo $number';
  }

  @override
  String get actionPlanStatusDone => 'Definido';

  @override
  String get actionPlanStatusEditing => 'Editando';

  @override
  String get actionPlanSubTargetHeading => 'Ação da submeta';

  @override
  String get actionPlanEditingIntro =>
      'Defina uma ação de preparação que sirva de apoio';

  @override
  String get actionPlanActionContentLabel => 'Ação concreta';

  @override
  String get actionPlanConditionTypeLabel => 'Tipo de condição de início';

  @override
  String get actionPlanConditionTime => 'Por horário';

  @override
  String get actionPlanConditionText => 'Por texto';

  @override
  String get actionPlanVisionToggle =>
      'Adicionar quem você quer ser com esta submeta';

  @override
  String get actionPlanOptional => 'Opcional';

  @override
  String get actionPlanDeleteSubTarget => 'Excluir esta submeta';

  @override
  String get actionPlanVisionHint =>
      'Ex.: Ser alguém que entra em ação logo ao acordar';

  @override
  String get actionPlanAddSubTarget => 'Adicionar uma submeta';

  @override
  String get actionPlanFinalBadge => 'Passo final';

  @override
  String get actionPlanFinalEyebrow => 'Meta essencial';

  @override
  String get actionPlanFinalHeading => 'Ação da meta principal';

  @override
  String get actionPlanFinalIntro => 'A ação principal que você quer alcançar';

  @override
  String get actionPlanFinalActionLabel =>
      'Ação para alcançar a meta principal';

  @override
  String get actionPlanFinish => 'Concluir e começar';

  @override
  String get reminderChannelName => 'Lembretes';

  @override
  String get reminderChannelDescription => 'Um aviso antes da próxima ação.';

  @override
  String get reminderStartAction => 'Iniciar';

  @override
  String get reminderCompleteAction => 'Concluir';
}
