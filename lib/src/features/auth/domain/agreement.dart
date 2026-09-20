import 'package:json_annotation/json_annotation.dart';

part 'agreement.g.dart';

/// A document a reader has to accept. Mirrors `dev.nexus.auth.agreements.Agreement`.
///
/// Deliberately has no `unknown` fallback, unlike the catalogue enums: a value this app cannot
/// name is a document it cannot show, and recording acceptance of something nobody was shown
/// is worse than refusing to draw the form at all.
@JsonEnum(valueField: 'wire')
enum Agreement {
  terms('TERMS'),
  privacy('PRIVACY'),

  /// Native only. The web is never asked for it.
  eula('EULA'),

  /// Web only, because the app stores its session in the keychain and sets no cookies. Carried
  /// so the map is total, not because it is expected.
  cookies('COOKIES');

  const Agreement(this.wire);

  /// The name the API uses.
  final String wire;

  /// What a reader calls it. The wire name is shouted and abbreviated, and neither belongs on
  /// a row someone is meant to read.
  String get label => switch (this) {
    Agreement.terms => 'Terms of Service',
    Agreement.privacy => 'Privacy Policy',
    Agreement.eula => 'End User Licence Agreement',
    Agreement.cookies => 'Cookie Policy',
  };
}

/// A document as `GET /agreements` describes it: which one, which version, and where to read it.
@JsonSerializable(createToJson: false)
class AgreementDocument {
  const AgreementDocument({
    required this.document,
    required this.version,
    required this.url,
  });

  factory AgreementDocument.fromJson(Map<String, dynamic> json) =>
      _$AgreementDocumentFromJson(json);

  final Agreement document;

  /// Opaque, and compared only for equality by the server. Sent back untouched.
  final String version;

  /// Where the text lives. The app links out rather than shipping copies, which would go stale
  /// against the version it is accepting.
  final String url;

  /// What to send back to accept this exact version.
  AcceptedAgreement get accepted => AcceptedAgreement(document: document, version: version);
}

/// One acceptance, as both the register body and `POST /agreements/accept` take it.
@JsonSerializable(createFactory: false)
class AcceptedAgreement {
  const AcceptedAgreement({required this.document, required this.version});

  final Agreement document;
  final String version;

  Map<String, dynamic> toJson() => _$AcceptedAgreementToJson(this);
}

/// The words of one document, as `GET /agreements/documents/{document}` serves them.
///
/// [version] and [markdown] arrive in the same answer on purpose: a client cannot then show
/// one revision and record acceptance of another.
@JsonSerializable(createToJson: false)
class AgreementText {
  const AgreementText({
    required this.document,
    required this.version,
    required this.title,
    required this.updated,
    required this.markdown,
  });

  factory AgreementText.fromJson(Map<String, dynamic> json) => _$AgreementTextFromJson(json);

  final Agreement document;
  final String version;
  final String title;

  /// The date on the document's own "last updated" line, already worded by the server.
  final String updated;

  /// A fixed and build-enforced subset: `##` and `###` headings, paragraphs, `- ` lists,
  /// inline code and `[label](/path)` links. Nothing else, and that will not change silently.
  final String markdown;

  /// What to send back to accept exactly the revision these words belong to.
  AcceptedAgreement get accepted => AcceptedAgreement(document: document, version: version);
}
