///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// en: 'Hello $name'
	String hello({required Object name}) => 'Hello ${name}';

	/// en: 'Save'
	String get save => 'Save';

	late final Translations$login$en login = Translations$login$en._(_root);
	late final Translations$nav$en nav = Translations$nav$en._(_root);
	late final Translations$home$en home = Translations$home$en._(_root);
	late final Translations$plan$en plan = Translations$plan$en._(_root);
	late final Translations$session$en session = Translations$session$en._(_root);
	late final Translations$progress$en progress = Translations$progress$en._(_root);
	late final Translations$practiceStreak$en practiceStreak = Translations$practiceStreak$en._(_root);
	late final Translations$dailyGoal$en dailyGoal = Translations$dailyGoal$en._(_root);
	late final Translations$logs$en logs = Translations$logs$en._(_root);
	late final Translations$metronome$en metronome = Translations$metronome$en._(_root);
	late final Translations$quickStartCard$en quickStartCard = Translations$quickStartCard$en._(_root);
}

// Path: login
class Translations$login$en {
	Translations$login$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Logged in successfully'
	String get success => 'Logged in successfully';

	/// en: 'Logged in failed'
	String get fail => 'Logged in failed';
}

// Path: nav
class Translations$nav$en {
	Translations$nav$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Home'
	String get home => 'Home';

	/// en: 'Plan'
	String get plan => 'Plan';

	/// en: 'Progress'
	String get progress => 'Progress';

	/// en: 'Session'
	String get session => 'Session';
}

// Path: home
class Translations$home$en {
	Translations$home$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Ensayo'
	String get title => 'Ensayo';

	late final Translations$home$quickStart$en quickStart = Translations$home$quickStart$en._(_root);
	late final Translations$home$recentPieces$en recentPieces = Translations$home$recentPieces$en._(_root);
}

// Path: plan
class Translations$plan$en {
	Translations$plan$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Practice Plan'
	String get title => 'Practice Plan';

	/// en: 'Curate Your Setlist'
	String get hero => 'Curate Your Setlist';

	/// en: 'The pieces you're working on, all in one place.'
	String get helper => 'The pieces you\'re working on, all in one place.';

	/// en: 'BPM'
	String get bpmUnit => 'BPM';

	late final Translations$plan$filter$en filter = Translations$plan$filter$en._(_root);
	late final Translations$plan$status$en status = Translations$plan$status$en._(_root);
	late final Translations$plan$tag$en tag = Translations$plan$tag$en._(_root);
	late final Translations$plan$form$en form = Translations$plan$form$en._(_root);
	late final Translations$plan$validation$en validation = Translations$plan$validation$en._(_root);
	late final Translations$plan$deleteDialog$en deleteDialog = Translations$plan$deleteDialog$en._(_root);
	late final Translations$plan$empty$en empty = Translations$plan$empty$en._(_root);
	late final Translations$plan$failure$en failure = Translations$plan$failure$en._(_root);

	/// en: 'Add piece'
	String get addPiece => 'Add piece';
}

// Path: session
class Translations$session$en {
	Translations$session$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'LIVE'
	String get live => 'LIVE';

	/// en: 'Session in progress'
	String get inProgress => 'Session in progress';

	/// en: '(one) {$count piece completed} (other) {$count pieces completed}'
	String piecesCompleted({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${count} piece completed',
		other: '${count} pieces completed',
	);

	/// en: 'PIECE $current OF $total'
	String piecePosition({required Object current, required Object total}) => 'PIECE ${current} OF ${total}';

	/// en: 'HOW DID IT FEEL?'
	String get moodLabel => 'HOW DID IT FEEL?';

	/// en: 'OBSERVATION & NOTES'
	String get noteLabel => 'OBSERVATION & NOTES';

	/// en: 'What did you notice?'
	String get noteHint => 'What did you notice?';

	/// en: 'DURATION'
	String get durationLabel => 'DURATION';

	/// en: 'TEMPO'
	String get tempoLabel => 'TEMPO';

	/// en: 'min'
	String get minutesUnit => 'min';

	late final Translations$session$mood$en mood = Translations$session$mood$en._(_root);
	late final Translations$session$validation$en validation = Translations$session$validation$en._(_root);

	/// en: 'Log Piece & Continue'
	String get logAndContinue => 'Log Piece & Continue';

	/// en: 'Skip'
	String get skip => 'Skip';

	/// en: 'All pieces are done. Finish whenever you're ready.'
	String get queueDone => 'All pieces are done. Finish whenever you\'re ready.';

	/// en: 'No pieces to log. Enjoy some free practice, or add pieces to your plan next time.'
	String get freePractice => 'No pieces to log. Enjoy some free practice, or add pieces to your plan next time.';

	/// en: 'Finish Session'
	String get finishSession => 'Finish Session';

	/// en: 'Close session'
	String get close => 'Close session';

	late final Translations$session$leave$en leave = Translations$session$leave$en._(_root);
	late final Translations$session$discardDialog$en discardDialog = Translations$session$discardDialog$en._(_root);
	late final Translations$session$failure$en failure = Translations$session$failure$en._(_root);

	/// en: 'Active logger'
	String get activeLogger => 'Active logger';
}

// Path: progress
class Translations$progress$en {
	Translations$progress$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Progress'
	String get title => 'Progress';

