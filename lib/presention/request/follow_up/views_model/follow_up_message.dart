import 'package:easy_localization/easy_localization.dart';

import '../../../../core/l10n/locale_keys.dart';

/// Who wrote a message in I08 · Follow-up conversation.
enum FollowUpSender { user, assistant }

/// One entry of the follow-up conversation, as display text in the app
/// language. A message is either a voice question ([voiceDuration] is set) or
/// text.
class FollowUpMessage {
  const FollowUpMessage({
    required this.sender,
    required this.meta,
    this.text,
    this.voiceDuration,
  });

  /// The design's conversation, until messages come from the API.
  static List<FollowUpMessage> designSample() => [
        FollowUpMessage(
          sender: FollowUpSender.user,
          voiceDuration: LocaleKeys.followUpVoiceDuration.tr(),
          meta: LocaleKeys.followUpVoiceMeta.tr(),
        ),
        FollowUpMessage(
          sender: FollowUpSender.assistant,
          text: LocaleKeys.followUpAnswer1Text.tr(),
          meta: LocaleKeys.followUpAnswer1Meta.tr(),
        ),
        FollowUpMessage(
          sender: FollowUpSender.user,
          text: LocaleKeys.followUpQuestion2Text.tr(),
          meta: LocaleKeys.followUpQuestion2Meta.tr(),
        ),
        FollowUpMessage(
          sender: FollowUpSender.assistant,
          text: LocaleKeys.followUpAnswer2Text.tr(),
          meta: LocaleKeys.followUpAnswer2Meta.tr(),
        ),
      ];

  final FollowUpSender sender;

  /// Time (and for the assistant, who wrote it), e.g. "AI · 10:25".
  final String meta;
  final String? text;

  /// Length of a voice question, e.g. "0:12".
  final String? voiceDuration;

  bool get isVoice => voiceDuration != null;
  bool get isFromUser => sender == FollowUpSender.user;
}
