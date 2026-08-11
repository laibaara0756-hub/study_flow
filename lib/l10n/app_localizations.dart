import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ur.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('ur'),
  ];

  /// No description provided for @helloWorld.
  ///
  /// In en, this message translates to:
  /// **'Hello World!'**
  String get helloWorld;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Study Flow'**
  String get welcomeMessage;

  /// No description provided for @selectLanguages.
  ///
  /// In en, this message translates to:
  /// **'Select Languages'**
  String get selectLanguages;

  /// No description provided for @chooseLanguages.
  ///
  /// In en, this message translates to:
  /// **'Choose languages you want to learn'**
  String get chooseLanguages;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @studentName.
  ///
  /// In en, this message translates to:
  /// **'Laiba sabir'**
  String get studentName;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgress;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @recentLectures.
  ///
  /// In en, this message translates to:
  /// **'Recent Lectures'**
  String get recentLectures;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @aiChat.
  ///
  /// In en, this message translates to:
  /// **'AI Chat'**
  String get aiChat;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @scanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get scanner;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @lectures.
  ///
  /// In en, this message translates to:
  /// **'Lectures'**
  String get lectures;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @greatProgress.
  ///
  /// In en, this message translates to:
  /// **'Great, your progress is almost done!'**
  String get greatProgress;

  /// No description provided for @nextTarget.
  ///
  /// In en, this message translates to:
  /// **'Next Target: 3 Physics Lectures'**
  String get nextTarget;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete Note?'**
  String get deleteNote;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @quiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quiz;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @ocrSnapToNotes.
  ///
  /// In en, this message translates to:
  /// **'OCR Snap-to-Notes'**
  String get ocrSnapToNotes;

  /// No description provided for @snapYourNotes.
  ///
  /// In en, this message translates to:
  /// **'Snap Your Notes'**
  String get snapYourNotes;

  /// No description provided for @pointYourCamera.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at handwritten notes, textbooks, or whiteboards. AI will extract and structure the content instantly.'**
  String get pointYourCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @forBestResults.
  ///
  /// In en, this message translates to:
  /// **'For Best Results'**
  String get forBestResults;

  /// No description provided for @ensureGoodLighting.
  ///
  /// In en, this message translates to:
  /// **'Ensure good lighting — avoid shadows on text'**
  String get ensureGoodLighting;

  /// No description provided for @holdPhoneSteady.
  ///
  /// In en, this message translates to:
  /// **'Hold phone steady — keep text flat and straight'**
  String get holdPhoneSteady;

  /// No description provided for @supportsPrintedText.
  ///
  /// In en, this message translates to:
  /// **'Supports printed text, handwriting & diagrams'**
  String get supportsPrintedText;

  /// No description provided for @worksWithLanguages.
  ///
  /// In en, this message translates to:
  /// **'Works with English, Urdu, and Roman Urdu'**
  String get worksWithLanguages;

  /// No description provided for @deleteLecture.
  ///
  /// In en, this message translates to:
  /// **'Delete Lecture'**
  String get deleteLecture;

  /// No description provided for @deleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete these details? This action cannot be undone.'**
  String get deleteConfirmation;

  /// No description provided for @exportingTo.
  ///
  /// In en, this message translates to:
  /// **'Exporting to'**
  String get exportingTo;

  /// No description provided for @formattingNotes.
  ///
  /// In en, this message translates to:
  /// **'Formatting notes...'**
  String get formattingNotes;

  /// No description provided for @exportSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Export Successful'**
  String get exportSuccessful;

  /// No description provided for @notesSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Your notes have been successfully saved to'**
  String get notesSavedTo;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @googleDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get googleDrive;

  /// No description provided for @exportAsGoogleDoc.
  ///
  /// In en, this message translates to:
  /// **'Export as Google Doc'**
  String get exportAsGoogleDoc;

  /// No description provided for @notion.
  ///
  /// In en, this message translates to:
  /// **'Notion'**
  String get notion;

  /// No description provided for @exportAsNotionPage.
  ///
  /// In en, this message translates to:
  /// **'Export as Notion page'**
  String get exportAsNotionPage;

  /// No description provided for @pdfFile.
  ///
  /// In en, this message translates to:
  /// **'PDF File'**
  String get pdfFile;

  /// No description provided for @saveAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get saveAsPdf;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy Text'**
  String get copyText;

  /// No description provided for @copyAllNotes.
  ///
  /// In en, this message translates to:
  /// **'Copy all notes'**
  String get copyAllNotes;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to Favorites!'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from Favorites'**
  String get removedFromFavorites;

  /// No description provided for @explanation.
  ///
  /// In en, this message translates to:
  /// **'EXPLANATION'**
  String get explanation;

  /// No description provided for @coreFormula.
  ///
  /// In en, this message translates to:
  /// **'CORE FORMULA'**
  String get coreFormula;

  /// No description provided for @keyNotes.
  ///
  /// In en, this message translates to:
  /// **'KEY NOTES'**
  String get keyNotes;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'EDIT'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'SAVE'**
  String get save;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes Saved Successfully!'**
  String get changesSaved;

  /// No description provided for @lectureDetails.
  ///
  /// In en, this message translates to:
  /// **'Lecture Details'**
  String get lectureDetails;

  /// No description provided for @exportNotes.
  ///
  /// In en, this message translates to:
  /// **'Export Notes'**
  String get exportNotes;

  /// No description provided for @notesTab.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTab;

  /// No description provided for @transcriptTab.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get transcriptTab;

  /// No description provided for @keywordsTab.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get keywordsTab;

  /// No description provided for @aiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI SUMMARY'**
  String get aiSummary;

  /// No description provided for @keyPoints.
  ///
  /// In en, this message translates to:
  /// **'KEY POINTS'**
  String get keyPoints;

  /// No description provided for @topTopics.
  ///
  /// In en, this message translates to:
  /// **'TOP TOPICS'**
  String get topTopics;

  /// No description provided for @aiDefinitions.
  ///
  /// In en, this message translates to:
  /// **'AI DEFINITIONS'**
  String get aiDefinitions;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @predict.
  ///
  /// In en, this message translates to:
  /// **'Predict'**
  String get predict;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get sources;

  /// No description provided for @topicConnections.
  ///
  /// In en, this message translates to:
  /// **'Topic Connections'**
  String get topicConnections;

  /// No description provided for @aiLearningAnalytics.
  ///
  /// In en, this message translates to:
  /// **'AI Learning Analytics'**
  String get aiLearningAnalytics;

  /// No description provided for @premiumLearningMaterials.
  ///
  /// In en, this message translates to:
  /// **'Premium Learning Materials'**
  String get premiumLearningMaterials;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @takeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take Quiz'**
  String get takeQuiz;

  /// No description provided for @predictedDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Predicted Difficulty'**
  String get predictedDifficulty;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @examImportance.
  ///
  /// In en, this message translates to:
  /// **'Exam Importance'**
  String get examImportance;

  /// No description provided for @averageScore.
  ///
  /// In en, this message translates to:
  /// **'Average Score'**
  String get averageScore;

  /// No description provided for @keyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Key Question'**
  String get keyQuestion;

  /// No description provided for @mostRepeated.
  ///
  /// In en, this message translates to:
  /// **'Most Repeated'**
  String get mostRepeated;

  /// No description provided for @timePerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Time per Ques'**
  String get timePerQuestion;

  /// No description provided for @allLectures.
  ///
  /// In en, this message translates to:
  /// **'All Lectures'**
  String get allLectures;

  /// No description provided for @searchLectures.
  ///
  /// In en, this message translates to:
  /// **'Search lectures...'**
  String get searchLectures;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @computerScience.
  ///
  /// In en, this message translates to:
  /// **'Computer Science'**
  String get computerScience;

  /// No description provided for @physics.
  ///
  /// In en, this message translates to:
  /// **'Physics'**
  String get physics;

  /// No description provided for @mathematics.
  ///
  /// In en, this message translates to:
  /// **'Mathematics'**
  String get mathematics;

  /// No description provided for @deleteLectureConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this lecture?'**
  String get deleteLectureConfirm;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @generalNotifications.
  ///
  /// In en, this message translates to:
  /// **'General App Notifications'**
  String get generalNotifications;

  /// No description provided for @generalNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep general app notifications updated for you.'**
  String get generalNotificationsDesc;

  /// No description provided for @dailyStudyReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily Study Reminders'**
  String get dailyStudyReminders;

  /// No description provided for @dailyStudyRemindersDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your study schedule with daily alerts.'**
  String get dailyStudyRemindersDesc;

  /// No description provided for @newLectureAlerts.
  ///
  /// In en, this message translates to:
  /// **'New Lecture Alerts'**
  String get newLectureAlerts;

  /// No description provided for @newLectureAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Get notified as soon as a new lecture is uploaded.'**
  String get newLectureAlertsDesc;

  /// No description provided for @quizResults.
  ///
  /// In en, this message translates to:
  /// **'Quiz Results'**
  String get quizResults;

  /// No description provided for @quizResultsDesc.
  ///
  /// In en, this message translates to:
  /// **'Instant updates on your performance and quiz scores.'**
  String get quizResultsDesc;

  /// No description provided for @communityDiscussions.
  ///
  /// In en, this message translates to:
  /// **'Community Discussions'**
  String get communityDiscussions;

  /// No description provided for @communityDiscussionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Updates from your study groups and classmates.'**
  String get communityDiscussionsDesc;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @extractText.
  ///
  /// In en, this message translates to:
  /// **'Extract Text'**
  String get extractText;

  /// No description provided for @recognizingText.
  ///
  /// In en, this message translates to:
  /// **'Recognizing Text...'**
  String get recognizingText;

  /// No description provided for @detectingTextRegions.
  ///
  /// In en, this message translates to:
  /// **'Detecting text regions...'**
  String get detectingTextRegions;

  /// No description provided for @recognizingCharacters.
  ///
  /// In en, this message translates to:
  /// **'Recognizing characters...'**
  String get recognizingCharacters;

  /// No description provided for @structuringContent.
  ///
  /// In en, this message translates to:
  /// **'Structuring content...'**
  String get structuringContent;

  /// No description provided for @generatingSmartNotes.
  ///
  /// In en, this message translates to:
  /// **'Generating smart notes...'**
  String get generatingSmartNotes;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get welcomeBack;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @searchQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Search quizzes...'**
  String get searchQuizzes;

  /// No description provided for @exploreCategories.
  ///
  /// In en, this message translates to:
  /// **'Explore Categories'**
  String get exploreCategories;

  /// No description provided for @noResultFound.
  ///
  /// In en, this message translates to:
  /// **'No Result Found!'**
  String get noResultFound;

  /// No description provided for @quizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzes;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @selectDifficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Select Difficulty Level'**
  String get selectDifficultyLevel;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'NORMAL'**
  String get normal;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get medium;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon...'**
  String get comingSoon;

  /// No description provided for @quizCompleted.
  ///
  /// In en, this message translates to:
  /// **'QUIZ COMPLETED'**
  String get quizCompleted;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'GO TO HOME'**
  String get goToHome;

  /// No description provided for @tapToStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get tapToStop;

  /// No description provided for @tapToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record'**
  String get tapToRecord;

  /// No description provided for @durationSaved.
  ///
  /// In en, this message translates to:
  /// **'Duration saved'**
  String get durationSaved;

  /// No description provided for @recordingComplete.
  ///
  /// In en, this message translates to:
  /// **'Recording Complete'**
  String get recordingComplete;

  /// No description provided for @audioReady.
  ///
  /// In en, this message translates to:
  /// **'Your audio is ready to process'**
  String get audioReady;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @uploadAudio.
  ///
  /// In en, this message translates to:
  /// **'Upload Audio File'**
  String get uploadAudio;

  /// No description provided for @uploadFormats.
  ///
  /// In en, this message translates to:
  /// **'Supports MP3, WAV, M4A'**
  String get uploadFormats;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @recordingTips.
  ///
  /// In en, this message translates to:
  /// **'Recording Tips'**
  String get recordingTips;

  /// No description provided for @tip1.
  ///
  /// In en, this message translates to:
  /// **'Keep device closer to speaker'**
  String get tip1;

  /// No description provided for @tip2.
  ///
  /// In en, this message translates to:
  /// **'Avoid background noise environments'**
  String get tip2;

  /// No description provided for @tip3.
  ///
  /// In en, this message translates to:
  /// **'Ensure clear audio pitch delivery'**
  String get tip3;

  /// No description provided for @aiProcessing.
  ///
  /// In en, this message translates to:
  /// **'AI Processing'**
  String get aiProcessing;

  /// No description provided for @convertingSpeech.
  ///
  /// In en, this message translates to:
  /// **'Converting speech into structured knowledge assets'**
  String get convertingSpeech;

  /// No description provided for @transcribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing audio stream...'**
  String get transcribing;

  /// No description provided for @identifyingSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Identifying distinct speakers...'**
  String get identifyingSpeakers;

  /// No description provided for @extractingConcepts.
  ///
  /// In en, this message translates to:
  /// **'Extracting core concepts...'**
  String get extractingConcepts;

  /// No description provided for @generatingNotes.
  ///
  /// In en, this message translates to:
  /// **'Generating structured notes...'**
  String get generatingNotes;

  /// No description provided for @creatingQuiz.
  ///
  /// In en, this message translates to:
  /// **'Creating interactive quizzes...'**
  String get creatingQuiz;

  /// No description provided for @finalizing.
  ///
  /// In en, this message translates to:
  /// **'Finalizing study ecosystem...'**
  String get finalizing;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'RECORDING'**
  String get recording;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get ready;

  /// No description provided for @recordLecture.
  ///
  /// In en, this message translates to:
  /// **'Record Lecture'**
  String get recordLecture;

  /// No description provided for @languagePro.
  ///
  /// In en, this message translates to:
  /// **'Language Pro'**
  String get languagePro;

  /// No description provided for @typeSomething.
  ///
  /// In en, this message translates to:
  /// **'Type something...'**
  String get typeSomething;

  /// No description provided for @translationWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Translation will appear here...'**
  String get translationWillAppear;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'URDU'**
  String get urdu;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'ENGLISH'**
  String get english;

  /// No description provided for @translateNow.
  ///
  /// In en, this message translates to:
  /// **'Translate Now'**
  String get translateNow;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network Error!'**
  String get networkError;

  /// No description provided for @studyFlowAI.
  ///
  /// In en, this message translates to:
  /// **'Study Flow AI'**
  String get studyFlowAI;

  /// No description provided for @startChatting.
  ///
  /// In en, this message translates to:
  /// **'Start chatting...'**
  String get startChatting;

  /// No description provided for @askAnything.
  ///
  /// In en, this message translates to:
  /// **'Ask anything...'**
  String get askAnything;

  /// No description provided for @playback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get playback;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback Speed'**
  String get playbackSpeed;

  /// No description provided for @normalPlaybackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Normal playback speed'**
  String get normalPlaybackSpeed;

  /// No description provided for @chapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get chapters;

  /// No description provided for @introduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introduction;

  /// No description provided for @smartReminders.
  ///
  /// In en, this message translates to:
  /// **'Smart Reminders'**
  String get smartReminders;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get dueToday;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @totalCards.
  ///
  /// In en, this message translates to:
  /// **'Total Cards'**
  String get totalCards;

  /// No description provided for @dailyReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get dailyReminders;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @howWellDidYouRemember.
  ///
  /// In en, this message translates to:
  /// **'How well did you remember?'**
  String get howWellDidYouRemember;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get forgot;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @lectureTitle1.
  ///
  /// In en, this message translates to:
  /// **'Introduction to Neural Networks'**
  String get lectureTitle1;

  /// No description provided for @lectureSubject1.
  ///
  /// In en, this message translates to:
  /// **'Computer Science'**
  String get lectureSubject1;

  /// No description provided for @lectureTitle2.
  ///
  /// In en, this message translates to:
  /// **'Quantum Mechanics Basics'**
  String get lectureTitle2;

  /// No description provided for @lectureSubject2.
  ///
  /// In en, this message translates to:
  /// **'Physics'**
  String get lectureSubject2;

  /// No description provided for @lectureSummary.
  ///
  /// In en, this message translates to:
  /// **'This lecture covers the fundamental units of quantum computing known as qubits. Unlike classical bits, qubits can exist in superposition, allowing for exponentially faster calculations in specific domains like cryptography and molecular modeling.'**
  String get lectureSummary;

  /// No description provided for @kp1.
  ///
  /// In en, this message translates to:
  /// **'Qubits are the building blocks of quantum computers.'**
  String get kp1;

  /// No description provided for @kp2.
  ///
  /// In en, this message translates to:
  /// **'Superposition allows a qubit to be in multiple states simultaneously.'**
  String get kp2;

  /// No description provided for @kp3.
  ///
  /// In en, this message translates to:
  /// **'Quantum Entanglement links particles regardless of distance.'**
  String get kp3;

  /// No description provided for @kp4.
  ///
  /// In en, this message translates to:
  /// **'Quantum supremacy represents the point where quantum computers outperform classical ones.'**
  String get kp4;

  /// No description provided for @profName.
  ///
  /// In en, this message translates to:
  /// **'Professor'**
  String get profName;

  /// No description provided for @studName.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studName;

  /// No description provided for @t1.
  ///
  /// In en, this message translates to:
  /// **'Welcome everyone! Today we are discussing Quantum Theory.'**
  String get t1;

  /// No description provided for @t2.
  ///
  /// In en, this message translates to:
  /// **'As you can see on the slide, the qubit is the fundamental unit... it behaves differently than a 0 or 1.'**
  String get t2;

  /// No description provided for @t3.
  ///
  /// In en, this message translates to:
  /// **'Sir, does this mean it can be both 0 and 1 at the same time?'**
  String get t3;

  /// No description provided for @t4.
  ///
  /// In en, this message translates to:
  /// **'Exactly. That is called Superposition. It\'s a core principle.'**
  String get t4;

  /// No description provided for @t5.
  ///
  /// In en, this message translates to:
  /// **'Let\'s move on to the practical applications in Astrobiology and Encryption.'**
  String get t5;

  /// No description provided for @t6.
  ///
  /// In en, this message translates to:
  /// **'How do we maintain the stability of these qubits?'**
  String get t6;

  /// No description provided for @t7.
  ///
  /// In en, this message translates to:
  /// **'Stability is maintained through extreme cooling, close to absolute zero.'**
  String get t7;

  /// No description provided for @tag1.
  ///
  /// In en, this message translates to:
  /// **'#Qubit'**
  String get tag1;

  /// No description provided for @tag2.
  ///
  /// In en, this message translates to:
  /// **'#Superposition'**
  String get tag2;

  /// No description provided for @tag3.
  ///
  /// In en, this message translates to:
  /// **'#Entanglement'**
  String get tag3;

  /// No description provided for @tag4.
  ///
  /// In en, this message translates to:
  /// **'#Cryptography'**
  String get tag4;

  /// No description provided for @tag5.
  ///
  /// In en, this message translates to:
  /// **'#Astrobiology'**
  String get tag5;

  /// No description provided for @tag6.
  ///
  /// In en, this message translates to:
  /// **'#Quantum_Gates'**
  String get tag6;

  /// No description provided for @tag7.
  ///
  /// In en, this message translates to:
  /// **'#Stability'**
  String get tag7;

  /// No description provided for @tag8.
  ///
  /// In en, this message translates to:
  /// **'#Cooling'**
  String get tag8;

  /// No description provided for @tag9.
  ///
  /// In en, this message translates to:
  /// **'#Algorithm'**
  String get tag9;

  /// No description provided for @def1Title.
  ///
  /// In en, this message translates to:
  /// **'Superposition'**
  String get def1Title;

  /// No description provided for @def1Desc.
  ///
  /// In en, this message translates to:
  /// **'The ability of a quantum system to be in multiple states at the same time until it is measured.'**
  String get def1Desc;

  /// No description provided for @def2Title.
  ///
  /// In en, this message translates to:
  /// **'Entanglement'**
  String get def2Title;

  /// No description provided for @def2Desc.
  ///
  /// In en, this message translates to:
  /// **'A phenomenon where particles are linked such that the quantum state of each cannot be described independently.'**
  String get def2Desc;

  /// No description provided for @def3Title.
  ///
  /// In en, this message translates to:
  /// **'Quantum Gates'**
  String get def3Title;

  /// No description provided for @def3Desc.
  ///
  /// In en, this message translates to:
  /// **'Basic quantum circuits operating on a small number of qubits.'**
  String get def3Desc;

  /// No description provided for @statusDetecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting text regions...'**
  String get statusDetecting;

  /// No description provided for @statusRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing characters...'**
  String get statusRecognizing;

  /// No description provided for @statusStructuring.
  ///
  /// In en, this message translates to:
  /// **'Structuring content...'**
  String get statusStructuring;

  /// No description provided for @statusGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating smart notes...'**
  String get statusGenerating;

  /// No description provided for @studyFlowLectures.
  ///
  /// In en, this message translates to:
  /// **'Study Flow Lectures'**
  String get studyFlowLectures;

  /// No description provided for @calculus.
  ///
  /// In en, this message translates to:
  /// **'Calculus: Derivatives'**
  String get calculus;

  /// No description provided for @extractedNotes.
  ///
  /// In en, this message translates to:
  /// **'EXTRACTED NOTES'**
  String get extractedNotes;

  /// No description provided for @scanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan Another'**
  String get scanAnother;

  /// No description provided for @saveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to Library'**
  String get saveToLibrary;

  /// No description provided for @exportPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait while we format your notes.'**
  String get exportPleaseWait;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export Successful!'**
  String get exportSuccess;

  /// No description provided for @exportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Your notes have been saved to'**
  String get exportSavedTo;

  /// No description provided for @awesome.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get awesome;

  /// No description provided for @exportOptionGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get exportOptionGoogleDrive;

  /// No description provided for @exportOptionGoogleDriveSub.
  ///
  /// In en, this message translates to:
  /// **'Export as Google Doc'**
  String get exportOptionGoogleDriveSub;

  /// No description provided for @exportOptionNotion.
  ///
  /// In en, this message translates to:
  /// **'Notion'**
  String get exportOptionNotion;

  /// No description provided for @exportOptionNotionSub.
  ///
  /// In en, this message translates to:
  /// **'Export as Notion page'**
  String get exportOptionNotionSub;

  /// No description provided for @exportOptionPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF File'**
  String get exportOptionPdf;

  /// No description provided for @exportOptionPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Save as formatted PDF'**
  String get exportOptionPdfSub;

  /// No description provided for @exportOptionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Text'**
  String get exportOptionCopy;

  /// No description provided for @exportOptionCopySub.
  ///
  /// In en, this message translates to:
  /// **'Copy all notes to clipboard'**
  String get exportOptionCopySub;

  /// No description provided for @lectureDerivativeBasicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Derivative Basics'**
  String get lectureDerivativeBasicsTitle;

  /// No description provided for @lectureDerivativeBasicsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Derivative tells the rate of change of a function.'**
  String get lectureDerivativeBasicsExplanation;

  /// No description provided for @lectureDerivativeBasicsNote1.
  ///
  /// In en, this message translates to:
  /// **'Slope of tangent'**
  String get lectureDerivativeBasicsNote1;

  /// No description provided for @lectureDerivativeBasicsNote2.
  ///
  /// In en, this message translates to:
  /// **'Instant change'**
  String get lectureDerivativeBasicsNote2;

  /// No description provided for @lectureDerivativeBasicsKeyword.
  ///
  /// In en, this message translates to:
  /// **'Calculus'**
  String get lectureDerivativeBasicsKeyword;

  /// No description provided for @lecturePowerRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Power Rule'**
  String get lecturePowerRuleTitle;

  /// No description provided for @lecturePowerRuleExplanation.
  ///
  /// In en, this message translates to:
  /// **'Rule for differentiating exponents.'**
  String get lecturePowerRuleExplanation;

  /// No description provided for @lecturePowerRuleNote1.
  ///
  /// In en, this message translates to:
  /// **'Bring power forward'**
  String get lecturePowerRuleNote1;

  /// No description provided for @lecturePowerRuleKeyword.
  ///
  /// In en, this message translates to:
  /// **'Power Rule'**
  String get lecturePowerRuleKeyword;

  /// No description provided for @lectureChainRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Chain Rule'**
  String get lectureChainRuleTitle;

  /// No description provided for @lectureChainRuleExplanation.
  ///
  /// In en, this message translates to:
  /// **'Rule for function within a function.'**
  String get lectureChainRuleExplanation;

  /// No description provided for @lectureChainRuleNote1.
  ///
  /// In en, this message translates to:
  /// **'Outer + inner function'**
  String get lectureChainRuleNote1;

  /// No description provided for @lectureChainRuleKeyword.
  ///
  /// In en, this message translates to:
  /// **'Chain Rule'**
  String get lectureChainRuleKeyword;

  /// No description provided for @lectureLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get lectureLimitsTitle;

  /// No description provided for @lectureLimitsExplanation.
  ///
  /// In en, this message translates to:
  /// **'The value a function approaches.'**
  String get lectureLimitsExplanation;

  /// No description provided for @lectureLimitsNote1.
  ///
  /// In en, this message translates to:
  /// **'Approach value'**
  String get lectureLimitsNote1;

  /// No description provided for @lectureLimitsKeyword.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get lectureLimitsKeyword;

  /// No description provided for @lectureProductRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Rule'**
  String get lectureProductRuleTitle;

  /// No description provided for @lectureProductRuleExplanation.
  ///
  /// In en, this message translates to:
  /// **'Rule for multiplying functions.'**
  String get lectureProductRuleExplanation;

  /// No description provided for @lectureProductRuleNote1.
  ///
  /// In en, this message translates to:
  /// **'First + second rule'**
  String get lectureProductRuleNote1;

  /// No description provided for @lectureProductRuleKeyword.
  ///
  /// In en, this message translates to:
  /// **'Product Rule'**
  String get lectureProductRuleKeyword;

  /// No description provided for @lectureApplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get lectureApplicationsTitle;

  /// No description provided for @lectureApplicationsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Real life use of derivatives.'**
  String get lectureApplicationsExplanation;

  /// No description provided for @lectureApplicationsNote1.
  ///
  /// In en, this message translates to:
  /// **'Physics use'**
  String get lectureApplicationsNote1;

  /// No description provided for @lectureApplicationsKeyword.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get lectureApplicationsKeyword;

  /// No description provided for @calculusTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculus: Derivatives'**
  String get calculusTitle;

  /// No description provided for @mathematicsSub.
  ///
  /// In en, this message translates to:
  /// **'Mathematics • Chapter 3'**
  String get mathematicsSub;

  /// No description provided for @realWorldUse.
  ///
  /// In en, this message translates to:
  /// **'Real-world Use'**
  String get realWorldUse;

  /// No description provided for @realWorldDesc.
  ///
  /// In en, this message translates to:
  /// **'Differentiation is used in space engineering to calculate the trajectory of rockets.'**
  String get realWorldDesc;

  /// No description provided for @prerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get prerequisites;

  /// No description provided for @prerequisitesDesc.
  ///
  /// In en, this message translates to:
  /// **'Master Algebraic functions and Limit properties before starting.'**
  String get prerequisitesDesc;

  /// No description provided for @examImportanceValue.
  ///
  /// In en, this message translates to:
  /// **'High (15%)'**
  String get examImportanceValue;

  /// No description provided for @optimizationProblems.
  ///
  /// In en, this message translates to:
  /// **'Optimization Problems'**
  String get optimizationProblems;

  /// No description provided for @chainRuleProofs.
  ///
  /// In en, this message translates to:
  /// **'Chain Rule Proofs'**
  String get chainRuleProofs;

  /// No description provided for @timePerQuestionValue.
  ///
  /// In en, this message translates to:
  /// **'~7.5 Minutes'**
  String get timePerQuestionValue;

  /// No description provided for @thomasCalculus.
  ///
  /// In en, this message translates to:
  /// **'Thomas\' Calculus'**
  String get thomasCalculus;

  /// No description provided for @thomasCalculusDesc.
  ///
  /// In en, this message translates to:
  /// **'Full Chapter 3 access with interactive examples.'**
  String get thomasCalculusDesc;

  /// No description provided for @mitCourseware.
  ///
  /// In en, this message translates to:
  /// **'MIT Courseware'**
  String get mitCourseware;

  /// No description provided for @mitCoursewareDesc.
  ///
  /// In en, this message translates to:
  /// **'Lec 1-10: Detailed video series on Derivatives.'**
  String get mitCoursewareDesc;

  /// No description provided for @wolframAlpha.
  ///
  /// In en, this message translates to:
  /// **'Wolfram Alpha'**
  String get wolframAlpha;

  /// No description provided for @wolframAlphaDesc.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step differentiation tools.'**
  String get wolframAlphaDesc;

  /// No description provided for @oxfordReview.
  ///
  /// In en, this message translates to:
  /// **'Oxford Review'**
  String get oxfordReview;

  /// No description provided for @oxfordReviewDesc.
  ///
  /// In en, this message translates to:
  /// **'History and application of Calculus.'**
  String get oxfordReviewDesc;

  /// No description provided for @periodicTableTrends.
  ///
  /// In en, this message translates to:
  /// **'Periodic Table Trends'**
  String get periodicTableTrends;

  /// No description provided for @chemistry.
  ///
  /// In en, this message translates to:
  /// **'Chemistry'**
  String get chemistry;

  /// No description provided for @normalSpeedDesc.
  ///
  /// In en, this message translates to:
  /// **'Normal playback speed'**
  String get normalSpeedDesc;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @studentCsDept.
  ///
  /// In en, this message translates to:
  /// **'Computer Science Department'**
  String get studentCsDept;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @weeklyGoals.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY GOALS'**
  String get weeklyGoals;

  /// No description provided for @uiDesignQuiz.
  ///
  /// In en, this message translates to:
  /// **'UI Design Quiz'**
  String get uiDesignQuiz;

  /// No description provided for @dartAdvance.
  ///
  /// In en, this message translates to:
  /// **'Dart Advance'**
  String get dartAdvance;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT SETTINGS'**
  String get accountSettings;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @studentsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Students Feedback'**
  String get studentsFeedback;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'Laiba sabir'**
  String get userName;

  /// No description provided for @passionateCsStudent.
  ///
  /// In en, this message translates to:
  /// **'Passionate Computer Science Student'**
  String get passionateCsStudent;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @universityId.
  ///
  /// In en, this message translates to:
  /// **'University ID'**
  String get universityId;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully'**
  String get profileSaved;

  /// No description provided for @generalNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'General App Notifications'**
  String get generalNotificationsTitle;

  /// No description provided for @generalNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Keep general app notifications updated for you.'**
  String get generalNotificationsSub;

  /// No description provided for @studyRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Study Reminders'**
  String get studyRemindersTitle;

  /// No description provided for @studyRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Track your study schedule with daily alerts.'**
  String get studyRemindersSub;

  /// No description provided for @lectureAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'New Lecture Alerts'**
  String get lectureAlertsTitle;

  /// No description provided for @lectureAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Get notified as soon as a new lecture is uploaded.'**
  String get lectureAlertsSub;

  /// No description provided for @quizResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz Results'**
  String get quizResultsTitle;

  /// No description provided for @quizResultsSub.
  ///
  /// In en, this message translates to:
  /// **'Instant updates on your performance and quiz scores.'**
  String get quizResultsSub;

  /// No description provided for @communityDiscussionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Discussions'**
  String get communityDiscussionsTitle;

  /// No description provided for @communityDiscussionsSub.
  ///
  /// In en, this message translates to:
  /// **'Updates from your study groups and classmates.'**
  String get communityDiscussionsSub;

  /// No description provided for @studentFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Student Feedback'**
  String get studentFeedbackTitle;

  /// No description provided for @experienceQuestion.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get experienceQuestion;

  /// No description provided for @experienceSub.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps us to improve our learning environment.'**
  String get experienceSub;

  /// No description provided for @rateOverall.
  ///
  /// In en, this message translates to:
  /// **'Rate your overall experience'**
  String get rateOverall;

  /// No description provided for @ratingPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get ratingPoor;

  /// No description provided for @ratingAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get ratingAverage;

  /// No description provided for @ratingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingGood;

  /// No description provided for @ratingExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get ratingExcellent;

  /// No description provided for @additionalComments.
  ///
  /// In en, this message translates to:
  /// **'Additional Comments'**
  String get additionalComments;

  /// No description provided for @suggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Write your suggestions here...'**
  String get suggestionsHint;

  /// No description provided for @submitFeedbackBtn.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get submitFeedbackBtn;

  /// No description provided for @feedbackApproved.
  ///
  /// In en, this message translates to:
  /// **'Feedback Approved! ✅\nThank you for your response.'**
  String get feedbackApproved;

  /// No description provided for @expPoor.
  ///
  /// In en, this message translates to:
  /// **'My experience was Poor! 😞'**
  String get expPoor;

  /// No description provided for @expAverage.
  ///
  /// In en, this message translates to:
  /// **'My experience was Average! 😐'**
  String get expAverage;

  /// No description provided for @expGood.
  ///
  /// In en, this message translates to:
  /// **'My experience was Good! 😊'**
  String get expGood;

  /// No description provided for @expExcellent.
  ///
  /// In en, this message translates to:
  /// **'My experience was Excellent! 🤩'**
  String get expExcellent;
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
      <String>['de', 'en', 'fr', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