	late final Translations$progress$recap$en recap = Translations$progress$recap$en._(_root);
}

// Path: practiceStreak
class Translations$practiceStreak$en {
	Translations$practiceStreak$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Practice streak'
	String get title => 'Practice streak';

	/// en: '(one) {$count day} (other) {$count days}'
	String days({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${count} day',
		other: '${count} days',
	);

	/// en: 'Couldn't load'
	String get loadFailure => 'Couldn\'t load';

	/// en: '(one) {day} (other) {days}'
	String unit({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'day',
		other: 'days',
	);
}

// Path: dailyGoal
class Translations$dailyGoal$en {
	Translations$dailyGoal$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Daily goal'
	String get title => 'Daily goal';

	/// en: '/ $goal min'
	String remaining({required Object goal}) => '/ ${goal} min';

	/// en: 'Edit daily goal'
	String get editorTitle => 'Edit daily goal';

	/// en: 'min'
	String get minutesUnit => 'min';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Couldn't save your goal.'
	String get saveFailure => 'Couldn\'t save your goal.';

	/// en: 'Daily goal · $percent%'
	String progress({required Object percent}) => 'Daily goal · ${percent}%';

	/// en: 'Couldn't load'
	String get loadFailure => 'Couldn\'t load';
}

// Path: logs
class Translations$logs$en {
	Translations$logs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Logs'
	String get title => 'Logs';

	/// en: 'Finished sessions will appear here.'
	String get empty => 'Finished sessions will appear here.';

	/// en: '(one) {$count piece} (other) {$count pieces}'
	String pieceCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${count} piece',
		other: '${count} pieces',
	);

	/// en: 'min'
	String get minutes => 'min';

	/// en: 'Couldn't load your logs.'
	String get loadFailure => 'Couldn\'t load your logs.';

	/// en: 'Try again'
	String get retry => 'Try again';

	/// en: 'Session'
	String get detailTitle => 'Session';

	/// en: 'No pieces were logged in this session.'
	String get detailEmpty => 'No pieces were logged in this session.';

	/// en: 'This session isn't available.'
	String get detailUnavailable => 'This session isn\'t available.';

	/// en: 'Couldn't load this session.'
	String get detailLoadFailure => 'Couldn\'t load this session.';

	/// en: 'No mood'
	String get noMood => 'No mood';

	/// en: 'Edit mood'
	String get editMood => 'Edit mood';

	/// en: 'Remove mood'
	String get removeMood => 'Remove mood';

	/// en: 'Save'
	String get saveMood => 'Save';

	/// en: 'Cancel'
	String get cancelMoodEdit => 'Cancel';

	/// en: 'Couldn't save the mood. Your choice is kept, so you can try again.'
	String get moodSaveFailure => 'Couldn\'t save the mood. Your choice is kept, so you can try again.';

	/// en: 'Back to Logs'
	String get backToLogs => 'Back to Logs';
}

// Path: metronome
class Translations$metronome$en {
	Translations$metronome$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quick metronome'
	String get title => 'Quick metronome';

	/// en: '$count bpm'
	String bpm({required Object count}) => '${count} bpm';

	/// en: 'BPM'
	String get unit => 'BPM';
}

// Path: quickStartCard
class Translations$quickStartCard$en {
	Translations$quickStartCard$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Start Session'
	String get startSession => 'Start Session';

	/// en: 'Resume Session'
	String get resumeSession => 'Resume Session';
}

// Path: home.quickStart
class Translations$home$quickStart$en {
	Translations$home$quickStart$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Ready to play'
	String get title => 'Ready to play';

	/// en: 'Your focus today: technical proficiency'
	String get subtitle => 'Your focus today: technical proficiency';

