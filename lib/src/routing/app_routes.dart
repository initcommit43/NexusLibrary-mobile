/// Every destination in the app, in one place.
///
/// Paths are written once here rather than as string literals at each call site: go_router
/// matches on them, the redirect compares against them, and a typo in either is a runtime
/// failure rather than a compile error.
enum AppRoute {
  /// Shown only while the stored refresh token is being traded for a session.
  splash('/splash'),
  signIn('/sign-in'),
  register('/register'),
  home('/'),

  /// Behind home: where the reader moves between modules.
  modules('/modules'),

  /// What was waiting, and what the reader has done.
  activity('/activity'),

  /// Everything the reader is tracking in the module they are in.
  library('/library'),

  /// The catalog to wander through: the counterpart to searching it.
  browse('/browse'),

  /// Searching the catalogue by name. Opened from the bar rather than a tab: it is a question
  /// asked from wherever the reader already is, and it closes back onto it.
  search('/search'),

  /// One catalogue shelf at its full length. Open with `openShelf`.
  shelf('/shelf/:mediaType/:shelf'),

  /// Who the reader is, and the way into settings.
  profile('/profile'),

  /// Asks for a link to set a new password. Reachable only while signed out.
  forgotPassword('/forgot-password'),

  /// Where a mailed reset link lands, `?token=` and all. The path is the one the server mails,
  /// so a universal link can hand it straight over.
  resetPassword('/reset-password'),

  /// Where a mailed confirmation link lands, on the same terms as [resetPassword].
  verifyEmail('/verify-email'),

  /// The documents a reader has to accept again before the app will let them past.
  agreements('/agreements'),

  /// Everything v1 lets a reader change.
  settings('/settings'),

  /// The name on the account and the address it is reached at.
  profileEdit('/settings/profile'),

  /// A new password, which ends every other session the old one could have reached.
  passwordEdit('/settings/password'),

  /// What the reader may see of titles their source marked 18+.
  matureContent('/settings/mature-content'),

  /// Declared once, and never editable afterwards.
  dateOfBirth('/settings/date-of-birth'),

  /// Deletes the entries on the shelves the reader chooses.
  clearLibrary('/settings/clear-library'),

  /// Where the catalogue comes from, and the attributions its licences require.
  credits('/settings/credits'),

  /// One legal document, read in the app. Open with `openAgreement`.
  agreementDocument('/legal/:document'),

  /// One title, tracked or not. Keyed by the catalogue rather than by an entry, so following a
  /// relation reaches a title nobody tracks yet. Open with `openMedia`.
  media('/media/:source/:externalId'),

  /// What one studio made. Open with `openStudio`.
  studio('/studio/:source/:studioId');

  const AppRoute(this.path);

  final String path;
}