	/// en: 'YOUR DAILY MOMENT'
	String get eyebrow => 'YOUR DAILY MOMENT';
}

// Path: home.recentPieces
class Translations$home$recentPieces$en {
	Translations$home$recentPieces$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recent pieces'
	String get title => 'Recent pieces';

	/// en: 'View all'
	String get viewAll => 'View all';
}

// Path: plan.filter
class Translations$plan$filter$en {
	Translations$plan$filter$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All'
	String get all => 'All';
}

// Path: plan.status
class Translations$plan$status$en {
	Translations$plan$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Learning'
	String get learning => 'Learning';

	/// en: 'Polishing'
	String get polishing => 'Polishing';

	/// en: 'Performance Ready'
	String get performanceReady => 'Performance Ready';

	/// en: 'Archived'
	String get archived => 'Archived';
}

// Path: plan.tag
class Translations$plan$tag$en {
	Translations$plan$tag$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Technique'
	String get technique => 'Technique';

	/// en: 'Repertoire'
	String get repertoire => 'Repertoire';

	/// en: 'Sight-reading'
	String get sightReading => 'Sight-reading';

	/// en: 'Theory'
	String get theory => 'Theory';

	/// en: 'Improvisation'
	String get improvisation => 'Improvisation';
}

// Path: plan.form
class Translations$plan$form$en {
	Translations$plan$form$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add Piece to Plan'
	String get addTitle => 'Add Piece to Plan';

	/// en: 'Edit Piece'
	String get editTitle => 'Edit Piece';

	/// en: 'TITLE'
	String get titleLabel => 'TITLE';

	/// en: 'COMPOSER (OPTIONAL)'
	String get composerLabel => 'COMPOSER (OPTIONAL)';

	/// en: 'CURRENT STATUS'
	String get statusLabel => 'CURRENT STATUS';

	/// en: 'TARGET TEMPO'
	String get tempoLabel => 'TARGET TEMPO';

	/// en: 'FOCUS TAGS'
	String get tagsLabel => 'FOCUS TAGS';

	/// en: 'Save Piece'
	String get save => 'Save Piece';

	/// en: 'Discard Changes'
	String get discard => 'Discard Changes';

	/// en: 'Delete piece'
	String get delete => 'Delete piece';

	/// en: 'Define the technical and artistic goals for your next musical project.'
	String get helper => 'Define the technical and artistic goals for your next musical project.';

	/// en: 'e.g. Nocturne in E-flat Major'
	String get titleHint => 'e.g. Nocturne in E-flat Major';

	/// en: 'e.g. Frédéric Chopin'
	String get composerHint => 'e.g. Frédéric Chopin';
}

// Path: plan.validation
class Translations$plan$validation$en {
	Translations$plan$validation$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add a title'
	String get titleRequired => 'Add a title';

	/// en: 'Keep the title to $max characters or fewer'
	String titleTooLong({required Object max}) => 'Keep the title to ${max} characters or fewer';

	/// en: 'Keep the composer to $max characters or fewer'
	String composerTooLong({required Object max}) => 'Keep the composer to ${max} characters or fewer';

	/// en: 'Use a tempo from $min to $max BPM'
	String bpmOutOfRange({required Object min, required Object max}) => 'Use a tempo from ${min} to ${max} BPM';
}

// Path: plan.deleteDialog
class Translations$plan$deleteDialog$en {
	Translations$plan$deleteDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete this piece?'
	String get title => 'Delete this piece?';

	/// en: 'It will be removed from your plan for good. To keep it, set its status to Archived instead.'
	String get body => 'It will be removed from your plan for good. To keep it, set its status to Archived instead.';

	/// en: 'Delete'
	String get confirm => 'Delete';

	/// en: 'Cancel'
	String get cancel => 'Cancel';
}

// Path: plan.empty
class Translations$plan$empty$en {
	Translations$plan$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Your plan is empty'
	String get title => 'Your plan is empty';

	/// en: 'Add the first piece you're working on.'
	String get body => 'Add the first piece you\'re working on.';

	/// en: 'Add a piece'
	String get action => 'Add a piece';

	/// en: 'No pieces match this filter.'
	String get noMatches => 'No pieces match this filter.';
}

// Path: plan.failure
class Translations$plan$failure$en {
	Translations$plan$failure$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Couldn't load your plan.'
	String get load => 'Couldn\'t load your plan.';

	/// en: 'Couldn't save the piece. Your changes are still here.'
	String get save => 'Couldn\'t save the piece. Your changes are still here.';

	/// en: 'Couldn't delete the piece.'
	String get delete => 'Couldn\'t delete the piece.';

	/// en: 'Try again'
	String get retry => 'Try again';
}

// Path: session.mood
class Translations$session$mood$en {
	Translations$session$mood$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Tough'
	String get tough => 'Tough';

	/// en: 'Okay'
	String get okay => 'Okay';

	/// en: 'Calm'
	String get calm => 'Calm';

	/// en: 'Inspired'
	String get inspired => 'Inspired';

	/// en: 'Proud'
	String get proud => 'Proud';
}

// Path: session.validation
class Translations$session$validation$en {
	Translations$session$validation$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Use a duration from $min to $max minutes'
	String durationOutOfRange({required Object min, required Object max}) => 'Use a duration from ${min} to ${max} minutes';

	/// en: 'Keep the note to $max characters or fewer'
	String noteTooLong({required Object max}) => 'Keep the note to ${max} characters or fewer';

	/// en: 'Use a tempo from $min to $max BPM'
	String tempoOutOfRange({required Object min, required Object max}) => 'Use a tempo from ${min} to ${max} BPM';
}

// Path: session.leave
class Translations$session$leave$en {
	Translations$session$leave$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Leave this session?'
	String get title => 'Leave this session?';

	/// en: 'You can finish it, discard it, or keep practicing.'
	String get body => 'You can finish it, discard it, or keep practicing.';

	/// en: 'Discard session'
	String get discard => 'Discard session';

	/// en: 'Keep Practicing'
	String get keepPracticing => 'Keep Practicing';
}

// Path: session.discardDialog
class Translations$session$discardDialog$en {
	Translations$session$discardDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Discard this session?'
	String get title => 'Discard this session?';

	/// en: 'The session and its piece logs will be deleted.'
	String get body => 'The session and its piece logs will be deleted.';

	/// en: 'Discard'
	String get confirm => 'Discard';

	/// en: 'Cancel'
	String get cancel => 'Cancel';
}

// Path: session.failure
class Translations$session$failure$en {
	Translations$session$failure$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Couldn't restore your session. You can start again.'
	String get restore => 'Couldn\'t restore your session. You can start again.';

	/// en: 'Couldn't start a session.'
	String get start => 'Couldn\'t start a session.';

	/// en: 'Couldn't save this piece. Your changes are still here.'
	String get log => 'Couldn\'t save this piece. Your changes are still here.';

	/// en: 'Couldn't finish the session. You can try again.'
	String get finish => 'Couldn\'t finish the session. You can try again.';

	/// en: 'Couldn't discard the session. You can try again.'
	String get discard => 'Couldn\'t discard the session. You can try again.';
}

// Path: progress.recap
class Translations$progress$recap$en {
	Translations$progress$recap$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'LAST SESSION · $date'
	String lastSession({required Object date}) => 'LAST SESSION · ${date}';

	/// en: 'Well done!'
	String get wellDone => 'Well done!';

	/// en: 'CURRENT STREAK'
	String get currentStreak => 'CURRENT STREAK';

	/// en: 'Total time'
	String get totalTime => 'Total time';

	/// en: '+$percent% vs avg'
	String aboveAverage({required Object percent}) => '+${percent}% vs avg';

	/// en: 'Target $minutes min'
	String target({required Object minutes}) => 'Target ${minutes} min';

	/// en: 'Session flow'
	String get sessionFlow => 'Session flow';

	/// en: 'FOCUS AREAS'
	String get focusAreas => 'FOCUS AREAS';

	/// en: '$bpm BPM'
	String tempo({required Object bpm}) => '${bpm} BPM';

	/// en: 'Weekly activity'
	String get weeklyActivity => 'Weekly activity';

	/// en: 'This week'
	String get thisWeek => 'This week';

	/// en: '$day, $minutes min'
	String dayMinutes({required Object day, required Object minutes}) => '${day}, ${minutes} min';

	/// en: 'Couldn't load your recap.'
	String get loadFailure => 'Couldn\'t load your recap.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'hello' => ({required Object name}) => 'Hello ${name}',
			'save' => 'Save',
			'login.success' => 'Logged in successfully',
			'login.fail' => 'Logged in failed',
			'nav.home' => 'Home',
			'nav.plan' => 'Plan',
			'nav.progress' => 'Progress',
			'nav.session' => 'Session',
			'home.title' => 'Ensayo',
			'home.quickStart.title' => 'Ready to play',
			'home.quickStart.subtitle' => 'Your focus today: technical proficiency',
			'home.quickStart.eyebrow' => 'YOUR DAILY MOMENT',
			'home.recentPieces.title' => 'Recent pieces',
			'home.recentPieces.viewAll' => 'View all',
			'plan.title' => 'Practice Plan',
			'plan.hero' => 'Curate Your Setlist',
			'plan.helper' => 'The pieces you\'re working on, all in one place.',
			'plan.bpmUnit' => 'BPM',
			'plan.filter.all' => 'All',
			'plan.status.learning' => 'Learning',
			'plan.status.polishing' => 'Polishing',
			'plan.status.performanceReady' => 'Performance Ready',
			'plan.status.archived' => 'Archived',
			'plan.tag.technique' => 'Technique',
			'plan.tag.repertoire' => 'Repertoire',
			'plan.tag.sightReading' => 'Sight-reading',
			'plan.tag.theory' => 'Theory',
			'plan.tag.improvisation' => 'Improvisation',
			'plan.form.addTitle' => 'Add Piece to Plan',
			'plan.form.editTitle' => 'Edit Piece',
			'plan.form.titleLabel' => 'TITLE',
			'plan.form.composerLabel' => 'COMPOSER (OPTIONAL)',
			'plan.form.statusLabel' => 'CURRENT STATUS',
			'plan.form.tempoLabel' => 'TARGET TEMPO',
			'plan.form.tagsLabel' => 'FOCUS TAGS',
			'plan.form.save' => 'Save Piece',
			'plan.form.discard' => 'Discard Changes',
			'plan.form.delete' => 'Delete piece',
			'plan.form.helper' => 'Define the technical and artistic goals for your next musical project.',
			'plan.form.titleHint' => 'e.g. Nocturne in E-flat Major',
			'plan.form.composerHint' => 'e.g. Frédéric Chopin',
			'plan.validation.titleRequired' => 'Add a title',
			'plan.validation.titleTooLong' => ({required Object max}) => 'Keep the title to ${max} characters or fewer',
			'plan.validation.composerTooLong' => ({required Object max}) => 'Keep the composer to ${max} characters or fewer',
			'plan.validation.bpmOutOfRange' => ({required Object min, required Object max}) => 'Use a tempo from ${min} to ${max} BPM',
			'plan.deleteDialog.title' => 'Delete this piece?',
			'plan.deleteDialog.body' => 'It will be removed from your plan for good. To keep it, set its status to Archived instead.',
			'plan.deleteDialog.confirm' => 'Delete',
			'plan.deleteDialog.cancel' => 'Cancel',
			'plan.empty.title' => 'Your plan is empty',
			'plan.empty.body' => 'Add the first piece you\'re working on.',
			'plan.empty.action' => 'Add a piece',
			'plan.empty.noMatches' => 'No pieces match this filter.',
			'plan.failure.load' => 'Couldn\'t load your plan.',
			'plan.failure.save' => 'Couldn\'t save the piece. Your changes are still here.',
			'plan.failure.delete' => 'Couldn\'t delete the piece.',
			'plan.failure.retry' => 'Try again',
			'plan.addPiece' => 'Add piece',
			'session.live' => 'LIVE',
			'session.inProgress' => 'Session in progress',
			'session.piecesCompleted' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${count} piece completed', other: '${count} pieces completed', ), 
			'session.piecePosition' => ({required Object current, required Object total}) => 'PIECE ${current} OF ${total}',
			'session.moodLabel' => 'HOW DID IT FEEL?',
			'session.noteLabel' => 'OBSERVATION & NOTES',
			'session.noteHint' => 'What did you notice?',
			'session.durationLabel' => 'DURATION',
			'session.tempoLabel' => 'TEMPO',
			'session.minutesUnit' => 'min',
			'session.mood.tough' => 'Tough',
			'session.mood.okay' => 'Okay',
			'session.mood.calm' => 'Calm',
			'session.mood.inspired' => 'Inspired',
			'session.mood.proud' => 'Proud',
			'session.validation.durationOutOfRange' => ({required Object min, required Object max}) => 'Use a duration from ${min} to ${max} minutes',
			'session.validation.noteTooLong' => ({required Object max}) => 'Keep the note to ${max} characters or fewer',
			'session.validation.tempoOutOfRange' => ({required Object min, required Object max}) => 'Use a tempo from ${min} to ${max} BPM',
			'session.logAndContinue' => 'Log Piece & Continue',
			'session.skip' => 'Skip',
			'session.queueDone' => 'All pieces are done. Finish whenever you\'re ready.',
			'session.freePractice' => 'No pieces to log. Enjoy some free practice, or add pieces to your plan next time.',
			'session.finishSession' => 'Finish Session',
			'session.close' => 'Close session',
			'session.leave.title' => 'Leave this session?',
			'session.leave.body' => 'You can finish it, discard it, or keep practicing.',
			'session.leave.discard' => 'Discard session',
			'session.leave.keepPracticing' => 'Keep Practicing',
			'session.discardDialog.title' => 'Discard this session?',
			'session.discardDialog.body' => 'The session and its piece logs will be deleted.',
			'session.discardDialog.confirm' => 'Discard',
			'session.discardDialog.cancel' => 'Cancel',
			'session.failure.restore' => 'Couldn\'t restore your session. You can start again.',
			'session.failure.start' => 'Couldn\'t start a session.',
			'session.failure.log' => 'Couldn\'t save this piece. Your changes are still here.',
			'session.failure.finish' => 'Couldn\'t finish the session. You can try again.',
			'session.failure.discard' => 'Couldn\'t discard the session. You can try again.',
			'session.activeLogger' => 'Active logger',
			'progress.title' => 'Progress',
			'progress.recap.lastSession' => ({required Object date}) => 'LAST SESSION · ${date}',
			'progress.recap.wellDone' => 'Well done!',
			'progress.recap.currentStreak' => 'CURRENT STREAK',
			'progress.recap.totalTime' => 'Total time',
			'progress.recap.aboveAverage' => ({required Object percent}) => '+${percent}% vs avg',
			'progress.recap.target' => ({required Object minutes}) => 'Target ${minutes} min',
			'progress.recap.sessionFlow' => 'Session flow',
			'progress.recap.focusAreas' => 'FOCUS AREAS',
			'progress.recap.tempo' => ({required Object bpm}) => '${bpm} BPM',
			'progress.recap.weeklyActivity' => 'Weekly activity',
			'progress.recap.thisWeek' => 'This week',
			'progress.recap.dayMinutes' => ({required Object day, required Object minutes}) => '${day}, ${minutes} min',
			'progress.recap.loadFailure' => 'Couldn\'t load your recap.',
			'practiceStreak.title' => 'Practice streak',
			'practiceStreak.days' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${count} day', other: '${count} days', ), 
			'practiceStreak.loadFailure' => 'Couldn\'t load',
			'practiceStreak.unit' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'day', other: 'days', ), 
			'dailyGoal.title' => 'Daily goal',
			'dailyGoal.remaining' => ({required Object goal}) => '/ ${goal} min',
			'dailyGoal.editorTitle' => 'Edit daily goal',
			'dailyGoal.minutesUnit' => 'min',
			'dailyGoal.save' => 'Save',
			'dailyGoal.saveFailure' => 'Couldn\'t save your goal.',
			'dailyGoal.progress' => ({required Object percent}) => 'Daily goal · ${percent}%',
			'dailyGoal.loadFailure' => 'Couldn\'t load',
			'logs.title' => 'Logs',
			'logs.empty' => 'Finished sessions will appear here.',
			'logs.pieceCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${count} piece', other: '${count} pieces', ), 
			'logs.minutes' => 'min',
			'logs.loadFailure' => 'Couldn\'t load your logs.',
			'logs.retry' => 'Try again',
			'logs.detailTitle' => 'Session',
			'logs.detailEmpty' => 'No pieces were logged in this session.',
			'logs.detailUnavailable' => 'This session isn\'t available.',
			'logs.detailLoadFailure' => 'Couldn\'t load this session.',
			'logs.noMood' => 'No mood',
			'logs.editMood' => 'Edit mood',
			'logs.removeMood' => 'Remove mood',
			'logs.saveMood' => 'Save',
			'logs.cancelMoodEdit' => 'Cancel',
			'logs.moodSaveFailure' => 'Couldn\'t save the mood. Your choice is kept, so you can try again.',
			'logs.backToLogs' => 'Back to Logs',
			'metronome.title' => 'Quick metronome',
			'metronome.bpm' => ({required Object count}) => '${count} bpm',
			'metronome.unit' => 'BPM',
			'quickStartCard.startSession' => 'Start Session',
			'quickStartCard.resumeSession' => 'Resume Session',
			_ => null,
		};
	}
}
